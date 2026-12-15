# C02: deliberately bounded numerical reference implementation.
# No modifications to C01 functions or experiment.
check_asym_m <- function(m) check_integer(m, "m", min = 2, max = 1000000)
check_asym_a <- function(a) check_numeric(a, "a", min = 0, max = 16, scalar = FALSE)

asym_quad <- function(a, m, kind) {
  b <- stats::qnorm(1 / m, lower.tail = FALSE)
  f <- function(z) {
    lp <- stats::pnorm(z + a, log.p = TRUE)
    if (kind == "derivative") {
      return(exp(log(m - 1) + stats::dnorm(z, log = TRUE) +
                   stats::dnorm(z + a, log = TRUE) + (m - 2) * lp))
    }
    w <- (m - 1) * lp
    stats::dnorm(z) * if (kind == "failure") -expm1(w) else exp(w)
  }
  # Split around the normal center, the decoy transition, and the
  # pairwise failure saddle; avoid a missed narrow or remote integrand.
  cuts <- sort(unique(c(-Inf, -a/2, b-a, 0, Inf)))
  parts <- lapply(seq_len(length(cuts)-1L), function(i) {
    stats::integrate(f, cuts[i], cuts[i+1L], rel.tol = 1e-9,
                     abs.tol = 1e-24, subdivisions = 1000L)
  })
  value <- sum(vapply(parts, function(x) x$value, numeric(1)))
  err <- sum(vapply(parts, function(x) x$abs.error, numeric(1)))
  if (!is.finite(value) || value <= 0 || !is.finite(err) ||
      err > 1e-7 * value + 1e-23 ||
      (kind != "derivative" && value > 1 + 1e-12)) {
    stop("Quadrature precision could not be resolved.", call. = FALSE)
  }
  if (kind != "derivative") min(value, 1) else value
}

#' Limiting Gaussian lineup detection and failure probabilities
#'
#' M9 independent-normal limiting experiment, not finite-sample detection.
#' Numerical domain is restricted to m <= 1000000 and a <= 16 for C02.
#' Failure is integrated directly rather than computed by subtracting from
#' one. Values are numerical approximations; a rounded one is not certainty.
#' @param a Nonnegative local signal, numeric vector, at most 16.
#' @param m Integer panel count from 2 through 1000000.
#' @param failure Logical scalar; return failure rather than detection.
#' @return Numeric vector of probabilities.
#' @export
lineup_limit_probability <- function(a, m, failure = FALSE) {
  m <- check_asym_m(m); check_asym_a(a)
  if (!is.logical(failure) || length(failure) != 1L || is.na(failure)) {
    stop("failure must be TRUE or FALSE.", call. = FALSE)
  }
  vapply(a, function(x) {
    if (x == 0) return(if (failure) 1 - 1/m else 1/m)
    if (m == 2L) return(stats::pnorm(x/sqrt(2), lower.tail = !failure))
    asym_quad(x, m, if (failure) "failure" else "power")
  }, numeric(1))
}

#' Derivative of limiting lineup detection
#'
#' Evaluate the strictly positive derivative with respect to local signal.
#' @param a Nonnegative local signal, numeric vector, at most 16.
#' @param m Integer panel count from 2 through 1000000.
#' @return Numeric vector of derivatives.
#' @export
lineup_limit_derivative <- function(a, m) {
  m <- check_asym_m(m); check_asym_a(a)
  if (m == 2L) return(stats::dnorm(a/sqrt(2))/sqrt(2))
  vapply(a, asym_quad, numeric(1), m = m, kind = "derivative")
}

#' Invert limiting Gaussian lineup detection
#'
#' Use the M11 analytic bracket and direct failure integration above one
#' half. Only interior thresholds are allowed. Numerical support excludes
#' thresholds within 1e-8 times chance of chance, or within 1e-12 of one.
#' Numerical failure is an error, not mathematical infeasibility.
#' @param m Integer panel count from 2 through 1000000.
#' @param tau Required probability strictly between chance and one.
#' @return List with local signal a, analytic bracket, and residual on the
#'   probability scale (detection minus target, evaluated without cancellation
#'   in the upper tail). This is not an interval with certified coverage.
#' @export
lineup_limit_inverse <- function(m, tau) {
  m <- check_asym_m(m)
  check_numeric(tau, "tau", min = 1/m, max = 1, strict_min = TRUE, strict_max = TRUE)
  if (tau - 1/m < 1e-8/m || 1-tau < 1e-12) {
    stop("Interior threshold outside the C02 numerical support.", call. = FALSE)
  }
  z <- stats::qnorm(tau)
  b <- stats::qnorm(1/m, lower.tail = FALSE)
  lo <- max(b+z, sqrt(2)*z)
  hi <- sqrt(2)*stats::qnorm((1-tau)/(m-1), lower.tail = FALSE)
  f <- if (tau > .5) {
    function(a) (1-tau) - lineup_limit_probability(a, m, failure = TRUE)
  } else {
    function(a) lineup_limit_probability(a, m) - tau
  }
  if (m == 2L) {
    a <- sqrt(2)*z
  } else {
    # Strict mathematical brackets for m>2; do not silently extend them.
    if (lo <= 0 || hi > 16 || hi <= lo || f(lo) > 0 || f(hi) < 0) {
      stop("Analytic root bracket unresolved at numerical precision.", call. = FALSE)
    }
    a <- stats::uniroot(f, c(lo, hi), tol = 1e-12, check.conv = TRUE)$root
  }
  residual <- f(a)
  if (!is.finite(a) || a <= 0 || abs(residual) > 1e-8*min(tau, 1-tau)+1e-15) {
    stop("Inverse residual outside numerical tolerance.", call. = FALSE)
  }
  list(a = a, bracket = c(lower = lo, upper = hi), residual = residual)
}

#' Limiting normalized isotropic heterogeneity frontier
#'
#' M10 and M11: normalized H/(n Delta^2) and ratio to the known-direction,
#' known-covariance Z frontier at matched size 1/m. Boundary statuses are
#' mathematical, not numerical. There is no finite-sample collision ceiling
#' in this limiting experiment. Interior numerical restrictions are those of
#' [lineup_limit_inverse()]. Ratio is undefined at the boundaries.
#' @param m Integer panel count from 2 through 1000000.
#' @param tau Required probability between zero and one, inclusive.
#' @return List with status, a, normalized_frontier, z_frontier, ratio,
#'   bracket and residual. NA denotes an undefined or infeasible quantity.
#' @export
lineup_limit_frontier <- function(m, tau) {
  m <- check_asym_m(m)
  check_numeric(tau, "tau", min = 0, max = 1)
  if (tau <= 1/m || tau == 1) {
    unbounded <- tau <= 1/m
    return(list(status = if (unbounded) "unbounded" else "infeasible",
                a = if (unbounded) 0 else NA_real_,
                normalized_frontier = if (unbounded) Inf else NA_real_,
                z_frontier = if (unbounded) Inf else NA_real_, ratio = NA_real_,
                bracket = c(lower = NA_real_, upper = NA_real_), residual = NA_real_))
  }
  inv <- lineup_limit_inverse(m, tau)
  az <- stats::qnorm(1/m, lower.tail = FALSE) + stats::qnorm(tau)
  ratio <- (az/inv$a)^2
  if (az <= 0 || !is.finite(ratio) || ratio <= 0 || ratio >= 1) {
    stop("Frontier ordering unresolved at numerical precision.", call. = FALSE)
  }
  list(status = "finite", a = inv$a, normalized_frontier = 1/inv$a^2,
       z_frontier = 1/az^2, ratio = ratio, bracket = inv$bracket,
       residual = inv$residual)
}

#' Conventional Gaussian detection benchmarks
#'
#' Evaluate the known-parameter equal-prior individual classification accuracy,
#' known-direction known-covariance one-sided Z-test power, or two-sample
#' Hotelling power. The latter uses the bivariate common-covariance model
#' (p=2, n>=2) and R's noncentral F convention lambda=n*d^2/2.
#' @param d Nonnegative finite Mahalanobis separations (vector).
#' @param criterion One of `classification`, `z`, or `hotelling`.
#' @param n Number of observations per group (ignored for classification).
#' @param alpha Test size in (0,1) (ignored for classification).
#' @return Numeric vector of accuracy or power.
#' @export
benchmark_detection <- function(d, criterion = c("classification", "z", "hotelling"), n = 30L, alpha = 0.05) {
  criterion <- match.arg(criterion)
  check_numeric(d, "d", min = 0, scalar = FALSE)
  if (criterion == "classification") return(stats::pnorm(d / 2))
  n <- check_nm(n, 2L)$n
  check_numeric(alpha, "alpha", min = 0, max = 1, strict_min = TRUE, strict_max = TRUE)
  if (criterion == "z") {
    out <- stats::pnorm(d * sqrt(n / 2) - stats::qnorm(alpha, lower.tail = FALSE))
    out[d == 0] <- alpha
    return(out)
  }
  if (n < 2L) stop("Bivariate Hotelling test requires n >= 2.", call. = FALSE)
  df2 <- 2 * n - 3
  critical <- stats::qf(alpha, 2, df2, lower.tail = FALSE)
  lambda <- n / 2 * d^2
  if (any(!is.finite(lambda))) stop("Noncentrality outside numerical range.", call. = FALSE)
  out <- stats::pf(critical, 2, df2, ncp = lambda, lower.tail = FALSE)
  out[d == 0] <- alpha
  out
}

#' Isotropic frontier for a conventional Gaussian benchmark
#'
#' Exact analytical inverses for classification and Z power; numerically invert
#' the noncentral F power for Hotelling. The covariance is assumed known at
#' each heterogeneity level for the Z benchmark. Thresholds at the baseline
#' are unbounded; thresholds at one are infeasible for finite positive H.
#' @param tau Required probability between zero and one, inclusive.
#' @param Delta Fixed positive distance between the bivariate means.
#' @param criterion One of `classification`, `z`, or `hotelling`.
#' @param n Number of observations per group (ignored for classification).
#' @param alpha Test size in (0,1) (ignored for classification).
#' @param tol Absolute separation root tolerance for Hotelling.
#' @return List with status, H, and d.
#' @export
benchmark_frontier <- function(tau, Delta = 2, criterion = c("classification", "z", "hotelling"), n = 30L, alpha = 0.05, tol = 1e-10) {
  criterion <- match.arg(criterion)
  check_numeric(tau, "tau", min = 0, max = 1)
  check_numeric(Delta, "Delta", min = 0, strict_min = TRUE)
  check_numeric(tol, "tol", min = 0, strict_min = TRUE)
  baseline <- benchmark_detection(0, criterion, n, alpha)
  if (tau <= baseline) return(frontier_result("unbounded", Inf, 0))
  if (tau >= 1) return(frontier_result("infeasible", NA_real_, NA_real_))
  if (tau - baseline <= 4 * .Machine$double.eps || 1 - tau <= 4 * .Machine$double.eps) stop("Threshold is too close to a numerical boundary.", call. = FALSE)
  d <- switch(criterion,
    classification = 2 * stats::qnorm(tau),
    z = sqrt(2 / n) * (stats::qnorm(alpha, lower.tail = FALSE) + stats::qnorm(tau)),
    hotelling = positive_root(function(x) benchmark_detection(x, criterion, n, alpha) - tau, tol))
  H <- 2 * (Delta / d)^2
  if (d <= 0 || !is.finite(H) || H <= 0) stop("Frontier is outside numerical range.", call. = FALSE)
  frontier_result("finite", H, d)
}

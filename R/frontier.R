#' Exact-reference isotropic lineup frontier
#'
#' Handle unbounded and infeasible regimes for any n,m. For an interior
#' threshold, invert the exact reference formula (n=1 or m=2). A numerically
#' indistinguishable boundary or unbracketed root is an error, not a zero
#' heterogeneity solution. The ceiling may round to one for large n.
#' @param n Number of observations per group.
#' @param m Number of panels.
#' @param tau Required detection probability between zero and one, inclusive.
#' @param Delta Fixed positive distance between bivariate population means.
#' @param tol Absolute separation root tolerance.
#' @return List with status (`finite`, `unbounded`, `infeasible`), H, d, ceiling.
#'   Infeasible H and d are NA; unbounded H is Inf and limiting d is zero.
#' @export
lineup_frontier_exact <- function(n, m, tau, Delta = 2, tol = 1e-10) {
  nm <- check_nm(n, m); n <- nm$n; m <- nm$m
  check_numeric(tau, "tau", min = 0, max = 1)
  check_numeric(Delta, "Delta", min = 0, strict_min = TRUE)
  check_numeric(tol, "tol", min = 0, strict_min = TRUE)
  ceiling <- lineup_ceiling(n, m)
  if (tau <= 1 / m) return(frontier_result("unbounded", Inf, 0, ceiling = ceiling))
  if (tau >= ceiling) {
    if (tau < 1 && abs(tau - ceiling) <= 4 * .Machine$double.eps && tau != ceiling) {
      stop("Threshold is numerically indistinguishable from the ceiling.", call. = FALSE)
    }
    return(frontier_result("infeasible", NA_real_, NA_real_, ceiling = ceiling))
  }
  if (ceiling - tau <= 4 * .Machine$double.eps || tau - 1 / m <= 4 * .Machine$double.eps) {
    stop("Interior threshold is too close to a numerical boundary.", call. = FALSE)
  }
  d <- positive_root(function(x) lineup_exact(n, m, x) - tau, tol)
  H <- 2 * (Delta / d)^2
  if (d <= 0 || !is.finite(H) || H <= 0) stop("Frontier is outside numerical range.", call. = FALSE)
  frontier_result("finite", H, d, ceiling = ceiling)
}

#' Confidence bracket for the isotropic lineup frontier
#'
#' Uses an independently prespecified finite grid and common threshold draws.
#' Hoeffding's inequality and a union bound over grid points give simultaneous
#' coverage of at least `level` for population detection probabilities, without
#' requiring independence across grid points. Population monotonicity then
#' brackets the exact inverse. Do not adapt the grid after inspecting these
#' same draws unless separately accounting for the selection. No root of a
#' noisy curve is represented as exact. Infinite or zero interval endpoints
#' denote unresolved numerical bounds, not attained population boundaries.
#' @param draws Independent replicates from [simulate_lineup_thresholds()].
#' @param d_grid Fixed increasing grid of nonnegative finite separations.
#' @param tau Required detection probability between zero and one, inclusive.
#' @param Delta Fixed positive distance between population means.
#' @param level Simultaneous confidence level, strictly between zero and one.
#' @return List with status, d_interval, H_interval, estimated crossing grid
#'   point (not an exact root), curve, level, and Hoeffding radius. Possible
#'   statuses are `unbounded`, `infeasible`, `bracketed`, `partial`,
#'   `unresolved`, and `inconsistent`.
#' @export
lineup_frontier_bracket <- function(draws, d_grid, tau, Delta = 2, level = 0.95) {
  check_threshold_draws(draws)
  check_numeric(d_grid, "d_grid", min = 0, scalar = FALSE)
  if (length(d_grid) < 2L || any(diff(d_grid) <= 0)) stop("d_grid must be strictly increasing with at least two points.", call. = FALSE)
  check_numeric(tau, "tau", min = 0, max = 1)
  check_numeric(Delta, "Delta", min = 0, strict_min = TRUE)
  check_numeric(level, "level", min = 0, max = 1, strict_min = TRUE, strict_max = TRUE)
  chance <- 1 / draws$m; ceiling <- lineup_ceiling(draws$n, draws$m)
  if (tau <= chance) return(list(status = "unbounded", H_interval = c(Inf, Inf), d_interval = c(0, 0), ceiling = ceiling))
  if (tau >= ceiling) return(list(status = "infeasible", H_interval = c(NA_real_, NA_real_), d_interval = c(NA_real_, NA_real_), ceiling = ceiling))
  if (ceiling - tau <= 4 * .Machine$double.eps || tau - chance <= 4 * .Machine$double.eps) stop("Threshold is too close to a numerical boundary.", call. = FALSE)
  curve <- estimate_lineup_threshold(draws, d_grid)
  radius <- sqrt(log(2 * length(d_grid) / (1 - level)) / (2 * draws$reps))
  curve$lower <- pmax(chance, curve$estimate - radius)
  curve$upper <- pmin(ceiling, curve$estimate + radius)
  curve$lower[curve$d == 0] <- chance
  curve$upper[curve$d == 0] <- chance
  curve$lower <- cummax(curve$lower)
  curve$upper <- rev(cummin(rev(curve$upper)))
  if (any(curve$lower > curve$upper)) {
    return(list(status = "inconsistent", H_interval = c(NA_real_, NA_real_), d_interval = c(NA_real_, NA_real_), curve = curve, level = level, radius = radius, ceiling = ceiling))
  }
  lo <- max(c(0, curve$d[curve$upper < tau]))
  hi <- min(c(Inf, curve$d[curve$lower >= tau]))
  if (lo > hi) return(list(status = "inconsistent", H_interval = c(NA_real_, NA_real_), d_interval = c(NA_real_, NA_real_), curve = curve, level = level, radius = radius, ceiling = ceiling))
  status <- if (lo > 0 && is.finite(hi)) "bracketed" else if (lo > 0 || is.finite(hi)) "partial" else "unresolved"
  H <- 2 * (Delta / c(hi, lo))^2
  crossing <- min(c(Inf, curve$d[curve$estimate >= tau]))
  list(status = status, d_interval = c(lower = lo, upper = hi),
       H_interval = stats::setNames(H, c("lower", "upper")), estimated_crossing_grid = crossing,
       curve = curve, level = level, radius = radius, ceiling = ceiling)
}

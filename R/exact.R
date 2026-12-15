#' Combinatorial detection ceiling
#'
#' Low-noise limit for signed indexed target identification with independent
#' decoys sampled with replacement. At large n the mathematical ceiling below
#' one can round to one in floating point.
#' @param n Number of observations per group.
#' @param m Number of panels.
#' @return Numeric scalar.
#' @export
lineup_ceiling <- function(n, m) {
  nm <- check_nm(n, m); n <- nm$n; m <- nm$m
  u <- exp(-lchoose(2 * n, n))
  if (u == 0 || m * u < .Machine$double.eps / 2) return(1)
  min(1, -expm1(m * log1p(-u)) / (m * u))
}

#' Exact Gaussian detection probability in reference cases
#'
#' Evaluate M4 for m=2 (any n) or n=1 (any m). At d=0 return exact chance.
#' For other n,m use Monte Carlo. For m=2 the exchange count is hypergeometric;
#' the sum is evaluated in probability space without large binomial coefficients.
#' @param n Number of observations per group.
#' @param m Number of panels.
#' @param d Nonnegative finite Mahalanobis separation (numeric vector).
#' @return Numeric vector of optimal detection probabilities.
#' @export
lineup_exact <- function(n, m, d) {
  nm <- check_nm(n, m); n <- nm$n; m <- nm$m
  check_numeric(d, "d", min = 0, scalar = FALSE)
  if (n == 1L) {
    q <- 2^(1 - m) / m + (2 / m) * (1 - 2^(1 - m)) * stats::pnorm(d / sqrt(2))
  } else if (m == 2L) {
    if (n > 1000000L) stop("Two-panel exact sum limited to n <= 1000000.", call. = FALSE)
    k <- 0:n
    w <- stats::dhyper(k, n, n, n)
    q <- vapply(d, function(x) sum(w * stats::pnorm(x * sqrt(k / 2))), numeric(1))
  } else {
    stop("Exact formula is available only for n=1 or m=2.", call. = FALSE)
  }
  q[d == 0] <- 1 / m
  q
}

#' Conditional detection from the target rank
#'
#' M4 rank identity. Assumes no tied distinct allocations, as occurs almost
#' surely under continuous Gaussian sampling. Evaluates the difference of
#' powers in log space; K must be an exactly representable integer no greater
#' than 2^53-1. This does not enumerate allocations.
#' @param L Number of distinct allocations scoring below the target (vector).
#' @param K Number of possible allocations.
#' @param m Number of panels.
#' @return Numeric vector of conditional detection probabilities.
#' @export
lineup_rank_probability <- function(L, K, m) {
  check_numeric(K, "K", min = 2, max = 2^53 - 1)
  if (K != floor(K)) stop("K must be an integer.", call. = FALSE)
  check_numeric(L, "L", min = 0, max = K - 1, scalar = FALSE)
  if (any(L != floor(L))) stop("L must contain integers.", call. = FALSE)
  m <- check_integer(m, "m", min = 2)
  # q = (a^(m-1)/m) * [1-(1-1/(L+1))^m] / [1/(L+1)]
  # log(a) uses log1p near a=1 to avoid loss in the upper tail.
  a <- (L + 1) / K
  loga <- log(a)
  near <- a > 0.5
  loga[near] <- log1p(-(K - (L[near] + 1)) / K)
  u <- 1 / (L + 1)
  exp((m - 1) * loga) * (-expm1(m * log1p(-u)) / (m * u))
}

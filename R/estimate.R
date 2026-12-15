#' Direct Monte Carlo lineup detection
#'
#' Independently generate standardized observations, random target positions,
#' and all balanced allocations; select a winning panel with random tie
#' breaking. Estimate success from Bernoulli trials. Uses the caller's RNG.
#' @param n Number of observations per group.
#' @param m Number of panels.
#' @param d Nonnegative finite Mahalanobis separation (scalar).
#' @param reps Number of independent replicates (at least two).
#' @return List with estimate, Monte Carlo standard error, replication count,
#'   and number of correct decisions. Standard error is descriptive, not a
#'   guaranteed confidence bound (especially near zero or one).
#' @export
estimate_lineup_direct <- function(n, m, d, reps = 2000L) {
  nm <- check_nm(n, m); n <- nm$n; m <- nm$m
  check_numeric(d, "d", min = 0)
  reps <- check_integer(reps, "reps", min = 2)
  success <- logical(reps)
  for (i in seq_len(reps)) {
    a <- draw_allocations(n, m)
    j <- sample.int(m, 1L)
    y <- d / 2 * a[, j] + stats::rnorm(2L * n)
    score <- as.vector(crossprod(a, y))
    winners <- which(score == max(score))
    success[i] <- winners[sample.int(length(winners), 1L)] == j
  }
  list(estimate = mean(success), se = stats::sd(success) / sqrt(reps),
       reps = reps, correct = sum(success))
}

#' Simulate Gaussian random thresholds
#'
#' Independently draw the noise and uniform balanced decoys with replacement
#' conditional on a fixed genuine allocation. Store the maximum nonduplicate
#' threshold T and weight 1/(1+B), with T=-Inf if all decoys duplicate g.
#' These draws can evaluate every separation using common random numbers.
#' @param n Number of observations per group.
#' @param m Number of panels.
#' @param reps Number of independent replicates (at least two).
#' @return Object of class `gl_threshold_draws` containing n, m, threshold,
#'   duplicates, weight, and reps.
#' @export
simulate_lineup_thresholds <- function(n, m, reps = 2000L) {
  nm <- check_nm(n, m); n <- nm$n; m <- nm$m
  reps <- check_integer(reps, "reps", min = 2)
  g <- fixed_g(n)
  threshold <- numeric(reps); duplicates <- integer(reps)
  for (i in seq_len(reps)) {
    a <- draw_allocations(n, m - 1L)
    z <- stats::rnorm(2L * n)
    difference <- g - a
    k <- colSums(difference != 0) / 2
    nonduplicate <- k > 0
    duplicates[i] <- sum(!nonduplicate)
    threshold[i] <- if (any(nonduplicate)) {
      max(-as.vector(crossprod(difference[, nonduplicate, drop = FALSE], z)) /
            (2 * k[nonduplicate]))
    } else -Inf
  }
  structure(list(n = n, m = m, threshold = threshold,
                 duplicates = duplicates, weight = 1 / (1 + duplicates),
                 reps = reps), class = "gl_threshold_draws")
}

check_threshold_draws <- function(draws) {
  if (!inherits(draws, "gl_threshold_draws")) stop("draws must come from simulate_lineup_thresholds().", call. = FALSE)
  nm <- check_nm(draws$n, draws$m)
  reps <- check_integer(draws$reps, "reps", min = 2)
  if (!is.numeric(draws$threshold) || length(draws$threshold) != reps ||
      anyNA(draws$threshold) || any(draws$threshold == Inf) ||
      !is.numeric(draws$duplicates) || length(draws$duplicates) != reps ||
      anyNA(draws$duplicates) || any(draws$duplicates != floor(draws$duplicates)) ||
      any(draws$duplicates < 0 | draws$duplicates >= nm$m) ||
      !is.numeric(draws$weight) || length(draws$weight) != reps ||
      anyNA(draws$weight) || any(draws$weight != 1 / (1 + draws$duplicates)) ||
      any((draws$threshold == -Inf) != (draws$duplicates == nm$m - 1L))) {
    stop("Malformed threshold draws.", call. = FALSE)
  }
  invisible(draws)
}

#' Evaluate a common-random-number detection curve
#'
#' Average the weighted indicators I(T < d)/(1+B). Standard errors are
#' pointwise Monte Carlo standard errors; grid estimates are dependent.
#' @param draws Independent replicates from [simulate_lineup_thresholds()].
#' @param d Nonnegative finite separations (vector).
#' @return Data frame of separation, estimate, standard error, and reps.
#' @export
estimate_lineup_threshold <- function(draws, d) {
  check_threshold_draws(draws)
  check_numeric(d, "d", min = 0, scalar = FALSE)
  result <- vapply(d, function(x) {
    v <- draws$weight * (draws$threshold < x)
    c(estimate = mean(v), se = stats::sd(v) / sqrt(draws$reps))
  }, numeric(2))
  data.frame(d = d, estimate = result[1L, ], se = result[2L, ], reps = draws$reps,
             row.names = NULL)
}

#' Conditional-rank Monte Carlo detection
#'
#' Enumerate all balanced allocations and integrate out the decoys and tie
#' breaking exactly conditional on each Gaussian draw. Uses common noise
#' across separation values, and an outer Monte Carlo expectation over noise.
#' Distinct-allocation score ties are rejected rather than silently applying
#' the almost-sure formula outside its assumptions. At finite precision,
#' extraordinarily large separations may create such artificial ties.
#' @param n Number of observations per group.
#' @param m Number of panels.
#' @param d Nonnegative finite separations (vector).
#' @param reps Number of independent noise replicates (at least two).
#' @param max_allocations Enumeration limit passed to [enumerate_allocations()].
#' @return Data frame with d, estimate, se, and reps.
#' @export
estimate_lineup_rank <- function(n, m, d, reps = 2000L, max_allocations = 20000L) {
  nm <- check_nm(n, m); n <- nm$n; m <- nm$m
  check_numeric(d, "d", min = 0, scalar = FALSE)
  reps <- check_integer(reps, "reps", min = 2)
  a <- enumerate_allocations(n, max_allocations)
  g <- a[, 1L]; K <- ncol(a)
  noise <- matrix(stats::rnorm(2L * n * reps), nrow = 2L * n)
  result <- vapply(d, function(x) {
    vals <- numeric(reps)
    for (i in seq_len(reps)) {
      y <- x / 2 * g + noise[, i]
      score <- as.vector(crossprod(a, y))
      if (any(!is.finite(score)) || sum(score == score[1L]) != 1L) {
        stop("Nonfinite scores or distinct-allocation target ties; rank identity not applicable.", call. = FALSE)
      }
      vals[i] <- lineup_rank_probability(sum(score < score[1L]), K, m)
    }
    c(estimate = mean(vals), se = stats::sd(vals) / sqrt(reps))
  }, numeric(2))
  data.frame(d = d, estimate = result[1L, ], se = result[2L, ], reps = reps,
             row.names = NULL)
}

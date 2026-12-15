#' Sample balanced signed allocations
#'
#' Draw independent uniform allocations with replacement. Columns are panels;
#' rows are observations. Exact duplicates are allowed.
#' @param n Number of observations per group, a positive integer.
#' @param count Number of allocations to sample.
#' @return A numeric matrix of balanced -1/+1 columns.
#' @export
sample_allocations <- function(n, count = 1L) {
  n <- check_nm(n, 2L)$n
  count <- check_integer(count, "count")
  draw_allocations(n, count)
}

#' Enumerate balanced signed allocations
#'
#' The first column is the fixed allocation with the first n entries +1.
#' Enumeration is deliberately bounded to prevent accidental large matrices.
#' @param n Number of observations per group.
#' @param max_allocations Maximum allowed number of columns (hard cap 100000).
#' @return A numeric matrix, with one balanced allocation per column.
#' @export
enumerate_allocations <- function(n, max_allocations = 20000L) {
  n <- check_nm(n, 2L)$n
  max_allocations <- check_integer(max_allocations, "max_allocations", max = 100000L)
  if (lchoose(2 * n, n) > log(max_allocations) + 1e-12) {
    stop("Allocation space exceeds enumeration limit.", call. = FALSE)
  }
  idx <- utils::combn(2L * n, n)
  a <- matrix(-1, nrow = 2L * n, ncol = ncol(idx))
  a[cbind(as.vector(idx), rep(seq_len(ncol(a)), each = n))] <- 1
  a
}

#' Generate the balanced Gaussian lineup experiment
#'
#' Draw all panel allocations independently with replacement, choose a uniform
#' target index, then generate common pooled profiles conditional on the target.
#' The returned target and parameters are research truth, not observer inputs.
#' @param n Number of observations per group.
#' @param m Number of lineup panels, at least two.
#' @param delta Finite numeric vector of signed population mean differences.
#' @param Sigma Symmetric positive definite common covariance matrix.
#' @return List containing `X` (profiles), `allocations`, `target`, `g`,
#'   `delta`, `Sigma`, `H` (trace), and `d` (Mahalanobis separation).
#' @export
gaussian_lineup <- function(n, m, delta = c(2, 0), Sigma = diag(2)) {
  nm <- check_nm(n, m); n <- nm$n; m <- nm$m
  check_numeric(delta, "delta", scalar = FALSE)
  p <- length(delta)
  if (!is.matrix(Sigma) || !is.numeric(Sigma) ||
      !identical(dim(Sigma), c(p, p)) || any(!is.finite(Sigma)) ||
      !isSymmetric(Sigma, tol = 0)) {
    stop("Sigma must be a finite symmetric matrix matching delta.", call. = FALSE)
  }
  U <- tryCatch(chol(Sigma), error = function(e) stop("Sigma must be positive definite.", call. = FALSE))
  a <- draw_allocations(n, m)
  j <- sample.int(m, 1L)
  g <- a[, j]
  X <- matrix(stats::rnorm(2L * n * p), nrow = 2L * n) %*% U + outer(g, delta / 2)
  d <- sqrt(sum(forwardsolve(t(U), delta)^2))
  list(X = X, allocations = a, target = j, g = g, delta = delta,
       Sigma = Sigma, H = sum(diag(Sigma)), d = d)
}

#' Score balanced lineup allocations
#'
#' Compute signed scores for a common vector of projected observations. For
#' the Gaussian oracle use y = X %*% solve(Sigma, delta), or the standardized
#' projection from M3. At d=0 a fixed standardized projection is valid.
#' @param y Numeric projection vector, one entry per observation.
#' @param allocations Matrix of balanced signed columns.
#' @return Numeric vector of panel scores.
#' @export
lineup_scores <- function(y, allocations) {
  check_numeric(y, "y", scalar = FALSE)
  check_balanced(allocations)
  if (length(y) != nrow(allocations)) stop("y must match allocation rows.", call. = FALSE)
  as.vector(crossprod(allocations, y))
}

#' Select a maximum signed-score panel
#'
#' Resolve exact score ties uniformly over the maximizing panel indices.
#' @param scores Finite numeric vector of scores.
#' @return Integer selected panel index.
#' @export
select_lineup_panel <- function(scores) {
  check_numeric(scores, "scores", scalar = FALSE)
  idx <- which(scores == max(scores))
  idx[sample.int(length(idx), 1L)]
}

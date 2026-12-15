check_integer <- function(x, name, min = 1, max = .Machine$integer.max) {
  if (!is.numeric(x) || is.complex(x) || length(x) != 1L || !is.finite(x) ||
      x != floor(x) || x < min || x > max) {
    stop(name, " must be a whole number in [", min, ", ", max, "].", call. = FALSE)
  }
  as.integer(x)
}
check_numeric <- function(x, name, min = -Inf, max = Inf, scalar = TRUE,
                          strict_min = FALSE, strict_max = FALSE) {
  if (!is.numeric(x) || is.complex(x) || !length(x) || (scalar && length(x) != 1L) ||
      any(!is.finite(x)) || any(x < min) || any(x > max) ||
      (strict_min && any(x == min)) || (strict_max && any(x == max))) {
    stop(name, " is outside its permitted numeric domain.", call. = FALSE)
  }
  invisible(x)
}
check_nm <- function(n, m) {
  list(n = check_integer(n, "n", max = floor(.Machine$integer.max / 2)),
       m = check_integer(m, "m", min = 2))
}
fixed_g <- function(n) rep(c(1, -1), each = n)
# Internal sampling; callers validate dimensions once.
draw_allocations <- function(n, count) {
  a <- matrix(-1, nrow = 2L * n, ncol = count)
  for (j in seq_len(count)) a[sample.int(2L * n, n), j] <- 1
  a
}
check_balanced <- function(a) {
  if (!is.matrix(a) || !is.numeric(a) || nrow(a) < 2L ||
      nrow(a) %% 2L || ncol(a) < 1L || anyNA(a) ||
      any(!a %in% c(-1, 1)) || any(colSums(a) != 0)) {
    stop("allocations must be a matrix of balanced -1/+1 columns.", call. = FALSE)
  }
}
# Bounded positive-root inversion. A failure to bracket is not infeasibility.
positive_root <- function(fun, tol = 1e-9) {
  check_numeric(tol, "tol", min = 0, strict_min = TRUE)
  hi <- 1
  for (i in seq_len(100L)) {
    fhi <- fun(hi)
    if (!is.finite(fhi)) stop("Nonfinite function during root search.")
    if (fhi >= 0) return(stats::uniroot(fun, c(0, hi), tol = tol)$root)
    hi <- 2 * hi
  }
  stop("Could not bracket a positive root at numerical precision.", call. = FALSE)
}
frontier_result <- function(status, H, d, ...) {
  structure(list(status = status, H = H, d = d, ...), class = "gl_frontier")
}

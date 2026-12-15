test_that("two exact families agree with independent sums and boundaries", {
  d <- c(0, .1, .5, 1, 2, 4)
  expect_equal(lineup_exact(1, 2, d), .25 + .5 * pnorm(d / sqrt(2)))
  for (n in c(2, 3, 5, 10)) {
    ref <- vapply(d, function(x) sum(choose(n, 0:n)^2 * pnorm(x * sqrt((0:n) / 2))) / choose(2*n, n), numeric(1))
    expect_equal(lineup_exact(n, 2, d), ref, tolerance = 1e-12)
    expect_true(all(diff(lineup_exact(n, 2, d)) > 0))
  }
  for (m in c(2, 3, 9, 20)) {
    p <- pnorm(d / sqrt(2))
    expect_equal(lineup_exact(1, m, d), p * lineup_rank_probability(1, 2, m) + (1 - p) * lineup_rank_probability(0, 2, m))
    expect_equal(lineup_exact(1, m, 0), 1/m)
  }
  expect_error(lineup_exact(3, 3, 1), "only")
  expect_error(lineup_exact(2, 2, -1), "domain")
})

test_that("rank identity telescopes and matches explicit binomial and occupancy expressions", {
  for (K in c(2, 6, 20, 252)) for (m in c(2, 3, 9, 20)) {
    L <- 0:(K-1)
    direct <- vapply(L, function(r) sum(choose(m-1, 0:(m-1)) * (r/K)^(m-1-(0:(m-1))) * (1/K)^(0:(m-1)) / (1+0:(m-1))), numeric(1))
    q <- lineup_rank_probability(L, K, m)
    expect_equal(q, direct, tolerance = 1e-12)
    expect_equal(mean(q), 1/m, tolerance = 1e-12)
    expect_true(all(diff(q) > 0))
  }
  for (n in c(1, 2, 3, 5, 10)) for (m in c(2, 9, 20)) {
    K <- choose(2*n,n)
    expect_equal(lineup_ceiling(n,m), mean((1-1/K)^(0:(m-1))), tolerance = 1e-12)
    expect_equal(lineup_rank_probability(K-1,K,m), lineup_ceiling(n,m), tolerance = 1e-12)
    expect_true(lineup_ceiling(n,m) < 1)
    expect_true(lineup_ceiling(n,m) > 1/m)
  }
  expect_equal(lineup_ceiling(30,9), 1)
  expect_equal(lineup_rank_probability(2^53-2, 2^53-1, 20), 1, tolerance = 1e-14)
  expect_error(lineup_rank_probability(2,2,9), "domain")
  expect_error(lineup_rank_probability(0,2^53,9), "domain")
})

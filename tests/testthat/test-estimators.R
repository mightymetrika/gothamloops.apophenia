test_that("threshold draws implement strict comparisons and duplicate weights", {
  draws <- structure(list(n=1L,m=3L,threshold=c(-Inf,0,1),duplicates=c(2L,1L,0L),weight=c(1/3,1/2,1),reps=3L),class="gl_threshold_draws")
  out <- estimate_lineup_threshold(draws,c(0,.5,1,2))
  expect_equal(out$estimate,c(1/3,1/3+1/2,1/3+1/2,1/3+1/2+1)/3)
  set.seed(24)
  draws <- simulate_lineup_thresholds(1,3,2000)
  expect_equal(draws$weight,1/(1+draws$duplicates))
  expect_equal(draws$threshold == -Inf,draws$duplicates == 2)
  expect_true(all(diff(estimate_lineup_threshold(draws,c(0,.5,1,2,4))$estimate)>=0))
  expect_error(estimate_lineup_threshold(draws,-1),"domain")
})

test_that("independent Monte Carlo methods agree with exact reference families", {
  # Nonasymptotic broad acceptance bounds: 1e-7 pointwise Hoeffding error.
  reps <- 3000L
  radius <- sqrt(log(2/1e-7)/(2*reps))
  for (s in list(c(1,9),c(3,2))) {
    n <- s[1]; m <- s[2]; d <- c(0,.8,2)
    set.seed(101+n)
    direct <- vapply(d,function(x) estimate_lineup_direct(n,m,x,reps)$estimate,numeric(1))
    set.seed(201+n)
    threshold <- estimate_lineup_threshold(simulate_lineup_thresholds(n,m,reps),d)$estimate
    set.seed(301+n)
    rank <- estimate_lineup_rank(n,m,d,reps)$estimate
    truth <- lineup_exact(n,m,d)
    expect_true(all(abs(direct-truth) <= radius))
    expect_true(all(abs(threshold-truth) <= radius))
    expect_true(all(abs(rank-truth) <= radius))
  }
})

test_that("confidence brackets preserve frontier orientation and mathematical regimes", {
  set.seed(25)
  draws <- simulate_lineup_thresholds(3,2,8000)
  grid <- seq(0,4,by=.05)
  exact <- lineup_frontier_exact(3,2,.8)
  out <- lineup_frontier_bracket(draws,grid,.8,level=.999)
  expect_equal(out$status,"bracketed")
  expect_true(out$d_interval[1] <= exact$d && exact$d <= out$d_interval[2])
  expect_true(out$H_interval[1] <= exact$H && exact$H <= out$H_interval[2])
  expect_true(all(diff(out$curve$lower)>=0))
  expect_true(all(diff(out$curve$upper)>=0))
  expect_equal(lineup_frontier_bracket(draws,grid,.5)$status,"unbounded")
  expect_equal(lineup_frontier_bracket(draws,grid,1)$status,"infeasible")
  expect_error(lineup_frontier_bracket(draws,c(0,2,1),.8),"increasing")
  partial <- lineup_frontier_bracket(draws,c(0,.01),.8,level=.999)
  expect_equal(partial$status,"partial")
  expect_equal(partial$d_interval[2],c(upper=Inf))
  expect_equal(partial$H_interval[1],c(lower=0))
})

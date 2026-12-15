test_that("exact frontier has correct regimes, inversion and scale", {
  for (s in list(c(1,3),c(3,2),c(10,2))) {
    n <- s[1]; m <- s[2]; tau <- (1/m + lineup_ceiling(n,m))/2
    f <- lineup_frontier_exact(n,m,tau)
    expect_equal(f$status,"finite")
    expect_equal(lineup_exact(n,m,f$d),tau,tolerance=1e-8)
    expect_equal(f$H * f$d^2,8)
    expect_equal(lineup_frontier_exact(n,m,tau,Delta=6)$H,9*f$H)
    expect_equal(lineup_frontier_exact(n,m,1/m)$H,Inf)
    expect_equal(lineup_frontier_exact(n,m,lineup_ceiling(n,m))$status,"infeasible")
    expect_true(is.na(lineup_frontier_exact(n,m,1)$H))
  }
  expect_error(lineup_frontier_exact(3,9,.6),"only")
})

test_that("benchmark inversions and size matched Z ordering are correct", {
  expect_equal(benchmark_detection(0,"classification"),.5)
  expect_equal(benchmark_detection(0,"z",n=5,alpha=.05),.05,tolerance=1e-14)
  expect_equal(benchmark_detection(0,"hotelling",n=2,alpha=.05),.05)
  expect_error(benchmark_detection(1,"hotelling",n=1),"requires")
  for (criterion in c("classification","z","hotelling")) {
    f <- benchmark_frontier(.8,criterion=criterion,n=5,alpha=.05)
    expect_equal(f$status,"finite")
    expect_equal(benchmark_detection(f$d,criterion,n=5,alpha=.05),.8,tolerance=1e-8)
    expect_equal(benchmark_frontier(.01,criterion=criterion,n=5)$H,Inf)
    expect_equal(benchmark_frontier(1,criterion=criterion,n=5)$status,"infeasible")
  }
  d <- c(.05,.2,.8,1.5,3)
  for (n in c(1,2,5)) {
    expect_true(all(lineup_exact(n,2,d) < benchmark_detection(d,"z",n=n,alpha=.5)))
    expect_lt(lineup_frontier_exact(n,2,.65)$H,benchmark_frontier(.65,criterion="z",n=n,alpha=.5)$H)
  }
  for (n in c(2,5,30)) {
    expect_true(all(diff(benchmark_detection(d,"hotelling",n=n,alpha=.05))>0))
  }
})

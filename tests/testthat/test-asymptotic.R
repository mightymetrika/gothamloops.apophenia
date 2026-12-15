test_that("M9 exact boundaries and two-panel formula hold", {
  for (m in c(2,3,9,20,100,1000000)) {
    expect_equal(lineup_limit_probability(0,m),1/m)
    expect_equal(lineup_limit_probability(0,m,TRUE),1-1/m)
  }
  a <- c(0,.1,1,3,8,16)
  expect_equal(lineup_limit_probability(a,2),pnorm(a/sqrt(2)))
  expect_equal(lineup_limit_probability(a,2,TRUE),pnorm(a/sqrt(2),lower.tail=FALSE))
  expect_equal(lineup_limit_derivative(a,2),dnorm(a/sqrt(2))/sqrt(2))
})

test_that("M9 derivative and matched power agree with independent quadrature", {
  for (m in c(3,9,20,100)) {
    a <- c(.2,1,3)
    p <- lineup_limit_probability(a,m)
    q <- lineup_limit_probability(a,m,TRUE)
    expect_equal(p+q,rep(1,3),tolerance=1e-9)
    expect_true(all(diff(p)>0))
    expect_true(all(p<pnorm(a-qnorm(1/m,lower.tail=FALSE))))
    expect_true(all(lineup_limit_derivative(a,m)>0))
    ref <- vapply(a,function(x) integrate(function(z) dnorm(z)*pnorm(z+x)^(m-1),-Inf,Inf,rel.tol=1e-10)$value,numeric(1))
    expect_equal(p,ref,tolerance=1e-8)
    step <- 1e-4
    fd <- (lineup_limit_probability(a+step,m)-lineup_limit_probability(a-step,m))/(2*step)
    expect_equal(lineup_limit_derivative(a,m),fd,tolerance=1e-7)
  }
})

test_that("M10 and M11 reproduce independent reference values and bounds", {
  ms <- c(2,3,5,9,20,100,1000)
  ref <- c(1.19023216,1.65241292,2.05279663,2.40492848,2.79208688,3.41647881,4.13069980)
  for (i in seq_along(ms)) {
    m <- ms[i]
    for (tau in c(.65,.8,.95)) {
      f <- lineup_limit_frontier(m,tau)
      expect_identical(f$status,"finite")
      expect_true(f$a >= f$bracket[1]-1e-10 && f$a <= f$bracket[2]+1e-10)
      expect_equal(lineup_limit_probability(f$a,m),tau,tolerance=1e-9)
      expect_true(f$ratio > 0 && f$ratio < 1)
      expect_equal(f$normalized_frontier,1/f$a^2)
      if (m==2) expect_equal(f$ratio,.5,tolerance=1e-12)
      if (tau==.8) expect_equal(f$a,ref[i],tolerance=1e-8)
    }
  }
})

test_that("finite two-panel ratios lie strictly below their limiting value", {
  for (n in c(1,2,5,10,30,100,1000)) {
    for (tau in c(.55,.65,.8)) {
      f <- lineup_frontier_exact(n,2,tau)
      if (tau >= lineup_ceiling(n,2)) {
        expect_identical(f$status,"infeasible")
      } else {
        expect_identical(f$status,"finite")
        expect_lt(f$H/(n*4/qnorm(tau)^2),.5)
      }
    }
    a <- c(.2,1,3)
    expect_true(all(lineup_exact(n,2,a*sqrt(2/n))<pnorm(a/sqrt(2))))
  }
})

test_that("limiting frontier boundaries and numerical domain are explicit", {
  for (m in c(2,9,20)) {
    for (tau in c(0,1/m)) {
      f <- lineup_limit_frontier(m,tau)
      expect_identical(f$status,"unbounded")
      expect_identical(f$normalized_frontier,Inf)
      expect_true(is.na(f$ratio))
    }
    f <- lineup_limit_frontier(m,1)
    expect_identical(f$status,"infeasible")
    expect_true(is.na(f$normalized_frontier))
  }
  expect_error(lineup_limit_probability(-1,9))
  expect_error(lineup_limit_probability(17,9))
  expect_error(lineup_limit_probability(1,1000001))
  expect_error(lineup_limit_probability(1,9,NA))
  expect_error(lineup_limit_inverse(9,1/9))
  expect_error(lineup_limit_inverse(9,1/9+1e-12),"numerical support")
  expect_error(lineup_limit_inverse(9,1-1e-14),"numerical support")
})

test_that("small failure tails and large panel counts remain resolved", {
  for (m in c(3,20,1000,1000000)) {
    for (tau in c(1/m+1e-6,.8,1-1e-10)) {
      f <- lineup_limit_frontier(m,tau)
      expect_true(f$a>0 && f$ratio>0 && f$ratio<1)
      if (tau>.5) {
        expect_true(abs(lineup_limit_probability(f$a,m,TRUE)/(1-tau)-1)<1e-7)
      } else {
        expect_true(abs(lineup_limit_probability(f$a,m)/tau-1)<1e-7)
      }
    }
  }
})

test_that("balanced allocation Gram reference holds by exhaustive enumeration", {
  for (n in 1:4) {
    B <- enumerate_allocations(n)
    R <- crossprod(B)/(2*n)
    expect_equal(mean(R[1,]),0,tolerance=1e-12)
    expect_equal(mean(R[1,]^2),1/(2*n-1),tolerance=1e-12)
    expect_equal(mean(R^2),1/(2*n-1),tolerance=1e-12)
  }
})

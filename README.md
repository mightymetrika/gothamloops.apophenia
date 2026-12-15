# gothamloops.apophenia

Mathematics-led research software for maximum attainable within-group heterogeneity subject to statistical detectability constraints. Separate from the submitted `gothamloops.stats` work and from the original Apophenia game. Development version 0.0.0.9000, C01 candidate (not a release).

Accepted model: balanced Gaussian groups, signed known-direction oracle, indexed target, independent balanced decoys sampled with replacement, population within-group covariance trace. Exact reference formulas and population frontier theorem are in `report/Canonical_Gaussian_Lineup_Frontier_M1-M8_Reconciled.Rmd` (unchanged accepted source).

For example, after local documentation and loading:

```r
pkgload::load_all()
lineup_exact(5, 2, c(0, .5, 1))
lineup_frontier_exact(5, 2, .8)
set.seed(1)
draws <- simulate_lineup_thresholds(5, 9, 10000)
lineup_frontier_bracket(draws, seq(0, 4, by = .025), .8)
benchmark_frontier(.8, criterion = "hotelling", n = 5, alpha = 1/9)
```

The general inverse is a confidence bracket over a prespecified grid, not an exact root. Exact reference inversion supports n=1 or m=2. Enumeration defaults to at most 20,000 allocations. Double precision can round ceilings to one; extremely close thresholds cannot reliably be distinguished. R tests and report rendering are pending on the researcher's local R installation. See `C01_ACCEPTANCE.md` and `PROJECT_HANDOFF.txt`.

No paid APIs, graphical observers, general-purpose framework, or manuscript submission work are part of C01. The package may grow as new mathematics is validated.

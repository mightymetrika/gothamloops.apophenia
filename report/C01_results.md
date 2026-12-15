# C01 — reviewed computational results

Date: December 14, 2026. Run: `20261214-175858`.
Package: `gothamloops.apophenia` 0.0.0.9000.

## Validation

Local R 4.6.0 (Windows 11 x64), Pandoc 3.8.3.
218/218 testthat assertions (22 estimators, 131 exact, 18 experiment,
47 frontier); 0 skipped cases, errors or warnings. Report assertions
and rendering succeeded. R CMD check --no-manual: 0 errors, 0 warnings,
0 notes; duration 42.7 seconds. The previous check's three documentation
cross-reference warnings were corrected without changing executable R code.
The returned ZIP passed archive integrity checking; its status, test CSV,
check log and summary agree. This is evidence review, not an independent
rerun of the R package in the assistant environment.

## Numerical findings

The maximum absolute two-panel reference discrepancy was about 2.22e-15.
The one-observation and ceiling checks passed at 1e-12 tolerance; the
Hotelling Poisson-mixture comparison passed at 1e-7 tolerance.

The three Monte Carlo methods agreed within the report's prespecified
simultaneous smoke-validation bounds. Rank estimation had lower observed
standard errors than both other methods in all 15 scenario/separation
combinations. For n=5, m=9, d=2 the standard errors were 0.00461260
(direct), 0.00459112 (threshold) and 0.00252096 (rank), an estimated
70.13% variance reduction relative to direct simulation. The comparison
does not measure runtime or efficiency per unit time.

For m=9, Delta=2, tau=.8, 10,000 threshold draws per n and a prespecified
grid 0 to 4 by .025:

| n | H lower | H upper | H/(n Delta^2) lower | upper | Z H | Hotelling H |
|---:|---:|---:|---:|---:|---:|---:|
| 5 | 2.5392 | 3.0296 | .1270 | .1515 | 4.7026 | 1.9413 |
| 10 | 5.7945 | 6.9227 | .1449 | .1731 | 9.4053 | 4.7309 |
| 30 | 17.5583 | 22.2222 | .1463 | .1852 | 28.2159 | 15.5777 |

Each bracket is a simultaneous 95% grid-based bracket for its own sample
size, not a joint 95% guarantee across the three sizes. Results are
consistent with approximately linear sample-size scaling but do not
establish a limiting constant. They illustrate the proven Z ordering
and suggest a Hotelling ordering in these settings only.

For exact two-panel calculations at tau=.65, the lineup/Z frontier ratios
for n=1,2,5,10,30 are .20961, .39578, .48130, .49206, .49753.
This suggests studying the local-alternative regime d=c/sqrt(n).
No new asymptotic theorem is claimed in this checkpoint.

## Evidence provenance

Original transfer ZIP: `C01_Evidence_20261214-175858.zip`.
SHA-256: `67ba43698aa4e9e6109742d55aa0c04ea572ace70a6395dbd3f835df0eebaa56`.

The CSV files in `c01-results/` are byte-for-byte copies from the
returned ZIP. They contain synthetic numerical results, not machine paths
or credentials. Full HTML, session information and log are retained
in the local validation directory, not copied into this tracked record.
The original accepted mathematical note remains unchanged.

CSV SHA-256 values:

- `ceiling.csv`: `a1cba9163d1962aee201bac3b72f50da3c9e1bf2adfddaee54081ddaa4ee7a21`
- `exact_frontiers.csv`: `f068bac49d4f32cd899fd9a863eb8efd8d15e997586d24393728fc8408e599da`
- `exact_one_per_group.csv`: `c79a4d97468e128e2d18739690d2d46933524abd47d7f6152a9b76f05c839d57`
- `exact_two_panel.csv`: `df5a7f9f58caf3aac7d8684095c1d495148d8945447fd3540c0001048d72ac9c`
- `general_detection_curves.csv`: `5df0457ed9c2d8c29ed526b49ff9fd3a1840426aff64e35c212b7996cd15edf8`
- `general_frontiers.csv`: `9f84ccada61778d8a3d229dbb8287170bc8b7f7614e72867292e8b7f21145829`
- `hotelling_check.csv`: `e6e354bbb04c4378a8c84d6b9fa6f06bda7884a933c0868c894f5bfce107d42e`
- `method_comparison.csv`: `f30a55da09d9ea6eb16cf1b5dbe550e77268600636d8848c221e3c3d4f19d4ad`
- `test_results.csv`: `7680cda45dc0ff4a31aab06c34c4582b7efda4385ebd7c28c67ae466733d80d6`

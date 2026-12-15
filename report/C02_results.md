# C02 computational results

Reviewed run: C02-20261214-191648 (local date 2026-12-14).
Baseline: public main 21dca5b. Package version 0.0.0.9000.
Evidence ZIP SHA-256: `20c189435dba6b93deda8f722eb3a13154e7cf0011af354acc1879679792e03a`.

## Validation

- R 4.6.0, Windows 11 x64; 487/487 test assertions (269 C02, 218 C01), no skipped cases, failures, errors or test warnings.
- Both the reconciled M9–M11 research note and C02 validation report rendered successfully.
- R CMD check --no-manual: 0 errors, 0 warnings, 0 notes. First-pass roxygen unresolved cross-reference was resolved in generated documentation; final Rd cross-references passed.
- Evidence ZIP CRC integrity verified. Five manifest-covered new source files match the candidate archive byte-for-byte by MD5; all six retained C01 R files and retained test files match their original or corrected candidate sources. Generated documentation was validated by the local check; the manifest records the tested local files rather than pre-generation files.
- Independent post-run SciPy integration at 44 distinct (m, tau) pairs in the reported limiting tables yielded maximum absolute failure probability residual 2.81e-15 and maximum relative residual 9.65e-13 (rounded upward). This is a numerical cross-check, not a certified error bound.

## Scientific findings

1. Sample-size scaling: at tau=0.8, two-panel normalized frontiers for n=2, 30, 1000 are 0.48882502, 0.70070400, 0.70573849, with limit 0.70588936. The exact finite-sample ratios lie below 1/2, as proved. For m=9, tau=0.8, 10,000 threshold replicates per sample size give separate 95% brackets: n=5 [0.12755,0.15379], 10 [0.14240,0.17290], 30 [0.15379,0.18904], 100 [0.16000,0.18904], 300 [0.15379,0.18904]. The limit is 0.17290027. These brackets do not estimate a convergence rate or provide joint coverage across n.
2. Comparative cost: at tau=0.8, m=9 and 20, limiting lineup-to-Z frontier ratios are 0.73533150 and 0.79306775, respectively, at matched size 1/m. They describe heterogeneity capacity, not a ratio of power. In the fixed-shape model they also yield reciprocal asymptotic per-group sample-size factors at a fixed H and Delta (under the same oracle assumptions).
3. Panel count versus detectability: at tau=0.8, the ratio is 0.95380638 at m=1,000,000 while the absolute normalized lineup frontier decreases to 0.03046863. At m=9 and 100, failure probability about 1e-10 gives ratios 0.64543293 and 0.76298396. These illustrate separate iterated limits, not joint convergence or monotonicity. Extreme parameter values are numerical illustrations, not recommendations for human lineup design.

## Evidence preservation

`report/c02-results/` contains the eight CSV files from the reviewed evidence verbatim (including the source MD5 manifest and test results). The larger rendered HTML reports and machine-specific logs remain in the project-local validation directory. No executable source or tests are changed by this closeout. Publication follows successful local verification of the manifest and explicit staging.

## Research boundary

M1–M11 and C01–C02 constitute a validated research foundation under the canonical signed Gaussian oracle experiment. No novelty claim is established. The next scientific decision is whether and how to extend the story beyond the oracle model toward actual graphical detectability and/or structured covariance or augmentation. Ancillary results remain public research notes, not mandatory manuscript content. Do not infer simultaneous-limit theorems, human observer performance or practical design recommendations from these calculations.

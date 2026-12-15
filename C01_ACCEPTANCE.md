# C01 acceptance procedure

Run locally in Windows PowerShell 5.1 from the new `gothamloops.apophenia` root. No remote repository is created by these commands. Existing repositories are out of scope.

```powershell
Rscript --vanilla scripts/install-c01-deps.R
if ($LASTEXITCODE -ne 0) { throw 'C01 dependencies unavailable.' }
Rscript --vanilla scripts/validate-c01.R
if ($LASTEXITCODE -ne 0) { throw 'C01 validation failed. Return the console output and evidence.' }
```

If dependencies are already installed, skip installation. `Rscript` must resolve to the intended local R executable. If it is not on PATH, use the full path to Rscript.exe. RStudio's Pandoc can be used via `RSTUDIO_PANDOC` if necessary. Do not downgrade existing dependencies merely to run this checkpoint.

The archive includes draft NAMESPACE/man documentation prepared from roxygen source without executing R. The script regenerates NAMESPACE/man documentation using roxygen2, runs testthat, renders the HTML validation report and runs `R CMD check --no-manual`. It writes a timestamped `validation-output` folder with results, CSVs, HTML, session info and check log. Only a successful run writes `C01_STATUS.txt`. The package is a candidate until these outputs have been reconciled.

Return the console output plus a ZIP of the latest evidence directory (run from the package root):

```powershell
$latest = Get-ChildItem -LiteralPath '.\validation-output' -Directory | Sort-Object Name -Descending | Select-Object -First 1
if (-not $latest) { throw 'No validation evidence found.' }
$evidence = Join-Path (Join-Path $HOME 'Downloads') ('C01_Evidence_' + $latest.Name + '.zip')
# Include evidence files but not built package/check library, to keep the archive small.
$items = @(Get-ChildItem -LiteralPath $latest.FullName -File | ForEach-Object FullName)
$log = Get-ChildItem -LiteralPath (Join-Path $latest.FullName 'check') -Recurse -Filter '00check.log' -File -ErrorAction SilentlyContinue | Select-Object -First 1
if ($log) { $items += $log.FullName }
Compress-Archive -LiteralPath $items -DestinationPath $evidence
$evidence
```

Do not commit or push before validation evidence is reviewed. R CMD check must report zero errors, warnings and notes; test failures and report assertion failures are blockers. A possible missing-Pandoc or package dependency failure is an environment issue, not mathematical evidence. After acceptance, initialize/commit a new repository and verify public GitHub account routing (`mightymetrika`) before any remote mutation, using repository-local identity and no global credential changes. No remote creation or push is authorized by this candidate alone.

## Reconciled validation (2026-12-14)

Run `20261214-175858` passed after a documentation-only correction.
See `report/C01_results.md` for the reviewed evidence and limitations.
Retain the full local validation directory; keep transient export ZIPs in
Downloads (adjust the path if Downloads is redirected). The closeout
records results without changing the accepted mathematical note or R code.

# Run from the repository root using Rscript --vanilla scripts/validate-c01.R.
# No installation, Git, remote API, or existing project mutation occurs here.
required <- c("roxygen2", "pkgload", "testthat", "rmarkdown", "knitr", "rcmdcheck")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly = TRUE)]
if (length(missing)) stop("Install missing packages before validation: ", paste(missing, collapse = ", "))
if (!file.exists("DESCRIPTION") || read.dcf("DESCRIPTION", fields="Package")[1,1] != "gothamloops.apophenia") stop("Run from the new package root.")
if (!rmarkdown::pandoc_available()) stop("Pandoc is required to render the validation report.")
root <- normalizePath(".", winslash="/", mustWork=TRUE)
base <- file.path(root,"validation-output")
dir.create(base,showWarnings=FALSE)
# New evidence directory per invocation; do not overwrite earlier evidence.
out <- file.path(base,format(Sys.time(),"%Y%m%d-%H%M%S"))
if (dir.exists(out)) stop("Evidence directory already exists; run again after the timestamp changes.")
dir.create(out)
out <- normalizePath(out,winslash="/",mustWork=TRUE)
cat("C01 evidence directory:",out,"\n")
roxygen2::roxygenise(root)
pkgload::load_all(root,quiet=TRUE)
results <- testthat::test_local(root,reporter="summary",stop_on_failure=TRUE,stop_on_warning=TRUE)
write.csv(as.data.frame(results)[,c("file","test","nb","failed","skipped","error","warning","passed")],file.path(out,"test_results.csv"),row.names=FALSE)
rmarkdown::render(file.path(root,"report","C01_validation.Rmd"),output_dir=out,
                  params=list(output_dir=out),envir=new.env(parent=globalenv()),quiet=FALSE)
check <- rcmdcheck::rcmdcheck(root,args=c("--no-manual"),check_dir=file.path(out,"check"),error_on="never")
writeLines(capture.output(print(check)),file.path(out,"rcmdcheck_summary.txt"))
if (length(check$errors)||length(check$warnings)||length(check$notes)) stop("R CMD check returned errors, warnings or notes; see evidence.")
writeLines(c("C01 VALIDATION PASSED",paste("R:",R.version.string),"Tests and numerical assertions passed; R CMD check returned 0 errors, 0 warnings, 0 notes."),file.path(out,"C01_STATUS.txt"))
cat("C01 VALIDATION PASSED\nEvidence:",out,"\n")

# Optional local setup; installs only missing validation dependencies.
required <- c("roxygen2", "pkgload", "testthat", "rmarkdown", "knitr", "rcmdcheck")
missing <- required[!vapply(required, requireNamespace, logical(1), quietly=TRUE)]
if (length(missing)) install.packages(missing, repos="https://cloud.r-project.org")
if (!all(vapply(required, requireNamespace, logical(1), quietly=TRUE))) stop("Required packages remain unavailable.")

# Purpose: Run nine stages of project in separate R sessions.
# Inputs: Project scripts, documentation, pinned raw CSVs and documented R environment.
# Outputs: The complete set of generated results files: data and figures.
# Stage and assumptions: Run from project root. Verify raw fingerprints and stop on failed stages.
if (!file.exists("R/01_inspect_depmap.R") || !file.exists("docs/depmap_inputs.md")) {
  stop("Run Rscript --vanilla R/run_pipeline.R from the project root.", call. = FALSE)
}
# Retain the verified baseline as a minimum, without pinning an exact version.
if (getRversion() < "4.1.2") {
  stop("R 4.1.2 or newer is required. The course CoCalc target is R 4.5.2.", call. = FALSE)
}
versions <- c(data.table = "1.14.2", ggplot2 = "3.3.5", scales = "1.1.1")
for (package in names(versions)) {
  if (!requireNamespace(package, quietly = TRUE)) {
    stop("Required package is unavailable: ", package, " ", versions[[package]], call. = FALSE)
  }
  installed <- as.character(packageVersion(package))
  if (installed != versions[[package]]) {
    warning(package, " ", installed, " differs from the verified version ", versions[[package]], ".")
  }
}
if (identical(Sys.info()[["sysname"]], "Linux") && !capabilities("cairo")) {
  stop("Linux figure export requires an R build with Cairo bitmap support.", call. = FALSE)
}

raw <- file.path("data", "raw", "DepMap_Public_26Q3", c("CRISPRGeneEffect.csv", "Model.csv"))
expected <- c("a0a87b48137996f620437604b8c2eb79", "a7423dbf345fcf5a822ab5fc7e854e5c")
check_raw <- function() {
  if (!all(file.exists(raw) & file.access(raw, 4L) == 0L)) {
    stop("Both raw inputs must be readable in data/raw/DepMap_Public_26Q3/.", call. = FALSE)
  }
  if (!identical(unname(tools::md5sum(raw)), expected)) {
    stop("Raw input checksum mismatch. Compare filenames and hashes in docs/depmap_inputs.md.", call. = FALSE)
  }
}
check_raw()
stages <- list(
  c("R/01_inspect_depmap.R", "26Q3"),
  "R/02_process_dependency.R",
  "R/03_plot_descriptive.R",
  "R/04_inference.R",
  "R/05_plot_statistical.R",
  "R/06_codependency.R",
  "R/07_plot_codependency.R",
  "R/08_plot_final.R",
  "R/09_export_review_tables.R"
)
rscript <- file.path(R.home("bin"), if (.Platform$OS.type == "windows") "Rscript.exe" else "Rscript")
# Each process must reload prerequisites from disk. A failed stage prevents
# downstream stages from silently consuming stale intermediates.
for (stage in stages) {
  message("Running ", paste(stage, collapse = " "))
  status <- system2(rscript, c("--vanilla", shQuote(stage)))
  if (status != 0L) {
    check_raw()
    stop("Pipeline stopped at ", stage[1L], " (exit ", status, ").", call. = FALSE)
  }
}
check_raw()
message("All stages completed. Raw checksums verified. See figures/final/26Q3/.")

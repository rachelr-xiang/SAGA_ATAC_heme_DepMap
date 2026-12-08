# Purpose: Package compact submission tables.
# Inputs: Three stage 04 result CSVs and two stage 06 summaries.
# Outputs: Five checksum-checked CSV copies in review_results/.
# Stage and assumptions: After 04 and 06. Copy files without transforming results.
statistical <- "tables/statistical/26Q3"
codependency <- "tables/codependency/26Q3"
sources <- c(
  file.path(statistical, c("omnibus_kruskal_wallis.csv", "pairwise_wilcoxon.csv",
                           "broad_dependency_summary.csv")),
  file.path(codependency, c("within_between_summary.csv", "shared_partner_summary.csv"))
)
out <- "review_results"
dir.create(out, showWarnings = FALSE)
stopifnot(all(file.exists(sources)), all(file.copy(sources, out, overwrite = TRUE)))
stopifnot(identical(unname(tools::md5sum(sources)),
                    unname(tools::md5sum(file.path(out, basename(sources))))))

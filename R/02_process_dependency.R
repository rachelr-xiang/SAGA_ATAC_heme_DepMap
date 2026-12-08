# Purpose: Build the frozen cohort and summarize scores.
# Inputs: Raw CSVs, stage 01 manifest, inventory and crosswalk, roster and DLBCL evidence.
# Outputs: Final cohort, summaries and missingness CSVs, and long-format scores.
# Stage and assumptions: After 01. Include approved screened cell lines and preserve missing scores.
library(data.table)
raw <- file.path("data", "raw", "DepMap_Public_26Q3")
qc <- file.path("tables", "qc", "26Q3")
tables <- file.path("tables", "descriptive", "26Q3")
processed <- file.path("data", "processed", "26Q3")
for (folder in c(tables, processed)) dir.create(folder, recursive = TRUE, showWarnings = FALSE)
manifest <- fread(file.path(qc, "input_manifest.csv"))
stopifnot(all(unname(tools::md5sum(manifest$file)) == manifest$md5))

# Start from the QC assignment rules and use only screened, documented cell lines.
inventory <- fread(file.path(qc, "model_annotation_inventory.csv"), na.strings = "NA")
models <- fread(file.path(raw, "Model.csv"), colClasses = "character")
stopifnot(!anyDuplicated(models$ModelID), !anyDuplicated(inventory$ModelID))
# D02 uses screened, confirmed cell lines only. The full inventory remains
# available for auditing models excluded from the analytical cohort.
inventory <- inventory[screened & cell_line_status == "Cell line"]
groups <- c("AML", "DLBCL", "Multiple myeloma", "B-ALL", "CML")
inventory[, assignment_source := "DepMap Public 26Q3 original disease annotation"]

# Cross-check each curated ABC/GCB candidate by ModelID, RRID, and OncoTree code.
evidence <- fread(file.path("docs", "dlbcl_identity_evidence.csv"))
identity <- merge(evidence, models[, .(ModelID, RRID, OncotreeCode)],
                  by = c("ModelID", "RRID", "OncotreeCode"))
stopifnot(nrow(identity) == nrow(evidence), !anyDuplicated(identity$ModelID),
          all(identity$ModelID %in% inventory[is.na(proposed_group), ModelID]))
inventory[identity, on = "ModelID", `:=`(proposed_group = "DLBCL", assignment_source = i.source)]
cohort <- inventory[proposed_group %in% groups,
                    .(ModelID, OncotreeLineage, OncotreePrimaryDisease, OncotreeSubtype,
                      OncotreeCode, malignancy = proposed_group, assignment_source)]
cohort[models, on = "ModelID", `:=`(CellLineName = i.CellLineName, RRID = i.RRID)]
setcolorder(cohort, c("ModelID", "CellLineName", "RRID"))
setorder(cohort, malignancy, ModelID)
stopifnot(!anyDuplicated(cohort$ModelID), !anyNA(cohort$CellLineName),
          all(nzchar(cohort$CellLineName)), setequal(cohort$malignancy, groups),
          all(cohort[, .N, by = malignancy]$N >= 10))
fwrite(cohort, file.path(tables, "final_cohort_assignments.csv"), na = "NA")

# Read all eight columns from the approved Markdown roster. Keep canonical
# approved symbols and attach release-specific headers from the QC crosswalk.
annotation_lines <- grep("^\\| [A-Z][A-Z0-9]+ \\|",
                          readLines(file.path("docs", "saga_atac_gene_annotations.md"), warn = FALSE),
                          value = TRUE)
annotation <- as.data.table(do.call(rbind, lapply(annotation_lines, function(line) {
  trimws(strsplit(substring(line, 2L, nchar(line) - 1L), "|", fixed = TRUE)[[1L]])
})))
setnames(annotation, c("gene", "saga_membership", "atac_membership", "functional_module",
                       "other_complexes", "alternative_or_alias", "proposed_role", "annotation_sources"))
annotation[, gene_order := .I]
mapping <- fread(file.path(qc, "gene_mapping_verification.csv"), colClasses = c(entrez_id = "character"))
stopifnot(nrow(annotation) == 37L, !anyDuplicated(annotation$gene), setequal(mapping$approved_symbol, annotation$gene),
          all(mapping$status == "Unique"), !anyDuplicated(mapping$score_header),
          identical(mapping[approved_symbol == "CSRP2BP", score_header], "KAT14 (57325)"))
annotation <- merge(annotation, mapping[, .(gene = approved_symbol, score_symbol, entrez_id, score_header)],
                    by = "gene", sort = FALSE)

# Select only the approved score columns. Melt explicitly retaining NA, so
# every approved gene has one row per selected model even without a score.
scores <- fread(file.path(raw, "CRISPRGeneEffect.csv"), select = c("V1", mapping$score_header),
                na.strings = c("", "NA"), check.names = FALSE)
setnames(scores, "V1", "ModelID")
stopifnot(!anyDuplicated(scores$ModelID), all(cohort$ModelID %in% scores$ModelID))
scores <- scores[ModelID %in% cohort$ModelID]
long <- melt(scores, id.vars = "ModelID", variable.name = "score_header",
             value.name = "chronos", variable.factor = FALSE, na.rm = FALSE)
long <- merge(long, annotation, by = "score_header")
long <- merge(long, cohort, by = "ModelID")
stopifnot(nrow(long) == nrow(cohort) * nrow(annotation), !anyDuplicated(long[, .(ModelID, gene)]))
setorder(long, gene_order, malignancy, ModelID)
fwrite(long, file.path(processed, "chronos_saga_atac_long.csv"), na = "NA")

# Separate cohort size from available observations. The fraction uses only
# nonmissing scores, and the formal eligibility flag is for later review.
# More negative Chronos scores indicate stronger inferred fitness dependency.
# The fraction of lines below -0.5 differs from applying the cutoff to group medians.
summary <- long[, {
  available <- chronos[!is.na(chronos)]
  n <- length(available)
  .(n_cell_lines = .N, n_nonmissing = n, n_missing = .N - n,
    mean_chronos = if (n) mean(available) else NA_real_,
    median_chronos = if (n) median(available) else NA_real_,
    iqr_chronos = if (n) IQR(available) else NA_real_,
    fraction_below_minus_0_5 = if (n) mean(available < -0.5) else NA_real_,
    eligible_for_formal_comparison = n >= 10L)
}, by = .(gene_order, gene, malignancy, saga_membership, atac_membership, functional_module)]
fwrite(summary, file.path(tables, "gene_descriptive_statistics.csv"), na = "NA")
fwrite(summary[, .(gene, malignancy, n_cell_lines, n_nonmissing, n_missing,
                   eligible_for_formal_comparison)],
       file.path(tables, "gene_missingness.csv"), na = "NA")
writeLines(capture.output(sessionInfo()), file.path(tables, "sessionInfo_processing.txt"))

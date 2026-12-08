# Purpose: Audit release files and propose disease groups.
# Inputs: Two raw 26Q3 CSVs, approved gene roster, release argument.
# Outputs: QC CSVs and session record under tables/qc/<release>/.
# Stage and assumptions: First stage. ModelIDs must be unique and valid. QC eligibility is historical.
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1L || !grepl("^[0-9]{2}Q[1-4]$", args[1L])) {
  stop("Usage: Rscript --vanilla R/01_inspect_depmap.R YYQn", call. = FALSE)
}
release <- args[1L]
input_dir <- file.path("data", "raw", paste0("DepMap_Public_", release))
paths <- file.path(input_dir, c("CRISPRGeneEffect.csv", "Model.csv"))
readable <- file.exists(paths) & file.access(paths, 4L) == 0L
if (any(!readable)) {
  stop("Missing or unreadable local input(s): ", paste(paths[!readable], collapse = ", "),
       call. = FALSE)
}
if (!requireNamespace("data.table", quietly = TRUE)) {
  stop("The existing data.table package is required. Request approval before installation.")
}

out_dir <- file.path("tables", "qc", release)
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)
write_qc <- function(x, name) {
  data.table::fwrite(x, file.path(out_dir, paste0(name, ".csv")), na = "NA")
}

# Preserve exact headers and keep ModelID as character. Treat parser warnings as
# errors so malformed rows cannot yield silent partial imports.
read_input <- function(path, model_metadata = FALSE) {
  withCallingHandlers(
    data.table::fread(path, header = TRUE, check.names = FALSE, fill = FALSE,
                      na.strings = c("", "NA"),
                      colClasses = if (model_metadata) "character" else list(character = 1L)),
    warning = function(w) stop(basename(path), ": ", conditionMessage(w), call. = FALSE)
  )
}
scores <- read_input(paths[1L])
models <- read_input(paths[2L], model_metadata = TRUE)
write_qc(data.frame(release = release, file = paths,
                    rows = c(nrow(scores), nrow(models)),
                    columns = c(ncol(scores), ncol(models)),
                    bytes = file.info(paths)$size,
                    md5 = unname(tools::md5sum(paths))), "input_manifest")
writeLines(capture.output(sessionInfo()), file.path(out_dir, "sessionInfo.txt"))

# Count missing cells across each input column and record duplicate headers.
column_qc <- function(x, filename) {
  data.frame(file = filename, position = seq_along(x), column = names(x),
             duplicate_header = duplicated(names(x)) | duplicated(names(x), fromLast = TRUE),
             missing = vapply(x, function(col) {
               if (is.character(col)) return(sum(is.na(col) | trimws(col) == ""))
               sum(is.na(col))
             }, integer(1L)),
             type = vapply(x, typeof, character(1L)))
}
columns <- rbind(column_qc(scores, basename(paths[1L])),
                 column_qc(models, basename(paths[2L])))
write_qc(columns, "input_columns")
required <- c("ModelID", "OncotreeLineage", "OncotreePrimaryDisease", "OncotreeSubtype")
if (nrow(models) == 0L || ncol(scores) < 2L || !all(required %in% names(models)) ||
    anyDuplicated(names(models))) {
  stop("Unexpected input schema. Review input_columns.csv before proceeding.")
}
score_header <- names(scores)[1L]
score_ids <- scores[[1L]]
model_ids <- models[["ModelID"]]
if (!score_header %in% c("ModelID", "", "V1", "...1", "Unnamed: 0") ||
    !any(grepl("^ACH-[0-9]+$", score_ids), na.rm = TRUE)) {
  stop("Could not verify the first score column as DepMap ModelID. Review input_columns.csv.")
}
message("Dimensions (rows x columns): scores ", paste(dim(scores), collapse = " x "),
        ", models ", paste(dim(models), collapse = " x "))
message("Score model identifier column: ", score_header,
        ". Full column and missingness inventory saved to input_columns.csv.")

# Extract identifiers from the usual 'SYMBOL (Entrez ID)' score headers.
# Preserve every header and flag nonmatching labels and ID collisions for review.
gene_labels <- names(scores)[-1L]
pattern <- "^(.+) \\(([0-9]+)\\)$"
parsed <- grepl(pattern, gene_labels)
symbols <- ifelse(parsed, sub(pattern, "\\1", gene_labels), NA_character_)
entrez <- ifelse(parsed, sub(pattern, "\\2", gene_labels), NA_character_)
repeated <- function(x) !is.na(x) & (duplicated(x) | duplicated(x, fromLast = TRUE))
write_qc(data.frame(column = seq_along(gene_labels) + 1L, label = gene_labels,
                    symbol = symbols, entrez_id = entrez, parsed = parsed,
                    duplicate_label = repeated(gene_labels),
                    duplicate_symbol = repeated(symbols),
                    duplicate_entrez = repeated(entrez)), "score_gene_identifiers")

# Verify the approved roster using headers only. The CSRP2BP alias is
# verified against the stable human NCBI Gene ID (https://www.ncbi.nlm.nih.gov/gene/57325).
roster_lines <- grep("^\\| [A-Z][A-Z0-9]+ \\|",
                     readLines(file.path("docs", "saga_atac_gene_annotations.md"), warn = FALSE),
                     value = TRUE)
roster <- sub("^\\| ([A-Z][A-Z0-9]+) \\|.*$", "\\1", roster_lines)
if (!length(roster) || anyDuplicated(roster)) stop("Check the approved gene roster format.")
mapping <- do.call(rbind, lapply(roster, function(gene) {
  alias <- gene == "CSRP2BP"
  hits <- if (alias) which(entrez == "57325") else which(symbols == gene)
  count <- length(hits)
  data.frame(approved_symbol = gene, matching_headers = count,
             status = c("Missing", "Unique", "Ambiguous")[min(count, 2L) + 1L],
             score_symbol = if (count) paste(symbols[hits], collapse = "; ") else NA_character_,
             entrez_id = if (count) paste(entrez[hits], collapse = "; ") else NA_character_,
             score_header = if (count) paste(gene_labels[hits], collapse = "; ") else NA_character_,
             match_rule = if (alias) "Verified alias via NCBI Gene ID 57325" else "Exact symbol")
}))
write_qc(mapping, "gene_mapping_verification")

dataset_summary <- function(path, data, is_score) {
  info <- columns[columns$file == basename(path), ]
  checked <- if (is_score) info[-1L, ] else info
  data.frame(file = basename(path), rows = nrow(data), columns = ncol(data),
             gene_columns = if (is_score) ncol(data) - 1L else NA_integer_,
             missing_cells = sum(checked$missing),
             missing_percent = 100 * sum(checked$missing) / (nrow(data) * nrow(checked)),
             columns_with_missing = sum(checked$missing > 0L),
             duplicate_header_columns = sum(info$duplicate_header),
             unparsed_gene_headers = if (is_score) sum(!parsed) else NA_integer_,
             duplicate_gene_symbol_columns = if (is_score) sum(repeated(symbols)) else NA_integer_,
             duplicate_entrez_columns = if (is_score) sum(repeated(entrez)) else NA_integer_,
             nonnumeric_gene_columns = if (is_score) sum(!checked$type %in% c("double", "integer")) else NA_integer_)
}
write_qc(rbind(dataset_summary(paths[1L], scores, TRUE),
               dataset_summary(paths[2L], models, FALSE)), "dataset_qc_summary")

# Keep row-level exceptions and report set differences in both directions.
id_audit <- function(ids, other_ids) {
  valid <- !is.na(ids) & grepl("^ACH-[0-9]+$", ids)
  data.frame(row = seq_along(ids), ModelID = ids, valid_format = valid,
             duplicate = repeated(ids), present_in_other_file = valid & ids %in% other_ids)
}
# Join on release-specific ModelIDs because display names can vary.
# A metadata-only ID may simply have no score matrix row.
score_audit <- id_audit(score_ids, model_ids)
model_audit <- id_audit(model_ids, score_ids)
write_qc(score_audit, "score_model_ids")
write_qc(model_audit, "annotation_model_ids")
write_qc(subset(score_audit, !present_in_other_file), "unmatched_score_rows")
write_qc(subset(model_audit, !present_in_other_file), "unmatched_annotation_rows")
matching_summary <- function(audit, filename) {
  valid_ids <- audit$ModelID[audit$valid_format]
  matched_ids <- unique(audit$ModelID[audit$present_in_other_file])
  data.frame(file = filename, rows = nrow(audit),
             unique_valid_ids = length(unique(valid_ids)),
             duplicated_ids = length(unique(audit$ModelID[audit$duplicate])),
             invalid_id_rows = sum(!audit$valid_format),
             matched_ids = length(matched_ids),
             match_percent = 100 * length(matched_ids) / length(unique(valid_ids)),
             unmatched_valid_ids = length(setdiff(valid_ids, matched_ids)))
}
write_qc(rbind(matching_summary(score_audit, basename(paths[1L])),
               matching_summary(model_audit, basename(paths[2L]))), "modelid_matching_summary")
message("Unmatched or invalid rows: scores ", sum(!score_audit$present_in_other_file),
        ", annotations ", sum(!model_audit$present_in_other_file), ".")
if (any(model_audit$duplicate) || any(score_audit$duplicate) ||
    any(!model_audit$valid_format) || any(!score_audit$valid_format)) {
  stop("Missing, malformed, or duplicate ModelIDs found. Review ID audits before counting cohorts.")
}

# Preserve the full pan-cancer annotation inventory, including unscreened models
# and unmatched coverage. Use lineage and tissue as broad candidate signals.
fields <- c(required, intersect(c("OncotreeCode", "SampleCollectionSite",
                                  "DepmapModelType", "ModelType", "GrowthPattern"),
                                names(models)))
annotations <- models[, ..fields]
annotations[, screened := ModelID %in% score_ids]
normalize <- function(x) {
  x[is.na(x)] <- ""
  trimws(gsub("[^a-z0-9]+", " ", tolower(x)))
}

# Exact normalized labels propose groups for review without pooling unmatched
# labels. Inventory other hematologic records even when a mapping is unknown.
group_labels <- list(
  AML = c("aml", "acute myeloid leukemia", "acute myelogenous leukemia"),
  `B-ALL` = c("b all", "b cell acute lymphoblastic leukemia",
              "b cell lymphoblastic leukemia",
              "b lymphoblastic leukemia", "b acute lymphoblastic leukemia",
              "precursor b cell acute lymphoblastic leukemia"),
  `T-ALL` = c("t all", "t cell acute lymphoblastic leukemia",
              "t cell lymphoblastic leukemia",
              "t lymphoblastic leukemia", "t acute lymphoblastic leukemia",
              "precursor t cell acute lymphoblastic leukemia"),
  `Multiple myeloma` = c("multiple myeloma", "plasma cell myeloma", "mm"),
  CML = c("cml", "chronic myeloid leukemia", "chronic myelogenous leukemia",
          "chronic myeloid leukemia bcr abl1"),
  DLBCL = c("dlbcl", "diffuse large b cell lymphoma", "diffuse large b cell lymphoma nos"),
  `Burkitt lymphoma` = c("burkitt lymphoma", "burkitt s lymphoma"),
  `ALCL, ALK-positive` = "anaplastic large cell lymphoma alk positive",
  `ALCL, ALK-negative` = "anaplastic large cell lymphoma alk negative",
  `Mantle cell lymphoma` = "mantle cell lymphoma",
  `CLL/SLL` = "chronic lymphocytic leukemia small lymphocytic lymphoma",
  `Hodgkin lymphoma` = "hodgkin lymphoma",
  `Primary effusion lymphoma` = "primary effusion lymphoma",
  `B-cell prolymphocytic leukemia` = "b cell prolymphocytic leukemia",
  `Splenic marginal zone lymphoma` = "splenic marginal zone lymphoma"
)
disease <- normalize(annotations$OncotreePrimaryDisease)
subtype <- normalize(annotations$OncotreeSubtype)
lineage <- normalize(annotations$OncotreeLineage)
site <- if ("SampleCollectionSite" %in% fields) normalize(annotations$SampleCollectionSite) else ""
hits <- vapply(group_labels, function(labels) disease %in% labels | subtype %in% labels,
               logical(nrow(annotations)))
# Preserve the matrix shape even if a release contains only one annotation row.
dim(hits) <- c(nrow(annotations), length(group_labels))
colnames(hits) <- names(group_labels)
group_count <- rowSums(hits)
proposed <- rep(NA_character_, nrow(annotations))
one_match <- group_count == 1L
if (any(one_match)) {
  proposed[one_match] <- colnames(hits)[max.col(hits[one_match, , drop = FALSE])]
}

lineage_signal <- grepl("(^| )(ha?ematopoietic|lymphoid|myeloid)( |$)", lineage)
site_signal <- grepl("ha?ematopoietic.*lymphoid|lymphoid.*ha?ematopoietic", site)
disease_pattern <- "leuk(ae|e)mia|lymphoma|myeloma|myelodysplas|myeloprolifer|mastocytosis|plasmacytoma"
disease_signal <- grepl(disease_pattern, disease) | grepl(disease_pattern, subtype)
# A tissue flag can reflect collection site, including for a solid tumor.
# Retain such rows for review alongside broad and ambiguous cancer labels.
annotation_status <- ifelse(disease == "non cancerous", "Non-cancerous",
                     ifelse(site_signal & !lineage_signal & !disease_signal & group_count == 0L,
                            "Collection-site flag only",
                     ifelse(group_count == 1L, "Proposed group", "Ambiguous or unassigned")))
annotations[, `:=`(annotation_status = annotation_status, hematologic_candidate = lineage_signal | site_signal |
                       disease_signal | group_count > 0L,
                     proposed_group = proposed, conflicting_group_labels = group_count > 1L)]
# DepMap documents ModelType as the type at onboarding. Keep unknown types
# visible and separate from confirmed cell lines for threshold calculations.
model_type <- if ("ModelType" %in% fields) normalize(annotations$ModelType) else
  rep("", nrow(annotations))
annotations[, cell_line_status := ifelse(model_type == "cell line", "Cell line",
                                         ifelse(model_type == "", "Unknown", "Other"))]
has_confirmed_cell_lines <- any(annotations$cell_line_status == "Cell line")
if (!has_confirmed_cell_lines) {
  warning("No confirmed cell-line ModelType labels. Review the release dictionary and inventory.")
}
write_qc(annotations, "model_annotation_inventory")

# Report raw label combinations for the whole release and retain candidates with
# unknown or conflicting assignments for human review.
grouping <- setdiff(names(annotations), c("ModelID", "screened"))
inventory <- annotations[, .(annotated_models = .N, screened_models = sum(screened),
                            screened_cell_lines = sum(screened & cell_line_status == "Cell line"),
                            screened_unknown_type = sum(screened & cell_line_status == "Unknown")),
                         by = grouping]
write_qc(inventory, "all_annotation_counts")
cohorts <- annotations[hematologic_candidate == TRUE & !is.na(proposed_group),
                       .(annotated_models = .N, screened_models = sum(screened),
                            screened_cell_lines = sum(screened & cell_line_status == "Cell line"),
                            screened_unknown_type = sum(screened & cell_line_status == "Unknown")),
                       by = "proposed_group"]
cohorts <- merge(data.table::data.table(proposed_group = names(group_labels)), cohorts,
                 by = "proposed_group", all.x = TRUE, sort = FALSE)
cohorts[is.na(annotated_models), `:=`(annotated_models = 0L, screened_models = 0L,
                                         screened_cell_lines = 0L, screened_unknown_type = 0L)]
cohorts[, support := ifelse(screened_cell_lines >= 10L, "Eligible for primary comparison",
                            ifelse(screened_cell_lines >= 5L, "Descriptive only",
                                   "Exclude from group-level comparisons"))]
cohorts[screened_unknown_type > 0L | !has_confirmed_cell_lines,
        support := "Review model types before applying thresholds"]
cohorts[, student_review := "Pending"]
write_qc(cohorts, "proposed_cohort_inclusion")

# Report disease-label counts separately from group totals. The support
# category applies to the proposed group, which can span several raw labels.
disease_fields <- c("OncotreeLineage", "OncotreePrimaryDisease", "OncotreeSubtype",
                    "proposed_group", "annotation_status")
heme_counts <- annotations[hematologic_candidate == TRUE & screened == TRUE,
                           .(screened_models = .N,
                             screened_cell_lines = sum(cell_line_status == "Cell line"),
                             screened_other_type = sum(cell_line_status == "Other"),
                             screened_unknown_type = sum(cell_line_status == "Unknown")),
                           by = disease_fields]
heme_counts[, proposed_inclusion := cohorts$support[match(proposed_group, cohorts$proposed_group)]]
heme_counts[annotation_status == "Ambiguous or unassigned", proposed_inclusion := "Review labels"]
heme_counts[annotation_status %in% c("Non-cancerous", "Collection-site flag only"),
            proposed_inclusion := "Outside hematologic malignancy scope"]
data.table::setorder(heme_counts, -screened_cell_lines, OncotreePrimaryDisease, OncotreeSubtype)
write_qc(heme_counts, "hematologic_disease_counts")
write_qc(annotations[hematologic_candidate == TRUE & is.na(proposed_group)],
         "unassigned_hematologic_models")
message("QC reports written to ", out_dir, ". Review provisional labels and counts.")

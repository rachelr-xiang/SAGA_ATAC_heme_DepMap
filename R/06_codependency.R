# Purpose: Estimate signed gene-pair correlations.
# Inputs: Stage 02 scores and cohort plus stage 04 omnibus roster metadata.
# Outputs: Pair estimates, focused and sensitivity summaries, figure inputs and a session record.
# Stage and assumptions: After 02 and 04. Use identical complete cases for both exploratory estimates.
library(data.table)
out <- "tables/codependency/26Q3"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
write_result <- function(data, name) fwrite(data, file.path(out, paste0(name, ".csv")), na = "NA")
long <- fread("data/processed/26Q3/chronos_saga_atac_long.csv", na.strings = "NA")
cohort <- fread("tables/descriptive/26Q3/final_cohort_assignments.csv")
groups <- c("AML", "DLBCL", "Multiple myeloma", "B-ALL", "CML")
sizes <- setNames(c(32L, 20L, 19L, 13L, 10L), groups)
stopifnot(nrow(cohort) == 94L, !anyDuplicated(cohort$ModelID),
          all(as.integer(table(factor(cohort$malignancy, levels = groups))) == sizes),
          !anyDuplicated(long[, .(ModelID, gene)]),
          nrow(long) == 94L * 37L,
          all(long$malignancy == cohort$malignancy[match(long$ModelID, cohort$ModelID)]))
annotations <- fread("tables/statistical/26Q3/omnibus_kruskal_wallis.csv")[,
  .(gene, gene_order, membership, saga_membership, atac_membership, functional_module,
    other_complexes, established_other_complex, alternative_assignment)]
setorder(annotations, gene_order)
stopifnot(nrow(annotations) == 37L, !anyDuplicated(annotations$gene),
          setequal(annotations$gene, long$gene))

# D05 fixes conservative partner sets for focused summaries. The broader
# display still includes documented multifunctional genes and associates.
saga <- c("TADA2B", "TADA1", "SUPT3H", "SUPT7L", "SUPT20H", "TAF5L", "TAF6L", "ATXN7", "USP22")
atac <- c("TADA2A", "YEATS2", "ZZZ3", "CSRP2BP", "MBIP")
shared <- c("SGF29", "TADA3", "KAT2A", "KAT2B")
stopifnot(identical(long[gene == "CSRP2BP", unique(score_header)], "KAT14 (57325)"))
sets <- data.table(gene = c(saga, atac, shared),
                   focused_group = rep(c("SAGA", "ATAC", "Shared"), lengths(list(saga, atac, shared))))
stopifnot(!anyDuplicated(sets$gene), all(sets$gene %in% annotations$gene),
          all(sets$focused_group == annotations$membership[match(sets$gene, annotations$gene)]))
sets[, retained_without_atxn7_mbip := !gene %in% c("ATXN7", "MBIP")]
write_result(sets, "focused_gene_sets")

wide <- dcast(long, ModelID + malignancy ~ gene, value.var = "chronos")
# Estimate both correlations on the same pairwise-complete rows. Ranks are
# recomputed for each pair before removing malignancy-associated rank means.
estimate_pair <- function(a, b) {
  x <- wide[[a]]
  y <- wide[[b]]
  complete <- is.finite(x) & is.finite(y)
  x <- x[complete]
  y <- y[complete]
  group <- factor(wide$malignancy[complete], levels = groups)
  group_counts <- as.integer(table(group))
  n <- length(x)
  pooled <- adjusted <- NA_real_
  pooled_status <- adjusted_status <- "Estimated"
  if (n < 30L) {
    pooled_status <- "Fewer than 30 matched observations"
  } else if (uniqueN(x) < 2L || uniqueN(y) < 2L) {
    pooled_status <- "Zero variance in matched scores"
  } else {
    rx <- rank(x, ties.method = "average")
    ry <- rank(y, ties.method = "average")
    # Pearson correlation of matched average ranks gives Spearman rho.
    pooled <- cor(rx, ry)
  }
  if (pooled_status != "Estimated") {
    adjusted_status <- pooled_status
  } else if (any(group_counts < 5L)) {
    adjusted_status <- "Fewer than five matched observations in an approved malignancy"
  } else {
    # Remove between-malignancy differences in mean rank for each gene.
    # Residual correlation can still reflect other shared fitness factors.
    residual_x <- residuals(lm(rx ~ group))
    residual_y <- residuals(lm(ry ~ group))
    tolerance <- sqrt(.Machine$double.eps)
    if (sd(residual_x) <= tolerance * sd(rx) || sd(residual_y) <= tolerance * sd(ry)) {
      adjusted_status <- "Insufficient residual rank variation"
    } else {
      adjusted <- cor(residual_x, residual_y)
    }
  }
  data.table(gene_a = a, gene_b = b, n_matched = n,
    n_aml = group_counts[1L], n_dlbcl = group_counts[2L], n_multiple_myeloma = group_counts[3L],
    n_b_all = group_counts[4L], n_cml = group_counts[5L],
    pooled_spearman = pooled, adjusted_rank_correlation = adjusted,
    adjusted_minus_pooled = adjusted - pooled, pooled_status = pooled_status,
    adjusted_status = adjusted_status)
}
# Unordered combinations exclude self-pairs and avoid duplicate A–B/B–A
# estimates. Mirror the matrix and add its diagonal for display only.
pairs <- combn(annotations$gene, 2L, simplify = FALSE)
results <- rbindlist(lapply(pairs, function(pair) estimate_pair(pair[1L], pair[2L])))
for (side in c("a", "b")) {
  genes <- results[[paste0("gene_", side)]]
  meta <- annotations[match(genes, gene)]
  for (field in setdiff(names(meta), "gene")) {
    set(results, j = paste0(field, "_", side), value = meta[[field]])
  }
  set(results, j = paste0("focused_group_", side), value = sets$focused_group[match(genes, sets$gene)])
}
stopifnot(nrow(results) == choose(37L, 2L), all(results$gene_a != results$gene_b))
write_result(results, "all_pairwise_correlations")

# Preserve individual coefficients for every focused category and recreate the
# same summaries after removing the two context-sensitive candidate partners.
focused <- results[focused_group_a %in% c("SAGA", "ATAC") & focused_group_b %in% c("SAGA", "ATAC")]
focused[, pair_type := fcase(focused_group_a == "SAGA" & focused_group_b == "SAGA", "SAGA–SAGA",
                            focused_group_a == "ATAC" & focused_group_b == "ATAC", "ATAC–ATAC",
                            default = "SAGA–ATAC")]
shared_pairs <- results[(focused_group_a == "Shared" & focused_group_b %in% c("SAGA", "ATAC")) |
                        (focused_group_b == "Shared" & focused_group_a %in% c("SAGA", "ATAC"))]
shared_pairs[, `:=`(shared_gene = fifelse(focused_group_a == "Shared", gene_a, gene_b),
                    partner_gene = fifelse(focused_group_a == "Shared", gene_b, gene_a),
                    partner_set = fifelse(focused_group_a == "Shared", focused_group_b, focused_group_a))]
with_sensitivity <- function(data) {
  rbindlist(list(copy(data)[, roster := "Full candidate sets"],
                 copy(data)[!gene_a %in% c("ATXN7", "MBIP") & !gene_b %in% c("ATXN7", "MBIP")][,
                   roster := "Without ATXN7 and MBIP"]))
}
by_estimate <- function(data) {
  melt(with_sensitivity(data), measure.vars = c("pooled_spearman", "adjusted_rank_correlation"),
       variable.name = "estimate", value.name = "correlation", variable.factor = FALSE)
}
focused_long <- by_estimate(focused)
shared_long <- by_estimate(shared_pairs)
summarize <- function(data, by_fields) {
  data[, {
    values <- correlation[!is.na(correlation)]
    .(n_pairs = .N, n_estimated = length(values),
      median_correlation = if (length(values)) median(values) else NA_real_,
      iqr_correlation = if (length(values)) IQR(values) else NA_real_)
  }, by = by_fields]
}
focused_summary <- summarize(focused_long, c("roster", "estimate", "pair_type"))
shared_summary <- summarize(shared_long, c("roster", "estimate", "shared_gene", "partner_set"))
shared_difference <- dcast(shared_summary, roster + estimate + shared_gene ~ partner_set,
                           value.var = "median_correlation")
setnames(shared_difference, c("SAGA", "ATAC"), c("median_saga", "median_atac"))
shared_difference[, saga_minus_atac := median_saga - median_atac]
write_result(focused_long, "focused_pair_coefficients")
write_result(focused_summary, "within_between_summary")
write_result(shared_long, "shared_partner_coefficients")
write_result(shared_summary, "shared_partner_summary")
write_result(shared_difference, "shared_partner_median_differences")

# Build the mirrored display matrix from unique estimates and explicit self-pairs.
diagonal <- rbindlist(lapply(annotations$gene, function(gene) estimate_pair(gene, gene)))
matrix_data <- rbindlist(list(results[, .(gene_x = gene_a, gene_y = gene_b, pooled_spearman, n_matched)],
  results[, .(gene_x = gene_b, gene_y = gene_a, pooled_spearman, n_matched)],
  diagonal[, .(gene_x = gene_a, gene_y = gene_b, pooled_spearman, n_matched)]))
ordered <- copy(annotations)
ordered[, membership_index := match(membership, c("Shared", "SAGA", "ATAC", "Reported associates"))]
setorder(ordered, membership_index, functional_module, gene_order)
matrix_table <- dcast(matrix_data, gene_y ~ gene_x, value.var = "pooled_spearman")
mat <- as.matrix(matrix_table[, annotations$gene, with = FALSE])
rownames(mat) <- matrix_table$gene_y
mat <- mat[annotations$gene, annotations$gene]
stopifnot(all(is.finite(mat)), isSymmetric(mat), all(abs(diag(mat) - 1) < 1e-10))
clustering <- hclust(as.dist(1 - mat), method = "average")
matrix_data[, `:=`(annotation_order_x = match(gene_x, ordered$gene),
                  annotation_order_y = match(gene_y, ordered$gene),
                  cluster_order_x = match(gene_x, clustering$labels[clustering$order]),
                  cluster_order_y = match(gene_y, clustering$labels[clustering$order]))]
write_result(matrix_data, "figure_7_comprehensive_matrix_data")
write_result(shared_long[roster == "Full candidate sets"], "figure_8_shared_heatmaps_data")
write_result(focused_long[roster == "Full candidate sets"], "figure_9_within_between_data")

selected <- data.table(gene_x = c("SGF29", "SGF29", "SGF29", "SGF29", "TADA2B", "TADA2A"),
                       gene_y = c("TADA2B", "TADA2A", "TAF5L", "YEATS2", "TAF5L", "YEATS2"))
scatter <- rbindlist(lapply(seq_len(nrow(selected)), function(i) {
  a <- selected$gene_x[i]
  b <- selected$gene_y[i]
  stats <- results[(gene_a == a & gene_b == b) | (gene_a == b & gene_b == a)]
  data.table(panel = i, gene_x = a, gene_y = b, ModelID = wide$ModelID, malignancy = wide$malignancy,
             chronos_x = wide[[a]], chronos_y = wide[[b]], n_matched = stats$n_matched,
             pooled_spearman = stats$pooled_spearman, adjusted_rank_correlation = stats$adjusted_rank_correlation)
}))
write_result(scatter[is.finite(chronos_x) & is.finite(chronos_y)], "figure_10_selected_scatterplots_data")
writeLines(capture.output(sessionInfo()), file.path(out, "sessionInfo_codependency.txt"))

# Purpose: Run rank tests and broad-dependency sensitivity.
# Inputs: Stage 02 long and descriptive data, and stage 03 cohort counts.
# Outputs: Omnibus, pairwise and broad-dependency CSVs and a session record.
# Stage and assumptions: After 02–03. Require 10 observed scores per tested group and separate BH families.
library(data.table)
out <- "tables/statistical/26Q3"
dir.create(out, recursive = TRUE, showWarnings = FALSE)
write_result <- function(x, name) fwrite(x, file.path(out, paste0(name, ".csv")), na = "NA")
long <- fread("data/processed/26Q3/chronos_saga_atac_long.csv", na.strings = "NA")
summary <- fread("tables/descriptive/26Q3/gene_descriptive_statistics.csv", na.strings = "NA")
counts <- fread("tables/descriptive/26Q3/cohort_counts.csv")
groups <- counts$malignancy
stopifnot(identical(groups, c("AML", "DLBCL", "Multiple myeloma", "B-ALL", "CML")),
          identical(counts$n_cell_lines, c(32L, 20L, 19L, 13L, 10L)),
          uniqueN(long$ModelID) == 94L, nrow(summary) == 185L)
genes <- unique(long[, .(gene, gene_order, saga_membership, atac_membership, functional_module, other_complexes)])
setorder(genes, gene_order)
genes[, membership := fcase(
  saga_membership == "—" & atac_membership == "Yes", "ATAC",
  !(saga_membership %in% c("—", "Interactor", "Reported associate")) & atac_membership == "—", "SAGA",
  saga_membership %in% c("Yes", "Alternative") & atac_membership %in% c("Yes", "Alternative"), "Shared",
  default = "Reported associates")]
genes[, established_other_complex := gene %in% c("TAF9", "TAF9B", "TAF10", "TAF12", "TRRAP",
                                                "ATXN7L3", "ENY2", "SF3B3", "SF3B5",
                                                "DR1", "WDR5", "POLE3", "POLE4", "TBP")]
genes[, alternative_assignment := grepl("alternative", paste(saga_membership, atac_membership), ignore.case = TRUE)]
excluded <- c("SF3B3", "SF3B5", "TBP", "HCFC1", "UBAP2L", "MAP3K7", "POLE3", "POLE4")
genes[, focused_roster := !gene %in% excluded]
stopifnot(nrow(genes) == 37L, sum(genes$focused_roster) == 29L)
group_key <- setNames(c("aml", "dlbcl", "multiple_myeloma", "b_all", "cml"), groups)

# Use a consistent A-minus-B contrast direction. Explicitly use the normal
# approximation with continuity correction and average ranks for tied scores.
pairs <- combn(groups, 2L, simplify = FALSE)
omnibus_rows <- vector("list", nrow(genes))
pair_rows <- vector("list", nrow(genes))
broad_rows <- vector("list", nrow(genes))
for (i in seq_len(nrow(genes))) {
  symbol <- genes$gene[i]
  x <- long[gene == symbol & !is.na(chronos)]
  by_group <- setNames(lapply(groups, function(g) x[malignancy == g, chronos]), groups)
  n <- lengths(by_group)
  med <- vapply(by_group, function(z) if (length(z)) median(z) else NA_real_, numeric(1))
  eligible <- names(n)[n >= 10L]
  tested <- x[malignancy %in% eligible]
  # Compare rank distributions across eligible groups. Median range is a
  # separate descriptive measure of effect magnitude.
  kw <- if (length(eligible) >= 2L && uniqueN(tested$chronos) > 1L) {
    kruskal.test(chronos ~ malignancy, data = tested)
  }
  n_cols <- as.list(setNames(n, paste0("n_", group_key)))
  median_cols <- as.list(setNames(med, paste0("median_", group_key)))
  observed <- med[!is.na(med)]
  min_median <- if (length(observed)) min(observed) else NA_real_
  max_median <- if (length(observed)) max(observed) else NA_real_
  omnibus_rows[[i]] <- c(list(gene = symbol), n_cols, median_cols, list(
    groups_tested = paste(eligible, collapse = "; "),
    statistic = if (!is.null(kw)) unname(kw$statistic) else NA_real_,
    df = if (!is.null(kw)) unname(kw$parameter) else NA_integer_,
    p_value = if (!is.null(kw)) kw$p.value else NA_real_,
    most_negative_group = paste(names(observed)[observed == min_median], collapse = "; "),
    least_negative_group = paste(names(observed)[observed == max_median], collapse = "; "),
    max_median_difference = max_median - min_median))
  # D06 evaluates eligible pairs regardless of omnibus significance.
  # Median(A) minus median(B) records the signed descriptive contrast.
  pair_rows[[i]] <- rbindlist(lapply(pairs, function(pair) {
    a <- pair[[1L]]
    b <- pair[[2L]]
    va <- by_group[[a]]
    vb <- by_group[[b]]
    w <- if (all(n[pair] >= 10L) && uniqueN(c(va, vb)) > 1L) {
      wilcox.test(va, vb, alternative = "two.sided", exact = FALSE, correct = TRUE)
    }
    data.table(gene = symbol, group_a = a, group_b = b,
               comparison = paste(a, b, sep = " − "), n_a = n[[a]], n_b = n[[b]],
               median_a = med[[a]], median_b = med[[b]], median_difference_a_minus_b = med[[a]] - med[[b]],
               statistic_w = if (!is.null(w)) unname(w$statistic) else NA_real_,
               p_value = if (!is.null(w)) w$p.value else NA_real_)
  }))
  # Operational classifications use each of the five observed medians and strict cutoffs.
  threshold_counts <- vapply(c(-0.3, -0.5, -0.7), function(t) sum(med < t, na.rm = TRUE), integer(1))
  classification <- if (anyNA(med)) rep(NA, 3L) else threshold_counts == 5L
  broad_rows[[i]] <- c(list(gene = symbol), median_cols, list(
    most_negative_median = min_median, least_negative_median = max_median,
    n_below_minus_0_3 = threshold_counts[1L], n_below_minus_0_5 = threshold_counts[2L],
    n_below_minus_0_7 = threshold_counts[3L],
    broad_minus_0_3 = classification[1L], broad_minus_0_5 = classification[2L],
    broad_minus_0_7 = classification[3L],
    same_classification_all_thresholds = if (anyNA(classification)) NA else length(unique(classification)) == 1L))
}
annotate <- function(x) merge(genes, x, by = "gene", sort = FALSE)
omnibus <- annotate(rbindlist(omnibus_rows))
pairwise <- annotate(rbindlist(pair_rows))
broad <- annotate(rbindlist(broad_rows))
stopifnot(nrow(omnibus) == 37L, nrow(pairwise) == 370L, nrow(broad) == 37L)
# D06 fixes separate BH families. Keep their planned sizes and leave
# unavailable p-values missing instead of treating them as nonsignificant.
omnibus[, fdr := p.adjust(p_value, method = "BH", n = 37L)]
pairwise[, fdr := p.adjust(p_value, method = "BH", n = 370L)]
omnibus[, significant := fdr < 0.05]
pairwise[, significant := fdr < 0.05]
write_result(omnibus, "omnibus_kruskal_wallis")
write_result(pairwise, "pairwise_wilcoxon")
write_result(broad, "broad_dependency_all_genes")
write_result(broad[broad_minus_0_3 %in% TRUE | broad_minus_0_5 %in% TRUE | broad_minus_0_7 %in% TRUE],
             "broad_dependency_summary")
writeLines(capture.output(sessionInfo()), file.path(out, "sessionInfo_inference.txt"))

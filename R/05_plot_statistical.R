# Purpose: Draw Figures 2b, 3b and 4–6.
# Inputs: Stages 02–04 scores, counts, descriptive and test/threshold tables, and plot helpers.
# Outputs: PDFs, PNGs, numerical figure CSVs and a session record.
# Stage and assumptions: After 04. Focused roster and color caps affect display only.
library(data.table)
library(ggplot2)
source("R/plot_style.R")
tables <- "tables/statistical/26Q3"
figures <- "figures/statistical/26Q3"
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
read_result <- function(name) fread(file.path(tables, paste0(name, ".csv")), na.strings = "NA")
write_plot_data <- function(x, name) fwrite(x, file.path(tables, paste0(name, ".csv")), na = "NA")
omnibus <- read_result("omnibus_kruskal_wallis")
pairwise <- read_result("pairwise_wilcoxon")
broad <- read_result("broad_dependency_all_genes")
descriptive <- fread("tables/descriptive/26Q3/gene_descriptive_statistics.csv", na.strings = "NA")
counts <- fread("tables/descriptive/26Q3/cohort_counts.csv")
long <- fread("data/processed/26Q3/chronos_saga_atac_long.csv", na.strings = "NA")
groups <- counts$malignancy
membership_order <- c("Shared", "SAGA", "ATAC", "Reported associates")
membership_palette <- setNames(c("#326D9B", "#773B83", "#26766C", "#AE6131"), membership_order)

# Label annotations through a shared display convention without changing data.
annotate_rows <- function(x) {
  x <- copy(x)
  x[, membership := factor(membership, levels = membership_order)]
  setorder(x, membership, functional_module, gene_order)
  x[, row_label := paste0(gene, ifelse(established_other_complex, "*", ""),
                          ifelse(alternative_assignment, "+", ""), "  |  ", functional_module)]
  x[, row_label := factor(row_label, levels = rev(unique(row_label)))]
  x
}
row_theme <- theme_publication + theme(
  panel.grid = element_blank(), axis.text.y = element_text(size = 8, color = "#262626"),
  axis.text.x = element_text(size = 9, color = "#262626"),
  strip.placement = "outside", strip.text.y.left = element_text(angle = 90),
  panel.spacing.y = grid::unit(2.5, "mm"))
scale_note <- "* Documented membership in another complex   + Alternative or context-dependent assignment"
row_facets <- facet_grid(membership ~ ., scales = "free_y", space = "free_y", switch = "y")

# Cap display colors only. The CSV retains the unmodified medians.
focused <- merge(descriptive, omnibus[focused_roster == TRUE,
  .(gene, membership, established_other_complex, alternative_assignment)], by = "gene")
focused <- annotate_rows(focused)
stopifnot(nrow(focused) == 145L)
write_plot_data(focused, "figure_2b_focused_heatmap_data")
focused[, malignancy := factor(malignancy, levels = groups)]
cohort_labels <- setNames(paste0(groups, "\n(n = ", counts$n_cell_lines, ")"), groups)
p <- ggplot(focused, aes(malignancy, row_label, fill = median_chronos)) +
  geom_tile(color = "white", size = 0.25) + row_facets +
  geom_text(data = focused[is.na(median_chronos)], label = "NA", size = 2.5) +
  scale_x_discrete(position = "top", labels = cohort_labels) +
  scale_fill_gradientn(colours = c("#134786", "white", "#AC4A29"), values = c(0, 0.8, 1),
    limits = c(-1, 0.25), oob = scales::squish, na.value = "#B9BDC3",
    breaks = c(-1, -0.75, -0.5, -0.25, 0, 0.25),
    labels = c("<= -1", "-0.75", "-0.50", "-0.25", "0", ">= +0.25"),
    name = "Median Chronos\n(color capped)", guide = guide_colorbar(barheight = grid::unit(5, "cm"))) +
  labs(title = "SAGA and ATAC dependency across malignancies",
       subtitle = "Focused 29-gene roster | Unscaled medians from DepMap Public 26Q3",
       x = NULL, y = NULL, caption = paste(scale_note, "Gray NA tiles indicate missing medians.", sep = "\n")) +
  row_theme
save_figure(p, "figure_2b_focused_heatmap", 11, 9.5)

# Use fixed scales and the requested panel ordering. Each plotted point is a cell line.
selected <- c("TADA2B", "TADA2A", "SGF29", "TAF5L", "TAF6L", "TADA1", "KAT2A", "KAT2B", "USP22")
points <- long[gene %in% selected, .(ModelID, CellLineName, gene, malignancy, chronos)]
points[, gene := factor(gene, levels = selected)]
points[, malignancy := factor(malignancy, levels = groups)]
setorder(points, gene, malignancy, ModelID)
write_plot_data(points, "figure_3b_nine_gene_distributions_data")
source("R/plot_nine_gene_distributions.R", local = new.env())

# Report actual test results and descriptive ranges without ranking by p-value alone.
scatter <- copy(omnibus)
scatter[, neg_log10_fdr := -log10(fdr)]
scatter[, label := paste0(gene, ifelse(established_other_complex, "*", ""))]
# Use two staggered label rows and leaders for the dense significant cluster.
labels <- copy(scatter[significant == TRUE])
setorder(labels, max_median_difference, gene)
labels[, label_x := seq(min(max_median_difference), max(max_median_difference), length.out = .N)]
labels[, label_y := max(scatter$neg_log10_fdr, na.rm = TRUE) + rep(c(0.18, 0.40), length.out = .N)]
scatter[labels, on = "gene", `:=`(label_x = i.label_x, label_y = i.label_y)]
write_plot_data(scatter, "figure_4_omnibus_variation_data")
p <- ggplot(scatter, aes(max_median_difference, neg_log10_fdr, color = membership)) +
  geom_hline(yintercept = -log10(0.05), linetype = "dashed", color = "#72767A") +
  geom_point(aes(shape = established_other_complex), size = 2.8) +
  geom_segment(data = labels, aes(xend = label_x, yend = label_y - 0.03),
               color = "#80868B", alpha = 0.65, size = 0.25, show.legend = FALSE) +
  geom_text(data = labels, aes(x = label_x, y = label_y, label = label),
            size = 3, vjust = 0, show.legend = FALSE) +
  scale_x_continuous(expand = expansion(mult = c(0.06, 0.13))) +
  scale_y_continuous(expand = expansion(mult = c(0.05, 0.13))) +
  scale_color_manual(values = membership_palette) +
  scale_shape_manual(values = c("FALSE" = 16, "TRUE" = 17), guide = "none") +
  labs(title = "Between-malignancy dependency variation",
       subtitle = "Kruskal-Wallis tests across five malignancies | Dashed line marks FDR = 0.05",
       x = "Maximum difference between cohort medians", y = expression(-log[10](FDR)),
       color = "Roster membership",
       caption = "Triangles and * indicate documented membership in another complex.") +
  theme_publication + theme(legend.position = "bottom")
save_figure(p, "figure_4_omnibus_variation", 9, 6)

# Show the full contrast context for each gene with an FDR-significant pair.
pair_labels <- data.table(group_a = c(rep(groups[1L], 4), rep(groups[2L], 3), rep(groups[3L], 2), groups[4L]),
                          group_b = unlist(lapply(2:5, function(i) groups[i:5])))
pair_labels[, comparison := paste(group_a, group_b, sep = " − ")]
short <- function(x) sub("Multiple myeloma", "Myeloma", x, fixed = TRUE)
pair_labels[, axis_label := paste0(short(group_a), "\n", short(group_b))]
displayed <- annotate_rows(pairwise[gene %in% pairwise[significant == TRUE, gene]])
displayed[, comparison := factor(comparison, levels = pair_labels$comparison)]
write_plot_data(displayed, "figure_5_pairwise_heatmap_data")
limit <- max(abs(displayed$median_difference_a_minus_b), na.rm = TRUE)
p <- ggplot(displayed, aes(comparison, row_label, fill = median_difference_a_minus_b)) +
  geom_tile(color = "white", size = 0.35) + row_facets +
  geom_text(data = displayed[significant == TRUE], label = "*", color = "#171717", size = 5, vjust = 0.72) +
  scale_x_discrete(position = "top", labels = setNames(pair_labels$axis_label, pair_labels$comparison)) +
  scale_fill_gradient2(low = "#1C5595", high = "#AA4B2B", mid = "white", midpoint = 0,
                       limits = c(-limit, limit), name = "Median difference\n(A minus B)") +
  labs(title = "Pairwise differences in median Chronos scores",
       subtitle = sprintf("%d genes with an FDR-significant pair | Columns show A over B", uniqueN(displayed$gene)),
       x = NULL, y = NULL,
       caption = paste("Tile * marks global FDR < 0.05. Negative values indicate a more negative median in A.",
                       scale_note, sep = "\n")) +
  row_theme + theme(panel.spacing.y = grid::unit(1.2, "mm"),
                    strip.text.y.left = element_text(angle = 0, size = 7))
save_figure(p, "figure_5_pairwise_heatmap", 12, 4.5)

# Count qualified cohorts for each threshold. A dark tile and white count mark 5/5.
thresholds <- c(n_below_minus_0_3 = "-0.3", n_below_minus_0_5 = "-0.5", n_below_minus_0_7 = "-0.7")
sensitivity <- melt(broad, measure.vars = names(thresholds), variable.name = "threshold_key",
                    value.name = "cohorts_below", variable.factor = FALSE)
sensitivity[, threshold := factor(unname(thresholds[threshold_key]), levels = unname(thresholds))]
sensitivity <- annotate_rows(sensitivity)
write_plot_data(sensitivity, "figure_6_threshold_sensitivity_data")
p <- ggplot(sensitivity, aes(threshold, row_label, fill = factor(cohorts_below, levels = 0:5))) +
  geom_tile(color = "white", size = 0.25) + row_facets +
  geom_text(aes(label = cohorts_below, color = cohorts_below == 5L), size = 2.7, show.legend = FALSE) +
  scale_color_manual(values = c("FALSE" = "#162631", "TRUE" = "white")) +
  scale_fill_manual(values = c("#F4F6F7", "#DDE9F0", "#BAD1E1", "#95B5CD", "#729AB9", "#17477F"),
                    drop = FALSE, name = "Malignancies", guide = guide_legend(nrow = 1)) +
  scale_x_discrete(position = "top") +
  labs(title = "Broad dependency across three Chronos thresholds",
       subtitle = "Tiles show the number of malignancies with median scores strictly below the cutoff",
       x = "Median Chronos cutoff", y = NULL,
       caption = paste("A dark tile marks 5 of 5 malignancies.", scale_note, sep = "\n")) +
  row_theme + theme(legend.position = "bottom")
save_figure(p, "figure_6_threshold_sensitivity", 10, 12)
writeLines(capture.output(sessionInfo()), file.path(tables, "sessionInfo_statistical_figures.txt"))

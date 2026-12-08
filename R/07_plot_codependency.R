# Purpose: Draw both Figure 7 versions and Figures 8–10.
# Inputs: Stage 06 plotting tables and focused sets, stage 04 roster, and plot_style.R.
# Outputs: Five PDF/PNG pairs and a session record.
# Stage and assumptions: After 06. Maintain signed scales and use the saved cluster ordering.
library(data.table)
library(ggplot2)
source("R/plot_style.R")
tables <- "tables/codependency/26Q3"
figures <- "figures/codependency/26Q3"
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
read_data <- function(name) fread(file.path(tables, paste0(name, ".csv")), na.strings = "NA")
annotations <- fread("tables/statistical/26Q3/omnibus_kruskal_wallis.csv")
sets <- read_data("focused_gene_sets")
groups <- names(palette)
estimate_names <- c(pooled_spearman = "Pooled Spearman",
                    adjusted_rank_correlation = "Malignancy-adjusted rank correlation")
correlation_fill <- scale_fill_gradient2(low = "#AE4E27", mid = "white", high = "#225389",
  midpoint = 0, limits = c(-1, 1), breaks = seq(-1, 1, by = 0.5), na.value = "#B9BDC3",
  name = "Correlation", guide = guide_colorbar(barheight = grid::unit(4, "cm")))
matrix_theme <- theme_publication + theme(panel.grid = element_blank(), axis.ticks = element_blank())

# The ordered matrix uses annotation boundaries and labels the module per row.
# The clustered version uses the same permutation on both axes and makes no
# membership claim based on the clusters.
matrix_data <- read_data("figure_7_comprehensive_matrix_data")
gene_labels <- setNames(paste0(annotations$gene,
  ifelse(annotations$established_other_complex, "*", ""),
  ifelse(annotations$membership == "Reported associates", "+", "")), annotations$gene)
for (ordering in c("annotation", "cluster")) {
  ordering_col <- paste0(ordering, "_order_x")
  gene_order <- unique(matrix_data[order(get(ordering_col)), gene_x])
  matrix_data[, `:=`(x_label = factor(gene_x, levels = gene_order),
                     y_label = factor(gene_y, levels = rev(gene_order)))]
  is_annotation <- ordering == "annotation"
  row_indices <- match(gene_order, annotations$gene)
  rows <- annotations[row_indices]
  stopifnot(identical(rows$gene, gene_order))
  y_labels <- if (is_annotation) setNames(paste(gene_labels[rows$gene], rows$functional_module, sep = "  |  "),
                                           rows$gene) else gene_labels
  p <- ggplot(matrix_data, aes(x_label, y_label, fill = pooled_spearman)) +
    geom_tile(color = "#eeeeee", size = 0.12) +
    correlation_fill + coord_equal(expand = FALSE) +
    scale_x_discrete(position = "top", labels = gene_labels) + scale_y_discrete(labels = y_labels) +
    labs(title = if (is_annotation) "Co-dependency across the 37-gene roster" else "Exploratory clustering of co-dependencies",
         subtitle = if (is_annotation) "Grouped by complex membership and functional module | DepMap Public 26Q3"
                    else "Average linkage | Distance = 1 minus pooled Spearman correlation",
         x = NULL, y = NULL,
         caption = "* Documented membership in another complex   + Reported associate or interactor") +
    matrix_theme + theme(axis.text.x = element_text(angle = 60, hjust = 0, size = 9),
                         axis.text.y = element_text(size = 8))
  if (is_annotation) {
    boundaries <- head(cumsum(rle(rows$membership)$lengths), -1)
    spans <- rle(rows$membership)
    p <- p + geom_vline(xintercept = boundaries + 0.5, color = "#32434F", size = 0.35) +
      geom_hline(yintercept = length(gene_order) + 0.5 - boundaries, color = "#32434F", size = 0.35)
    # Group labels complement module and gene labels without covering cells.
    p <- p + labs(caption = paste(
      paste(spans$values, spans$lengths, sep = ": ", collapse = "   |   "),
      "* Documented membership in another complex   + Reported associate or interactor", sep = "\n"))
  }
  save_figure(p, paste0("figure_7_", ordering, "_ordered_matrix"), if (is_annotation) 15 else 13, 12)
}

# Put pooled and adjusted estimates side by side with shared ordering and color.
shared <- read_data("figure_8_shared_heatmaps_data")
partner_order <- sets[focused_group != "Shared", gene]
shared[, `:=`(shared_gene = factor(shared_gene, levels = sets[focused_group == "Shared", gene]),
              partner_gene = factor(partner_gene, levels = rev(partner_order)),
              partner_set = factor(partner_set, levels = c("SAGA", "ATAC")),
              estimate_label = factor(estimate_names[estimate], levels = unname(estimate_names)))]
p <- ggplot(shared, aes(shared_gene, partner_gene, fill = correlation)) +
  geom_tile(color = "white", size = 0.35) +
  geom_text(aes(label = ifelse(is.na(correlation), "NA", sprintf("%.2f", round(correlation, 2))),
                color = !is.na(correlation) & abs(correlation) >= 0.56), size = 3.1) +
  scale_color_manual(values = c("FALSE" = "#162631", "TRUE" = "white"), guide = "none") +
  facet_grid(partner_set ~ estimate_label, scales = "free_y", space = "free_y", switch = "y") +
  scale_x_discrete(position = "top") + correlation_fill +
  labs(title = "Co-dependencies of shared SAGA and ATAC subunits",
       subtitle = "Candidate partners | Signed correlations from individual cell lines",
       x = NULL, y = NULL,
       caption = "CSRP2BP is labeled KAT14 in DepMap Public 26Q3.") +
  matrix_theme + theme(strip.placement = "outside", panel.spacing.y = grid::unit(3, "mm"))
save_figure(p, "figure_8_shared_partner_heatmaps", 11, 8)

# The pair is the plotting unit. The estimates share genes and cell lines.
pairs <- read_data("figure_9_within_between_data")
pairs[, `:=`(pair_type = factor(pair_type, c("SAGA–SAGA", "ATAC–ATAC", "SAGA–ATAC")),
             estimate_label = factor(estimate_names[estimate], levels = unname(estimate_names)))]
pair_labels <- c("SAGA–SAGA" = "SAGA / SAGA", "ATAC–ATAC" = "ATAC / ATAC", "SAGA–ATAC" = "SAGA / ATAC")
estimate_colors <- setNames(c("#326D9B", "#A34549"), unname(estimate_names))
p <- ggplot(pairs, aes(pair_type, correlation, color = estimate_label, fill = estimate_label)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#737373", size = 0.35) +
  geom_boxplot(width = 0.46, alpha = 0.15, outlier.shape = NA) +
  geom_point(position = position_jitter(width = 0.12, height = 0, seed = 5350), alpha = 0.55, size = 1.6) +
  facet_wrap(~ estimate_label, nrow = 1) + scale_x_discrete(labels = pair_labels) +
  scale_color_manual(values = estimate_colors, guide = "none") +
  scale_fill_manual(values = estimate_colors, guide = "none") +
  scale_y_continuous(limits = c(-1, 1), breaks = seq(-1, 1, by = 0.5)) +
  labs(title = "Within- and between-complex co-dependencies",
       subtitle = "Each point is one distinct candidate gene pair", x = NULL, y = "Signed correlation") +
  theme_publication + theme(panel.grid.major.x = element_blank())
save_figure(p, "figure_9_within_between_correlations", 10, 5.5)

# Every point represents one model. List the estimate and matched size in each
# strip. Fixed scales enable comparisons of score magnitudes across panels.
scatter <- read_data("figure_10_selected_scatterplots_data")
panel_info <- unique(scatter[, .(panel, gene_x, gene_y, n_matched, pooled_spearman, adjusted_rank_correlation)])
setorder(panel_info, panel)
panel_info[, label := sprintf("%s (x) vs %s (y)\nPooled %.2f | Adjusted %.2f | n = %d",
                              gene_x, gene_y, pooled_spearman, adjusted_rank_correlation, n_matched)]
scatter[, panel_label := factor(panel_info$label[match(panel, panel_info$panel)], levels = panel_info$label)]
p <- ggplot(scatter, aes(chronos_x, chronos_y, color = factor(malignancy, levels = groups))) +
  geom_point(size = 1.45, alpha = 0.68) + facet_wrap(~ panel_label, ncol = 3) +
  scale_color_manual(values = palette) +
  labs(title = "Selected SAGA and ATAC co-dependencies",
       subtitle = "Chronos gene effects for individual DepMap Public 26Q3 cell lines",
       x = "First gene Chronos effect", y = "Second gene Chronos effect", color = NULL) +
  theme_publication + theme(legend.position = "bottom", panel.spacing = grid::unit(6, "mm"))
save_figure(p, "figure_10_selected_scatterplots", 12, 7.5)
writeLines(capture.output(sessionInfo()), file.path(tables, "sessionInfo_codependency_figures.txt"))

# Purpose: Assemble the report figure from existing results.
# Inputs: Stage 02 scores, 03 counts, 04 pairwise tests, 05 focused heatmap, 06 plot inputs and plot_style.R.
# Outputs: Final PDF and PNG, panel C scores and a session record.
# Stage and assumptions: After 02–06. SUPT7L annotations use saved global FDRs.
library(data.table)
library(ggplot2)
source("R/plot_style.R")
figures <- "figures/final/26Q3"
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
counts <- fread("tables/descriptive/26Q3/cohort_counts.csv")
groups <- counts$malignancy
short <- setNames(c("AML", "DLBCL", "MM", "B-ALL", "CML"), groups)
complex_colors <- c(Shared = "#326D9B", SAGA = "#773B83", ATAC = "#26766C")
final_theme <- theme_minimal(base_size = 7.5) +
  theme(plot.title = element_text(size = 9, face = "bold", margin = margin(b = 4)),
        panel.grid.minor = element_blank(), axis.title = element_text(size = 7),
        axis.text = element_text(size = 7, color = "#252A30"),
        strip.text = element_text(size = 7, face = "bold"),
        legend.title = element_text(size = 6.8), legend.text = element_text(size = 6.5),
        plot.margin = margin(4, 5, 3, 5), legend.margin = margin(0, 0, 0, 0),
        legend.box.spacing = grid::unit(2, "pt"))
tile_theme <- final_theme +
  theme(panel.grid = element_blank(), legend.position = "bottom", strip.placement = "outside",
        strip.text.y.left = element_text(angle = 90), panel.spacing.y = grid::unit(2, "pt"))
bar_guide <- guide_colorbar(direction = "horizontal", title.position = "top",
                           barwidth = grid::unit(1.7, "in"), barheight = grid::unit(5, "pt"))
correlation_scale <- scale_fill_gradient2(low = "#AE4E27", mid = "white", high = "#225389",
    midpoint = 0, limits = c(-1, 1), breaks = c(-1, 0, 1), na.value = "#B9BDC3",
    guide = bar_guide, name = "Adjusted rank correlation")

# A. Use the frozen cohort ordering and model counts.
a <- ggplot(counts, aes(n_cell_lines, factor(malignancy, levels = rev(groups)), fill = malignancy)) +
  geom_col(width = 0.65, show.legend = FALSE) +
  geom_text(aes(label = n_cell_lines), hjust = -0.25, size = 2.45) +
  scale_y_discrete(labels = short) +
  scale_x_continuous(breaks = c(0, 10, 20, 30), expand = expansion(mult = c(0, 0.15))) +
  scale_fill_manual(values = palette) +
  labs(title = "A   Screened cell lines", y = NULL, x = NULL) +
  final_theme + theme(panel.grid.major.y = element_blank())

# B. Use the existing 29-gene row order. Cap only display colors as before.
focused <- fread("tables/statistical/26Q3/figure_2b_focused_heatmap_data.csv", na.strings = "NA")
stopifnot(nrow(focused) == 29L * 5L)
focused[, gene_label := paste0(gene, ifelse(established_other_complex, "*", ""),
                               ifelse(alternative_assignment, "+", ""))]
focused[, `:=`(gene_label = factor(gene_label, rev(unique(gene_label))),
               malignancy = factor(malignancy, groups),
               membership = factor(membership, names(complex_colors)))]
b <- ggplot(focused, aes(malignancy, gene_label, fill = median_chronos)) +
  geom_tile(color = "white", size = 0.22) +
  geom_text(data = focused[is.na(median_chronos)], label = "NA", size = 2) +
  facet_grid(membership ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_x_discrete(position = "top", labels = short) +
  scale_fill_gradientn(colours = c("#134786", "white", "#AC4A29"), values = c(0, 0.8, 1),
    limits = c(-1, 0.25), oob = scales::squish, na.value = "#B9BDC3",
    breaks = c(-1, -0.5, 0, 0.25), labels = c("<= -1", "-0.5", "0", ">= +0.25"),
    name = "Median Chronos score (color capped)", guide = bar_guide) +
  labs(title = "B   Focused dependency heatmap", x = NULL, y = NULL) +
  tile_theme + theme(axis.text.y = element_text(size = 6.8))

# C. Three distributions allow full cohort labels and a shared scale: the two
# complex-associated HAT adaptors and a structural gene with a myeloma contrast.
long <- fread("data/processed/26Q3/chronos_saga_atac_long.csv", na.strings = "NA")
selected <- c("TADA2B", "TADA2A", "SUPT7L")
distributions <- long[gene %in% selected, .(ModelID, gene, malignancy, chronos)]
stopifnot(nrow(distributions) == sum(counts$n_cell_lines) * length(selected))
distributions[, `:=`(gene = factor(gene, selected), malignancy = factor(malignancy, groups))]
data_dir <- "tables/final/26Q3"
dir.create(data_dir, recursive = TRUE, showWarnings = FALSE)
fwrite(distributions, file.path(data_dir, "panel_c_distributions_data.csv"), na = "NA")
# Import the two already-calculated global FDR values. The brackets are a
# display layer only and are confined to the SUPT7L facet.
comparisons <- fread("tables/statistical/26Q3/pairwise_wilcoxon.csv")
annotations <- comparisons[gene == "SUPT7L" & significant == TRUE &
  ((group_a == "AML" & group_b == "Multiple myeloma") |
   (group_a == "Multiple myeloma" & group_b == "CML")),
  .(gene, group_a, group_b, fdr, x_a = match(group_a, groups), x_b = match(group_b, groups))]
stopifnot(nrow(annotations) == 2L, all(is.finite(annotations$fdr)))
annotations[, `:=`(gene = factor(gene, selected),
                   bracket_y = ifelse(group_a == "AML", 0.84, 1.17),
                   label = sprintf("FDR = %.3f", fdr))]
brackets <- rbindlist(list(
  annotations[, .(gene, x = x_a, xend = x_b, y = bracket_y, yend = bracket_y)],
  annotations[, .(gene, x = x_a, xend = x_a, y = bracket_y, yend = bracket_y - 0.09)],
  annotations[, .(gene, x = x_b, xend = x_b, y = bracket_y, yend = bracket_y - 0.09)]))
c_plot <- ggplot(distributions, aes(malignancy, chronos, color = malignancy, fill = malignancy)) +
  geom_hline(yintercept = c(0, -1), color = "#737373", linetype = "dashed", size = 0.23) +
  geom_boxplot(width = 0.49, alpha = 0.13, size = 0.25, outlier.shape = NA, na.rm = TRUE) +
  geom_point(position = position_jitter(width = 0.14, height = 0, seed = 5350),
             size = 0.7, alpha = 0.55, na.rm = TRUE) +
  geom_segment(data = brackets, aes(x = x, xend = xend, y = y, yend = yend),
               inherit.aes = FALSE, color = "#333333", size = 0.24) +
  geom_text(data = annotations, aes(x = (x_a + x_b) / 2, y = bracket_y + 0.05, label = label),
            inherit.aes = FALSE, color = "#333333", vjust = 0, size = 2.05) +
  facet_wrap(~ gene, ncol = 1, strip.position = "right") +
  scale_x_discrete(labels = short) +
  scale_y_continuous(breaks = c(-1, 0), expand = expansion(mult = c(0.04, 0.10))) +
  scale_color_manual(values = palette) + scale_fill_manual(values = palette) +
  labs(title = "C   Selected gene dependencies", x = NULL, y = "Chronos gene effect") +
  final_theme + theme(panel.grid.major.x = element_blank(), legend.position = "none",
                      panel.spacing.y = grid::unit(3, "pt"), strip.text.y.right = element_text(angle = 0))

# D. Plot each focused pair, preserving pooled and adjusted coefficients.
pairs <- fread("tables/codependency/26Q3/figure_9_within_between_data.csv", na.strings = "NA")
pair_types <- c("SAGA–SAGA", "ATAC–ATAC", "SAGA–ATAC")
pair_colors <- setNames(c(complex_colors["SAGA"], complex_colors["ATAC"], "#606D7A"), pair_types)
pairs[, `:=`(pair_type = factor(pair_type, pair_types),
             estimate = factor(estimate, c("pooled_spearman", "adjusted_rank_correlation"),
                               labels = c("Pooled", "Malignancy-adjusted")))]
d <- ggplot(pairs, aes(pair_type, correlation, color = pair_type, fill = pair_type)) +
  geom_hline(yintercept = 0, linetype = "dashed", color = "#737373", size = 0.23) +
  geom_boxplot(width = 0.48, alpha = 0.16, size = 0.27, outlier.shape = NA, na.rm = TRUE) +
  geom_point(position = position_jitter(width = 0.14, height = 0, seed = 5350),
             size = 0.65, alpha = 0.55, na.rm = TRUE) +
  facet_wrap(~ estimate, nrow = 1) +
  scale_x_discrete(labels = function(x) sub("–", "–\n", x, fixed = TRUE), drop = FALSE) +
  scale_y_continuous(breaks = c(-0.2, 0, 0.3, 0.6)) +
  scale_color_manual(values = pair_colors) + scale_fill_manual(values = pair_colors) +
  labs(title = "D   Within- and between-complex co-dependency", x = NULL, y = "Correlation") +
  final_theme + theme(legend.position = "none", panel.grid.major.x = element_blank(),
                      panel.spacing.x = grid::unit(6, "pt"), axis.text.x = element_text(size = 6.1))

# E. Read the adjusted half of the existing shared-partner figure input.
sets <- fread("tables/codependency/26Q3/focused_gene_sets.csv")
partners <- fread("tables/codependency/26Q3/figure_8_shared_heatmaps_data.csv", na.strings = "NA")[
  estimate == "adjusted_rank_correlation"]
stopifnot(nrow(partners) == 56L)
partners[, `:=`(shared_gene = factor(shared_gene, sets[focused_group == "Shared", gene]),
                partner_gene = factor(partner_gene, rev(sets[focused_group != "Shared", gene])),
                partner_set = factor(partner_set, c("SAGA", "ATAC")))]
e <- ggplot(partners, aes(shared_gene, partner_gene, fill = correlation)) +
  geom_tile(color = "white", size = 0.23) +
  geom_text(aes(label = ifelse(is.na(correlation), "NA", sprintf("%.2f", correlation))), size = 2.05) +
  facet_grid(partner_set ~ ., scales = "free_y", space = "free_y", switch = "y") +
  scale_x_discrete(position = "top") + correlation_scale +
  labs(title = "E   Malignancy-adjusted shared-subunit co-dependency", x = NULL, y = NULL) +
  tile_theme + theme(plot.title.position = "plot")

# The 7-inch width fits US Letter with 0.75-inch report margins.
# Explicit panel positions keep the two heatmaps tall enough for gene labels.
viewport_grob <- function(grob, ...) grid::grobTree(grob, vp = grid::viewport(...))
footer <- grid::textGrob(
  "MM, multiple myeloma   |   * Other documented complex   |   + Alternative assignment   |   Gray = missing",
  x = grid::unit(5, "pt"), just = "left", gp = grid::gpar(fontsize = 6.6))
left <- grid::grobTree(
  viewport_grob(ggplotGrob(a), layout.pos.row = 1),
  viewport_grob(ggplotGrob(b), layout.pos.row = 2),
  vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 1,
                      layout = grid::grid.layout(2, 1, heights = grid::unit(c(1.5, 6.3), "null"))))
right <- grid::grobTree(
  viewport_grob(ggplotGrob(c_plot), layout.pos.row = 1),
  viewport_grob(ggplotGrob(d), layout.pos.row = 2),
  viewport_grob(ggplotGrob(e), layout.pos.row = 3),
  vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 3,
                      layout = grid::grid.layout(3, 1, heights = grid::unit(c(3.15, 1.65, 3.35), "null"))))
figure <- grid::grobTree(
  left, right, viewport_grob(footer, layout.pos.row = 2, layout.pos.col = 1:3),
  vp = grid::viewport(layout = grid::grid.layout(2, 3,
    heights = grid::unit.c(grid::unit(1, "null"), grid::unit(0.24, "in")),
    widths = grid::unit.c(grid::unit(3.2, "null"), grid::unit(0.09, "in"), grid::unit(3.71, "null")))))
save_figure(figure, "final_multipanel", 7, 8.45)
writeLines(capture.output(sessionInfo()), file.path(data_dir, "sessionInfo_final_figure.txt"))

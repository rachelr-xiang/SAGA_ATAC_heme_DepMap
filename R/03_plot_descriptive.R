# Purpose: Draw original Figures 1–3.
# Inputs: Stage 02 cohort, descriptive statistics and long scores, plus plot_style.R.
# Outputs: Figure PDFs and PNGs, cohort counts and dependency heatmap CSVs.
# Stage and assumptions: After 02. Count unique ModelIDs and display unscaled medians.
library(data.table)
library(ggplot2)
tables <- file.path("tables", "descriptive", "26Q3")
figures <- file.path("figures", "descriptive", "26Q3")
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
cohort <- fread(file.path(tables, "final_cohort_assignments.csv"))
summary <- fread(file.path(tables, "gene_descriptive_statistics.csv"), na.strings = "NA")
long <- fread(file.path("data", "processed", "26Q3", "chronos_saga_atac_long.csv"), na.strings = "NA")
counts <- cohort[, .(n_cell_lines = uniqueN(ModelID)), by = malignancy]
setorder(counts, -n_cell_lines, malignancy)
malignancies <- counts$malignancy
stopifnot(length(malignancies) == 5L, nrow(summary) == 37L * 5L)
fwrite(counts, file.path(tables, "cohort_counts.csv"))

source("R/plot_style.R")

# Figure 1 orders counts from largest at top and labels the unique ModelID totals.
count_plot <- ggplot(counts, aes(n_cell_lines, factor(malignancy, levels = rev(malignancies)),
                                 fill = malignancy)) +
  geom_col(width = 0.65, show.legend = FALSE) +
  geom_text(aes(label = n_cell_lines), hjust = -0.3, size = 3.7) +
  scale_fill_manual(values = palette) +
  scale_x_continuous(expand = expansion(mult = c(0, 0.14))) +
  labs(title = "CRISPR-screened cell lines by malignancy",
       subtitle = sprintf("DepMap Public 26Q3 | %d unique cell lines", sum(counts$n_cell_lines)),
       x = "Unique cell lines", y = NULL) +
  theme_publication + theme(panel.grid.major.y = element_blank())
save_figure(count_plot, "figure_1_cohort_counts", 7, 4)

# Figure 2 uses roster membership, not only conservative partner roles. Preserve
# the documented module on every row and use one zero-centered color scale.
summary[, membership := fcase(
  saga_membership == "—" & atac_membership == "Yes", "ATAC",
  !(saga_membership %in% c("—", "Interactor", "Reported associate")) & atac_membership == "—", "SAGA",
  saga_membership %in% c("Yes", "Alternative") & atac_membership %in% c("Yes", "Alternative"), "Shared",
  default = "Reported associates")]
summary[, membership := factor(membership, levels = c("Shared", "SAGA", "ATAC", "Reported associates"))]
setorder(summary, membership, functional_module, gene_order)
fwrite(summary, file.path(tables, "dependency_heatmap_data.csv"), na = "NA")
row_order <- unique(summary$gene)
summary[, malignancy := factor(malignancy, levels = malignancies)]
summary[, gene := factor(gene, levels = rev(row_order))]
axis_labels <- setNames(paste0(malignancies, "\n(n = ", counts$n_cell_lines, ")"), malignancies)
# Fixed reference colors around zero make modest negative and positive medians
# visible. Extend the endpoints to cover all observed values without clipping.
fill_limits <- c(min(-3, summary$median_chronos, na.rm = TRUE),
                 max(0.25, summary$median_chronos, na.rm = TRUE))
fill_anchors <- c(fill_limits[1], -1, -0.5, 0, fill_limits[2])
heatmap <- ggplot(summary, aes(malignancy, gene, fill = median_chronos)) +
  geom_tile(color = "white", size = 0.3) +
  facet_grid(membership ~ ., scales = "free_y", space = "free_y", switch = "y") +
  geom_text(data = summary[is.na(median_chronos)], label = "NA", size = 2.3) +
  scale_x_discrete(position = "top", labels = axis_labels) +
  scale_y_discrete(labels = setNames(paste0(row_order, "  |  ",
    summary[match(row_order, gene), functional_module]), row_order)) +
  scale_fill_gradientn(colours = c("#103B80", "#4D78B1", "#9CBCDB", "#FFFFFF", "#A54523"),
                       values = scales::rescale(fill_anchors, from = fill_limits), limits = fill_limits,
                       breaks = c(-3, -2, -1, -0.5, 0, 0.25), na.value = "#B9BDC3",
                       name = "Median\nChronos score", guide = guide_colorbar(barheight = grid::unit(5, "cm"))) +
  labs(title = "SAGA and ATAC dependency across malignancies",
       subtitle = "DepMap Public 26Q3 | Unscaled medians by gene and malignancy",
       caption = "Gray tiles marked NA indicate missing medians.",
       x = NULL, y = NULL) +
  theme_publication +
  theme(panel.grid = element_blank(), axis.text.y = element_text(size = 8, color = "#262626"),
        axis.text.x = element_text(size = 8, color = "#262626"),
        strip.placement = "outside", strip.text.y.left = element_text(angle = 90),
        panel.spacing.y = grid::unit(2.5, "mm"), legend.position = "right")
save_figure(heatmap, "figure_2_dependency_heatmap", 11, 12)

# Figure 3 shares the y-axis across genes. Boxplot outliers are omitted as
# separate glyphs because every observed cell line is already plotted.
selected_genes <- c("TADA2B", "TADA2A", "TAF5L", "TAF6L", "SGF29", "KAT2A", "KAT2B")
points <- long[gene %in% selected_genes & !is.na(chronos)]
points[, gene := factor(gene, levels = selected_genes)]
points[, malignancy := factor(malignancy, levels = malignancies)]
distribution <- ggplot(points, aes(malignancy, chronos, color = malignancy, fill = malignancy)) +
  geom_hline(yintercept = c(-1, 0), linetype = "dashed", color = "#737373", size = 0.35) +
  geom_boxplot(width = 0.49, alpha = 0.15, outlier.shape = NA, show.legend = FALSE) +
  geom_point(position = position_jitter(width = 0.15, height = 0, seed = 5350),
             size = 1.2, alpha = 0.68) +
  facet_wrap(~ gene, ncol = 3, drop = FALSE) +
  scale_x_discrete(drop = FALSE, labels = c("Multiple myeloma" = "Myeloma")) +
  scale_color_manual(values = palette, breaks = malignancies, drop = FALSE) +
  scale_fill_manual(values = palette, guide = "none") +
  labs(title = "Dependency distributions for selected subunits",
       subtitle = "DepMap Public 26Q3 | Dashed lines mark the approximate reference scores at 0 and -1",
       x = NULL, y = "Chronos gene effect", color = NULL) +
  theme_publication +
  theme(panel.grid.major.x = element_blank(), axis.text.x = element_text(angle = 35, hjust = 1),
        legend.position = "bottom")
save_figure(distribution, "figure_3_gene_distributions", 10, 8)
writeLines(capture.output(sessionInfo()), file.path(tables, "sessionInfo_figures.txt"))

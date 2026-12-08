# Purpose: Draw Figure 3b with independently labeled panels.
# Inputs: Stage 05 nine-gene plot input and plot_style.R.
# Outputs: Figure 3b PDF and PNG.
# Stage and assumptions: Called by 05 or run alone after its input exists. All nine panels share y limits and ticks.
library(ggplot2)
source("R/plot_style.R")
figures <- "figures/statistical/26Q3"
dir.create(figures, recursive = TRUE, showWarnings = FALSE)
points <- read.csv("tables/statistical/26Q3/figure_3b_nine_gene_distributions_data.csv")
genes <- c("TADA2B", "TADA2A", "SGF29", "TAF5L", "TAF6L", "TADA1", "KAT2A", "KAT2B", "USP22")
groups <- c("AML", "DLBCL", "Multiple myeloma", "B-ALL", "CML")
axis_labels <- setNames(c("AML", "DLBCL", "MM", "B-ALL", "CML"), groups)
stopifnot(setequal(points$gene, genes), setequal(points$malignancy, groups))

# Share coordinate limits and half-unit ticks across all nine independent axes.
y_limits <- range(c(-1, 0, points$chronos), na.rm = TRUE)
y_breaks <- seq(ceiling(y_limits[1L] * 2) / 2, floor(y_limits[2L] * 2) / 2, by = 0.5)
panel_grobs <- lapply(seq_along(genes), function(i) {
  gene_data <- points[points$gene == genes[i], ]
  p <- ggplot(gene_data, aes(malignancy, chronos, color = malignancy, fill = malignancy)) +
    geom_hline(yintercept = c(-1, 0), linetype = "dashed", color = "#737373", size = 0.35) +
    geom_boxplot(width = 0.49, alpha = 0.15, outlier.shape = NA, na.rm = TRUE) +
    geom_point(position = position_jitter(width = 0.15, height = 0, seed = 5350),
               size = 1.2, alpha = 0.55, na.rm = TRUE) +
    scale_x_discrete(limits = groups, labels = axis_labels, drop = FALSE) +
    scale_y_continuous(breaks = y_breaks, expand = expansion(mult = 0.06)) +
    coord_cartesian(ylim = y_limits) +
    scale_color_manual(values = palette) +
    scale_fill_manual(values = palette) +
    labs(title = genes[i], x = NULL, y = NULL) +
    theme_publication +
    theme(panel.grid.major.x = element_blank(), legend.position = "none",
          plot.title = element_text(size = 11, hjust = 0.5, margin = margin(b = 5)),
          axis.text.x = element_text(size = 9, color = "#262626", margin = margin(t = 4)),
          axis.text.y = element_text(size = 9),
          plot.margin = margin(8, 12, 12, 8))
  grid::grobTree(ggplotGrob(p), vp = grid::viewport(layout.pos.row = (i - 1L) %/% 3L + 2L,
                                                  layout.pos.col = (i - 1L) %% 3L + 2L))
})

# Allocate a shared header and y title outside the panel grid.
layout <- grid::grid.layout(4, 4,
  heights = grid::unit.c(grid::unit(0.82, "in"), grid::unit(rep(1, 3), "null")),
  widths = grid::unit.c(grid::unit(0.43, "in"), grid::unit(rep(1, 3), "null")))
header <- grid::grobTree(
  grid::textGrob("Selected SAGA and ATAC subunit dependencies",
                 x = grid::unit(8, "pt"), y = 0.62, just = "left",
                 gp = grid::gpar(fontface = "bold", fontsize = 16)),
  grid::textGrob("DepMap Public 26Q3  |  Dashed lines mark reference scores at 0 and -1",
                 x = grid::unit(8, "pt"), y = 0.24, just = "left",
                 gp = grid::gpar(fontsize = 10)),
  vp = grid::viewport(layout.pos.row = 1, layout.pos.col = 2:4))
y_title <- grid::textGrob("Chronos gene effect", rot = 90,
  gp = grid::gpar(fontface = "bold", fontsize = 11),
  vp = grid::viewport(layout.pos.row = 2:4, layout.pos.col = 1))
figure <- grid::gTree(children = do.call(grid::gList, c(list(header, y_title), panel_grobs)),
                     vp = grid::viewport(layout = layout))
save_figure(figure, "figure_3b_nine_gene_distributions", 11, 8.4)

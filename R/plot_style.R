# Purpose: Share disease colors, theme, and plot export.
# Inputs: Plot or grid grob, dimensions, name, and caller-defined figures directory.
# Outputs: Vector PDF and 300 dpi PNG.
# Stage and assumptions: Sourced by plotting stages. Requires ggplot2 and a working graphics device.
palette <- c(AML = "#276392", DLBCL = "#A34549", "Multiple myeloma" = "#247665",
             "B-ALL" = "#735494", CML = "#9B601B")
theme_publication <- theme_minimal(base_size = 11) +
  theme(panel.grid.minor = element_blank(), plot.title = element_text(face = "bold", size = 15),
        plot.subtitle = element_text(margin = margin(b = 9)),
        axis.title = element_text(face = "bold"), strip.text = element_text(face = "bold"),
        plot.margin = margin(12, 16, 12, 12))
save_figure <- function(plot, name, width, height) {
  ggsave(file.path(figures, paste0(name, ".pdf")), plot, width = width, height = height, bg = "white")
  png_path <- file.path(figures, paste0(name, ".png"))
  platform <- Sys.info()[["sysname"]]
  if (identical(platform, "Linux")) {
    # Set physical units and resolution at the device boundary so output does
    # not depend on how different ggplot2 versions wrap a custom PNG device.
    png_cairo <- function(filename, width, height, bg) {
      grDevices::png(filename, width = width, height = height, units = "in",
                     res = 300, bg = bg, type = "cairo")
    }
    ggsave(png_path, plot, device = png_cairo,
           width = width, height = height, dpi = 300, bg = "white")
  } else {
    ggsave(png_path, plot, width = width, height = height, dpi = 300, bg = "white")
  }
  # The macOS Quartz device sets the pixel dimensions but omits PNG density.
  # Write density metadata with built-in sips without resizing the image.
  if (identical(platform, "Darwin")) {
    status <- system2("sips", c("-s", "dpiWidth", "300", "-s", "dpiHeight", "300",
                               shQuote(png_path)), stdout = FALSE)
    if (status != 0L) stop("Could not set PNG density metadata for ", png_path)
  }
}


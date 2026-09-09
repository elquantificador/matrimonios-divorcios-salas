# ============================================================
# Shared plot style
# Author: OpenAI Codex
# Purpose: Keep charts visually aligned with the ENIGHUR drafts
# Inputs:  ggplot and survminer objects
# Outputs: Shared palette, theme, and formatting helpers
# ============================================================

# 0. Setup ----
# set.seed(42)
library(ggplot2)
library(scales)

quanti_cols <- c(
  ink = "#333333",
  blue = "#2D6A9F",
  blue_dark = "#1A3A5C",
  blue_mid = "#5B8FB4",
  blue_light = "#A7BED3",
  blue_pale = "#D9E6F2",
  orange = "#D4691E",
  orange_dark = "#A8400A",
  axis = "#999999",
  muted = "#4D4D4D"
)

quanti_palette_binary <- c(quanti_cols[["blue"]], quanti_cols[["orange"]])

# Ordered child-count groups use a blue tonal scale, matching the ENIGHUR
# charts while keeping every endpoint label readable on a white background.
quanti_palette_children <- c(
  quanti_cols[["blue_dark"]],
  quanti_cols[["blue"]],
  "#3F7EA0",
  "#557F96",
  "#6D8EA2"
)

quanti_figure_width <- 8
quanti_figure_height <- 6

quanti_theme <- function(base_size = 12) {
  theme_classic(base_size = base_size, base_family = "sans") +
    theme(
      axis.text = element_text(colour = "grey20", size = 12),
      axis.title.x = element_text(
        size = 12,
        margin = margin(t = 8),
        hjust = 0.5
      ),
      axis.title.y = element_text(
        size = 12,
        margin = margin(r = 8),
        hjust = 0.5
      ),
      axis.line = element_line(colour = "grey60"),
      legend.position = "none",
      panel.grid = element_blank(),
      plot.margin = margin(8, 16, 8, 12),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      plot.background = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA)
    )
}

quanti_risk_table_theme <- theme_classic(
  base_size = 10.5,
  base_family = "sans"
) +
  theme(
    plot.title = element_blank(),
    axis.title = element_blank(),
    axis.text.x = element_text(colour = quanti_cols[["ink"]]),
    axis.text.y = element_text(colour = quanti_cols[["ink"]]),
    panel.grid = element_blank(),
    strip.background = element_blank(),
    strip.text = element_blank(),
    plot.background = element_rect(fill = "white", colour = NA),
    panel.background = element_rect(fill = "white", colour = NA)
  )

invisible(sessionInfo())

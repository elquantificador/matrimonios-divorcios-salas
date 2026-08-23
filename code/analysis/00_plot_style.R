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
  ink = "#16354f",
  blue = "#2f6f9f",
  blue_mid = "#5d8fb6",
  blue_light = "#9dbdd5",
  blue_pale = "#e8f0f6",
  grid = "#dbe5ec",
  muted = "#637684"
)

quanti_palette_binary <- c(quanti_cols[["ink"]], quanti_cols[["blue_light"]])
quanti_palette_multi <- c(
  quanti_cols[["ink"]],
  quanti_cols[["blue"]],
  quanti_cols[["blue_mid"]],
  quanti_cols[["blue_light"]],
  "#bfd4e3"
)

quanti_theme <- function(base_size = 12) {
  theme_minimal(base_size = base_size, base_family = "sans") +
    theme(
      plot.title.position = "plot",
      plot.caption.position = "plot",
      plot.title = element_text(face = "bold", colour = quanti_cols[["ink"]], size = rel(1.2), margin = margin(b = 6)),
      plot.subtitle = element_text(colour = quanti_cols[["muted"]], size = rel(0.96), margin = margin(b = 10)),
      plot.caption = element_text(colour = quanti_cols[["muted"]], size = rel(0.82), hjust = 0, margin = margin(t = 10)),
      axis.title = element_text(face = "bold", colour = quanti_cols[["ink"]]),
      axis.text = element_text(colour = quanti_cols[["ink"]]),
      panel.grid.minor = element_blank(),
      panel.grid.major.x = element_blank(),
      panel.grid.major.y = element_line(colour = quanti_cols[["grid"]], linewidth = 0.4),
      axis.ticks = element_line(colour = quanti_cols[["grid"]], linewidth = 0.3),
      legend.position = "bottom",
      legend.title = element_blank(),
      legend.text = element_text(colour = quanti_cols[["ink"]]),
      legend.key.width = unit(1.3, "lines"),
      strip.text = element_text(face = "bold", colour = quanti_cols[["ink"]]),
      plot.background = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA)
    )
}

quanti_risk_table_theme <- theme_minimal(
  base_size = 10.5,
  base_family = "sans"
) +
  theme(
    plot.title = element_blank(),
    axis.title = element_blank(),
    axis.text.x = element_text(colour = quanti_cols[["ink"]]),
    axis.text.y = element_text(colour = quanti_cols[["ink"]]),
    panel.grid.minor = element_blank(),
    panel.grid.major.x = element_blank(),
    panel.grid.major.y = element_line(
      colour = quanti_cols[["grid"]],
      linewidth = 0.35
    ),
    strip.background = element_blank(),
    strip.text = element_blank(),
    plot.background = element_rect(fill = "white", colour = NA),
    panel.background = element_rect(fill = "white", colour = NA)
  )

invisible(sessionInfo())

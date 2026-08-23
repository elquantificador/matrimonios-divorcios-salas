# ============================================================
# Descriptive outputs
# Author: El Quantificador
# Purpose: Export descriptive tables and charts for the rebuilt
#          2020 marriage cohort
# Inputs:  Final cohort file and linkage audit table
# Outputs: Descriptive charts and summary tables
# ============================================================

# 0. Setup ----
# set.seed(42)
library(dplyr)
library(ggplot2)
library(ggpointdensity)
library(readr)
library(scales)
source(
  here::here("code", "analysis", "00_plot_style.R"),
  encoding = "UTF-8"
)

path_final <- here::here("data", "final")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")

cohort <- readRDS(file.path(path_final, "cohort_2020_final.rds"))
linkage_audit <- read_csv(
  file.path(path_tables, "tab_linkage_audit.csv"),
  show_col_types = FALSE
)

analysis_cohort <- cohort |>
  filter(
    primary_link_eligible,
    !is.na(age_1),
    !is.na(age_2)
  )

# 1. Clean and transform ----
children_summary <- cohort |>
  filter(primary_link_eligible) |>
  count(children_group, event_registered_divorce, name = "n") |>
  mutate(
    children_group = if_else(
      is.na(children_group),
      "Sin categoría",
      children_group
    )
  )

linkage_audit <- linkage_audit |>
  mutate(
    source_year = factor(source_year),
    linked_label = label_number(big.mark = ".", decimal.mark = ",")(
      linked_within_five_years
    )
  )

# 2. Build figures ----
fig_age_density <- ggplot(analysis_cohort, aes(x = age_1, y = age_2)) +
  geom_pointdensity(size = 0.65) +
  scale_color_gradient(
    low = quanti_cols[["blue_pale"]],
    high = quanti_cols[["ink"]],
    breaks = pretty_breaks(4),
    labels = label_number(big.mark = ".", decimal.mark = ",")
  ) +
  scale_x_continuous(breaks = pretty_breaks(8)) +
  scale_y_continuous(breaks = pretty_breaks(8)) +
  labs(
    title = "Edades de las parejas en la cohorte de 2020",
    subtitle = "Cada punto es un matrimonio; el color muestra su concentración",
    x = "Edad del contrayente 1",
    y = "Edad del contrayente 2",
    color = "Matrimonios cercanos",
    caption = "Fuente: REMD 2020, INEC. Elaboración propia."
  ) +
  quanti_theme(base_size = 12) +
  theme(legend.position = "right")

fig_linked_divorces <- ggplot(
  linkage_audit,
  aes(x = source_year, y = linked_within_five_years)
) +
  geom_col(width = 0.68, fill = quanti_cols[["ink"]]) +
  geom_text(
    aes(label = linked_label),
    vjust = -0.45,
    size = 3.6,
    colour = quanti_cols[["ink"]]
  ) +
  scale_y_continuous(
    labels = label_number(big.mark = ".", decimal.mark = ","),
    breaks = pretty_breaks(5),
    expand = expansion(mult = c(0, 0.12))
  ) +
  labs(
    title = "Divorcios enlazados por año de registro",
    subtitle = paste(
      "Cada matrimonio se observa durante cinco años",
      "desde su inscripción en 2020"
    ),
    x = "Año de registro del divorcio",
    y = "Divorcios enlazados",
    caption = paste(
      "Fuente: REMD 2020-2025, INEC. Elaboración propia.",
      "Solo incluye enlaces únicos con fecha exacta de matrimonio."
    )
  ) +
  quanti_theme(base_size = 12)

# 3. Export ----
ggsave(
  filename = file.path(path_graphs, "fig_age_hex_2020_cohort.png"),
  plot = fig_age_density,
  width = 8.8,
  height = 6.6,
  dpi = 320,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_linked_divorces_by_year.png"),
  plot = fig_linked_divorces,
  width = 8.8,
  height = 5.8,
  dpi = 320,
  bg = "white"
)

write_csv(
  children_summary,
  file.path(path_tables, "tab_children_event_summary.csv")
)
invisible(sessionInfo())

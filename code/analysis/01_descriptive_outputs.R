# ============================================================
# Descriptive outputs
# Author: El Quantificador
# Purpose: Export descriptive tables and charts for the 2015-2025
#          REMD records and the rebuilt 2020 marriage cohort
# Inputs:  Raw REMD files and final cohort file
# Outputs: Descriptive charts and summary tables
# ============================================================

# 0. Setup ----
age_plot_min <- 18
age_plot_max <- 80
age_plot_seed <- 2020
age_trend_color <- "#c65437"
age_trend_width <- 0.9
set.seed(age_plot_seed)
library(dplyr)
library(ggplot2)
library(ggpointdensity)
library(haven)
library(purrr)
library(readr)
library(scales)
library(tibble)
source(
  here::here("code", "analysis", "00_plot_style.R"),
  encoding = "UTF-8"
)

path_final <- here::here("data", "final")
path_raw <- here::here("data", "raw")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")

cohort <- readRDS(file.path(path_final, "cohort_2020_final.rds"))

analysis_cohort <- cohort |>
  filter(
    primary_link_eligible,
    !is.na(age_1),
    !is.na(age_2)
  )

age_plot <- analysis_cohort |>
  filter(
    age_1 >= age_plot_min,
    age_1 <= age_plot_max,
    age_2 >= age_plot_min,
    age_2 <= age_plot_max
  )

# 1. Clean and transform ----
record_files <- bind_rows(
  tibble(
    year = 2015:2025,
    record_type = "Matrimonios",
    file = file.path(
      path_raw,
      paste0("remd_matrimonios_", year, ".sav")
    )
  ),
  tibble(
    year = 2015:2025,
    record_type = "Divorcios",
    file = file.path(
      path_raw,
      paste0("remd_divorcios_", year, ".sav")
    )
  )
)

missing_record_files <- record_files |>
  filter(!file.exists(file))

if (nrow(missing_record_files) > 0) {
  stop(
    "At least one 2015-2025 REMD file is missing. Run the download script first.",
    call. = FALSE
  )
}

annual_records <- record_files |>
  mutate(
    records = map_int(
      file,
      \(path) nrow(read_sav(path, col_select = 1))
    ),
    record_type = factor(
      record_type,
      levels = c("Matrimonios", "Divorcios")
    )
  ) |>
  select(year, record_type, records)

annual_labels <- annual_records |>
  filter(year == max(year)) |>
  mutate(
    label = paste0(
      record_type,
      ": ",
      label_number(big.mark = ".", decimal.mark = ",")(records)
    )
  )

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

# 2. Build figures ----
fig_annual_records <- ggplot(
  annual_records,
  aes(x = year, y = records, colour = record_type, group = record_type)
) +
  geom_line(linewidth = 0.8) +
  geom_point(size = 2.2) +
  geom_text(
    data = annual_labels,
    aes(label = label),
    hjust = -0.08,
    size = 3.8,
    show.legend = FALSE
  ) +
  scale_colour_manual(
    values = c(
      "Matrimonios" = quanti_cols[["blue"]],
      "Divorcios" = quanti_cols[["orange"]]
    )
  ) +
  scale_x_continuous(
    breaks = 2015:2025,
    limits = c(2015, 2027),
    expand = expansion(mult = c(0, 0))
  ) +
  scale_y_continuous(
    labels = label_number(big.mark = ".", decimal.mark = ","),
    breaks = pretty_breaks(6),
    limits = c(0, NA),
    expand = expansion(mult = c(0, 0.08))
  ) +
  coord_cartesian(clip = "off") +
  labs(
    x = "Año de registro",
    y = "Registros"
  ) +
  quanti_theme(base_size = 12) +
  theme(plot.margin = margin(8, 90, 8, 12))

fig_age_density <- ggplot(age_plot, aes(x = age_1, y = age_2)) +
  geom_pointdensity(
    size = 0.5,
    adjust = 0.7,
    position = position_jitter(
      width = 0.42,
      height = 0.42,
      seed = age_plot_seed
    )
  ) +
  geom_smooth(
    method = "lm",
    formula = y ~ x,
    se = FALSE,
    linewidth = age_trend_width,
    colour = age_trend_color
  ) +
  scale_color_gradientn(
    colours = c(
      quanti_cols[["blue_pale"]],
      quanti_cols[["blue_light"]],
      quanti_cols[["blue"]],
      quanti_cols[["ink"]]
    ),
    trans = "sqrt",
    guide = "none"
  ) +
  scale_x_continuous(breaks = seq(20, age_plot_max, by = 10)) +
  scale_y_continuous(breaks = seq(20, age_plot_max, by = 10)) +
  coord_fixed(
    xlim = c(age_plot_min, age_plot_max),
    ylim = c(age_plot_min, age_plot_max),
    ratio = 1,
    expand = FALSE
  ) +
  labs(
    x = "Edad del contrayente 1",
    y = "Edad del contrayente 2"
  ) +
  quanti_theme(base_size = 12)

# 3. Export ----
ggsave(
  filename = file.path(path_graphs, "fig_records_2015_2025.png"),
  plot = fig_annual_records,
  width = quanti_figure_width,
  height = quanti_figure_height,
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_records_2015_2025.svg"),
  plot = fig_annual_records,
  width = quanti_figure_width,
  height = quanti_figure_height,
  device = grDevices::svg,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_age_hex_2020_cohort.png"),
  plot = fig_age_density,
  width = 8,
  height = 7.2,
  dpi = 320,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_age_hex_2020_cohort.svg"),
  plot = fig_age_density,
  width = 8,
  height = 7.2,
  device = grDevices::svg,
  bg = "white"
)

write_csv(
  annual_records,
  file.path(path_tables, "tab_annual_records_2015_2025.csv")
)

write_csv(
  children_summary,
  file.path(path_tables, "tab_children_event_summary.csv")
)
invisible(sessionInfo())

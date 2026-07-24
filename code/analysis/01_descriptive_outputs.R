# ============================================================
# Descriptive outputs
# Author: OpenAI Codex
# Purpose: Export descriptive tables and charts for the rebuilt
#          2014 marriage cohort
# Inputs:  Final cohort file and linkage audit table
# Outputs: Descriptive charts and summary tables
# ============================================================

# 0. Setup ----
library(dplyr)
library(ggplot2)
library(readr)
library(scales)
source(here::here("code", "analysis", "00_plot_style.R"))

path_final <- here::here("data", "final")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")

cohort <- readRDS(file.path(path_final, "cohort_2014_final.rds"))
linkage_audit <- readr::read_csv(file.path(path_tables, "tab_linkage_audit.csv"), show_col_types = FALSE)

analysis_cohort <- cohort %>%
  filter(analysis_eligible) %>%
  filter(!is.na(edad_hom), !is.na(edad_muj)) %>%
  filter(edad_hom > 0, edad_muj > 0, edad_hom < 100, edad_muj < 100)

# 1. Load Data ----

# 2. Clean / Transform ----
children_summary <- cohort %>%
  filter(analysis_eligible) %>%
  count(children_group, event_registered_divorce, name = "n") %>%
  mutate(children_group = if_else(is.na(children_group), "Sin categoría", children_group))

linkage_audit <- linkage_audit %>%
  mutate(
    divorce_year = factor(divorce_year),
    matched_label = percent(matched_share, accuracy = 0.1)
  )

# 3. Analysis ----
fig_age_hex <- ggplot(analysis_cohort, aes(x = edad_hom, y = edad_muj)) +
  geom_hex(bins = 34, colour = "white", linewidth = 0.15) +
  scale_fill_gradient(low = quanti_cols[["blue_pale"]], high = quanti_cols[["ink"]]) +
  scale_x_continuous(breaks = pretty_breaks(8)) +
  scale_y_continuous(breaks = pretty_breaks(8)) +
  labs(
    title = "Edades de las parejas en la cohorte de 2014",
    subtitle = "Cada hexágono agrupa parejas con edades parecidas",
    x = "Edad del esposo",
    y = "Edad de la esposa",
    fill = "Parejas",
    caption = "Fuente: REMD 2014, INEC. Elaboración propia."
  ) +
  quanti_theme(base_size = 12)

fig_linkage <- ggplot(linkage_audit, aes(x = divorce_year, y = matched_share)) +
  geom_col(width = 0.68, fill = quanti_cols[["ink"]]) +
  geom_text(aes(label = matched_label), vjust = -0.45, size = 3.6, colour = quanti_cols[["ink"]]) +
  scale_y_continuous(labels = percent_format(accuracy = 1), limits = c(0, 0.9), breaks = seq(0, 0.8, 0.2)) +
  labs(
    title = "Emparejamiento de divorcios por año de registro del divorcio",
    subtitle = "La tasa se calcula sobre divorcios con llave utilizable y matrimonio declarado en 2014",
    x = "Año de divorcio",
    y = "Proporción emparejada",
    caption = "Fuente: REMD 2014-2019, INEC. Elaboración propia."
  ) +
  quanti_theme(base_size = 12)

# 4. Export ----
ggsave(
  filename = file.path(path_graphs, "fig_age_hex_2014_cohort.png"),
  plot = fig_age_hex,
  width = 8.8,
  height = 6.6,
  dpi = 320,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_linkage_rate_by_divorce_year.png"),
  plot = fig_linkage,
  width = 8.8,
  height = 5.8,
  dpi = 320,
  bg = "white"
)

write_csv(children_summary, file.path(path_tables, "tab_children_event_summary.csv"))


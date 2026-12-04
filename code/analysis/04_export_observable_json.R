# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Escribir un JSON por gráfico del artículo para la versión
#   interactiva (Observable Plot) en elquantificador.org. Los registros
#   anuales, las cohortes y las curvas de Kaplan-Meier (gráficos 2, 4 y
#   5) salen de las tablas de outputs/tables.
# Inputs:  outputs/tables/tab_annual_records_2015_2025.csv,
#   outputs/tables/tab_cohort_five_year_divorce.csv,
#   outputs/tables/tab_km_curves.csv
# Outputs: outputs/observable/grafico1.json a grafico5.json
# ============================================================

# 0. Setup ----

library(dplyr)
library(jsonlite)
library(purrr)
library(readr)

source("code/functions/plot_style.R", encoding = "UTF-8")

tables_dir <- "outputs/tables"
output_dir <- "outputs/observable"
script_path <- "code/analysis/04_export_observable_json.R"
chart_prefix <- "matrimonios-2026"

dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

# Coma decimal en los porcentajes, como en las etiquetas de los PNG.

pct_label <- function(x) {
  paste0(formatC(100 * x, format = "f", digits = 1, decimal.mark = ","), "%")
}

# 1. Read inputs ----

annual_records <- read_csv(
  file.path(tables_dir, "tab_annual_records_2015_2025.csv"),
  show_col_types = FALSE
)

cohort_rates <- read_csv(
  file.path(tables_dir, "tab_cohort_five_year_divorce.csv"),
  show_col_types = FALSE
)

km_curves <- read_csv(
  file.path(tables_dir, "tab_km_curves.csv"),
  show_col_types = FALSE
)

# 2. Gráfico 1: registros anuales ----

grafico1_json <- list(
  id = paste0(chart_prefix, "-grafico1"),
  kind = "line",
  config = list(
    x = "anio",
    y = "registros",
    series = "tipo",
    x_format = "year",
    x_ticks = seq(2015, 2025, by = 2),
    x_ticks_compact = c(2015, 2020, 2025),
    x_label = "Año de registro",
    y_label = "Registros",
    show_points = TRUE,
    palette = list(
      Matrimonios = quanti_cols[["blue"]],
      Divorcios = quanti_cols[["orange"]]
    )
  ),
  source_script = script_path,
  data = annual_records |>
    transmute(anio = year, tipo = record_type, registros = records)
)

# 3. Gráfico 3: divorcio a cinco años por cohorte ----

# El año va como texto para que cada cohorte sea una barra; 2020 lleva
# el naranja que la destaca en el gráfico de R.

cohort_data <- cohort_rates |>
  transmute(
    cohorte = as.character(cohort_year),
    porcentaje = round(100 * registered_divorce_share_5y, 2),
    etiqueta = pct_label(registered_divorce_share_5y),
    matrimonios = eligible_marriages,
    divorcios = registered_divorces_5y
  )

grafico3_json <- list(
  id = paste0(chart_prefix, "-grafico3"),
  kind = "bar",
  config = list(
    x = "cohorte",
    y = "porcentaje",
    label = "etiqueta",
    y_format = "percent_points",
    x_label = "Año de inscripción del matrimonio",
    y_label = "Con divorcio registrado en cinco años",
    palette = set_names(
      if_else(
        cohort_data$cohorte == "2020",
        quanti_cols[["orange"]],
        quanti_cols[["blue"]]
      ),
      cohort_data$cohorte
    ) |>
      as.list(),
    tip_fields = list(
      list(field = "cohorte", label = "Cohorte"),
      list(field = "etiqueta", label = "Con divorcio registrado"),
      list(field = "divorcios", label = "Divorcios registrados"),
      list(field = "matrimonios", label = "Matrimonios elegibles")
    )
  ),
  source_script = script_path,
  data = cohort_data
)

# 4. Gráficos 2, 4 y 5: curvas de Kaplan-Meier ----

# Un punto por mes de seguimiento, en puntos porcentuales. Los grupos
# llevan los nombres cortos de las etiquetas de los gráficos de R, y el
# tooltip dice el tiempo en años y meses.

km_points <- km_curves |>
  mutate(
    meses = round(time * 12),
    momento = case_when(
      meses == 0 ~ "Inscripción",
      meses %% 12 == 0 ~ paste(meses %/% 12, if_else(meses == 12, "año", "años")),
      meses < 12 ~ paste(meses, if_else(meses == 1, "mes", "meses")),
      TRUE ~ paste0(
        meses %/% 12, if_else(meses %/% 12 == 1, " año y ", " años y "),
        meses %% 12, if_else(meses %% 12 == 1, " mes", " meses")
      )
    ),
    grupo = case_when(
      group == "4 o más hijos" ~ "4+ hijos",
      group == "Ambas personas solteras" ~ "Ambas solteras",
      group == "Al menos una persona divorciada" ~ "Divorcio previo",
      TRUE ~ group
    ),
    anios = round(time, 4),
    porcentaje = round(100 * estimate, 3),
    bajo = round(100 * conf_low, 3),
    alto = round(100 * conf_high, 3)
  )

# Configuración común a las tres curvas: eje de cero a cinco años y
# porcentajes con coma decimal. Los puntos mensuales se unen con rectas,
# que a esta escala se ven como los escalones diarios del gráfico de R.

km_config <- list(
  x = "anios",
  y = "porcentaje",
  series = "grupo",
  x_tip = "momento",
  x_ticks = 0:5,
  x_tick_rotate = 0,
  x_label = "Años desde la inscripción",
  y_label = "Matrimonios con un divorcio registrado",
  y_format = "percent_points",
  value_format = "percent_points"
)

grafico2_json <- list(
  id = paste0(chart_prefix, "-grafico2"),
  kind = "line",
  config = c(
    km_config,
    list(
      y_domain = c(0, 6),
      y_ticks = 0:6,
      band_low = "bajo",
      band_high = "alto",
      palette = list(`Todos los matrimonios` = quanti_cols[["blue"]])
    )
  ),
  source_script = script_path,
  data = km_points |>
    filter(chart == "overall") |>
    select(anios, momento, grupo, porcentaje, bajo, alto)
)

grafico4_json <- list(
  id = paste0(chart_prefix, "-grafico4"),
  kind = "line",
  config = c(
    km_config,
    list(
      y_domain = c(0, 6.5),
      y_ticks = 0:6,
      palette = set_names(
        as.list(quanti_palette_children),
        c("0 hijos", "1 hijo", "2 hijos", "3 hijos", "4+ hijos")
      )
    )
  ),
  source_script = script_path,
  data = km_points |>
    filter(chart == "children") |>
    select(anios, momento, grupo, porcentaje)
)

grafico5_json <- list(
  id = paste0(chart_prefix, "-grafico5"),
  kind = "line",
  config = c(
    km_config,
    list(
      y_domain = c(0, 8),
      y_ticks = seq(0, 8, by = 2),
      palette = list(
        `Ambas solteras` = quanti_palette_binary[[1]],
        `Divorcio previo` = quanti_palette_binary[[2]]
      )
    )
  ),
  source_script = script_path,
  data = km_points |>
    filter(chart == "prior_status") |>
    select(anios, momento, grupo, porcentaje)
)

# 5. Write outputs ----

charts <- list(
  grafico1 = grafico1_json,
  grafico2 = grafico2_json,
  grafico3 = grafico3_json,
  grafico4 = grafico4_json,
  grafico5 = grafico5_json
)

iwalk(
  charts,
  \(chart, name) write_json(
    chart,
    file.path(output_dir, paste0(name, ".json")),
    auto_unbox = TRUE,
    digits = NA,
    pretty = TRUE,
    dataframe = "rows"
  )
)

message("JSON de los gráficos interactivos escritos en ", output_dir)

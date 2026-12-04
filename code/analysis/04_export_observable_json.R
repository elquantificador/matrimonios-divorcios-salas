# ============================================================
# Exportar los datos de los gráficos interactivos
# Author: Daniel Sánchez Pazmiño
# Purpose: Escribir un JSON por gráfico del artículo para la versión
#   interactiva (Observable Plot) en elquantificador.org. Los registros
#   anuales y las cohortes salen de las tablas de outputs/tables. Las
#   curvas de Kaplan-Meier (gráficos 2, 4 y 5) siguen como imagen.
# Inputs:  outputs/tables/tab_annual_records_2015_2025.csv,
#   outputs/tables/tab_cohort_five_year_divorce.csv
# Outputs: outputs/observable/grafico1.json, outputs/observable/grafico3.json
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

# 4. Write outputs ----

charts <- list(
  grafico1 = grafico1_json,
  grafico3 = grafico3_json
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

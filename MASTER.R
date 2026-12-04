# ============================================================
# Reproducir el artículo sobre los matrimonios de la pandemia
# Author: Christian Salas Márquez y El Quantificador
# Purpose: Ejecutar en orden los scripts de descarga, limpieza y análisis
#   del REMD desde la raíz del repositorio. Ver el artículo es un paso
#   aparte, documentado en README.md.
# Inputs:  Los scripts de code/cleaning y code/analysis
# Outputs: data/raw, data/intermediate, data/final, outputs/graphs y
#   outputs/tables
# ============================================================

# 0. Setup ----

library(purrr)

# Los archivos SPSS del INEC traen etiquetas con tildes.

Sys.setlocale("LC_CTYPE", ".UTF-8")

pipeline_scripts <- c(
  "code/cleaning/00_download_remd.R",
  "code/cleaning/01_check_raw_files.R",
  "code/cleaning/02_build_cohort.R",
  "code/analysis/01_descriptive_outputs.R",
  "code/analysis/02_survival_outputs.R",
  "code/analysis/03_compare_cohorts.R",
  "code/analysis/04_export_observable_json.R"
)

# 1. Run the pipeline ----

# Cada script corre en su propio entorno para que los objetos no pasen de
# un paso a otro; un stop() en cualquier script detiene la corrida.

walk(
  pipeline_scripts,
  \(pipeline_script) {
    source(pipeline_script, local = new.env(), encoding = "UTF-8")
  }
)

# 2. Write run record ----

dir.create("outputs/tables", recursive = TRUE, showWarnings = FALSE)

writeLines(
  capture.output(sessionInfo()),
  "outputs/tables/session_info.txt"
)

message("Pipeline completo. Revisa outputs/.")

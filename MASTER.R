# ============================================================
# MASTER SCRIPT
# Author: OpenAI Codex
# Purpose: Rebuild the REMD marriage-divorce analysis workflow
# Inputs:  Raw REMD files downloaded into data/raw
# Outputs: Final cohort files, audit tables, and exported graphs
# ============================================================

# 0. Setup ----
# set.seed(42)
utf8_locale <- Sys.setlocale("LC_CTYPE", ".UTF-8")

if (is.na(utf8_locale) || !nzchar(utf8_locale)) {
  stop("R could not activate a UTF-8 locale.", call. = FALSE)
}

required_packages <- c(
  "here",
  "dplyr",
  "readr",
  "purrr",
  "stringr",
  "forcats",
  "haven",
  "lubridate",
  "ggplot2",
  "ggpointdensity",
  "survival",
  "survminer",
  "tibble"
)

missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]

if (length(missing_packages) > 0) {
  stop(
    sprintf(
      "Missing R packages: %s. Install them before running MASTER.R.",
      paste(missing_packages, collapse = ", ")
    ),
    call. = FALSE
  )
}

purrr::walk(required_packages, library, character.only = TRUE)

path_raw <- here::here("data", "raw")
path_intermediate <- here::here("data", "intermediate")
path_final <- here::here("data", "final")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")
path_docs <- here::here("documentation")

dir.create(path_raw, recursive = TRUE, showWarnings = FALSE)
dir.create(path_intermediate, recursive = TRUE, showWarnings = FALSE)
dir.create(path_final, recursive = TRUE, showWarnings = FALSE)
dir.create(path_graphs, recursive = TRUE, showWarnings = FALSE)
dir.create(path_tables, recursive = TRUE, showWarnings = FALSE)
dir.create(path_docs, recursive = TRUE, showWarnings = FALSE)

# 1. Acquire inputs ----
source(
  here::here("code", "cleaning", "01_download_raw_data.R"),
  encoding = "UTF-8"
)

# 2. Check inputs ----
source(
  here::here("code", "cleaning", "00_check.R"),
  encoding = "UTF-8"
)

# 3. Clean / Transform ----
source(
  here::here("code", "cleaning", "02_build_cohort.R"),
  encoding = "UTF-8"
)

# 4. Analysis ----
source(
  here::here("code", "analysis", "01_descriptive_outputs.R"),
  encoding = "UTF-8"
)
source(
  here::here("code", "analysis", "02_survival_outputs.R"),
  encoding = "UTF-8"
)
source(
  here::here("code", "analysis", "03_compare_cohorts.R"),
  encoding = "UTF-8"
)

# 5. Export ----
writeLines(
  capture.output(sessionInfo()),
  here::here("outputs", "tables", "session_info.txt")
)

message("Rebuild completed. Review outputs/tables and outputs/graphs.")
invisible(sessionInfo())

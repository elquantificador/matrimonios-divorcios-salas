# ============================================================
# MASTER SCRIPT
# Author: OpenAI Codex
# Purpose: Rebuild the REMD marriage-divorce analysis workflow
# Inputs:  Raw REMD files downloaded into data/raw
# Outputs: Final cohort files, audit tables, and exported graphs
# ============================================================

# 0. Setup ----
required_packages <- c(
  "here",
  "dplyr",
  "readr",
  "purrr",
  "stringr",
  "forcats",
  "haven",
  "ggplot2",
  "hexbin",
  "survival",
  "survminer",
  "broom",
  "tibble"
)

missing_packages <- required_packages[!vapply(required_packages, requireNamespace, logical(1), quietly = TRUE)]

if (length(missing_packages) > 0) {
  install.packages(missing_packages, repos = "https://cloud.r-project.org")
}

invisible(lapply(required_packages, library, character.only = TRUE))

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

# 1. Load Data ----
source(here::here("code", "cleaning", "01_download_raw_data.R"))

# 2. Clean / Transform ----
source(here::here("code", "cleaning", "02_build_cohort.R"))

# 3. Analysis ----
source(here::here("code", "analysis", "01_descriptive_outputs.R"))
source(here::here("code", "analysis", "02_survival_outputs.R"))

# 4. Export ----
message("Rebuild completed. Review outputs/tables and outputs/graphs.")

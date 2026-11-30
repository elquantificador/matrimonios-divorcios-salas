# ============================================================
# Validate the REMD analysis inputs
# Author: El Quantificador
# Purpose: Fail early when packages, folders, or source files are missing.
# Inputs:  Project folders and raw REMD files
# Outputs: Clear console diagnostics before the rebuild starts
# ============================================================

# 0. Setup ----
# set.seed(42)
required_years <- 2015:2025
required_files <- c(
  paste0("remd_matrimonios_", required_years, ".sav"),
  paste0("remd_divorcios_", required_years, ".sav")
)

path_raw <- here::here("data", "raw")
path_outputs <- here::here("outputs")

# 1. Validate inputs ----
if (!dir.exists(path_raw)) {
  stop("The data/raw directory is missing.", call. = FALSE)
}

missing_files <- required_files[!file.exists(file.path(path_raw, required_files))]

if (length(missing_files) > 0) {
  stop(
    sprintf("Missing required raw REMD files: %s", paste(missing_files, collapse = ", ")),
    call. = FALSE
  )
}

empty_files <- required_files[
  file.info(file.path(path_raw, required_files))$size <= 0
]

if (length(empty_files) > 0) {
  stop(
    sprintf("Empty raw REMD files: %s", paste(empty_files, collapse = ", ")),
    call. = FALSE
  )
}

if (!dir.exists(path_outputs)) {
  stop("The outputs directory is missing.", call. = FALSE)
}

# 2. Report ----
message("Input check passed: the 2015-2025 marriage and divorce files are available.")
invisible(sessionInfo())

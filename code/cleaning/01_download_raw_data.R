# ============================================================
# Download raw REMD files
# Author: OpenAI Codex
# Purpose: Download the source files needed for the rebuild
# Inputs:  Public GitHub raw URLs from the original project
# Outputs: Raw .sav files written into data/raw
# ============================================================

# 0. Setup ----
library(dplyr)
library(readr)
library(tibble)

path_raw <- here::here("data", "raw")
options(timeout = max(600, getOption("timeout")))

raw_files <- tribble(
  ~file_name, ~url,
  "remd_matrimonios_2014.sav", "https://raw.githubusercontent.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/main/Articulo3_LIDE/Databases_REMD/REMD_2014/Matrimonios_2014.sav",
  "remd_divorcios_2014.sav", "https://raw.githubusercontent.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/main/Articulo3_LIDE/Databases_REMD/REMD_2014/Divorcios_2014.sav",
  "remd_divorcios_2015.sav", "https://raw.githubusercontent.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/main/Articulo3_LIDE/Databases_REMD/REMD_2015/divorcios%202015.sav",
  "remd_divorcios_2016.sav", "https://raw.githubusercontent.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/main/Articulo3_LIDE/Databases_REMD/REMD_2016/EDV%202016.sav",
  "remd_divorcios_2017.sav", "https://raw.githubusercontent.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/main/Articulo3_LIDE/Databases_REMD/REMD_2017/EDV%202017.sav",
  "remd_divorcios_2018.sav", "https://raw.githubusercontent.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/main/Articulo3_LIDE/Databases_REMD/REMD_2018/EDV%202018.sav",
  "remd_divorcios_2019.sav", "https://raw.githubusercontent.com/christianjaviersalasmarquez/LIDE_ESPOL_Christian_Salas/main/Articulo3_LIDE/Databases_REMD/REMD_2019/EDV_2019.sav"
)

download_one <- function(file_name, url) {
  destination <- file.path(path_raw, file_name)
  temp_destination <- paste0(destination, ".part")

  if (!file.exists(destination) || file.info(destination)$size <= 0) {
    if (file.exists(temp_destination)) {
      unlink(temp_destination)
    }

    download.file(url = url, destfile = temp_destination, mode = "wb", method = "libcurl", quiet = FALSE)

    if (!file.exists(temp_destination) || file.info(temp_destination)$size <= 0) {
      stop(sprintf("Download failed for %s", file_name))
    }

    if (file.exists(destination)) {
      unlink(destination)
    }

    ok <- file.rename(temp_destination, destination)

    if (!ok) {
      stop(sprintf("Could not move downloaded file into place for %s", file_name))
    }
  }

  tibble(
    file_name = file_name,
    url = url,
    local_path = destination,
    exists = file.exists(destination),
    size_bytes = if (file.exists(destination)) file.info(destination)$size else NA_real_
  )
}

# 1. Load Data ----
inventory <- purrr::pmap_dfr(raw_files, download_one)

# 2. Clean / Transform ----
stopifnot(all(inventory$exists))

# 3. Analysis ----

# 4. Export ----
readr::write_csv(inventory, here::here("data", "intermediate", "raw_file_inventory.csv"))

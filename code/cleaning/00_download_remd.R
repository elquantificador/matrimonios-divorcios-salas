# ============================================================
# Download and prepare the official REMD source files
# Author: El Quantificador
# Purpose: Acquire the 2015-2025 marriage and divorce records from the
#          INEC statistics pages (ecuadorencifras.gob.ec)
# Inputs:  Official INEC SPSS archives, one or two per year
# Outputs: Canonically named raw .sav files and a source inventory
# ============================================================

# 0. Setup ----
# set.seed(42)
library(dplyr)
library(purrr)
library(readr)
library(tibble)

path_raw <- here::here("data", "raw")
path_archives <- file.path(path_raw, "source_archives")
path_intermediate <- here::here("data", "intermediate")

dir.create(path_raw, recursive = TRUE, showWarnings = FALSE)
dir.create(path_archives, recursive = TRUE, showWarnings = FALSE)
dir.create(path_intermediate, recursive = TRUE, showWarnings = FALSE)
options(timeout = max(600, getOption("timeout")))

# INEC publishes each year on its own page with a different archive
# layout. The ANDA catalogue serves the same files but answered 403 in
# 2026, so the script reads the public pages instead. Some archives hold
# the .sav inside a second zip; inner_archive_pattern names that zip.

inec_data <- "https://www.ecuadorencifras.gob.ec/documentos/datos/Poblacion_y_Demografia"
inec_web <- "https://www.ecuadorencifras.gob.ec/documentos/web-inec/Poblacion_y_Demografia/Matrimonios_Divorcios"

sources <- tribble(
  ~target_file, ~operation, ~year, ~archive_file, ~download_url, ~member_pattern, ~inner_archive_pattern,
  "remd_matrimonios_2015.sav", "Matrimonios", 2015L, "bdd_matrimonios_2015_spss.zip", paste0(inec_data, "/matrimonios/spss/bdd_matrimonios_2015_spss.zip"), "[.]sav$", NA_character_,
  "remd_divorcios_2015.sav", "Divorcios", 2015L, "bdd_divorcios_2015_spss.zip", paste0(inec_data, "/divorcios/spss/bdd_divorcios_2015_spss.zip"), "[.]sav$", NA_character_,
  "remd_matrimonios_2016.sav", "Matrimonios", 2016L, "bdd_matrimonios_2016_spss.zip", paste0(inec_data, "/matrimonios/spss/bdd_matrimonios_2016_spss.zip"), "[.]sav$", NA_character_,
  "remd_divorcios_2016.sav", "Divorcios", 2016L, "bdd_divorcios_2016_spss.zip", paste0(inec_data, "/divorcios/spss/bdd_divorcios_2016_spss.zip"), "[.]sav$", NA_character_,
  "remd_matrimonios_2017.sav", "Matrimonios", 2017L, "bdd_matrimonios_2017_spss.zip", paste0(inec_data, "/matrimonios/spss/bdd_matrimonios_2017_spss.zip"), "[.]sav$", "[.]zip$",
  "remd_divorcios_2017.sav", "Divorcios", 2017L, "bdd_divorcios_2017_spss.zip", paste0(inec_data, "/divorcios/spss/bdd_divorcios_2017_spss.zip"), "[.]sav$", "[.]zip$",
  "remd_matrimonios_2018.sav", "Matrimonios", 2018L, "bdd_matrimonios_divorcios_2018_spss.zip", paste0(inec_data, "/matrimonios/spss/bdd_matrimonios_divorcios_2018_spss.zip"), "EMA 2018[.]sav$", NA_character_,
  "remd_divorcios_2018.sav", "Divorcios", 2018L, "bdd_matrimonios_divorcios_2018_spss.zip", paste0(inec_data, "/matrimonios/spss/bdd_matrimonios_divorcios_2018_spss.zip"), "EDV 2018[.]sav$", NA_character_,
  "remd_matrimonios_2019.sav", "Matrimonios", 2019L, "bdd_Mat-Div-2019_spss.zip", paste0(inec_web, "/2019/bdd_Mat-Div-2019_spss.zip"), "[.]sav$", "EMA_2019[.]zip$",
  "remd_divorcios_2019.sav", "Divorcios", 2019L, "bdd_Mat-Div-2019_spss.zip", paste0(inec_web, "/2019/bdd_Mat-Div-2019_spss.zip"), "[.]sav$", "EDV_2019[.]zip$",
  "remd_matrimonios_2020.sav", "Matrimonios", 2020L, "Base_de_datos_EMD_2020.zip", paste0(inec_web, "/2020/Base_de_datos_EMD_2020.zip"), "[.]sav$", "EMA_2020[.]zip$",
  "remd_divorcios_2020.sav", "Divorcios", 2020L, "Base_de_datos_EMD_2020.zip", paste0(inec_web, "/2020/Base_de_datos_EMD_2020.zip"), "[.]sav$", "EDV_2020[.]zip$",
  "remd_matrimonios_2021.sav", "Matrimonios", 2021L, "Base_de_datos_EDV_EMA_2021.zip", paste0(inec_web, "/2021/Base_de_datos_EDV_EMA_2021.zip"), "[.]sav$", "EMA_2021[.]zip$",
  "remd_divorcios_2021.sav", "Divorcios", 2021L, "Base_de_datos_EDV_EMA_2021.zip", paste0(inec_web, "/2021/Base_de_datos_EDV_EMA_2021.zip"), "[.]sav$", "EDV_2021[.]zip$",
  "remd_matrimonios_2022.sav", "Matrimonios", 2022L, "Bases_de_datos_EDV_EMA_2022.zip", paste0(inec_web, "/2022/Bases_de_datos_EDV_EMA_2022.zip"), "[.]sav$", "EMA_2022[.]zip$",
  "remd_divorcios_2022.sav", "Divorcios", 2022L, "Bases_de_datos_EDV_EMA_2022.zip", paste0(inec_web, "/2022/Bases_de_datos_EDV_EMA_2022.zip"), "[.]sav$", "EDV_2022[.]zip$",
  "remd_matrimonios_2023.sav", "Matrimonios", 2023L, "remd_2023_spss.zip", paste0(inec_web, "/2023/Base_de_Datos_EDV_EMA_SPSS.zip"), "EMA_2023[.]sav$", NA_character_,
  "remd_divorcios_2023.sav", "Divorcios", 2023L, "remd_2023_spss.zip", paste0(inec_web, "/2023/Base_de_Datos_EDV_EMA_SPSS.zip"), "EDV_2023[.]sav$", NA_character_,
  "remd_matrimonios_2024.sav", "Matrimonios", 2024L, "remd_2024_spss.zip", paste0(inec_web, "/2024/Base_de_Datos_EDV_EMA_SPSS.zip"), "EMA_2024[.]sav$", NA_character_,
  "remd_divorcios_2024.sav", "Divorcios", 2024L, "remd_2024_spss.zip", paste0(inec_web, "/2024/Base_de_Datos_EDV_EMA_SPSS.zip"), "EDV_2024[.]sav$", NA_character_,
  "remd_matrimonios_2025.sav", "Matrimonios", 2025L, "remd_2025_spss.zip", paste0(inec_web, "/2025/Base_de_Datos_EDV_EMA_SPSS.zip"), "EMA_2025[.]sav$", NA_character_,
  "remd_divorcios_2025.sav", "Divorcios", 2025L, "remd_2025_spss.zip", paste0(inec_web, "/2025/Base_de_Datos_EDV_EMA_SPSS.zip"), "EDV_2025[.]sav$", NA_character_
)

download_archive <- function(archive_file, download_url) {
  archive_path <- file.path(path_archives, archive_file)

  if (file.exists(archive_path) && file.info(archive_path)$size > 0) {
    return(archive_path)
  }

  partial_path <- paste0(archive_path, ".part")
  download.file(
    url = download_url,
    destfile = partial_path,
    mode = "wb",
    method = "libcurl",
    quiet = FALSE
  )

  if (!file.exists(partial_path) || file.info(partial_path)$size <= 0) {
    stop(sprintf("Download failed for %s", archive_file), call. = FALSE)
  }

  if (!file.rename(partial_path, archive_path)) {
    stop(sprintf("Could not save %s", archive_file), call. = FALSE)
  }

  archive_path
}

extract_sav <- function(
  archive_path,
  member_pattern,
  destination,
  inner_archive_pattern = NA_character_
) {
  temp_dir <- tempfile("remd_extract_")
  dir.create(temp_dir)
  on.exit(unlink(temp_dir, recursive = TRUE, force = TRUE), add = TRUE)

  working_archive <- archive_path

  if (!is.na(inner_archive_pattern)) {
    outer_members <- unzip(archive_path, list = TRUE)$Name
    inner_member <- outer_members[grepl(inner_archive_pattern, outer_members)]

    if (length(inner_member) != 1) {
      stop("The expected nested SPSS archive was not found.", call. = FALSE)
    }

    unzip(archive_path, files = inner_member, exdir = temp_dir)
    working_archive <- file.path(temp_dir, inner_member)
  }

  members <- unzip(working_archive, list = TRUE)$Name
  sav_member <- members[grepl(member_pattern, members)]

  if (length(sav_member) != 1) {
    stop(
      sprintf("Expected one file matching %s in %s.", member_pattern, archive_path),
      call. = FALSE
    )
  }

  extract_dir <- file.path(temp_dir, "sav")
  dir.create(extract_dir)
  unzip(working_archive, files = sav_member, exdir = extract_dir)
  extracted_path <- file.path(extract_dir, sav_member)

  if (!file.copy(extracted_path, destination, overwrite = TRUE)) {
    stop(sprintf("Could not extract %s", basename(destination)), call. = FALSE)
  }

  destination
}

prepare_source <- function(
  target_file,
  operation,
  year,
  archive_file,
  download_url,
  member_pattern,
  inner_archive_pattern
) {
  target_path <- file.path(path_raw, target_file)
  archive_path <- file.path(path_archives, archive_file)

  if (!file.exists(target_path) || file.info(target_path)$size <= 0) {
    archive_path <- download_archive(archive_file, download_url)
    extract_sav(
      archive_path,
      member_pattern,
      target_path,
      inner_archive_pattern
    )
  }

  tibble(
    target_file = target_file,
    operation = operation,
    year = year,
    download_url = download_url,
    archive_file = archive_file,
    archive_exists = file.exists(archive_path),
    target_exists = file.exists(target_path),
    target_size_bytes = if (file.exists(target_path)) {
      file.info(target_path)$size
    } else {
      NA_real_
    }
  )
}

# 1. Acquire inputs ----
inventory <- pmap(sources, prepare_source) |>
  list_rbind()

# 2. Validate ----
if (!all(inventory$target_exists)) {
  stop("At least one required REMD source file is missing.", call. = FALSE)
}

# 3. Export ----
write_csv(inventory, file.path(path_intermediate, "raw_file_inventory.csv"))
invisible(sessionInfo())

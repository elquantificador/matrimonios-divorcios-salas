# ============================================================
# Download and prepare the official REMD source files
# Author: El Quantificador
# Purpose: Acquire the 2015-2025 marriage and divorce records
#          located through EcuDataMCP
# Inputs:  Official INEC ANDA and BIINEC archives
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

sources <- tribble(
  ~target_file, ~operation, ~year, ~catalog_id, ~archive_file, ~download_url, ~member_pattern, ~inner_archive_pattern, ~direct_file, ~access_method,
  "remd_matrimonios_2015.sav", "Matrimonios", 2015L, 572L, "ema_2015.sav", "https://anda.inec.gob.ec/anda5/index.php/catalog/572/download/8721", NA_character_, NA_character_, TRUE, "ANDA direct download",
  "remd_divorcios_2015.sav", "Divorcios", 2015L, 572L, "edv_2015.sav", "https://anda.inec.gob.ec/anda5/index.php/catalog/572/download/8722", NA_character_, NA_character_, TRUE, "ANDA direct download",
  "remd_matrimonios_2016.sav", "Matrimonios", 2016L, 596L, "ema_2016.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/596/download/9774", "EMA.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2016.sav", "Divorcios", 2016L, 596L, "edv_2016.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/596/download/9775", "EDV.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2017.sav", "Matrimonios", 2017L, 651L, "ema_2017.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/651/download/11423", "EMA.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2017.sav", "Divorcios", 2017L, 651L, "edv_2017.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/651/download/11424", "EDV.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2018.sav", "Matrimonios", 2018L, 739L, "ema_2018.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/739/download/13958", "EMA.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2018.sav", "Divorcios", 2018L, 739L, "edv_2018.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/739/download/13959", "EDV.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2019.sav", "Matrimonios", 2019L, 815L, "ema_2019.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/815/download/16519", "EMA.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2019.sav", "Divorcios", 2019L, 815L, "edv_2019.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/815/download/16520", "EDV.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2020.sav", "Matrimonios", 2020L, 892L, "ema_2020.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/892/download/18700", "EMA_2020[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2020.sav", "Divorcios", 2020L, 892L, "edv_2020.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/892/download/18701", "EDV_2020[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2021.sav", "Matrimonios", 2021L, 923L, "ema_2021.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/923/download/19302", "EMA.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2021.sav", "Divorcios", 2021L, 923L, "edv_2021.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/923/download/19303", "EDV_2021[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2022.sav", "Matrimonios", 2022L, 972L, "ema_2022.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/972/download/20580", "EMA.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2022.sav", "Divorcios", 2022L, 972L, "edv_2022.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/972/download/20581", "EDV_2022[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2023.sav", "Matrimonios", 2023L, 1038L, "ema_2023.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/1038/download/22367", "EMA.*[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_divorcios_2023.sav", "Divorcios", 2023L, 1038L, "edv_2023.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/1038/download/22368", "EDV_2023[.]sav$", NA_character_, FALSE, "ANDA direct download",
  "remd_matrimonios_2024.sav", "Matrimonios", 2024L, 1134L, "remd_2024_spss.zip", NA_character_, "EMA_2024[.]sav$", NA_character_, FALSE, "BIINEC session download",
  "remd_divorcios_2024.sav", "Divorcios", 2024L, 1134L, "edv_2024.zip", NA_character_, "EDV_2024[.]sav$", NA_character_, FALSE, "BIINEC session download",
  "remd_matrimonios_2025.sav", "Matrimonios", 2025L, 1315L, "remd_2025.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/1315/download/27811", "EMA_2025[.]sav$", "Base_de_Datos_EDV_EMA_SPSS[.]zip$", FALSE, "ANDA direct download",
  "remd_divorcios_2025.sav", "Divorcios", 2025L, 1315L, "remd_2025.zip", "https://anda.inec.gob.ec/anda5/index.php/catalog/1315/download/27811", "EDV_2025[.]sav$", "Base_de_Datos_EDV_EMA_SPSS[.]zip$", FALSE, "ANDA direct download"
) |>
  mutate(
    catalog_url = paste0(
      "https://anda.inec.gob.ec/anda5/index.php/catalog/",
      catalog_id
    )
  )

download_archive <- function(archive_file, download_url, catalog_url) {
  archive_path <- file.path(path_archives, archive_file)

  if (file.exists(archive_path) && file.info(archive_path)$size > 0) {
    return(archive_path)
  }

  if (is.na(download_url)) {
    stop(
      paste0(
        "The 2024 divorce archive must be downloaded from INEC BIINEC ",
        "and saved as data/raw/source_archives/edv_2024.zip. Catalog: ",
        catalog_url
      ),
      call. = FALSE
    )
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
  inner_archive_pattern = NA_character_,
  direct_file = FALSE
) {
  if (direct_file) {
    if (!file.copy(archive_path, destination, overwrite = TRUE)) {
      stop(sprintf("Could not copy %s", basename(destination)), call. = FALSE)
    }

    return(destination)
  }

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
  catalog_id,
  archive_file,
  download_url,
  member_pattern,
  inner_archive_pattern,
  direct_file,
  access_method,
  catalog_url
) {
  target_path <- file.path(path_raw, target_file)
  archive_path <- file.path(path_archives, archive_file)

  if (!file.exists(target_path) || file.info(target_path)$size <= 0) {
    archive_path <- download_archive(archive_file, download_url, catalog_url)
    extract_sav(
      archive_path,
      member_pattern,
      target_path,
      inner_archive_pattern,
      direct_file
    )
  }

  tibble(
    target_file = target_file,
    operation = operation,
    year = year,
    catalog_id = catalog_id,
    catalog_url = catalog_url,
    download_url = download_url,
    access_method = access_method,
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

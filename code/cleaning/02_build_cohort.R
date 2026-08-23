# ============================================================
# Build the 2020 marriage cohort and linkage candidates
# Author: El Quantificador
# Purpose: Standardise REMD records and create a transparent,
#          one-to-one linkage for the 2020 marriage cohort
# Inputs:  Raw REMD .sav files in data/raw
# Outputs: Analysis cohort, linkage diagnostics, and audit tables
# ============================================================

# 0. Setup ----
# set.seed(42)
library(dplyr)
library(haven)
library(lubridate)
library(purrr)
library(readr)
library(tibble)

COHORT_YEAR <- 2020L
FOLLOWUP_YEARS <- 5

path_raw <- here::here("data", "raw")
path_intermediate <- here::here("data", "intermediate")
path_final <- here::here("data", "final")
path_tables <- here::here("outputs", "tables")

assert_columns <- function(data, columns, source_name) {
  missing_columns <- setdiff(columns, names(data))

  if (length(missing_columns) > 0) {
    stop(
      sprintf(
        "%s is missing required fields: %s",
        source_name,
        paste(missing_columns, collapse = ", ")
      ),
      call. = FALSE
    )
  }
}

parse_remd_date <- function(value) {
  as.Date(gsub("/", "-", as.character(value)))
}

standardize_code <- function(value) {
  suppressWarnings(as.integer(as.character(zap_labels(value))))
}

build_linkage_key <- function(
  sex_1,
  birth_1,
  sex_2,
  birth_2,
  marriage_date
) {
  person_1 <- if_else(
    !is.na(sex_1) & !is.na(birth_1),
    paste(sex_1, birth_1, sep = ":"),
    NA_character_
  )
  person_2 <- if_else(
    !is.na(sex_2) & !is.na(birth_2),
    paste(sex_2, birth_2, sep = ":"),
    NA_character_
  )

  if_else(
    !is.na(person_1) & !is.na(person_2) & !is.na(marriage_date),
    paste(
      pmin(person_1, person_2),
      pmax(person_1, person_2),
      marriage_date,
      sep = "|"
    ),
    NA_character_
  )
}

standardize_divorce_file <- function(path, source_year) {
  raw <- read_sav(path)
  required_columns <- c(
    "fecha_insc",
    "anio_insc",
    "anio_mat",
    "fecha_mat",
    "sexo_1",
    "sexo_2",
    "fecha_nac1",
    "fecha_nac2"
  )

  assert_columns(raw, required_columns, basename(path))

  raw |>
    transmute(
      source_year = source_year,
      divorce_registration_date = parse_remd_date(fecha_insc),
      divorce_registration_year = as.integer(anio_insc),
      marriage_year_reported = as.integer(anio_mat),
      marriage_date_reported = parse_remd_date(fecha_mat),
      sex_1 = standardize_code(sexo_1),
      sex_2 = standardize_code(sexo_2),
      birth_1 = parse_remd_date(fecha_nac1),
      birth_2 = parse_remd_date(fecha_nac2)
    ) |>
    mutate(
      linkage_key = build_linkage_key(
        sex_1,
        birth_1,
        sex_2,
        birth_2,
        marriage_date_reported
      ),
      missing_linkage_fields = is.na(linkage_key),
      missing_divorce_registration = is.na(divorce_registration_date)
    )
}

# 1. Load data ----
marriage_path <- file.path(path_raw, "remd_matrimonios_2020.sav")
divorce_years <- 2020:2025
divorce_paths <- file.path(
  path_raw,
  paste0("remd_divorcios_", divorce_years, ".sav")
)

required_paths <- c(marriage_path, divorce_paths)
missing_files <- required_paths[!file.exists(required_paths)]

if (length(missing_files) > 0) {
  stop(
    sprintf("Missing raw REMD files: %s", paste(missing_files, collapse = ", ")),
    call. = FALSE
  )
}

marriages_raw <- read_sav(marriage_path)
assert_columns(
  marriages_raw,
  c(
    "fecha_insc",
    "anio_insc",
    "mes_insc",
    "dia_insc",
    "sexo_1",
    "sexo_2",
    "fecha_nac1",
    "fecha_nac2",
    "edad_1",
    "edad_2",
    "hijos_rec",
    "nac_1",
    "nac_2",
    "est_civi1",
    "est_civi2"
  ),
  basename(marriage_path)
)

marriages_2020 <- marriages_raw |>
  transmute(
    marriage_id = row_number(),
    registration_date = parse_remd_date(fecha_insc),
    registration_year = as.integer(anio_insc),
    registration_month = standardize_code(mes_insc),
    registration_day = as.integer(dia_insc),
    sex_1 = standardize_code(sexo_1),
    sex_2 = standardize_code(sexo_2),
    birth_1 = parse_remd_date(fecha_nac1),
    birth_2 = parse_remd_date(fecha_nac2),
    age_1 = as.numeric(edad_1),
    age_2 = as.numeric(edad_2),
    children_registered = as.integer(hijos_rec),
    nationality_1 = standardize_code(nac_1),
    nationality_2 = standardize_code(nac_2),
    prior_status_1 = as.character(as_factor(est_civi1)),
    prior_status_2 = as.character(as_factor(est_civi2))
  ) |>
  mutate(
    age_1 = if_else(between(age_1, 12, 99), age_1, NA_real_),
    age_2 = if_else(between(age_2, 12, 99), age_2, NA_real_),
    same_nationality = case_when(
      is.na(nationality_1) | is.na(nationality_2) ~ NA_character_,
      nationality_1 == 9L | nationality_2 == 9L ~ NA_character_,
      nationality_1 == nationality_2 ~ "Misma nacionalidad",
      TRUE ~ "Diferente nacionalidad"
    ),
    either_previously_divorced = case_when(
      prior_status_1 == "Divorciado" | prior_status_2 == "Divorciado" ~
        "Al menos una persona divorciada",
      prior_status_1 == "Soltero" & prior_status_2 == "Soltero" ~
        "Ambas personas solteras",
      TRUE ~ NA_character_
    ),
    age_gap_abs = abs(age_1 - age_2),
    linkage_key = build_linkage_key(
      sex_1,
      birth_1,
      sex_2,
      birth_2,
      registration_date
    ),
    missing_linkage_fields = is.na(linkage_key),
    missing_registration_date = is.na(registration_date),
    children_group = case_when(
      children_registered == 99 ~ NA_character_,
      children_registered == 0 ~ "0 hijos",
      children_registered == 1 ~ "1 hijo",
      children_registered == 2 ~ "2 hijos",
      children_registered == 3 ~ "3 hijos",
      children_registered >= 4 ~ "4 o más hijos",
      TRUE ~ NA_character_
    )
  )

divorces_standardized <- map2(
  divorce_paths,
  divorce_years,
  standardize_divorce_file
)
names(divorces_standardized) <- paste0("divorces_", divorce_years)

iwalk(
  divorces_standardized,
  \(data, name) saveRDS(
    data,
    file.path(path_intermediate, paste0(name, "_standardized.rds"))
  )
)

all_divorces <- divorces_standardized |>
  list_rbind(names_to = "source_name") |>
  mutate(divorce_id = row_number())

# 2. Link records ----
# A match requires the exact marriage date and the order-independent pair of
# sex and birth date values. The full key must be unique in both universes.
marriage_key_counts <- marriages_2020 |>
  filter(!is.na(linkage_key)) |>
  count(linkage_key, name = "marriage_key_n")

divorce_key_counts <- all_divorces |>
  filter(!is.na(linkage_key)) |>
  count(linkage_key, name = "divorce_key_n")

unique_divorce_events <- all_divorces |>
  left_join(
    divorce_key_counts,
    by = join_by(linkage_key),
    relationship = "many-to-one"
  ) |>
  filter(
    !missing_linkage_fields,
    !missing_divorce_registration,
    divorce_key_n == 1
  ) |>
  select(
    linkage_key,
    divorce_id,
    divorce_registration_date,
    divorce_registration_year,
    marriage_year_reported,
    marriage_date_reported,
    source_year
  )

cohort <- marriages_2020 |>
  left_join(
    marriage_key_counts,
    by = join_by(linkage_key),
    relationship = "many-to-one"
  ) |>
  left_join(
    divorce_key_counts,
    by = join_by(linkage_key),
    relationship = "many-to-one"
  ) |>
  left_join(
    unique_divorce_events,
    by = join_by(linkage_key),
    relationship = "many-to-one"
  ) |>
  mutate(
    marriage_key_n = coalesce(marriage_key_n, 0L),
    divorce_key_n = coalesce(divorce_key_n, 0L),
    followup_end_date = registration_date %m+% years(FOLLOWUP_YEARS),
    primary_link_eligible = !missing_linkage_fields &
      !missing_registration_date &
      marriage_key_n == 1 &
      divorce_key_n <= 1,
    event_in_window = primary_link_eligible &
      !is.na(divorce_registration_date) &
      divorce_registration_date >= registration_date &
      divorce_registration_date <= followup_end_date,
    event_registered_divorce = as.integer(event_in_window),
    followup_years = if_else(
      event_in_window,
      time_length(
        interval(registration_date, divorce_registration_date),
        unit = "years"
      ),
      FOLLOWUP_YEARS
    ),
    linkage_status = case_when(
      missing_linkage_fields ~ "Missing linkage fields",
      missing_registration_date ~ "Missing marriage registration date",
      marriage_key_n > 1 ~ "Repeated marriage linkage key",
      divorce_key_n > 1 ~ "Repeated divorce linkage key",
      event_in_window ~ "Unique link within five years",
      !is.na(divorce_id) ~ "Unique link outside five-year window",
      TRUE ~ "No unique divorce link"
    )
  )

# 3. Validate and export diagnostics ----
if (any(cohort$registration_year != COHORT_YEAR, na.rm = TRUE)) {
  stop("The marriage cohort contains registrations outside 2020.", call. = FALSE)
}

if (any(
  cohort$event_registered_divorce == 1L &
    (
      is.na(cohort$followup_years) |
        cohort$followup_years < 0 |
        cohort$followup_years > FOLLOWUP_YEARS
    )
)) {
  stop("The primary linkage generated an invalid follow-up time.", call. = FALSE)
}

if (anyDuplicated(cohort$divorce_id[cohort$event_registered_divorce == 1L])) {
  stop("A divorce record was assigned to more than one marriage.", call. = FALSE)
}

unique_marriages <- marriages_2020 |>
  left_join(
    marriage_key_counts,
    by = join_by(linkage_key),
    relationship = "many-to-one"
  ) |>
  filter(
    !missing_linkage_fields,
    !missing_registration_date,
    marriage_key_n == 1
  ) |>
  mutate(
    followup_end_date = registration_date %m+% years(FOLLOWUP_YEARS)
  ) |>
  select(
    marriage_id,
    linkage_key,
    registration_date,
    followup_end_date
  )

linkage_audit <- all_divorces |>
  left_join(
    divorce_key_counts,
    by = join_by(linkage_key),
    relationship = "many-to-one"
  ) |>
  left_join(
    unique_marriages,
    by = join_by(linkage_key),
    relationship = "many-to-one"
  ) |>
  mutate(
    linked_within_five_years = !missing_linkage_fields &
      !missing_divorce_registration &
      divorce_key_n == 1 &
      !is.na(marriage_id) &
      divorce_registration_date >= registration_date &
      divorce_registration_date <= followup_end_date
  ) |>
  summarise(
    registered_divorces = n(),
    complete_linkage_key = sum(!missing_linkage_fields, na.rm = TRUE),
    unique_divorce_linkage_key = sum(
      !missing_linkage_fields & divorce_key_n == 1,
      na.rm = TRUE
    ),
    linkage_key_found_in_2020_cohort = sum(!is.na(marriage_id), na.rm = TRUE),
    linked_within_five_years = sum(linked_within_five_years, na.rm = TRUE),
    .by = source_year
  )

linkage_strategy_summary <- cohort |>
  filter(primary_link_eligible) |>
  summarise(
    strategy = paste(
      "Unique exact marriage date plus order-independent",
      "sex and birth-date pair"
    ),
    followup_clock = "Marriage registration to divorce registration",
    followup_years = FOLLOWUP_YEARS,
    eligible_marriages = n(),
    linked_divorces = sum(event_registered_divorce, na.rm = TRUE),
    share_with_linked_divorce = mean(event_registered_divorce, na.rm = TRUE)
  )

linkage_collisions <- cohort |>
  summarise(
    records = n(),
    records_missing_linkage_fields = sum(
      missing_linkage_fields,
      na.rm = TRUE
    ),
    records_missing_marriage_registration_date = sum(
      missing_registration_date,
      na.rm = TRUE
    ),
    repeated_marriage_linkage_key = sum(
      marriage_key_n > 1 & !missing_linkage_fields,
      na.rm = TRUE
    ),
    marriages_with_repeated_divorce_linkage_key = sum(
      divorce_key_n > 1 & !missing_linkage_fields,
      na.rm = TRUE
    ),
    primary_eligible = sum(primary_link_eligible, na.rm = TRUE),
    primary_linked_divorce = sum(event_registered_divorce, na.rm = TRUE),
    unique_links_outside_window = sum(
      linkage_status == "Unique link outside five-year window",
      na.rm = TRUE
    )
  )

cohort_flow <- tibble(
  step = c(
    "2020 marriage records",
    "Records with complete linkage fields",
    "Records with unique marriage linkage key",
    "Primary linkage-eligible cohort",
    "Unique divorce links within five years"
  ),
  records = c(
    nrow(cohort),
    sum(!cohort$missing_linkage_fields, na.rm = TRUE),
    sum(
      cohort$marriage_key_n == 1 & !cohort$missing_linkage_fields,
      na.rm = TRUE
    ),
    sum(cohort$primary_link_eligible, na.rm = TRUE),
    sum(cohort$event_registered_divorce, na.rm = TRUE)
  )
)

analysis_summary <- cohort |>
  filter(primary_link_eligible) |>
  summarise(
    marriages = n(),
    linked_divorces = sum(event_registered_divorce, na.rm = TRUE),
    linked_divorce_share = mean(event_registered_divorce, na.rm = TRUE),
    median_age_1 = median(age_1, na.rm = TRUE),
    median_age_2 = median(age_2, na.rm = TRUE)
  )

saveRDS(cohort, file.path(path_final, "cohort_2020_final.rds"))
write_csv(cohort, file.path(path_final, "cohort_2020_final.csv"))
write_csv(linkage_audit, file.path(path_tables, "tab_linkage_audit.csv"))
write_csv(
  linkage_strategy_summary,
  file.path(path_tables, "tab_linkage_strategy_summary.csv")
)
write_csv(
  linkage_collisions,
  file.path(path_tables, "tab_linkage_collisions.csv")
)
write_csv(cohort_flow, file.path(path_tables, "tab_cohort_flow.csv"))
write_csv(analysis_summary, file.path(path_tables, "tab_analysis_summary.csv"))
invisible(sessionInfo())

# ============================================================
# Build final 2014 cohort
# Author: OpenAI Codex
# Purpose: Standardize the REMD files, audit the linkage, and
#          create an analysis-ready marriage cohort
# Inputs:  Raw REMD .sav files from data/raw
# Outputs: Final cohort files and linkage audit tables
# ============================================================

# 0. Setup ----
library(dplyr)
library(forcats)
library(haven)
library(purrr)
library(readr)
library(stringr)
library(tibble)

path_raw <- here::here("data", "raw")
path_intermediate <- here::here("data", "intermediate")
path_final <- here::here("data", "final")
path_tables <- here::here("outputs", "tables")

coerce_int <- function(x) {
  as.integer(as.character(haven::zap_labels(x)))
}

coerce_chr <- function(x) {
  as.character(haven::as_factor(x))
}

safe_date <- function(x) {
  as.Date(x, origin = "1970-01-01")
}

build_key <- function(year_value, month_value, day_value, male_birth, female_birth) {
  paste(
    sprintf("%04d", as.integer(year_value)),
    sprintf("%02d", as.integer(month_value)),
    sprintf("%02d", as.integer(day_value)),
    as.character(male_birth),
    as.character(female_birth),
    sep = "|"
  )
}

standardize_marriage_2014 <- function(path) {
  raw <- haven::read_sav(path)

  raw %>%
    mutate(
      row_id = dplyr::row_number(),
      registration_date = safe_date(fecha_insc),
      male_birth = safe_date(fecha_nach),
      female_birth = safe_date(fecha_nacm),
      reg_year = as.integer(anio_insc),
      reg_month = coerce_int(mes_insc),
      reg_day = as.integer(dia_insc),
      marriage_key = build_key(reg_year, reg_month, reg_day, male_birth, female_birth),
      missing_key_parts = is.na(registration_date) | is.na(male_birth) | is.na(female_birth),
      children_registered = as.integer(hijos_rec),
      children_group = case_when(
        children_registered == 99 ~ NA_character_,
        children_registered == 0 ~ "0 hijos",
        children_registered == 1 ~ "1 hijo",
        children_registered == 2 ~ "2 hijos",
        children_registered == 3 ~ "3 hijos",
        children_registered >= 4 ~ "4 o mas hijos",
        TRUE ~ NA_character_
      ),
      same_nationality = case_when(
        is.na(coerce_int(nac_hom)) | is.na(coerce_int(nac_muj)) ~ NA_character_,
        coerce_int(nac_hom) == coerce_int(nac_muj) ~ "Misma nacionalidad",
        TRUE ~ "Diferente nacionalidad"
      ),
      prior_status_h = coerce_chr(est_civih),
      prior_status_m = coerce_chr(est_civim),
      either_previously_divorced = case_when(
        prior_status_h == "Divorciado" | prior_status_m == "Divorciada" ~ "Al menos una persona divorciada",
        prior_status_h == "Soltero" & prior_status_m == "Soltera" ~ "Ninguna persona divorciada",
        TRUE ~ NA_character_
      ),
      age_gap_abs = abs(as.numeric(edad_hom) - as.numeric(edad_muj)),
      age_gap_group = case_when(
        is.na(age_gap_abs) ~ NA_character_,
        age_gap_abs <= 2 ~ "0 a 2 anos",
        age_gap_abs <= 5 ~ "3 a 5 anos",
        TRUE ~ "6 anos o mas"
      )
    ) %>%
    select(
      row_id,
      marriage_key,
      missing_key_parts,
      registration_date,
      reg_year,
      reg_month,
      reg_day,
      male_birth,
      female_birth,
      edad_hom,
      edad_muj,
      children_registered,
      children_group,
      same_nationality,
      prior_status_h,
      prior_status_m,
      either_previously_divorced,
      age_gap_abs,
      age_gap_group
    )
}

standardize_divorce_file <- function(path, year) {
  raw <- haven::read_sav(path)

  if (year < 2019) {
    out <- raw %>%
      transmute(
        divorce_year = year,
        anio_mat = as.integer(anio_mat),
        mes_mat = coerce_int(mes_mat),
        dia_mat = as.integer(dia_mat),
        male_birth = safe_date(fecha_nach),
        female_birth = safe_date(fecha_nacm),
        dur_mat = as.numeric(dur_mat)
      )
  } else {
    out <- raw %>%
      mutate(
        sex_1 = coerce_chr(sexo_1),
        sex_2 = coerce_chr(sexo_2),
        male_birth = case_when(
          sex_1 == "Hombre" ~ safe_date(fecha_nac1),
          sex_2 == "Hombre" ~ safe_date(fecha_nac2),
          TRUE ~ as.Date(NA)
        ),
        female_birth = case_when(
          sex_1 == "Mujer" ~ safe_date(fecha_nac1),
          sex_2 == "Mujer" ~ safe_date(fecha_nac2),
          TRUE ~ as.Date(NA)
        )
      ) %>%
      transmute(
        divorce_year = year,
        anio_mat = as.integer(anio_mat),
        mes_mat = coerce_int(mes_mat),
        dia_mat = as.integer(dia_mat),
        male_birth = male_birth,
        female_birth = female_birth,
        dur_mat = as.numeric(dur_mat)
      )
  }

  out %>%
    mutate(
      marriage_key = build_key(anio_mat, mes_mat, dia_mat, male_birth, female_birth),
      missing_key_parts = is.na(anio_mat) | is.na(mes_mat) | is.na(dia_mat) | is.na(male_birth) | is.na(female_birth)
    )
}

raw_paths <- list(
  marriages_2014 = file.path(path_raw, "remd_matrimonios_2014.sav"),
  divorces_2014 = file.path(path_raw, "remd_divorcios_2014.sav"),
  divorces_2015 = file.path(path_raw, "remd_divorcios_2015.sav"),
  divorces_2016 = file.path(path_raw, "remd_divorcios_2016.sav"),
  divorces_2017 = file.path(path_raw, "remd_divorcios_2017.sav"),
  divorces_2018 = file.path(path_raw, "remd_divorcios_2018.sav"),
  divorces_2019 = file.path(path_raw, "remd_divorcios_2019.sav")
)

stopifnot(all(file.exists(unlist(raw_paths))))

# 1. Load Data ----
marriages_2014 <- standardize_marriage_2014(raw_paths$marriages_2014)

divorce_years <- 2014:2019
divorces_standardized <- purrr::map2(
  .x = file.path(path_raw, paste0("remd_divorcios_", divorce_years, ".sav")),
  .y = divorce_years,
  .f = standardize_divorce_file
)

names(divorces_standardized) <- paste0("divorces_", divorce_years)

# 2. Clean / Transform ----
divorces_2014_cohort <- purrr::map(
  divorces_standardized,
  ~ .x %>%
    filter(anio_mat == 2014)
)

purrr::iwalk(
  divorces_2014_cohort,
  ~ saveRDS(.x, file.path(path_intermediate, paste0(.y, "_standardized.rds")))
)

all_divorces_2014 <- bind_rows(divorces_2014_cohort) %>%
  mutate(divorce_id = row_number())

marriage_key_counts <- marriages_2014 %>%
  count(marriage_key, name = "marriage_key_n")

divorce_key_counts <- all_divorces_2014 %>%
  count(marriage_key, name = "divorce_key_n")

unique_divorce_events <- all_divorces_2014 %>%
  filter(!missing_key_parts) %>%
  group_by(marriage_key) %>%
  summarise(
    divorce_year = min(divorce_year, na.rm = TRUE),
    duration_years = min(dur_mat, na.rm = TRUE),
    divorce_records = dplyr::n(),
    .groups = "drop"
  )

cohort <- marriages_2014 %>%
  left_join(marriage_key_counts, by = "marriage_key") %>%
  left_join(unique_divorce_events, by = "marriage_key") %>%
  left_join(divorce_key_counts, by = "marriage_key") %>%
  mutate(
    marriage_key_n = coalesce(marriage_key_n, 0L),
    divorce_key_n = coalesce(divorce_key_n, 0L),
    ambiguous_key = marriage_key_n > 1 | divorce_key_n > 1,
    event_registered_divorce = if_else(!is.na(divorce_year) & !ambiguous_key & !missing_key_parts, 1L, 0L),
    followup_years = if_else(event_registered_divorce == 1L, duration_years, 5),
    analysis_eligible = !missing_key_parts & !ambiguous_key,
    analysis_note = case_when(
      missing_key_parts ~ "Missing key parts",
      ambiguous_key ~ "Ambiguous key",
      event_registered_divorce == 1L ~ "Matched registered divorce",
      TRUE ~ "No matched divorce by key"
    )
  )

linkage_audit <- bind_rows(divorces_2014_cohort, .id = "source_name") %>%
  group_by(divorce_year) %>%
  summarise(
    candidate_records = n(),
    missing_key_records = sum(.data[["missing_key_parts"]]),
    usable_records = sum(!.data[["missing_key_parts"]]),
    unique_keys = n_distinct(.data[["marriage_key"]][!.data[["missing_key_parts"]]]),
    matched_records = sum(.data[["marriage_key"]][!.data[["missing_key_parts"]]] %in% cohort$marriage_key[cohort$analysis_eligible]),
    matched_share = matched_records / usable_records,
    .groups = "drop"
  )

cohort_flow <- tibble(
  step = c(
    "2014 marriage records",
    "Records with complete key parts",
    "Records with unique cohort keys",
    "Final analysis cohort",
    "Matched registered divorces in final cohort"
  ),
  records = c(
    nrow(cohort),
    sum(!cohort$missing_key_parts),
    sum(cohort$marriage_key_n == 1 & !cohort$missing_key_parts),
    sum(cohort$analysis_eligible),
    sum(cohort$event_registered_divorce)
  )
)

# 3. Analysis ----
analysis_summary <- cohort %>%
  filter(analysis_eligible) %>%
  summarise(
    marriages = n(),
    matched_divorces = sum(event_registered_divorce),
    matched_share = mean(event_registered_divorce),
    median_male_age = median(edad_hom, na.rm = TRUE),
    median_female_age = median(edad_muj, na.rm = TRUE)
  )

# 4. Export ----
saveRDS(cohort, file.path(path_final, "cohort_2014_final.rds"))
write_csv(cohort, file.path(path_final, "cohort_2014_final.csv"))
write_csv(linkage_audit, file.path(path_tables, "tab_linkage_audit.csv"))
write_csv(cohort_flow, file.path(path_tables, "tab_cohort_flow.csv"))
write_csv(analysis_summary, file.path(path_tables, "tab_analysis_summary.csv"))

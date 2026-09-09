# ============================================================
# Compare five-year registered divorce across marriage cohorts
# Author: OpenAI Codex
# Purpose: Apply one linkage rule and one five-year window to
#          marriages registered from 2015 through 2020
# Inputs:  Annual REMD marriage and divorce files in data/raw
# Outputs: Cohort comparison data, table, and chart
# ============================================================

# 0. Setup ----
# set.seed(42)
library(dplyr)
library(ggplot2)
library(haven)
library(lubridate)
library(purrr)
library(readr)
library(tibble)

source(
  here::here("code", "analysis", "00_plot_style.R"),
  encoding = "UTF-8"
)

COHORT_YEARS <- 2015:2020
FOLLOWUP_YEARS <- 5L
DIVORCE_YEARS <- min(COHORT_YEARS):(
  max(COHORT_YEARS) + FOLLOWUP_YEARS
)

path_raw <- here::here("data", "raw")
path_final <- here::here("data", "final")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")

dir.create(path_final, recursive = TRUE, showWarnings = FALSE)
dir.create(path_graphs, recursive = TRUE, showWarnings = FALSE)
dir.create(path_tables, recursive = TRUE, showWarnings = FALSE)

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

standardize_marriage_cohort <- function(path, cohort_year) {
  if (cohort_year <= 2018L) {
    raw <- read_sav(
      path,
      col_select = all_of(
        c(
          "fecha_insc",
          "anio_insc",
          "fecha_nach",
          "fecha_nacm"
        )
      )
    )

    standardized <- raw |>
      transmute(
        cohort_year = cohort_year,
        marriage_id = row_number(),
        registration_date = ymd(as.character(fecha_insc), quiet = TRUE),
        registration_year = as.integer(anio_insc),
        sex_1 = 1L,
        sex_2 = 2L,
        birth_1 = ymd(as.character(fecha_nach), quiet = TRUE),
        birth_2 = ymd(as.character(fecha_nacm), quiet = TRUE)
      )
  } else {
    raw <- read_sav(
      path,
      col_select = all_of(
        c(
          "fecha_insc",
          "anio_insc",
          "sexo_1",
          "sexo_2",
          "fecha_nac1",
          "fecha_nac2"
        )
      )
    )

    standardized <- raw |>
      transmute(
        cohort_year = cohort_year,
        marriage_id = row_number(),
        registration_date = ymd(as.character(fecha_insc), quiet = TRUE),
        registration_year = as.integer(anio_insc),
        sex_1 = suppressWarnings(
          as.integer(as.character(zap_labels(sexo_1)))
        ),
        sex_2 = suppressWarnings(
          as.integer(as.character(zap_labels(sexo_2)))
        ),
        birth_1 = ymd(as.character(fecha_nac1), quiet = TRUE),
        birth_2 = ymd(as.character(fecha_nac2), quiet = TRUE)
      )
  }

  standardized |>
    mutate(
      linkage_key = build_linkage_key(
        sex_1,
        birth_1,
        sex_2,
        birth_2,
        registration_date
      ),
      missing_linkage_fields = is.na(linkage_key)
    )
}

standardize_divorce_year <- function(path, source_year) {
  if (source_year <= 2018L) {
    raw <- read_sav(
      path,
      col_select = all_of(
        c(
          "fecha_insc",
          "fecha_mat",
          "fecha_nach",
          "fecha_nacm"
        )
      )
    )

    standardized <- raw |>
      transmute(
        source_year = source_year,
        divorce_registration_date = ymd(
          as.character(fecha_insc),
          quiet = TRUE
        ),
        marriage_date_reported = ymd(
          as.character(fecha_mat),
          quiet = TRUE
        ),
        sex_1 = 1L,
        sex_2 = 2L,
        birth_1 = ymd(as.character(fecha_nach), quiet = TRUE),
        birth_2 = ymd(as.character(fecha_nacm), quiet = TRUE)
      )
  } else {
    raw <- read_sav(
      path,
      col_select = all_of(
        c(
          "fecha_insc",
          "fecha_mat",
          "sexo_1",
          "sexo_2",
          "fecha_nac1",
          "fecha_nac2"
        )
      )
    )

    standardized <- raw |>
      transmute(
        source_year = source_year,
        divorce_registration_date = ymd(
          as.character(fecha_insc),
          quiet = TRUE
        ),
        marriage_date_reported = ymd(
          as.character(fecha_mat),
          quiet = TRUE
        ),
        sex_1 = suppressWarnings(
          as.integer(as.character(zap_labels(sexo_1)))
        ),
        sex_2 = suppressWarnings(
          as.integer(as.character(zap_labels(sexo_2)))
        ),
        birth_1 = ymd(as.character(fecha_nac1), quiet = TRUE),
        birth_2 = ymd(as.character(fecha_nac2), quiet = TRUE)
      )
  }

  standardized |>
    mutate(
      cohort_year = year(marriage_date_reported),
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

# 1. Load and standardize data ----
marriage_paths <- file.path(
  path_raw,
  paste0("remd_matrimonios_", COHORT_YEARS, ".sav")
)
divorce_paths <- file.path(
  path_raw,
  paste0("remd_divorcios_", DIVORCE_YEARS, ".sav")
)

required_paths <- c(marriage_paths, divorce_paths)
missing_paths <- required_paths[!file.exists(required_paths)]

if (length(missing_paths) > 0) {
  stop(
    paste("Missing raw REMD files:", paste(missing_paths, collapse = ", ")),
    call. = FALSE
  )
}

all_marriages <- map2(
  marriage_paths,
  COHORT_YEARS,
  standardize_marriage_cohort
) |>
  list_rbind()

all_divorces <- map2(
  divorce_paths,
  DIVORCE_YEARS,
  standardize_divorce_year
) |>
  list_rbind() |>
  mutate(divorce_id = row_number())

candidate_divorces <- all_divorces |>
  filter(
    cohort_year %in% COHORT_YEARS,
    source_year >= cohort_year,
    source_year <= cohort_year + FOLLOWUP_YEARS
  )

# 2. Apply one linkage rule to every cohort ----
# Each cohort uses the same exact, order-independent key and an individual
# five-year window from marriage registration to divorce registration.
marriage_key_counts <- all_marriages |>
  filter(
    registration_year == cohort_year,
    !missing_linkage_fields
  ) |>
  count(cohort_year, linkage_key, name = "marriage_key_n")

divorce_key_counts <- candidate_divorces |>
  filter(!missing_linkage_fields) |>
  count(cohort_year, linkage_key, name = "divorce_key_n")

unique_divorce_events <- candidate_divorces |>
  left_join(
    divorce_key_counts,
    by = join_by(cohort_year, linkage_key),
    relationship = "many-to-one"
  ) |>
  filter(
    !missing_linkage_fields,
    !missing_divorce_registration,
    divorce_key_n == 1L
  ) |>
  select(
    cohort_year,
    linkage_key,
    divorce_id,
    divorce_registration_date,
    source_year
  )

cohort_comparison <- all_marriages |>
  left_join(
    marriage_key_counts,
    by = join_by(cohort_year, linkage_key),
    relationship = "many-to-one"
  ) |>
  left_join(
    divorce_key_counts,
    by = join_by(cohort_year, linkage_key),
    relationship = "many-to-one"
  ) |>
  left_join(
    unique_divorce_events,
    by = join_by(cohort_year, linkage_key),
    relationship = "many-to-one"
  ) |>
  mutate(
    marriage_key_n = coalesce(marriage_key_n, 0L),
    divorce_key_n = coalesce(divorce_key_n, 0L),
    followup_end_date = registration_date %m+% years(FOLLOWUP_YEARS),
    registration_year_matches = registration_year == cohort_year,
    linkage_eligible = registration_year_matches &
      !missing_linkage_fields &
      marriage_key_n == 1L &
      divorce_key_n <= 1L,
    event_in_window = linkage_eligible &
      !is.na(divorce_registration_date) &
      divorce_registration_date >= registration_date &
      divorce_registration_date <= followup_end_date,
    registered_divorce_5y = as.integer(event_in_window)
  )

# 3. Validate and summarise ----
if (anyDuplicated(
  cohort_comparison$divorce_id[
    cohort_comparison$registered_divorce_5y == 1L
  ]
)) {
  stop("A divorce record was assigned more than once.", call. = FALSE)
}

cohort_flow <- cohort_comparison |>
  summarise(
    total_marriages = n(),
    records_outside_cohort_year = sum(
      !registration_year_matches | is.na(registration_year_matches),
      na.rm = TRUE
    ),
    records_missing_linkage_fields = sum(
      missing_linkage_fields,
      na.rm = TRUE
    ),
    records_with_repeated_marriage_key = sum(
      marriage_key_n > 1L & !missing_linkage_fields,
      na.rm = TRUE
    ),
    records_with_repeated_divorce_key = sum(
      divorce_key_n > 1L & !missing_linkage_fields,
      na.rm = TRUE
    ),
    eligible_marriages = sum(linkage_eligible, na.rm = TRUE),
    registered_divorces_5y = sum(registered_divorce_5y, na.rm = TRUE),
    .by = cohort_year
  )

cohort_rates <- cohort_comparison |>
  filter(linkage_eligible) |>
  summarise(
    registered_divorce_share_5y = mean(
      registered_divorce_5y,
      na.rm = TRUE
    ),
    .by = cohort_year
  ) |>
  left_join(
    cohort_flow,
    by = join_by(cohort_year),
    relationship = "one-to-one"
  ) |>
  arrange(cohort_year)

cohort_2020_reference <- readRDS(
  file.path(path_final, "cohort_2020_final.rds")
) |>
  filter(primary_link_eligible) |>
  summarise(
    eligible_marriages = n(),
    registered_divorces_5y = sum(
      event_registered_divorce,
      na.rm = TRUE
    )
  )

cohort_2020_comparison <- cohort_rates |>
  filter(cohort_year == 2020L) |>
  select(eligible_marriages, registered_divorces_5y)

if (!identical(cohort_2020_reference, cohort_2020_comparison)) {
  stop(
    "The cohort comparison does not reproduce the validated 2020 result.",
    call. = FALSE
  )
}

prepandemic_summary <- cohort_rates |>
  filter(cohort_year < 2020L) |>
  summarise(
    eligible_marriages = sum(eligible_marriages, na.rm = TRUE),
    registered_divorces_5y = sum(registered_divorces_5y, na.rm = TRUE),
    registered_divorce_share_5y = registered_divorces_5y /
      eligible_marriages
  )

plot_data <- cohort_rates |>
  mutate(
    cohort = factor(cohort_year, levels = COHORT_YEARS),
    focus = if_else(cohort_year == 2020L, "2020", "2015-2019"),
    label = scales::percent(
      registered_divorce_share_5y,
      accuracy = 0.1,
      decimal.mark = ","
    )
  )

# 4. Figure ----
plot_cohort_comparison <- ggplot(
  plot_data,
  aes(
    x = cohort,
    y = registered_divorce_share_5y,
    fill = focus
  )
) +
  geom_col(width = 0.64) +
  geom_text(
    aes(label = label),
    vjust = -0.55,
    size = 3.7,
    colour = quanti_cols[["ink"]]
  ) +
  scale_fill_manual(
    values = c(
      "2015-2019" = quanti_cols[["blue"]],
      "2020" = quanti_cols[["orange"]]
    )
  ) +
  scale_y_continuous(
    labels = scales::percent_format(
      accuracy = 1,
      decimal.mark = ","
    ),
    limits = c(
      0,
      max(plot_data$registered_divorce_share_5y, na.rm = TRUE) * 1.18
    ),
    expand = expansion(mult = c(0, 0))
  ) +
  labs(
    x = "A\u00f1o de inscripci\u00f3n del matrimonio",
    y = "Con divorcio registrado en cinco a\u00f1os"
  ) +
  quanti_theme(base_size = 12) +
  theme(
    legend.position = "none",
    plot.margin = margin(8, 18, 8, 12)
  )

# 5. Export ----
saveRDS(
  cohort_comparison,
  file.path(path_final, "cohort_comparison_2015_2020.rds")
)

write_csv(
  cohort_rates,
  file.path(path_tables, "tab_cohort_five_year_divorce.csv")
)

write_csv(
  prepandemic_summary,
  file.path(path_tables, "tab_prepandemic_cohort_summary.csv")
)

ggsave(
  filename = file.path(
    path_graphs,
    "fig_cohort_five_year_divorce.png"
  ),
  plot = plot_cohort_comparison,
  width = quanti_figure_width,
  height = quanti_figure_height,
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(
    path_graphs,
    "fig_cohort_five_year_divorce.svg"
  ),
  plot = plot_cohort_comparison,
  width = quanti_figure_width,
  height = quanti_figure_height,
  device = grDevices::svg,
  bg = "white"
)

invisible(sessionInfo())

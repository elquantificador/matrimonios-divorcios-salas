# ============================================================
# Survival outputs
# Author: OpenAI Codex
# Purpose: Export Kaplan-Meier outputs and descriptive group
#          comparisons for the rebuilt 2020 marriage cohort
# Inputs:  Final cohort file
# Outputs: Survival charts, statistical result tables and the monthly
#          Kaplan-Meier curves (tab_km_curves.csv)
# ============================================================

# 0. Setup ----
# set.seed(42)
library(dplyr)
library(ggplot2)
library(readr)
library(stringr)
library(survival)
library(survminer)
library(tibble)
source(
  here::here("code", "functions", "plot_style.R"),
  encoding = "UTF-8"
)

path_final <- here::here("data", "final")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")
FOLLOWUP_YEARS <- 5
overall_plot_limits <- c(0, 0.06)
children_plot_limits <- c(0, 0.065)
prior_status_plot_limits <- c(0, 0.08)
five_year_plot_limits <- c(0, 0.08)
followup_plot_max <- 5.8

cohort <- readRDS(file.path(path_final, "cohort_2020_final.rds"))

analysis_cohort <- cohort |>
  filter(primary_link_eligible) |>
  filter(
    !is.na(followup_years),
    followup_years >= 0,
    followup_years <= FOLLOWUP_YEARS
  )

analysis_children <- analysis_cohort |>
  filter(!is.na(children_group)) |>
  mutate(
    children_group = factor(
      children_group,
      levels = c("0 hijos", "1 hijo", "2 hijos", "3 hijos", "4 o más hijos")
    )
  )

analysis_prior_status <- analysis_cohort |>
  filter(!is.na(either_previously_divorced)) |>
  mutate(
    prior_status = factor(
      either_previously_divorced,
      levels = c(
        "Ambas personas solteras",
        "Al menos una persona divorciada"
      )
    )
  )

# 1. Load Data ----
km_overall <- survfit(Surv(followup_years, event_registered_divorce) ~ 1, data = analysis_cohort)
km_children <- survfit(Surv(followup_years, event_registered_divorce) ~ children_group, data = analysis_children)
km_prior_status <- survfit(
  Surv(followup_years, event_registered_divorce) ~ prior_status,
  data = analysis_prior_status
)

# 2. Clean / Transform ----
logrank_children <- survdiff(
  Surv(followup_years, event_registered_divorce) ~ children_group,
  data = analysis_children
)

logrank_prior_status <- survdiff(
  Surv(followup_years, event_registered_divorce) ~ prior_status,
  data = analysis_prior_status
)

logrank_table <- tibble(
  comparison = c(
    "children_group",
    "either_previously_divorced"
  ),
  chisq = c(
    unname(logrank_children$chisq),
    unname(logrank_prior_status$chisq)
  ),
  df = c(
    length(logrank_children$n) - 1,
    length(logrank_prior_status$n) - 1
  ),
  p_value = c(
    1 - pchisq(logrank_children$chisq, df = length(logrank_children$n) - 1),
    1 - pchisq(
      logrank_prior_status$chisq,
      df = length(logrank_prior_status$n) - 1
    )
  )
)

children_five_year_summary <- summary(km_children, times = FOLLOWUP_YEARS)
prior_status_five_year_summary <- summary(km_prior_status, times = FOLLOWUP_YEARS)

children_five_year_estimates <- tibble(
  dimension = "Hijos reconocidos",
  group = str_remove(
    as.character(children_five_year_summary$strata),
    "^[^=]+="
  ),
  group_n = as.integer(km_children$n),
  estimate = 1 - children_five_year_summary$surv,
  conf_low = 1 - children_five_year_summary$upper,
  conf_high = 1 - children_five_year_summary$lower
)

prior_status_five_year_estimates <- tibble(
  dimension = "Divorcio previo",
  group = str_remove(
    as.character(prior_status_five_year_summary$strata),
    "^[^=]+="
  ),
  group_n = as.integer(km_prior_status$n),
  estimate = 1 - prior_status_five_year_summary$surv,
  conf_low = 1 - prior_status_five_year_summary$upper,
  conf_high = 1 - prior_status_five_year_summary$lower
)

five_year_table <- bind_rows(
  children_five_year_estimates,
  prior_status_five_year_estimates
) |>
  mutate(
    dimension = factor(
      dimension,
      levels = c("Hijos reconocidos", "Divorcio previo")
    ),
    label = scales::percent(
      estimate,
      accuracy = 0.1,
      decimal.mark = ","
    ),
    group = factor(
      group,
      levels = c(
        "0 hijos",
        "1 hijo",
        "2 hijos",
        "3 hijos",
        "4 o más hijos",
        "Al menos una persona divorciada",
        "Ambas personas solteras"
      )
    )
  )

children_end_labels <- five_year_table |>
  filter(dimension == "Hijos reconocidos") |>
  mutate(
    annotation = case_when(
      group == "4 o más hijos" ~ paste0("4+ hijos: ", label),
      TRUE ~ paste0(group, ": ", label)
    )
  )

prior_status_end_labels <- five_year_table |>
  filter(dimension == "Divorcio previo") |>
  mutate(
    annotation = case_when(
      group == "Ambas personas solteras" ~ paste0(
        "Ambas solteras\n",
        label
      ),
      TRUE ~ paste0("Divorcio previo\n", label)
    )
  )

overall_summary <- summary(km_overall, times = 1:FOLLOWUP_YEARS)
overall_survival <- tibble(
  year = overall_summary$time,
  marriages_at_risk = overall_summary$n.risk,
  divorces_during_interval = overall_summary$n.event,
  survival_estimate = overall_summary$surv,
  registered_divorce_estimate = 1 - overall_summary$surv,
  registered_divorce_conf_low = 1 - overall_summary$upper,
  registered_divorce_conf_high = 1 - overall_summary$lower
)

# The interactive charts on the site redraw the three Kaplan-Meier curves
# from these values: the cumulative share with a registered divorce, read
# at the end of each month of follow-up.

km_grid <- seq(0, FOLLOWUP_YEARS, by = 1 / 12)
overall_curve <- summary(km_overall, times = km_grid, extend = TRUE)
children_curve <- summary(km_children, times = km_grid, extend = TRUE)
prior_status_curve <- summary(km_prior_status, times = km_grid, extend = TRUE)

km_curves <- bind_rows(
  tibble(
    chart = "overall",
    group = "Todos los matrimonios",
    time = overall_curve$time,
    estimate = 1 - overall_curve$surv,
    conf_low = 1 - overall_curve$upper,
    conf_high = 1 - overall_curve$lower
  ),
  tibble(
    chart = "children",
    group = str_remove(as.character(children_curve$strata), "^[^=]+="),
    time = children_curve$time,
    estimate = 1 - children_curve$surv,
    conf_low = 1 - children_curve$upper,
    conf_high = 1 - children_curve$lower
  ),
  tibble(
    chart = "prior_status",
    group = str_remove(as.character(prior_status_curve$strata), "^[^=]+="),
    time = prior_status_curve$time,
    estimate = 1 - prior_status_curve$surv,
    conf_low = 1 - prior_status_curve$upper,
    conf_high = 1 - prior_status_curve$lower
  )
)

overall_five_year <- overall_survival |>
  filter(year == FOLLOWUP_YEARS) |>
  mutate(
    label = scales::percent(
      registered_divorce_estimate,
      accuracy = 0.1,
      decimal.mark = ","
    )
  )

km_args <- list(
  censor = FALSE,
  break.time.by = 1,
  xlim = c(0, followup_plot_max),
  fun = "event",
  surv.scale = "percent",
  size = 0.8,
  ggtheme = quanti_theme(base_size = 12),
  tables.theme = quanti_risk_table_theme,
  font.x = c(12, "plain", "grey20"),
  font.y = c(12, "plain", "grey20"),
  font.tickslab = c(12, "plain", "grey20")
)

# 3. Analysis ----
plot_overall <- do.call(
  ggsurvplot,
  c(
    list(
      fit = km_overall,
      data = analysis_cohort,
      conf.int = TRUE,
      conf.int.fill = quanti_cols[["blue_light"]],
      conf.int.alpha = 0.22,
      risk.table = FALSE,
      legend = "none",
      ylim = overall_plot_limits,
      xlab = "Años desde la inscripción",
      ylab = "Matrimonios con un divorcio registrado",
      palette = quanti_cols[["blue"]],
      legend.title = NULL
    ),
    km_args
  )
)

plot_children <- do.call(
  ggsurvplot,
  c(
    list(
      fit = km_children,
      data = analysis_children,
      conf.int = FALSE,
      risk.table = FALSE,
      legend = "none",
      ylim = children_plot_limits,
      xlab = "Años desde la inscripción",
      ylab = "Matrimonios con un divorcio registrado",
      palette = quanti_palette_children,
      legend.title = NULL
    ),
    km_args
  )
)

plot_prior_status <- do.call(
  ggsurvplot,
  c(
    list(
      fit = km_prior_status,
      data = analysis_prior_status,
      conf.int = FALSE,
      risk.table = FALSE,
      legend = "none",
      ylim = prior_status_plot_limits,
      xlab = "Años desde la inscripción",
      ylab = "Matrimonios con un divorcio registrado",
      palette = quanti_palette_binary,
      legend.title = NULL
    ),
    km_args
  )
)

plot_five_year <- ggplot(five_year_table, aes(x = estimate, y = group)) +
  geom_segment(aes(x = conf_low, xend = conf_high, yend = group), colour = quanti_cols[["blue_light"]], linewidth = 1.15) +
  geom_point(colour = quanti_cols[["blue"]], size = 2.8) +
  geom_text(aes(label = label), hjust = -0.15, size = 3.4, colour = quanti_cols[["ink"]]) +
  facet_grid(dimension ~ ., scales = "free_y", space = "free_y") +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1, decimal.mark = ","),
    limits = five_year_plot_limits,
    breaks = seq(0, 0.08, 0.02)
  ) +
  labs(
    x = "Matrimonios con un divorcio registrado",
    y = NULL
  ) +
  coord_cartesian(clip = "off") +
  quanti_theme(base_size = 12) +
  theme(
    panel.spacing.y = unit(1.1, "lines"),
    plot.margin = margin(10, 28, 10, 10),
    strip.background = element_blank(),
    strip.text = element_text(
      colour = "grey20",
      face = "bold",
      size = 12,
      hjust = 0
    )
  )

plot_overall$plot <- plot_overall$plot +
  geom_text(
    data = overall_five_year,
    aes(
      x = 5.05,
      y = registered_divorce_estimate,
      label = label
    ),
    hjust = 0,
    size = 3.8,
    colour = quanti_cols[["blue"]],
    inherit.aes = FALSE
  ) +
  theme(plot.margin = margin(8, 40, 8, 12))

plot_children$plot <- plot_children$plot +
  geom_text(
    data = children_end_labels,
    aes(x = 5.05, y = estimate, label = annotation),
    colour = quanti_palette_children,
    hjust = 0,
    size = 3.4,
    inherit.aes = FALSE
  ) +
  theme(plot.margin = margin(8, 165, 8, 12))

plot_prior_status$plot <- plot_prior_status$plot +
  geom_text(
    data = prior_status_end_labels,
    aes(x = 5.05, y = estimate, label = annotation),
    colour = quanti_palette_binary,
    hjust = 0,
    size = 3.4,
    inherit.aes = FALSE
  ) +
  theme(plot.margin = margin(8, 125, 8, 12))

# 4. Export ----
ggsave(
  filename = file.path(path_graphs, "fig_km_overall.png"),
  plot = plot_overall$plot,
  width = quanti_figure_width,
  height = quanti_figure_height,
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_km_overall.svg"),
  plot = plot_overall$plot,
  width = quanti_figure_width,
  height = quanti_figure_height,
  device = grDevices::svg,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_km_children.png"),
  plot = plot_children$plot,
  width = quanti_figure_width,
  height = quanti_figure_height,
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_km_children.svg"),
  plot = plot_children$plot,
  width = quanti_figure_width,
  height = quanti_figure_height,
  device = grDevices::svg,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_km_prior_status.png"),
  plot = plot_prior_status$plot,
  width = quanti_figure_width,
  height = quanti_figure_height,
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_km_prior_status.svg"),
  plot = plot_prior_status$plot,
  width = quanti_figure_width,
  height = quanti_figure_height,
  device = grDevices::svg,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_five_year_estimates.png"),
  plot = plot_five_year,
  width = 10,
  height = 6,
  dpi = 300,
  bg = "white"
)

ggsave(
  filename = file.path(path_graphs, "fig_five_year_estimates.svg"),
  plot = plot_five_year,
  width = 10,
  height = 6,
  device = grDevices::svg,
  bg = "white"
)

write_csv(logrank_table, file.path(path_tables, "tab_logrank_tests.csv"))
write_csv(five_year_table, file.path(path_tables, "tab_five_year_estimates.csv"))
write_csv(overall_survival, file.path(path_tables, "tab_overall_survival.csv"))
write_csv(km_curves, file.path(path_tables, "tab_km_curves.csv"))
invisible(sessionInfo())


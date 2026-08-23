# ============================================================
# Survival outputs
# Author: OpenAI Codex
# Purpose: Export Kaplan-Meier outputs and descriptive group
#          comparisons for the rebuilt 2020 marriage cohort
# Inputs:  Final cohort file
# Outputs: Survival charts and statistical result tables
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
  here::here("code", "analysis", "00_plot_style.R"),
  encoding = "UTF-8"
)

path_final <- here::here("data", "final")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")
FOLLOWUP_YEARS <- 5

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

analysis_nationality <- analysis_cohort |>
  filter(!is.na(same_nationality)) |>
  mutate(
    same_nationality = factor(
      same_nationality,
      levels = c("Misma nacionalidad", "Diferente nacionalidad")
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
km_nationality <- survfit(Surv(followup_years, event_registered_divorce) ~ same_nationality, data = analysis_nationality)
km_prior_status <- survfit(
  Surv(followup_years, event_registered_divorce) ~ prior_status,
  data = analysis_prior_status
)

# 2. Clean / Transform ----
logrank_nationality <- survdiff(
  Surv(followup_years, event_registered_divorce) ~ same_nationality,
  data = analysis_nationality
)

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
    "same_nationality",
    "children_group",
    "either_previously_divorced"
  ),
  chisq = c(
    unname(logrank_nationality$chisq),
    unname(logrank_children$chisq),
    unname(logrank_prior_status$chisq)
  ),
  df = c(
    length(logrank_nationality$n) - 1,
    length(logrank_children$n) - 1,
    length(logrank_prior_status$n) - 1
  ),
  p_value = c(
    1 - pchisq(logrank_nationality$chisq, df = length(logrank_nationality$n) - 1),
    1 - pchisq(logrank_children$chisq, df = length(logrank_children$n) - 1),
    1 - pchisq(
      logrank_prior_status$chisq,
      df = length(logrank_prior_status$n) - 1
    )
  )
)

five_year_estimates <- function(fit, dimension) {
  fit_summary <- summary(fit, times = FOLLOWUP_YEARS)
  strata <- fit_summary$strata

  tibble(
    dimension = dimension,
    group = if (is.null(strata)) {
      "Total"
    } else {
      str_remove(as.character(strata), "^[^=]+=")
    },
    group_n = as.integer(fit$n),
    estimate = fit_summary$surv,
    conf_low = fit_summary$lower,
    conf_high = fit_summary$upper
  )
}

five_year_table <- bind_rows(
  five_year_estimates(km_children, "Hijos reconocidos"),
  five_year_estimates(km_nationality, "Nacionalidad"),
  five_year_estimates(km_prior_status, "Divorcio previo")
) |>
  mutate(
    dimension = factor(dimension, levels = c("Hijos reconocidos", "Nacionalidad", "Divorcio previo")),
    label = scales::percent(
      estimate,
      accuracy = 0.1,
      decimal.mark = ","
    ),
    group = factor(group, levels = rev(unique(group[order(dimension, estimate)])))
  )

overall_summary <- summary(km_overall, times = 1:FOLLOWUP_YEARS)
overall_survival <- tibble(
  year = overall_summary$time,
  marriages_at_risk = overall_summary$n.risk,
  divorces_during_interval = overall_summary$n.event,
  estimate = overall_summary$surv,
  conf_low = overall_summary$lower,
  conf_high = overall_summary$upper
)

km_args <- list(
  censor = FALSE,
  break.time.by = 1,
  xlim = c(0, FOLLOWUP_YEARS),
  surv.scale = "percent",
  ggtheme = quanti_theme(base_size = 12),
  tables.theme = quanti_risk_table_theme,
  font.title = c(14, "bold", quanti_cols[["ink"]]),
  font.subtitle = c(11, "plain", quanti_cols[["muted"]]),
  font.x = c(11, "bold", quanti_cols[["ink"]]),
  font.y = c(11, "bold", quanti_cols[["ink"]]),
  font.tickslab = c(10, "plain", quanti_cols[["ink"]]),
  risk.table.height = 0.25,
  risk.table.y.text = TRUE,
  risk.table.fontsize = 3.2,
  risk.table.title = "Matrimonios en seguimiento"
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
      ylim = c(0.94, 1),
      xlab = "Años desde la inscripción",
      ylab = "Proporción sin divorcio enlazado",
      title = "Matrimonios sin un divorcio enlazado",
      subtitle = "Cinco años desde la inscripción en 2020",
      palette = quanti_cols[["ink"]],
      legend.title = NULL
    ),
    km_args
  )
)

plot_nationality <- do.call(
  ggsurvplot,
  c(
    list(
      fit = km_nationality,
      data = analysis_nationality,
      conf.int = FALSE,
      risk.table = FALSE,
      legend = "bottom",
      ylim = c(0.90, 1),
      legend.labs = c("Misma nacionalidad", "Diferente nacionalidad"),
      xlab = "Años desde la inscripción",
      ylab = "Proporción sin divorcio enlazado",
      title = "Divorcio enlazado según nacionalidad",
      subtitle = "Comparación descriptiva entre ambos grupos",
      palette = quanti_palette_binary,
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
      legend = "bottom",
      ylim = c(0.90, 1),
      legend.labs = c(
        "0 hijos",
        "1 hijo",
        "2 hijos",
        "3 hijos",
        "4 o más hijos"
      ),
      xlab = "Años desde la inscripción",
      ylab = "Proporción sin divorcio enlazado",
      title = "Divorcio enlazado según hijos reconocidos",
      subtitle = "Los grupos se definen al momento del registro del matrimonio",
      palette = quanti_palette_multi,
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
      legend = "bottom",
      ylim = c(0.90, 1),
      legend.labs = c(
        "Ambas personas solteras",
        "Al menos una persona divorciada"
      ),
      xlab = "Años desde la inscripción",
      ylab = "Proporción sin divorcio enlazado",
      title = "Divorcio enlazado según estado civil anterior",
      subtitle = "Compara parejas solteras con matrimonios que tienen un divorcio previo",
      palette = quanti_palette_binary,
      legend.title = NULL
    ),
    km_args
  )
)

plot_five_year <- ggplot(five_year_table, aes(x = estimate, y = group)) +
  geom_segment(aes(x = conf_low, xend = conf_high, yend = group), colour = quanti_cols[["blue_light"]], linewidth = 1.15) +
  geom_point(colour = quanti_cols[["ink"]], size = 2.8) +
  geom_text(aes(label = label), hjust = -0.15, size = 3.4, colour = quanti_cols[["ink"]]) +
  facet_grid(dimension ~ ., scales = "free_y", space = "free_y") +
  scale_x_continuous(
    labels = scales::percent_format(accuracy = 1, decimal.mark = ","),
    limits = c(0.90, 1.00),
    breaks = seq(0.90, 1.00, 0.02)
  ) +
  labs(
    title = "Proporción sin divorcio enlazado a cinco años, por grupo",
    subtitle = "Cinco años desde la inscripción de los matrimonios de 2020",
    x = "Proporción sin divorcio enlazado",
    y = NULL,
    caption = "Fuente: REMD 2020-2025, INEC. Elaboración propia. Las líneas muestran intervalos de confianza de 95%."
  ) +
  coord_cartesian(clip = "off") +
  quanti_theme(base_size = 12) +
  theme(
    panel.spacing.y = unit(1.1, "lines"),
    plot.margin = margin(10, 28, 10, 10)
  )

plot_overall$plot <- plot_overall$plot + labs(caption = "Fuente: REMD 2020-2025, INEC. Elaboración propia.")
plot_nationality$plot <- plot_nationality$plot + labs(caption = "Fuente: REMD 2020-2025, INEC. Elaboración propia.")
plot_children$plot <- plot_children$plot + labs(caption = "Fuente: REMD 2020-2025, INEC. Elaboración propia.")
plot_prior_status$plot <- plot_prior_status$plot + labs(caption = "Fuente: REMD 2020-2025, INEC. Elaboración propia.")

# 4. Export ----
png(file.path(path_graphs, "fig_km_overall.png"), width = 2600, height = 1550, res = 260, bg = "white")
print(plot_overall$plot)
dev.off()

png(file.path(path_graphs, "fig_km_nationality.png"), width = 2600, height = 1550, res = 260, bg = "white")
print(plot_nationality$plot)
dev.off()

png(file.path(path_graphs, "fig_km_children.png"), width = 2600, height = 1550, res = 260, bg = "white")
print(plot_children$plot)
dev.off()

png(file.path(path_graphs, "fig_km_prior_status.png"), width = 2600, height = 1550, res = 260, bg = "white")
print(plot_prior_status$plot)
dev.off()

ggsave(
  filename = file.path(path_graphs, "fig_five_year_estimates.png"),
  plot = plot_five_year,
  width = 8.8,
  height = 6.6,
  dpi = 320,
  bg = "white"
)

write_csv(logrank_table, file.path(path_tables, "tab_logrank_tests.csv"))
write_csv(five_year_table, file.path(path_tables, "tab_five_year_estimates.csv"))
write_csv(overall_survival, file.path(path_tables, "tab_overall_survival.csv"))
invisible(sessionInfo())


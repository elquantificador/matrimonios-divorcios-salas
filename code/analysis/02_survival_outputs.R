# ============================================================
# Survival outputs
# Author: OpenAI Codex
# Purpose: Export Kaplan-Meier and Cox model outputs for the
#          rebuilt 2014 marriage cohort
# Inputs:  Final cohort file
# Outputs: Survival charts and statistical result tables
# ============================================================

# 0. Setup ----
library(broom)
library(dplyr)
library(ggplot2)
library(readr)
library(survival)
library(survminer)
library(tibble)
source(here::here("code", "analysis", "00_plot_style.R"))

path_final <- here::here("data", "final")
path_graphs <- here::here("outputs", "graphs")
path_tables <- here::here("outputs", "tables")

cohort <- readRDS(file.path(path_final, "cohort_2014_final.rds"))

analysis_cohort <- cohort %>%
  filter(analysis_eligible) %>%
  filter(!is.na(followup_years), followup_years >= 0, followup_years <= 5)

analysis_children <- analysis_cohort %>%
  filter(!is.na(children_group)) %>%
  mutate(
    children_group = recode(children_group, "4 o mas hijos" = "4 o más hijos"),
    children_group = factor(children_group, levels = c("0 hijos", "1 hijo", "2 hijos", "3 hijos", "4 o más hijos"))
  )

analysis_nationality <- analysis_cohort %>%
  filter(!is.na(same_nationality)) %>%
  mutate(same_nationality = factor(same_nationality, levels = c("Misma nacionalidad", "Diferente nacionalidad")))

analysis_prior_status <- analysis_cohort %>%
  filter(!is.na(either_previously_divorced)) %>%
  mutate(either_previously_divorced = factor(either_previously_divorced, levels = c("Ninguna persona divorciada", "Al menos una persona divorciada")))

# 1. Load Data ----
km_overall <- survfit(Surv(followup_years, event_registered_divorce) ~ 1, data = analysis_cohort)
km_children <- survfit(Surv(followup_years, event_registered_divorce) ~ children_group, data = analysis_children)
km_nationality <- survfit(Surv(followup_years, event_registered_divorce) ~ same_nationality, data = analysis_nationality)
km_prior_status <- survfit(Surv(followup_years, event_registered_divorce) ~ either_previously_divorced, data = analysis_prior_status)

# 2. Clean / Transform ----
cox_data <- analysis_cohort %>%
  filter(!is.na(children_group), !is.na(same_nationality), !is.na(either_previously_divorced), !is.na(age_gap_abs))

cox_model <- coxph(
  Surv(followup_years, event_registered_divorce) ~
    children_group +
    same_nationality +
    either_previously_divorced +
    age_gap_abs,
  data = cox_data
)

logrank_nationality <- survdiff(
  Surv(followup_years, event_registered_divorce) ~ same_nationality,
  data = analysis_nationality
)

logrank_children <- survdiff(
  Surv(followup_years, event_registered_divorce) ~ children_group,
  data = analysis_children
)

tidy_cox <- broom::tidy(cox_model, exponentiate = TRUE, conf.int = TRUE)

logrank_table <- tibble(
  comparison = c("same_nationality", "children_group"),
  chisq = c(unname(logrank_nationality$chisq), unname(logrank_children$chisq)),
  df = c(length(logrank_nationality$n) - 1, length(logrank_children$n) - 1),
  p_value = c(
    1 - pchisq(logrank_nationality$chisq, df = length(logrank_nationality$n) - 1),
    1 - pchisq(logrank_children$chisq, df = length(logrank_children$n) - 1)
  )
)

five_year_estimates <- function(fit, dimension) {
  fit_summary <- summary(fit, times = 5)
  strata <- fit_summary$strata

  tibble(
    dimension = dimension,
    group = if (is.null(strata)) "Total" else sub("^[^=]+=", "", as.character(strata)),
    estimate = fit_summary$surv,
    conf_low = fit_summary$lower,
    conf_high = fit_summary$upper
  )
}

five_year_table <- bind_rows(
  five_year_estimates(km_children, "Hijos reconocidos"),
  five_year_estimates(km_nationality, "Nacionalidad"),
  five_year_estimates(km_prior_status, "Divorcio previo")
) %>%
  mutate(
    dimension = factor(dimension, levels = c("Hijos reconocidos", "Nacionalidad", "Divorcio previo")),
    label = scales::percent(estimate, accuracy = 0.1),
    group = factor(group, levels = rev(unique(group[order(dimension, estimate)])))
  )

km_args <- list(
  censor = FALSE,
  break.time.by = 1,
  xlim = c(0, 5),
  ylim = c(0, 1),
  surv.scale = "percent",
  risk.table = TRUE,
  risk.table.height = 0.23,
  risk.table.y.text = FALSE,
  legend = "bottom",
  ggtheme = quanti_theme(base_size = 12),
  tables.theme = quanti_table_theme(base_size = 10),
  font.title = c(15, "bold", quanti_cols[["ink"]]),
  font.subtitle = c(11, "plain", quanti_cols[["muted"]]),
  font.x = c(11, "bold", quanti_cols[["ink"]]),
  font.y = c(11, "bold", quanti_cols[["ink"]]),
  font.tickslab = c(10, "plain", quanti_cols[["ink"]]),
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
      xlab = "Años desde 2014",
      ylab = "Proporción sin divorcio enlazado",
      title = "Proporción de matrimonios de 2014 sin divorcio enlazado",
      subtitle = "Cohorte con llaves únicas y fechas completas",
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
      xlab = "Años desde 2014",
      ylab = "Proporción sin divorcio enlazado",
      title = "Proporción sin divorcio enlazado por nacionalidad",
      subtitle = "Comparación entre parejas de misma y diferente nacionalidad",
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
      xlab = "Años desde 2014",
      ylab = "Proporción sin divorcio enlazado",
      title = "Proporción sin divorcio enlazado por hijos reconocidos",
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
      xlab = "Años desde 2014",
      ylab = "Proporción sin divorcio enlazado",
      title = "Proporción sin divorcio enlazado por antecedente de divorcio",
      subtitle = "Distingue si al menos una persona ya había estado divorciada",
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
  scale_x_continuous(labels = scales::percent_format(accuracy = 1), limits = c(0.90, 1.00), breaks = seq(0.90, 1.00, 0.02)) +
  labs(
    title = "Proporción sin divorcio enlazado a cinco años, por grupo",
    subtitle = "Estimaciones para matrimonios inscritos en 2014 y divorcios enlazados hasta 2019",
    x = "Proporción sin divorcio enlazado",
    y = NULL,
    caption = "Fuente: REMD 2014-2019, INEC. Elaboración propia. Las líneas muestran intervalos de confianza de 95%."
  ) +
  coord_cartesian(clip = "off") +
  quanti_theme(base_size = 12) +
  theme(
    panel.spacing.y = unit(1.1, "lines"),
    plot.margin = margin(10, 28, 10, 10)
  )

plot_overall$plot <- plot_overall$plot + labs(caption = "Fuente: REMD 2014-2019, INEC. Elaboración propia.")
plot_nationality$plot <- plot_nationality$plot + labs(caption = "Fuente: REMD 2014-2019, INEC. Elaboración propia.")
plot_children$plot <- plot_children$plot + labs(caption = "Fuente: REMD 2014-2019, INEC. Elaboración propia.")
plot_prior_status$plot <- plot_prior_status$plot + labs(caption = "Fuente: REMD 2014-2019, INEC. Elaboración propia.")

# 4. Export ----
png(file.path(path_graphs, "fig_km_overall.png"), width = 2600, height = 1850, res = 260, bg = "white")
print(plot_overall)
dev.off()

png(file.path(path_graphs, "fig_km_nationality.png"), width = 2600, height = 1850, res = 260, bg = "white")
print(plot_nationality)
dev.off()

png(file.path(path_graphs, "fig_km_children.png"), width = 2600, height = 1850, res = 260, bg = "white")
print(plot_children)
dev.off()

png(file.path(path_graphs, "fig_km_prior_status.png"), width = 2600, height = 1850, res = 260, bg = "white")
print(plot_prior_status)
dev.off()

ggsave(
  filename = file.path(path_graphs, "fig_five_year_estimates.png"),
  plot = plot_five_year,
  width = 8.8,
  height = 6.6,
  dpi = 320,
  bg = "white"
)

write_csv(tidy_cox, file.path(path_tables, "tab_cox_model.csv"))
write_csv(logrank_table, file.path(path_tables, "tab_logrank_tests.csv"))
write_csv(five_year_table, file.path(path_tables, "tab_five_year_estimates.csv"))


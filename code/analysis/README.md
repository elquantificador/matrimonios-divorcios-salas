# Analysis

## Propósito

Cálculos, tablas y figuras del artículo.

## Contenido

- `01_descriptive_outputs.R`: registros anuales 2015-2025 y edades de la cohorte.
- `02_survival_outputs.R`: curvas de Kaplan-Meier, estimaciones a cinco años y pruebas log-rank.
- `03_compare_cohorts.R`: divorcio a cinco años de las cohortes 2015 a 2020.
- `04_export_observable_json.R`: escribe en `outputs/observable/` los datos de los gráficos interactivos 1 y 3 del sitio.

## Convención de nombres

`NN_verbo_descripcion.R`, en el orden de `MASTER.R`.

## Dependencias

Lee `data/final/cohort_2020_final.rds`, `data/raw/` y `code/functions/plot_style.R`.

# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** ¿Qué pasó con los matrimonios de la pandemia?
- **Autoría:** Christian Salas Márquez
- **Fecha de publicación:** 2026-09-16
- **Artículo publicado:** https://elquantificador.org/post/valores/matrimonios-pandemia-ecuador-cinco-anos-despues/
- **Categoría:** Valores y comportamiento
- **Edición:** Julio-Diciembre 2026

## Estado

Publicado el 2026-09-16; el sitio registra una actualización el 2026-10-01. El
título publicado es "¿Qué pasó con los matrimonios de la pandemia?"; el campo
Título conserva el nombre del repositorio.

## Pregunta y alcance

El artículo pregunta cuántos de los matrimonios inscritos en Ecuador en 2020
registraron un divorcio antes de cumplir cinco años. Sigue a 34.990 matrimonios
de 2020 enlazados con los registros de divorcio 2020 a 2025 del Registro
Estadístico de Matrimonios y Divorcios (REMD) del INEC; 1.714 aparecen con un
divorcio en ese plazo (4,9 %). La cobertura es nacional, la unidad de análisis
es el matrimonio inscrito y el seguimiento se compara con las cohortes de
matrimonios de 2015 a 2019.

## Requisitos

- R 4.5.x, según el README anterior; la versión exacta queda en
  `outputs/tables/session_info.txt` al ejecutar `MASTER.R`.
- Paquetes de R: dplyr, forcats, ggplot2, ggpointdensity, haven, here,
  lubridate, purrr, readr, scales, stringr, survival, survminer, tibble.
  `MASTER.R` se detiene con la lista de los que falten.

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Registro Estadístico de Matrimonios y Divorcios (REMD), archivos de matrimonios (EMA) y divorcios (EDV) en formato SPSS | INEC, catálogo ANDA | 2015 a 2023 y 2025 (un par de archivos por año) | Descarga automática desde `anda.inec.gob.ec` | `code/cleaning/01_download_raw_data.R` |
| REMD 2024, archivos de matrimonios (EMA) y divorcios (EDV) en formato SPSS | INEC, BIINEC (catálogo 1134) | 2024 | Manual: BIINEC entrega el archivo en una sesión interactiva | `code/cleaning/01_download_raw_data.R` (verifica el archivo) |

Para el REMD 2024, descarga los archivos desde
https://anda.inec.gob.ec/anda5/index.php/catalog/1134 y guárdalos en
`data/raw/source_archives/` como `edv_2024.zip` (divorcios) y
`remd_2024_spss.zip` (matrimonios), los nombres que el script espera. Los
identificadores de catálogo y las rutas de descarga de cada año quedan en
`data/intermediate/raw_file_inventory.csv` y en `documentation/fuentes.csv`.

## Salidas

- `data/final/cohort_2020_final.rds` y `.csv`: cohorte de matrimonios de 2020
  con el enlace a divorcios (no se versionan).
- `outputs/tables/tab_linkage_audit.csv`, `tab_linkage_strategy_summary.csv`,
  `tab_linkage_collisions.csv`: auditoría del enlace entre matrimonios y
  divorcios.
- `outputs/tables/tab_cohort_flow.csv` y `tab_analysis_summary.csv`: flujo de la
  cohorte y resumen (34.990 matrimonios, 1.714 divorcios enlazados).
- `outputs/tables/tab_annual_records_2015_2025.csv` y
  `tab_children_event_summary.csv`: registros anuales y eventos según hijos.
- `outputs/tables/tab_overall_survival.csv`, `tab_five_year_estimates.csv` y
  `tab_logrank_tests.csv`: curva de supervivencia, estimaciones a cinco años y
  pruebas log-rank.
- `outputs/tables/tab_cohort_five_year_divorce.csv` y
  `tab_prepandemic_cohort_summary.csv`: divorcio a cinco años por cohorte
  2015 a 2020.
- `outputs/tables/session_info.txt`: versiones de R y paquetes de la última
  ejecución.
- `outputs/graphs/fig_records_2015_2025`, `fig_age_hex_2020_cohort`,
  `fig_km_overall`, `fig_km_children`, `fig_km_prior_status`,
  `fig_five_year_estimates` y `fig_cohort_five_year_divorce` (`.png` y `.svg`):
  registros anuales, edades de las parejas, curvas de Kaplan-Meier y
  comparación de cohortes.
- `report/article/articulo_final.md` y `.docx`: texto del artículo; la nota
  metodológica está en `report/nota/`.

## Cómo replicar en este repositorio

Este repositorio ya tiene `MASTER.R`, que es el único punto de entrada.

1. Clona el repositorio y ábrelo desde su raíz (el archivo `.here` fija la
   raíz del proyecto).
2. Instala los paquetes de la sección Requisitos; `MASTER.R` se detiene con un
   mensaje si falta alguno.
3. Si vas a reproducir el REMD 2024, coloca antes en
   `data/raw/source_archives/` los archivos `edv_2024.zip` y
   `remd_2024_spss.zip` (descarga manual desde BIINEC).
4. Ejecuta `Rscript --vanilla MASTER.R`. En orden, descarga y extrae los
   archivos SPSS a `data/raw/` (`01_download_raw_data.R`), valida los insumos
   (`00_check.R`), construye la cohorte de 2020 y el enlace
   (`02_build_cohort.R`), genera los resultados descriptivos
   (`01_descriptive_outputs.R`), los de supervivencia
   (`02_survival_outputs.R`) y la comparación de cohortes
   (`03_compare_cohorts.R`), y guarda `outputs/tables/session_info.txt`.
5. Revisa las tablas en `outputs/tables/` y las figuras en `outputs/graphs/`.

Los archivos de `data/raw/`, `data/intermediate/` y `data/final/` no se
versionan; se regeneran con el paso 4.

## README anterior

Texto del README de este repositorio antes de adoptar el README estándar,
conservado sin cambios de contenido para no perder información.

### Matrimonios y divorcios en Ecuador

#### Overview

This repository follows the marriages registered in Ecuador in 2020 through the REMD divorce records published from 2020 to 2025. The goal is to rebuild the linkage, the charts, and the survival analysis from code rather than from one long article file.

#### How to Replicate

1. Clone the repository.
2. Open the project from the repository root.
3. Run `Rscript --vanilla MASTER.R`.

The pipeline verifies the required REMD inputs, prepares an analysis-ready cohort, and exports tables, figures, linkage diagnostics, and the R session information used for the rebuild.

#### Current Scope

- Cohort: marriages registered in 2020.
- Follow-up window: five years from each marriage registration date.
- Event: a divorce registration linked to the marriage within that window.
- Core outputs:
  - linkage audit tables;
  - a registration-to-registration linkage audit;
  - descriptive charts for the 2020 cohort;
  - Kaplan-Meier curves with enlarged y-axes for visual comparison; the overall curve includes a confidence band;
  - five-year group estimates and log-rank comparisons.

#### Software & Versions

- R 4.5.x
- Packages must be installed before running the analysis. The master script stops with a clear list if any are missing.
- `outputs/tables/session_info.txt` records the R and package versions used for the latest rebuild.

#### Data Access

The raw files come from the official INEC ANDA and BIINEC catalogs located through EcuDataMCP. This repository does not commit raw `.sav` files by default. The cleaning pipeline downloads and extracts the public archives into `data/raw/`; the 2024 divorce archive is kept locally because BIINEC serves it through an interactive download session.

#### Repository Map

- `report/article/articulo_final.md`: final article with the corrected results and Salas's original narrative structure.
- `report/article/articulo_final.docx`: Word equivalent of the final article.
- `report/article/archive/`: preserved historical article sources and the retired HTML rendering; these are not used by the pipeline.
- `report/nota/nota_metodologica_ecudatamcp.md`: methodological note describing the public-data discovery and analysis workflow.
- `report/nota/nota_metodologica_ecudatamcp.docx`: Word equivalent of the methodological note.
- `MASTER.R`: single entry point for the full rebuild.
- `code/`: data preparation and analysis scripts.
- `data/`: raw, intermediate, and final datasets.
- `outputs/`: exported figures and tables.
- `documentation/`: notes on variables, assumptions, and source structure.

#### Linkage design and limitation

The primary linkage uses the exact marriage date and an order-independent pair made from each partner's sex and date of birth. It accepts only one-to-one matches and excludes combinations repeated in either source. Follow-up starts on the marriage registration date and ends on the divorce registration date, so both ends of the clock use comparable administrative fields. Every eligible marriage is observed for exactly five years.

The exact marriage date must agree between the marriage and divorce files. This added condition makes the linkage stricter than matching on dates of birth alone.

The linkage combination is not a common administrative identifier. Data-entry errors can hide a real link, and unrelated couples can share the same values by chance. The analysis therefore measures registered divorces that this procedure links within five years. It does not measure separations, unregistered events, or complete relationship duration.

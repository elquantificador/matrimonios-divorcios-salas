# Ficha del artículo

Completa esta ficha al crear el repositorio y mantenla al día. Es el único
lugar con datos propios del artículo; el README es igual en todos los
repositorios.

## Identificación

- **Título:** ¿Qué pasó con los matrimonios de la pandemia?
- **Autoría:** Christian Salas Márquez
- **Fecha de publicación:** 2026-09-16
- **Artículo publicado:** <https://elquantificador.org/post/valores/matrimonios-pandemia-ecuador-cinco-anos-despues/>
- **Categoría:** Valores y comportamiento
- **Edición:** Julio-Diciembre 2026

## Estado

Publicado el 2026-09-16; el sitio registra una actualización el 2026-10-01.
`article/index.md` guarda el texto tal como salió en el sitio y
`pdf/articulos/2026-09-16-matrimonios.pdf` es su PDF.

## Pregunta y alcance

El artículo pregunta cuántos de los matrimonios inscritos en Ecuador en 2020
registraron un divorcio antes de cumplir cinco años. Sigue a 34.990 matrimonios
de 2020 enlazados con los registros de divorcio 2020 a 2025 del Registro
Estadístico de Matrimonios y Divorcios (REMD) del INEC; 1.714 aparecen con un
divorcio en ese plazo (4,9 %). La cobertura es nacional, la unidad de análisis
es el matrimonio inscrito y el seguimiento se compara con las cohortes de
matrimonios de 2015 a 2019. El enlace usa la fecha exacta del matrimonio y el
par de sexo y fecha de nacimiento de los cónyuges; no es un identificador
administrativo común (ver la sección del README anterior).

## Requisitos

- R 4.5.x; la versión exacta queda en `outputs/tables/session_info.txt` al
  ejecutar `MASTER.R`.
- Paquetes de R: dplyr, forcats, ggplot2, ggpointdensity, haven, here,
  lubridate, purrr, readr, scales, stringr, survival, survminer, tibble.
- `.here` marca la raíz del proyecto para `here::here()`.
- Pasos manuales: los archivos SPSS del REMD (ver Fuentes de datos).

## Fuentes de datos

| Fuente | Institución | Periodo | Acceso | Script |
|---|---|---|---|---|
| Registro Estadístico de Matrimonios y Divorcios (REMD), archivos de matrimonios (EMA) y divorcios (EDV) en formato SPSS | INEC, catálogo ANDA | 2015 a 2023 y 2025 (un par de archivos por año) | Descarga automática desde `anda.inec.gob.ec` (ver la nota sobre el bloqueo) | `code/cleaning/00_download_remd.R` |
| REMD 2024, archivos de matrimonios (EMA) y divorcios (EDV) en formato SPSS | INEC, BIINEC (catálogo 1134) | 2024 | Manual: BIINEC entrega el archivo en una sesión interactiva | `code/cleaning/00_download_remd.R` (usa el archivo guardado) |

Para el REMD 2024, descarga los archivos desde
<https://anda.inec.gob.ec/anda5/index.php/catalog/1134> y guárdalos en
`data/raw/source_archives/` como `edv_2024.zip` (divorcios) y
`remd_2024_spss.zip` (matrimonios), los nombres que el script espera. Los
identificadores de catálogo y las rutas de descarga de cada año quedan en
`documentation/fuentes.csv` y, tras la corrida, en
`data/intermediate/raw_file_inventory.csv`.

**Bloqueo de ANDA (2026-11-29).** Desde la red donde se probó la
reestructuración, `anda.inec.gob.ec` respondió `403 Forbidden` a todas las
páginas, incluidas las rutas `catalog/<id>/download/<id>` que usa el script.
Si te pasa lo mismo, descarga a mano desde un navegador cada archivo de
`documentation/fuentes.csv` y guárdalo en `data/raw/source_archives/` con el
nombre de la columna `archive_file` de `code/cleaning/00_download_remd.R`
(por ejemplo `ema_2016.zip`, `edv_2016.zip`, `ema_2015.sav`); el script usa
los archivos ya guardados y no vuelve a descargarlos. Los datos crudos no se
versionan, así que sin ellos `MASTER.R` se detiene en el primer paso.

## Cómo replicar

`Rscript MASTER.R` corre, cada uno en su propio entorno:

1. `code/cleaning/00_download_remd.R`: descarga y extrae los archivos SPSS a
   `data/raw/`.
2. `code/cleaning/01_check_raw_files.R`: comprueba que estén los 22 archivos.
3. `code/cleaning/02_build_cohort.R`: construye la cohorte de 2020 y el enlace.
4. `code/analysis/01_descriptive_outputs.R`: resultados descriptivos.
5. `code/analysis/02_survival_outputs.R`: resultados de supervivencia.
6. `code/analysis/03_compare_cohorts.R`: comparación de cohortes.

Al final guarda `outputs/tables/session_info.txt`.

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
- `outputs/graphs/fig_records_2015_2025`, `fig_age_hex_2020_cohort`,
  `fig_km_overall`, `fig_km_children`, `fig_km_prior_status`,
  `fig_five_year_estimates` y `fig_cohort_five_year_divorce` (`.png` y `.svg`):
  registros anuales, edades de las parejas, curvas de Kaplan-Meier y
  comparación de cohortes.
- `article/images/`: copias de cinco figuras del artículo con el mismo nombre
  que en `outputs/graphs/` (el pipeline no las copia).
- Solo una parte de las salidas se versiona; `.gitignore` conserva la lista
  del autor.

## Material archivado

- `documentation/archive/report/article/articulo_final.md` y `.docx`: texto
  final del artículo preparado antes de la publicación; `archive/` guarda los
  borradores originales y el HTML retirado.
- `documentation/archive/report/nota/`: nota metodológica sobre el uso de
  EcuDataMCP.
- `documentation/archive/references.bib` y `citation-es.csl`: bibliografía y
  estilo que usa `articulo_final.md` (rutas relativas `../../`).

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

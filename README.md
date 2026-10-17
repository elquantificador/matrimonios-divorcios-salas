# Matrimonios y divorcios en Ecuador

## Overview

This repository follows the marriages registered in Ecuador in 2020 through the REMD divorce records published from 2020 to 2025. The goal is to rebuild the linkage, the charts, and the survival analysis from code rather than from one long article file.

## How to Replicate

1. Clone the repository.
2. Open the project from the repository root.
3. Run `Rscript --vanilla MASTER.R`.

The pipeline verifies the required REMD inputs, prepares an analysis-ready cohort, and exports tables, figures, linkage diagnostics, and the R session information used for the rebuild.

## Current Scope

- Cohort: marriages registered in 2020.
- Follow-up window: five years from each marriage registration date.
- Event: a divorce registration linked to the marriage within that window.
- Core outputs:
  - linkage audit tables;
  - a registration-to-registration linkage audit;
  - descriptive charts for the 2020 cohort;
  - Kaplan-Meier curves with enlarged y-axes for visual comparison; the overall curve includes a confidence band;
  - five-year group estimates and log-rank comparisons.

## Software & Versions

- R 4.5.x
- Packages must be installed before running the analysis. The master script stops with a clear list if any are missing.
- `outputs/tables/session_info.txt` records the R and package versions used for the latest rebuild.

## Data Access

The raw files come from the official INEC ANDA and BIINEC catalogs located through EcuDataMCP. This repository does not commit raw `.sav` files by default. The cleaning pipeline downloads and extracts the public archives into `data/raw/`; the 2024 divorce archive is kept locally because BIINEC serves it through an interactive download session.

## Repository Map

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

## Linkage design and limitation

The primary linkage uses the exact marriage date and an order-independent pair made from each partner's sex and date of birth. It accepts only one-to-one matches and excludes combinations repeated in either source. Follow-up starts on the marriage registration date and ends on the divorce registration date, so both ends of the clock use comparable administrative fields. Every eligible marriage is observed for exactly five years.

The exact marriage date must agree between the marriage and divorce files. This added condition makes the linkage stricter than matching on dates of birth alone.

The linkage combination is not a common administrative identifier. Data-entry errors can hide a real link, and unrelated couples can share the same values by chance. The analysis therefore measures registered divorces that this procedure links within five years. It does not measure separations, unregistered events, or complete relationship duration.


## Licencias y cómo citar

- **Código:** [MIT](LICENSE).
- **Texto, figuras y tablas:** [CC BY-NC 4.0](LICENSE-content).
- **Datos de terceros:** conservan los términos de su fuente
  ([aviso](DATA-NOTICE.md)).
- **Nombre y logotipos:** todos los derechos reservados.

Las cifras y resultados pueden citarse libremente. Menciona a los autores y a
El Quantificador (LIDE) y enlaza la publicación original. Los usos comerciales
de gráficos, tablas o texto requieren autorización previa:
elquantificador@laboratoriolide.org. Ver también `CITATION.cff`.

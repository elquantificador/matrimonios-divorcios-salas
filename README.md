# Matrimonios y divorcios en Ecuador

## Overview

This repository rebuilds the 2014 marriage cohort analysis from the Ecuador REMD files with a cleaner, reproducible workflow. The goal is to rebuild the linkage, the charts, and the survival analysis from code rather than from one long article file.

## How to Replicate

1. Clone the repository.
2. Open the project from the repository root.
3. Run `MASTER.R`.

The pipeline downloads the required REMD files, prepares an analysis-ready cohort, and exports tables and graphs.

## Current Scope

- Cohort: marriages registered in 2014.
- Follow-up window: divorces observed from 2014 to 2019.
- Core outputs:
  - linkage audit tables;
  - descriptive charts for the 2014 cohort;
  - Kaplan-Meier curves with full y-axis and confidence bands;
  - simple group comparisons and Cox models for selected covariates.

## Software & Versions

- R 4.5.x
- Packages used in the scripts are installed automatically if missing.

## Data Access

The raw files come from the public repository linked in the original draft by Christian Salas. This repository does not commit raw `.sav` files by default. Instead, the cleaning pipeline downloads them into `data/raw/`.

## Repository Map

- `Draft_Articulo3_LIDE_REMD_original.Rmd`: original source draft.
- `REVISION.md`: editorial and technical review of the original draft.
- `REPRODUCIBILIDAD.md`: reproducibility audit and recommendations.
- `MASTER.R`: single entry point for the full rebuild.
- `code/`: data preparation and analysis scripts.
- `data/`: raw, intermediate, and final datasets.
- `outputs/`: exported figures and tables.
- `documentation/`: notes on variables, assumptions, and source structure.

## Important Limitation

The original linkage relies on registration-side marriage records and divorce-side marriage fields that may not line up perfectly. This rebuild makes that limitation explicit and reports linkage rates so the final results stay proportional to what the data can actually support.

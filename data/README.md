# Data

## Purpose

This folder stores the data pipeline from untouched source files to analysis-ready outputs.

## Contents

- `raw/`: downloaded source `.sav` files.
- `intermediate/`: standardized yearly files and linkage diagnostics.
- `final/`: analysis-ready cohort files.

## Naming Convention

Use descriptive file names tied to their role in the pipeline, such as `remd_divorcios_2025_standardized.rds` or `cohort_2020_final.rds`.

## Dependencies

`raw/` is filled by the download script. `intermediate/` is produced by cleaning scripts. `final/` is produced after linkage and variable construction are complete.

# Cleaning

## Propósito

Descarga del REMD y construcción de la cohorte de matrimonios de 2020 enlazada con los divorcios.

## Contenido

- `00_download_remd.R`: descarga los archivos SPSS de matrimonios y divorcios 2015-2025 a `data/raw/` y escribe `data/intermediate/raw_file_inventory.csv`.
- `01_check_raw_files.R`: comprueba que los 22 archivos SPSS estén en `data/raw/`.
- `02_build_cohort.R`: arma la cohorte de 2020, el enlace con los divorcios y las tablas de auditoría.

## Convención de nombres

`NN_verbo_descripcion.R`, en el orden de `MASTER.R`.

## Dependencias

Lee `data/raw/` y escribe `data/intermediate/`, `data/final/` y `outputs/tables/`.

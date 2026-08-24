# Raw data

## Purpose

This folder stores source files exactly as downloaded.

## Contents

Expected files include the annual marriage and divorce files for 2015 to 2025. The full series supports the descriptive comparison; the 2020 marriage file and the 2020 to 2025 divorce files support the cohort analysis.

## Naming Convention

Keep the downloaded file names stable so the scripts can find them without manual edits.

## Dependencies

Files are created by `code/cleaning/01_download_raw_data.R`. Their official INEC catalog identifiers and download routes are written to `data/intermediate/raw_file_inventory.csv`. Do not edit raw files by hand.

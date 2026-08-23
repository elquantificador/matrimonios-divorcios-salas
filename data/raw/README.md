# Raw data

## Purpose

This folder stores source files exactly as downloaded.

## Contents

Expected files include the 2020 marriages file and the 2020 to 2025 divorce files used in the rebuilt cohort analysis.

## Naming Convention

Keep the downloaded file names stable so the scripts can find them without manual edits.

## Dependencies

Files are created by `code/cleaning/01_download_raw_data.R`. Their official INEC catalog identifiers and download routes are written to `data/intermediate/raw_file_inventory.csv`. Do not edit raw files by hand.

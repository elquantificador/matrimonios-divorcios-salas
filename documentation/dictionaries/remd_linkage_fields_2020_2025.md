# REMD linkage fields, 2020-2025

## Purpose

This note documents the fields used to link marriages registered in 2020 with divorce records and to measure five years of administrative follow-up.

## Primary linkage fields

| Standard field | Marriage file | Divorce files | Meaning | Role |
|---|---|---|---|---|
| `registration_date` | `fecha_insc` | — | Date the marriage was registered | Follow-up start and linkage component |
| `marriage_date_reported` | — | `fecha_mat` | Marriage date reported with the divorce | Linkage component |
| `sex_1`, `sex_2` | `sexo_1`, `sexo_2` | `sexo_1`, `sexo_2` | Sex recorded for each partner | Linkage component |
| `birth_1`, `birth_2` | `fecha_nac1`, `fecha_nac2` | `fecha_nac1`, `fecha_nac2` | Date of birth of each partner | Linkage component |
| `divorce_registration_date` | — | `fecha_insc` | Date the divorce was entered in the marriage record | Follow-up end when linked |

The primary key combines the exact marriage date with an order-independent pair of sex and birth-date values. A link is accepted only if the full key occurs once in the marriage cohort and once across the 2020-2025 divorce files.

## Follow-up rule

Follow-up starts on the marriage registration date. A linked divorce counts as an event when its registration date falls on or after that date and no later than the marriage's fifth anniversary. Otherwise, the marriage is censored at five years.

## Interpretation

The published files do not contain a shared marriage identifier. The composite key is therefore an approximation. Missing fields, transcription differences, and repeated combinations can hide a real divorce. The results count divorces linked by this rule, not every separation or divorce experienced by the cohort.

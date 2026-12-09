# Data Overview

---
title: Data Overview
---

## Data Sources

Our project uses publicly available police records from the
[Berkeley Police Transparency Hub](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/).

We examine three main types of recorded police activity:
calls for service, police stops, and arrests. Each dataset
provides a different perspective on police activity in Berkeley.

We also use geographic boundary files to support the
geographic analyses.

## Main Datasets

::::{grid} 1 1 3 3

:::{card} Calls for Service

Contains recorded incidents, timestamps, call categories,
sources, dispositions, and geographic information.

Used to examine temporal patterns, geographic distributions,
category composition, and year-to-year stability.

[Data Source](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/cfs-stats)
:::

:::{card} Police Stop Data

Contains recorded police stops, dates, times, stop identifiers,
and geographic information.

Used to compare temporal and geographic patterns between
calls for service and police stops.

[Data Source](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/stop-data)
:::

:::{card} Arrest Records

Contains arrest identifiers, dates, arrest types,
statutes, and charge descriptions.

Used to examine the composition of recorded charges
and differences across arrest types.

[Data Source](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/crimes)
:::

::::

## Study Periods

The four research sections use different study periods
depending on their research questions and available data.

| Research Section | Dataset | Study Period |
| --- | --- | --- |
| A. Temporal Patterns | Calls for Service and Police Stops | 2024–2025 |
| B. Geographic Distribution | Calls for Service and Police Stops | 2025 |
| C. Category Composition | Calls for Service | 2016–2021 |
| C. Category Composition | Arrest Records | October 31–November 25, 2026 |
| D. Year-to-Year Stability | Calls for Service | 2021–2025 |
| D. Year-to-Year Stability | Calls for Service and Police Stops | 2024–2025 |

The study periods are selected according to the objectives
of each analysis. The arrest records cover a shorter period
and are analyzed separately from calls for service.

## Raw Data

The original datasets are preserved without modification
to support reproducibility.

### Shared Datasets

| File | Description |
| --- | --- |
| `data/raw/callsforservice_csv.csv` | Calls for Service records used in Parts A, B, and D |
| `data/raw/Berkeley_PD_Stop_Data_2024-Current.csv` | Police stop records used in Parts A, B, and D |
| `data/raw/berkeley_city_boundary.geojson` | Berkeley city boundary |
| `data/raw/berkeley_area_zcta_2020.geojson` | 2020 Census ZIP Code Tabulation Area boundaries |

### Category Composition Datasets

Part C uses separate snapshots of calls for service
and arrest records.

| File | Raw Records | Available Dates |
| --- | ---: | --- |
| `data/Category/raw/callsforservice_pst_15-19.csv` | 429,619 | January 1, 2016–December 30, 2021 |
| `data/Category/raw/Arrests_Log.csv` | 176 | October 31–November 25, 2026 |

The actual date coverage of the historical Calls for Service
dataset was determined by inspecting the recorded dates,
rather than relying on its filename.

## Data Preparation

Although the research sections share some original datasets,
each section applies cleaning procedures appropriate to
its research questions.

### A. Temporal Patterns

The temporal analysis focuses on when recorded police
activity occurs.

The main preparation steps include:

- Converting Calls for Service timestamps from UTC to Berkeley local time.
- Extracting calendar dates, years, and hours.
- Retaining valid records for Berkeley during 2024 and 2025.
- Classifying dates as weekdays or weekends.
- Validating police stop times.
- Deduplicating police stops using their unique stop identifiers.

The final cleaned datasets contain 121,253 calls for service
and 8,752 unique police stops.

### B. Geographic Distribution

The geographic analysis focuses on how calls for service
and police stops are distributed across geographic areas.

Police stop coordinates are checked against the Berkeley
city boundary and assigned to 2020 Census ZIP Code
Tabulation Areas (ZCTAs).

The analysis uses recorded ZIP codes from the cleaned
Calls for Service dataset prepared for Part D.

The 2025 geographic analysis includes 59,369 calls for
service and 4,310 unique police stops across 13 areas.

### C. Category Composition

The category analysis focuses on the composition of
calls for service and recorded arrest charges.

The main preparation steps include:

- Inspecting data types, missing values, and duplicate records.
- Standardizing selected variable names and text fields.
- Extracting recorded calendar dates and years.
- Applying analysis-specific eligibility criteria.
- Separating multiple charge descriptions within arrest records.
- Counting repeated charges within the same arrest record only once.

The Calls for Service and Arrests datasets cover different
periods and are analyzed separately.

### D. Year-to-Year Stability

The year-to-year analysis focuses on changes in the
geographic distribution of recorded police activity.

Calls for Service records are filtered to retain valid
dates, Berkeley city information, and valid five-digit
ZIP codes. Records with selected uncertain or inconsistent
address information are excluded.

The final cleaned Calls for Service dataset contains
304,740 records from 2021 through 2025.

The analysis also uses the geographically cleaned Police
Stops dataset prepared for Part B, containing 8,672 unique
stops from 2024 through 2025.

## Cleaned Datasets

Cleaned datasets are stored separately from the original
files so that the data preparation process can be reproduced.

| Dataset | Study Period | Cleaned Records |
| --- | --- | ---: |
| Temporal Patterns: Calls for Service | 2024–2025 | 121,253 |
| Temporal Patterns: Police Stops | 2024–2025 | 8,752 |
| Geographic Distribution: Calls for Service | 2025 | 59,369 |
| Geographic Distribution: Police Stops | 2025 | 4,310 |
| Year-to-Year Stability: Calls for Service | 2021–2025 | 304,740 |
| Shared Geographic Police Stops | 2024–2025 | 8,672 |

:::{note} Why do the record counts differ?

The temporal and geographic analyses use different
eligibility criteria.

The temporal analysis requires valid dates and times,
while the geographic analyses require additional location
information and geographic validation.

Therefore, different cleaned record counts are expected
and do not necessarily indicate inconsistencies in the
original datasets.

The table reports analysis-specific counts and should
not be summed to obtain a project-wide sample size.
:::

Part C applies additional eligibility criteria separately
for each research question. Its analytical sample sizes
may therefore differ across comparisons.

## Geographic Definitions

The geographic analyses compare recorded postal ZIP codes
for calls for service with Census ZCTAs assigned to
police stop coordinates.

Although ZIP codes and ZCTAs are related, their geographic
definitions are not identical.

Parts B and D include sensitivity checks to examine whether
excluding selected ZIP codes commonly associated with
neighboring cities changes the main findings.

These checks help evaluate the robustness of the results
but do not independently verify every recorded location.

## Shared Data and Collaboration

Parts B and D share two cleaned datasets:

- `data/Year-to-Year-Stability/calls_clean_2021_2025.csv`
- `data/Geographic/stops_clean_2024_2025.csv`

This allows the geographic distribution and year-to-year
analyses to use consistent geographic data preparation
without duplicating the same cleaning work.

Parts A and C maintain separate cleaned datasets because
their research questions require different variables,
study periods, and preparation procedures.

## Data Limitations

Several limitations should be considered when interpreting
the results of this project.

- Calls for service include both public requests and
  officer-initiated activity.
- Police stops and arrests represent recorded enforcement
  activity rather than all crimes or incidents.
- Recorded police activity may not represent every event
  occurring in Berkeley.
- Data coverage and cleaning criteria vary across sections.
- Recorded ZIP codes and Census ZCTAs are not identical
  geographic definitions.
- The arrest dataset covers a limited observation period.
- Differences in reporting and enforcement practices may
  influence the observed patterns.

Our analyses are descriptive. The results should not be
interpreted as direct measures of crime rates, community
safety, or causal relationships.

## Data Availability and Reproducibility

The original data snapshots, cleaned datasets, analysis
scripts, and supporting geographic files are organized
in our project repository.

Each research section includes its own software environment,
Makefile, and documentation describing the steps required
to reproduce the analysis.

For additional information, see our
[Reproducibility](reproducibility.md) page and
[GitHub repository](https://github.com/UCB-stat159-f26/final-project-2-team-30).

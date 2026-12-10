# Part A: Temporal Patterns

## Overview

This part of the STAT 159 Final Project examines the temporal patterns of police activity in Berkeley, California, during 2024 and 2025.

We use Berkeley Police Department Calls for Service and Police Stops datasets to examine how police activity varies across hours of the day, weekdays, weekends, and years.

The analysis uses cleaned datasets, reusable R functions, automated tests, visualizations, and Quarto reports.

Understanding when police activity occurs can help us better understand how recorded police activity varies throughout the day and across different days of the week. We are also interested in whether these temporal patterns remained consistent between 2024 and 2025.

## Research Questions

### A1: Weekday and Weekend Temporal Patterns

How do the hourly patterns of calls for service and police stops differ between weekdays and weekends in Berkeley, California, during 2024 and 2025? Which hours of the day show the largest differences?

We calculate average hourly event counts per calendar day and compare the temporal patterns across day types and years.

### A2: Hourly Concentration of Police Activity

Are police stops more concentrated during certain hours of the day than calls for service in Berkeley, California, during 2024 and 2025? How does the hourly concentration of each event type change between the two years?

We calculate hourly proportions, the Herfindahl-Hirschman Index (HHI), peak hours, peak-hour percentages, and the combined percentage of events occurring during the four hours with the highest activity.

## Data Sources and Cleaning

We use two Berkeley Police Department datasets stored in the shared `data/raw/` directory.

The original datasets are preserved without modification. Separate cleaned datasets are generated for the temporal analysis.

The original datasets are publicly available through the Berkeley Police Transparency Hub:

- [Calls for Service](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/cfs-stats)
- [Police Stop Data](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/stop-data)

### Calls for Service (2024-2025)

**Raw dataset:** `data/raw/callsforservice_csv.csv`

**Cleaning script:** `code/Temporal-Patterns/clean_data.R`

**Cleaned dataset:** `data/Temporal-Patterns/calls_clean.csv`

The following cleaning procedures are applied:

1. Parse the original timestamps recorded in UTC.
2. Convert timestamps to Berkeley local time using the America/Los_Angeles time zone.
3. Extract the local calendar date, year, and hour.
4. Retain records with valid dates, City recorded as BERKELEY, and years 2024 or 2025.
5. Classify Monday through Friday as weekdays and Saturday and Sunday as weekends.
6. Retain the incident identifier, date, year, hour, day type, and source.
7. Verify that incident identifiers are nonmissing, nonempty, and unique.

The final cleaned dataset contains 121,253 calls for service.

The calls for service dataset includes both requests for service and officer-initiated activity. Therefore, these records should not be interpreted as only requests made by the public.

### Police Stops (2024-2025)

**Raw dataset:** `data/raw/Berkeley_PD_Stop_Data_2024-Current.csv`

**Cleaning script:** `code/Temporal-Patterns/clean_data.R`

**Cleaned dataset:** `data/Temporal-Patterns/stops_clean.csv`

The following cleaning procedures are applied:

1. Convert stop dates into Date objects.
2. Retain records with valid dates, City recorded as BERKELEY, and years 2024 or 2025.
3. Validate that stop times follow the HH:MM format.
4. Extract the hour from the recorded stop time.
5. Classify each date as a weekday or weekend.
6. Verify that stop identifiers are nonmissing and nonempty.
7. Check whether repeated stop identifiers have conflicting dates or times.
8. Retain one record per unique police stop using LEA_Record_ID.

The police stops dataset may contain multiple person-level records belonging to the same stop. Deduplication prevents these records from being counted as separate police stops.

A total of 222 additional records are removed through deduplication.

The final cleaned dataset contains 8,752 unique police stops.

### Data Validation

The raw datasets are inspected using:

`code/Temporal-Patterns/check_data.R`

The cleaning script also verifies that:

- The cleaned calls dataset contains 121,253 records.
- The cleaned stops dataset contains 8,752 records.
- All hours are between 0 and 23.
- All records belong to 2024 or 2025.
- All day classifications are either Weekday or Weekend.

## Analysis Methods

### A1: Average Hourly Event Counts

The analysis includes all 731 calendar days from January 1, 2024, through December 31, 2025.

For each year, day type, and hour, we calculate the average number of events per calendar day.

Average hourly count = Number of events during that hour / Number of calendar days in the corresponding year and day type.

Using calendar days as the denominator accounts for the different numbers of weekdays and weekends and includes days or hours with zero recorded events.

We also summarize average daily event counts to compare overall activity between weekdays and weekends.

### A2: Hourly Concentration

For each year and event type, we calculate the proportion of events occurring during each of the 24 hours.

Hourly proportion = Number of events during an hour / Total number of events during the corresponding year.

The Herfindahl-Hirschman Index (HHI) is calculated as the sum of the squared hourly proportions.

The HHI ranges from 1/24 (approximately 0.04167) to 1.

A value closer to 1/24 indicates that events are more evenly distributed across the day. A higher value indicates that events are more concentrated during particular hours.

We also identify:

- The hour or hours with the highest event proportion.
- The percentage of events occurring during the peak hour.
- The combined percentage of events occurring during the four hours with the highest event proportions.

## Main Findings

### A1: Weekday and Weekend Patterns

Average daily calls for service and police stops are higher on weekdays than on weekends in both years.

| Event Type | Year | Weekday | Weekend |
|---|---:|---:|---:|
| Calls for Service | 2024 | 173.19 | 153.22 |
| Calls for Service | 2025 | 171.39 | 146.23 |
| Police Stops | 2024 | 13.10 | 9.43 |
| Police Stops | 2025 | 12.99 | 9.12 |

Average daily activity is also slightly lower in 2025 than in 2024 for both event types and day types.

### A2: Hourly Concentration

| Event Type | Year | HHI | Peak Hour |
|---|---:|---:|---|
| Calls for Service | 2024 | 0.04719 | 4 PM |
| Calls for Service | 2025 | 0.04760 | 4 PM |
| Police Stops | 2024 | 0.04947 | 1 PM |
| Police Stops | 2025 | 0.04885 | 1 PM |

Police stops are slightly more concentrated across hours than calls for service in both years.

The peak hours remain consistent between 2024 and 2025. Calls for service peak at 4 PM, while police stops peak at 1 PM.

All four HHI values are relatively close to the uniform distribution benchmark of 1/24, suggesting that activity is not extremely concentrated within a small number of hours.

Between 2024 and 2025, the HHI for calls for service increased slightly from 0.04719 to 0.04760, while the HHI for police stops decreased slightly from 0.04947 to 0.04885. These small changes suggest that the overall hourly concentration of recorded police activity remained relatively stable across the two years.

| Event Type | Year | Peak-Hour Percentage | Top Four Hours Percentage |
|---|---:|---:|---:|
| Calls for Service | 2024 | 6.14% | 23.68% |
| Calls for Service | 2025 | 6.50% | 24.49% |
| Police Stops | 2024 | 6.84% | 24.16% |
| Police Stops | 2025 | 6.36% | 24.08% |

## Limitations

- The analysis only covers Berkeley during 2024 and 2025.
- Calls for service and police stops represent different types of police activity and should not be interpreted as equivalent events.
- Recorded activity may not represent all incidents occurring in Berkeley.
- Weekday and weekend classifications are based on the calendar day and do not separately account for holidays.
- The analysis is descriptive and does not establish causal relationships.
- The analysis uses the recorded stop dates and times as local calendar information.
- Calls for service include officer-initiated activity and should not be interpreted exclusively as public requests for police assistance.

## Assumptions

- We assume that the recorded dates and times accurately represent when calls for service and police stops occurred.
- We assume that the recorded city information correctly identifies events occurring in Berkeley.
- We assume that records sharing the same LEA_Record_ID represent the same police stop.
- We assume that the data collection and reporting practices are sufficiently comparable between 2024 and 2025.
- We treat each calendar day equally when calculating average hourly and daily event counts.
- Both cleaned datasets contain recorded events on all 731 calendar days in the study period, including 366 days in 2024 and 365 days in 2025. However, this does not guarantee that every individual event was recorded.

## Repository Structure

All files specific to Part A are organized into Temporal-Patterns subdirectories.

| Directory | Description |
|---|---|
| `data/raw/` | Shared original datasets |
| `data/Temporal-Patterns/` | Cleaned datasets |
| `code/Temporal-Patterns/` | Cleaning, analysis, and plotting scripts |
| `outcome/Temporal-Patterns/` | Saved statistical results |
| `outcome/Temporal-Patterns/` | Generated visualizations |
| `reports/Temporal-Patterns/` | Quarto source files and HTML reports |
| `tests/Temporal-Patterns/` | Automated unit tests |
| `environments/Temporal-Patterns/` | Conda environment specification |
| `makefiles/Temporal-Patterns/` | Automated reproduction workflow |
| `readmes/Temporal-Patterns/` | Documentation for Part A |
| `ai_documentation/Temporal-Patterns/` | AI usage documentation for Part A |
| `licenses/Temporal-Patterns/` | Licensing information for Part A |

## Reusable Functions

The reusable functions are stored in:

`code/Temporal-Patterns/temporal_functions.R`

| Function | Purpose |
|---|---|
| `classify_day()` | Classify dates as weekdays or weekends |
| `clean_calls()` | Clean calls for service records |
| `clean_stops()` | Clean and deduplicate police stop records |
| `calculate_hourly_average()` | Calculate average hourly event counts |
| `calculate_hourly_proportions()` | Calculate hourly event proportions |
| `calculate_hhi()` | Calculate the hourly concentration index |
| `summarize_hourly_concentration()` | Summarize HHI, peak hours, and concentration percentages |

Each main function includes comments describing its purpose, inputs, outputs, and important processing steps.

## Reproducibility Instructions

All commands below should be executed from the repository root.

### 1. Create and Activate the Conda Environment

The software environment is defined in:

`environments/Temporal-Patterns/environment.yml`

The environment includes:

- R 4.4.2
- knitr
- rmarkdown
- Quarto
- GNU Make

Create or update the environment using the Makefile:

```bash
make -f makefiles/Temporal-Patterns/Makefile env
```

The Makefile creates the environment if it does not exist and updates it if it already exists.

Alternatively, create the environment manually:

```bash
conda env create -f environments/Temporal-Patterns/environment.yml
```

On Berkeley DataHub, initialize Conda for the current terminal session before activating the environment:

```bash
source /srv/conda/etc/profile.d/conda.sh
```

Activate the environment:

```bash
conda activate stat159-temporal-patterns
```

On Berkeley DataHub, unset inherited R environment variables to prevent conflicts with the Conda environment:

```bash
unset R_HOME R_LIBS R_LIBS_USER R_LIBS_SITE
```

Verify that the correct environment and software are being used:

```bash
echo $CONDA_DEFAULT_ENV
which Rscript
Rscript --version
which quarto
quarto --version
```

The active environment should be `stat159-temporal-patterns`, and both Rscript and Quarto should be located inside the Conda environment.

### 2. Validate and Clean the Data

```bash
Rscript code/Temporal-Patterns/check_data.R
Rscript code/Temporal-Patterns/clean_data.R
```

The generated cleaned datasets are:

- `data/Temporal-Patterns/calls_clean.csv`
- `data/Temporal-Patterns/stops_clean.csv`

### 3. Run the Statistical Analyses

Run the A1 analysis:

```bash
Rscript code/Temporal-Patterns/a1_weekday_weekend.R
```

Run the A2 analysis:

```bash
Rscript code/Temporal-Patterns/a2_hourly_concentration.R
```

The generated statistical results are:

- `outcome/Temporal-Patterns/a1_daily_summary.csv`
- `outcome/Temporal-Patterns/a1_hourly_summary.csv`
- `outcome/Temporal-Patterns/a2_concentration_summary.csv`
- `outcome/Temporal-Patterns/a2_hourly_proportions.csv`

These files contain the numerical results used in the visualizations and reports.

### 4. Generate the Figures

```bash
Rscript code/Temporal-Patterns/plot_a1.R
Rscript code/Temporal-Patterns/plot_a2.R
```

The generated figures are:

- `outcome/Temporal-Patterns/a1_calls_hourly.png`
- `outcome/Temporal-Patterns/a1_stops_hourly.png`
- `outcome/Temporal-Patterns/a2_hhi_comparison.png`
- `outcome/Temporal-Patterns/a2_hourly_proportions.png`

### 5. Render the Quarto Reports

```bash
quarto render reports/Temporal-Patterns/a1_results.qmd --to html
quarto render reports/Temporal-Patterns/a2_results.qmd --to html
```

The generated reports are:

- `reports/Temporal-Patterns/a1_results.html`
- `reports/Temporal-Patterns/a2_results.html`

These reports describe the research questions, methods, statistical results, visualizations, and limitations.

The HTML files are generated outputs that can be reproduced from the corresponding Quarto source files.

### 6. Run the Automated Tests

```bash
Rscript tests/Temporal-Patterns/test_temporal_functions.R
```

The test script verifies the seven main reusable functions used for data cleaning and temporal analysis.

The automated tests help verify the functions independently of the complete analysis workflow.

All seven main functions passed the automated tests during the tested workflow.

### 7. Reproduce Everything with Make

Alternatively, the complete Part A workflow can be reproduced using the provided Makefile.

After activating the Conda environment and unsetting inherited R environment variables, run:

```bash
make -f makefiles/Temporal-Patterns/Makefile all
```

This command automatically:

1. Validates the original raw datasets.
2. Cleans both datasets.
3. Runs the automated tests.
4. Performs the A1 and A2 statistical analyses.
5. Generates all four figures.
6. Renders both Quarto reports to HTML.

The Makefile automatically locates Rscript and Quarto from the active software environment and executes the workflow in the required dependency order.

The complete workflow was successfully tested using the stat159-temporal-patterns Conda environment.

## License

The original code developed for Section A is licensed under the
BSD 3-Clause License. The original reports, documentation, and
visualizations are licensed under the Creative Commons
Attribution 4.0 International License (CC BY 4.0).

The original datasets remain subject to the licensing conditions
of their original providers.

See [License](../../licenses/Temporal-Patterns/LICENSE.md)
for more information.

## AI Documentation

See [AI Documentation](../../ai_documentation/Temporal-Patterns/AI_Documentation.md)
for information about how AI was used during this project.
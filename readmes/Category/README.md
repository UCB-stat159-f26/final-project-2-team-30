# Final Project: Investigation on Berkeley Police Transparency Hub Datasets

Authors: Karen Liu Yau, Siyu Lin, Zhixin Xie, Peishan Zhou  
Course: STAT 159

## General Intro

This project investigates how recorded police activity in Berkeley varies across time, geographic areas, and incident categories using Calls for Service, Stop Data, and Crime Data (Arrests) from the
Berkeley Police Transparency Hub.

Our motivation is to understand what aggregate police activity totals reveal and what they may conceal. Areas with similar activity levels may have different category compositions, and patterns observed in calls for service may differ from those observed in police stops. We examine these differences through descriptive summaries, visualizations, and comparisons across geographic areas and study
periods.

Calls for service, police stops, and arrests represent different aspects of recorded police activity. They are analyzed within their available coverage and are not treated as interchangeable measures of crime or public demand. Our findings describe patterns and associations rather than establish causal explanations.

The project combines data preparation, documented analysis code, saved figures and numerical results, and a Quarto website. Together, these components support a transparent and reproducible workflow.

**Division of work:**

We divided our research into four parts:

- A — Temporal patterns.
- B — Geographic distribution.
- C — Incident categories.
- D — Year-to-year stability.

Karen is responsible for Part A. Further contribution details will be added by the team.

Zhixin is responsible for Part B. Further contribution details will be added by the team.

Siyu is responsible for Part C, which examines the following questions:

- Which call categories make up a larger share of calls in high-volume areas than they do citywide?
- Do areas with high shares of citywide calls for service remain prominent after the most common call category is excluded?
- Which charge categories appear most frequently in arrest records, and how does their composition differ across arrest types?

Part C compares call-category shares in high-volume areas with the citywide baseline, assesses whether these areas remain prominent after excluding the most common call category, and examines charge composition across arrest types.


Peishan is responsible for Part D. Further contribution details will be added by the team.

## Project Structure

The structure below describes Part C. Paths are relative to the repository root.

This README is located at `readmes/Category/README.md`.
The report source and PDF are planned files.

```text
final-project-2-team-30/
├── .gitignore
├── instructions.md
├── ai documentation/
│   └── Category/
│       └── ai_documentation.txt
├── code/
│   └── Category/
│       ├── analysis_functions.R       # Shared calculation functions
│       ├── calls_categories.R         # Q1: Call-category composition
│       ├── still_highest.R            # Q2: Area shares after exclusion
│       ├── most_frequent.R            # Q3: Arrest-charge comparisons
│       ├── check_data.qmd             # Data inspection and cleaning
│       ├── check_data.html            # Rendered inspection report
│       └── check_data_files/          # Supporting HTML resources
├── data/
│   └── Category/
│       ├── raw/
│       │   ├── callsforservice_pst_15-19.csv
│       │   └── Arrests_Log.csv
│       └── processed/
│           ├── calls_clean.csv
│           └── arrests_clean.csv
├── environments/
│   └── Category/
│       └── environment.yml            # Conda dependencies
├── licenses/
│   └── Category/
│       └── LICENSE                    # MIT license for Part C code
├── makefiles/
│   └── Category/
│       └── Makefile                   # Automated Part C workflow
├── outcome/
│   └── Category/
│       ├── q1_category_composition.png
│       ├── q2_area_shares_before_after.png
│       ├── q2_area_comparison.csv
│       ├── q3_top_arrest_charges.png
│       ├── q3_charge_counts.csv
│       ├── q3_charges_by_arrest_type.png
│       ├── q3_charge_comparison.csv
│       ├── q3_charge_count_distribution.png
│       ├── q3_charge_count_distribution.csv
│       ├── q3_charge_count_boxplot.png
│       ├── q3_charge_count_summary.csv
│       ├── q3_sample_size_by_arrest_type.png
│       └── q3_arrest_type_totals.csv
├── report/
│   └── Category/
│       ├── report.qmd                 # Planned Part C report source
│       └── report.pdf                 # Planned rendered PDF report
├── readmes/
│   └── Category/
│       └── README.md                  # Part C documentation
└── tests/
    └── Category/
        ├── test_call_categories.R
        ├── test_area_comparison.R
        └── test_arrest_charges.R
```

## Datasets Info

### Datasets Intro & Download

The overall project uses Calls for Service, Stop Data, and Arrests Data from the
[Berkeley Police Transparency Hub](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/).

Part C uses the following two datasets:

- **Calls for Service:** Contains incident numbers, timestamps, call categories, sources, priorities, dispositions, and location fields. Records include both public requests and officer-initiated activity. The Part C source file, `data/Category/raw/callsforservice_pst_15-19.csv`, contains 429,619 records. Despite its filename, its valid dates range from January 1, 2016, to December 30, 2021. Source: [Calls for Service page](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/cfs-stats).

- **Arrests Data:** Contains arrest and case identifiers, timestamps, arrest types, statutes, and charge descriptions. The Part C source file, `data/Category/raw/Arrests_Log.csv`, contains 176 records with displayed dates from October 31 to November 25, 2026. A record may contain multiple charges. This file does not provide usable geographic information for the planned analysis. Source: [Crime Data page](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/crimes).

The linked pages provide source context and dashboards; downloadable records can be located through the Hub's Open Data Portal. The Part C raw files are included in `data/Category/raw/`, so reproducing the preparation step does not require downloading a new snapshot.

Calls and Arrests cover different periods and are analyzed separately. Arrest records describe recorded enforcement activity and should not be interpreted as a measure of all crimes committed.

### Datasets Used in Each Part and Wrangling Methods

| Part | Research focus | Datasets | Preparation needed |
| --- | --- | --- | --- |
| A | Hourly patterns and weekday–weekend differences | Calls for Service; Stop Data | Parse timestamps, derive hours and day types, and define comparable study periods. |
| B | Geographic concentration and differences in area shares | Calls for Service; Stop Data | Validate location fields, use consistent geographic units, and calculate area counts and shares. |
| C | Call-category composition and charge composition across arrest types | Calls for Service; Arrests Data | Standardize selected fields, inspect duplicates and missing values, and prepare charge descriptions. |
| D | Changes in geographic patterns across years | Calls for Service; Stop Data | Check annual coverage, select study periods, and harmonize geographic units. |

Descriptions of Parts A, B, and D should be confirmed against the team's final analyses. The Calls file used in Part C does not cover 2024–2025; analyses of those years require a different Calls snapshot.

### Part C: Data Preparation

Data inspection and preparation are documented in `code/Category/check_data.qmd`.

The preparation workflow includes:

- Preserve original files in `data/Category/raw/`.
- Check dimensions, field names, data types, and date coverage.
- Inspect duplicate records.
- Select relevant variables and assign consistent variable names.
- Remove leading and trailing whitespace from text values.
- Convert empty text values to missing values (`NA`).
- Standardize Calls city names to uppercase.
- Extract displayed calendar dates without time-zone conversion
  and derive year variables.
- Inspect missing values, ZIP codes, call sources, and arrest types.
- Save prepared records separately in `data/Category/processed/`.

#### Raw Data and Prepared Data

Original files are preserved without modification in `data/Category/raw/`.

Prepared datasets are saved at:

- `data/Category/processed/calls_clean.csv`
- `data/Category/processed/arrests_clean.csv`

#### Text Formatting and Variable Names

Selected variables receive consistent names for subsequent analysis. Leading and trailing whitespace is removed, empty text values are converted to `NA`, and Calls city names are standardized to uppercase.

The meanings of the original call categories and charge descriptions are preserved.

#### Dates and Temporal Coverage

Calendar dates are extracted as displayed in the original timestamps, without time-zone conversion. Year variables are then derived.

Missing or unparseable dates and annual and monthly record counts are inspected. Temporal coverage is determined from the records, rather than inferred from filenames.

#### Missing Values and Analytical Filtering

Records are not automatically deleted whenever any field is missing. Each analysis applies exclusions according to the variables it needs.

For example, the call-category comparison requires a known category and ZIP code. A missing call source does not necessarily prevent a record from entering that comparison.

The citywide baseline refers to eligible Berkeley records with known ZIP codes and categories, rather than every raw record.

#### Arrest Charges

Multi-charge descriptions remain intact in the prepared arrest data. During analysis, descriptions are split at semicolons, surrounding whitespace is removed, and repeated charges within the same arrest
record are counted only once.

A record may contain multiple distinct charges. Therefore, charge percentages across categories do not necessarily sum to 100%.

To reproduce data preparation, run from the repository root:

```bash
make -f makefiles/Category/Makefile data
```

## Software Requirements

The following versions were recorded in the original DataHub environment used for Part C. These are reference versions, not minimum requirements or a complete record of the project Conda environment.

### Software

| Software | Version | Purpose |
| --- | --- | --- |
| R | 4.4.2 | Data preparation and analysis |
| Quarto | 1.10.18 | Render analysis documents and reports |
| Git | 2.55.0 | Version control |
| GNU Make | 4.3 | Workflow automation |
| Conda | 26.3.2 | Environment management |

### R Packages

| Package | Version | Purpose |
| --- | --- | --- |
| dplyr | 1.2.1 | Data filtering, grouping, and summaries |
| tidyr | 1.3.2 | Split charge descriptions and complete combinations |
| ggplot2 | 4.0.3 | Generate figures |
| knitr | 1.51 | Execute R code in Quarto documents |
| rmarkdown | 2.31 | Support rendering of R-based documents |

The project dependencies are specified in
`environments/Category/environment.yml`.

Tests use base R assertions (`stopifnot()`) and do not require a
separate testing package.

## Installation

Git, Conda, and GNU Make must be available in the terminal.

Clone the Part C branch and enter the repository:

```bash
git clone --branch incident-category-analysis https://github.com/UCB-stat159-f26/final-project-2-team-30.git
cd final-project-2-team-30
```

Create or update the project environment:

```bash
make -f makefiles/Category/Makefile env
```

This sets up the `stat159-final-project` Conda environment. The Makefile uses `conda run`, so manual environment activation is not required.

## Reproducing Part C

Run all commands below from the repository root.

### Run the Complete Analysis Workflow

```bash
make -f makefiles/Category/Makefile all
```

This command prepares the data, renders the data inspection HTML, generates the analysis figures and tables, and runs the three test scripts.

### Prepare the Data

The original datasets must be present at:

- `data/Category/raw/callsforservice_pst_15-19.csv`
- `data/Category/raw/Arrests_Log.csv`

Run:

```bash
make -f makefiles/Category/Makefile data
```

This executes `code/Category/check_data.qmd` and generates:

- `data/Category/processed/calls_clean.csv`
- `data/Category/processed/arrests_clean.csv`
- `code/Category/check_data.html`

Supporting HTML resources are stored in
`code/Category/check_data_files/`.

### Generate Figures and Tables

```bash
make -f makefiles/Category/Makefile figures
```

This target prepares the data before running:

1. `code/Category/calls_categories.R`: compares call-category
   composition in high-volume ZIP areas with the citywide baseline.
2. `code/Category/still_highest.R`: compares area shares and rankings
   before and after excluding the most common call category.
3. `code/Category/most_frequent.R`: summarizes recorded charges
   and compares their distributions across arrest types.

Figures and numerical summaries are saved in `outcome/Category/`.

### Testing

Run:

```bash
make -f makefiles/Category/Makefile test
```

The test scripts are:

- `tests/Category/test_call_categories.R`
- `tests/Category/test_area_comparison.R`
- `tests/Category/test_arrest_charges.R`

These scripts use small datasets and base R assertions to check category shares, area comparisons, and arrest-charge calculations.

The Part C analysis workflow and all three test scripts completed successfully after the directory paths were updated. All 16 expected output files were also confirmed to exist and contain data.

These checks verify selected calculations and successful execution, they do not establish that every analytical assumption or interpretation is correct.

### Report — Planned

The report source will be stored at `report/Category/report.qmd`.

The rendered PDF will be saved alongside it at `report/Category/report.pdf`, rather than in `outcome/Category/`.

Once the report source is available and a working LaTeX installation is configured, render it with:

```bash
conda run --no-capture-output -n stat159-final-project env -u R_HOME quarto render report/Category/report.qmd --to pdf
```

Report rendering is not yet included in the current `all` target.

## License

Original Part C project code is licensed under the
[MIT License](../../licenses/Category/LICENSE).

Original report text, website content, and team-created figures are
licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/),
unless otherwise noted.

BPD datasets and third-party materials remain subject to their original
terms and are excluded from these licenses.
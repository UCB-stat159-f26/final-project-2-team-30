# Final Project: Investigation on Berkeley Police Transparency Hub Datasets

Authors: Karen Liu Yau, Siyu Lin, Zhixin Xie, Peishan Zhou
Course: STAT 159

## General Intro
Given the Berkeley Police Transparency Hub datasets, our team mainly wants to investigate the **Time and Locations of Police Activity Recorded in Berkeley** based on the Calls for Service, Stop Data, and Crime Data chosen. 

This project investigates how recorded police activity in Berkeley varies across time, geographic areas, and incident categories using Calls for Service, Stop Data, and Crime Data (Arrests) from the Berkeley Police Transparency Hub.

Our motivation is to understand what aggregate police activity totals reveal and what they may conceal. Areas with similar activity levels may have different category compositions, and patterns observed in calls for service may differ from those observed in police stops. We examine these differences through descriptive summaries, visualizations, and comparisons across geographic areas and study periods.

Calls for service, police stops, and arrests represent different aspects of recorded police activity. They are analyzed within their available coverage and are not treated as interchangeable measures of crime or public demand. Our findings describe patterns and associations rather than establish causal explanations.

The project combines data preparation, documented analysis code, saved figures and numerical results, and a Quarto website. Together, these components support a transparent and reproducible workflow.

**Division of work:**
We divided our research question into 4 parts: 
- A --
- B --
- C -- Which incident categories lead to the differences across locations in Berkeley?
- D --

Karen is ......

Siyu is taking charge of Part C, which is mainly about the direction of incident categories. Siyu dived in to break it into the following questions: 

- Which call categories make up a larger share of calls in high-volume areas than they do citywide?
- Do areas with high shares of citywide calls for service remain prominent after the most common call category is excluded?
- Which charge categories appear most frequently in arrest records, and how does their composition differ across arrest types?

Compare call-category shares in high-volume areas with the citywide baseline, assess whether these areas remain prominent after excluding the most common call category, and examine charge composition across arrest types.

Zhixin is ......

Peishan is ......

## Project 2 Structure
- `data/`: Raw CSV datasets downloaded from the Data Portal tab of the BPD Transparency Hub: https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/search. More details are in `Datasets Info`.
- `code/`: R scripts for .
- `Makefile`: Commands for running the analyses, rendering the dashboard and report, and removing generated files.
- `environment.yml`: Conda environment specification listing the software and packages required to reproduce the project.
- `.gitignore`: Rules for excluding temporary files.
- `README.md`: Project overview and structure.
- `outputs/`: Exported tables, charts, and HTML dashboard generated from the datasets in `data/` and the R and Quarto files in `code/` and `scripts/`.
- `ai_documentation.txt`: Documentation explaining AI assistance in this project, including tools used, prompts, outputs, and how the assistance contributed to each team member's work.
- `LICENSE`:

## Datasets Info
### Datasets Intro & Download

This project uses three datasets from the
[Berkeley Police Transparency Hub](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/):
Calls for Service, Stop Data, and Arrests Data.

- **Calls for Service:** Contains incident numbers, timestamps, call
  categories, sources, priorities, dispositions, and location fields.
  Records include both public requests and officer-initiated activity.
  The file currently used in Part C,
  `data/raw/callsforservice_pst_15-19.csv`, contains 429,619 records.
  Despite its filename, its valid dates range from January 1, 2016,
  to December 30, 2021.
  Source: [Calls for Service page](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/cfs-stats).

- **Arrests Data:** Contains arrest and case identifiers, timestamps,
  arrest types, statutes, and charge descriptions. The Part C source
  file, `data/raw/Arrests_Log.csv`, contains 176 records with displayed
  dates from October 31 to November 25, 2026. A record may contain
  multiple charges. This file does not provide usable geographic
  information for the planned analysis.
  Source: [Crime Data page](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/crimes).

The linked pages provide source context and dashboards; downloadable
records can be located through the Hub's Open Data Portal. The Part C
raw files are included in `data/raw/`, so reproducing that preparation
step does not require downloading a new snapshot.

Calls and Arrests cover different periods and are analyzed separately.
Arrest records describe recorded enforcement activity and should not
be interpreted as a measure of all crimes committed.

### Datasets Used in Each Part and Wrangling Methods

| Part | Research focus | Datasets | Preparation needed |
| --- | --- | --- | --- |
| A | Hourly patterns and weekday–weekend differences | Calls for Service; Stop Data | Parse timestamps, derive hours and day types, and define comparable study periods. |
| B | Geographic concentration and differences in area shares | Calls for Service; Stop Data | Validate location fields, use consistent geographic units, and calculate area counts and shares. |
| C | Call-category composition and charge composition across arrest types | Calls for Service; Crime Data (Arrests Data) | Standardize selected fields, inspect duplicates and missing values, validate ZIP codes, and prepare charge categories. |
| D | Changes in geographic patterns across years | Calls for Service; Stop Data | Check annual coverage, select appropriate study periods, and harmonize geographic units. |

The preparation methods for Parts A, B, and D will be updated as those
analyses are finalized. The current Calls file used in Part C does not
cover 2024–2025; Part D requires Calls data covering those years.

#### Part C: Completed Data Preparation
The data cleaning process for Part C can be summarized as following:
Data inspection and preparation are documented in
`scripts/check_data.qmd`.

- Preserve original files in `data/raw/`.
- Check dataset dimensions, field names, data types, and date coverage.
- Check exact duplicate records after excluding export-index fields.
- Select relevant variables and assign consistent variable names.
- Remove leading and trailing whitespace from text values.
- Convert empty text values to missing values (`NA`).
- Standardize Calls city names to uppercase.
- Extract displayed calendar dates without converting time zones and
  derive year variables.
- Inspect missing values, ZIP codes, call sources, and arrest types.
- Save prepared records as `data/processed/calls_clean.csv` and
  `data/processed/arrests_clean.csv`.

**Part C datasets preparation in details**
- Preserve the raw data. Original files are stored in `data/raw/` without modification. Prepared datasets are saved separately in data/processed/, and all processing steps are documented in a Quarto document for reproducibility.

- Handle duplicate records cautiously. Export index fields that do not describe the underlying event, such as the unnamed Calls index and the Arrests ObjectId, are excluded from exact duplicate comparisons. Only one copy is retained when all remaining source fields are identical. Records are not removed solely because they share a case number, since one case may involve multiple arrests.

- Select relevant fields and standardize variable names. The Calls dataset retains incident identifiers, dates, call categories, sources, cities, and ZIP codes. The Arrests dataset retains arrest and case identifiers, original timestamps, arrest types, and charge-related fields. Consistent variable names support subsequent analysis.

- Standardize text formatting. Leading and trailing whitespace is removed using trimws(), empty strings are converted to NA, and Calls city names are standardized to uppercase. The meanings of the original call categories and charge descriptions are preserved.

- Inspect dates and temporal coverage. Calendar dates are extracted as displayed in the original timestamps without time-zone conversion, and year variables are derived. Missing or unparseable dates and annual and monthly record counts are inspected. Coverage is determined from the data rather than the filenames.

- Handle missing values according to analytical needs. Records are not automatically deleted whenever any field is missing. Exclusions will depend on the variables required for each question, and excluded counts will be reported. For example, category-by-area analysis requires a call category and ZIP code, whereas a missing source does not necessarily prevent inclusion.

- Separate basic cleaning from analytical filtering. Prepared files retain ZIP codes awaiting validation and records with missing dates. Study periods, geographic inclusion rules, and the definition of high-volume areas will be specified before analysis. Multi-charge descriptions in the Arrests dataset remain intact at this stage and will later be separated and classified using documented rules.

To reproduce Part C data preparation, run the following command from
the repository root:

```bash
quarto render scripts/check_data.qmd
```



## Software Requirements

The following versions were available in the DataHub environment used
for Part C. These are recorded environment versions, not minimum
supported versions.

### Software

| Software | Version | Purpose |
| --- | --- | --- |
| R | 4.4.2 | Data preparation and analysis |
| Quarto | 1.10.18 | Render documents and build the website |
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
| rmarkdown | 2.31 | Support rendering of R-based Quarto documents |

### Render Completed Graphics

## Installation

Clone the repository and enter the project directory:

```bash
git clone https://github.com/UCB-stat159-f26/final-project-2-team-30.git
cd final-project-2-team-30
```

R and Quarto must be installed and available in the terminal.
Install the R packages required for Part C if they are not already available:

```bash
Rscript -e 'install.packages(c("dplyr", "tidyr", "ggplot2", "knitr", "rmarkdown"), repos = "https://cloud.r-project.org")'
```

This installs the currently available package versions. The versions
used in our DataHub environment are recorded under Software Requirements.

## Reproducing Part C

Run all commands below from the repository root.

### Prepare the Data

The original Calls for Service and Arrests files must be present in
`data/raw/`.

```bash
quarto render scripts/check_data.qmd
```

This creates:

- `data/processed/calls_clean.csv`
- `data/processed/arrests_clean.csv`
- The rendered data inspection report.

### Generate Figures and Tables

Run the analysis scripts after preparing the data:

```bash
Rscript scripts/calls_categories.R
Rscript scripts/still_highest.R
Rscript scripts/most_frequent.R
```

These scripts analyze:

1. Call-category composition in high-volume ZIP areas.
2. Area shares and rankings before and after excluding the most common
   call category.
3. Recorded charges and their distributions across arrest types.

Figures and numerical summaries are saved in `outputs/`.

## Testing

Automated function tests are being prepared. The test command and
coverage description will be added once the tests have been implemented
and verified.

Running the analysis scripts checks whether the workflow executes,
but does not replace automated tests of the underlying functions.

## License

Original project code is licensed under the [MIT License](LICENSE).

Original report text, website content, and team-created figures are
licensed under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/),
unless otherwise noted.

BPD datasets and third-party materials remain subject to their original
terms and are excluded from these licenses.
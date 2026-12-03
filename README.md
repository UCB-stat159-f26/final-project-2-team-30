# Final Project: Investigation on Berkeley Police Transparency Hub Datasets

Authors: Karen Liu Yau, Siyu Lin, Zhixin Xie, Peishan Zhou
Course: STAT 159

## General Intro
Given the Berkeley Police Transparency Hub datasets, our team mainly wants to investigate the **Time and Locations of Police Activity Recorded in Berkeley** based on the Calls for Service, Stop Data, and Crime Data chosen.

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
- 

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
| C | Call-category composition and charge composition across arrest types | Calls for Service; Arrests Data | Standardize selected fields, inspect duplicates and missing values, validate ZIP codes, and prepare charge categories. |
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
### Render Completed Graphics

## Team Contributions and Reflections

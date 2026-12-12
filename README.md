# Beyond the Numbers: Patterns in Berkeley Police Activity

[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/UCB-stat159-f26/final-project-2-team-30/main)

**STAT 159 Final Project — Team 30**

**Authors:** Karen Liu Yau, Zhixin Xie, Siyu Lin, and Peishan Zhou

**Project Website**: https://ucb-stat159-f26.github.io/final-project-2-team-30/

## 1. Description

This project investigates patterns in recorded police activity in Berkeley, California, using publicly available data from the Berkeley Police Transparency Hub.

### Motivation

Overall counts of calls for service, police stops, and arrests do not fully explain patterns in recorded police activity. They do not show when these events occur, where they are concentrated, what types of incidents are recorded, or whether these patterns change over time. Using publicly available Berkeley Police Department data, our project aims to provide a clearer understanding of these patterns across different time periods, geographic areas, and incident categories.

We examine police activity from four perspectives:

- **Part A — Temporal Patterns:** When does police activity occur?
- **Part B — Geographic Distribution:** Where is police activity concentrated?
- **Part C — Incident Categories:** What types of activity contribute to these patterns?
- **Part D — Year-to-Year Stability:** Do geographic patterns remain stable over time?

We use R to clean and analyze the data, create figures and numerical summaries, and test our functions. We also use Git and GitHub for collaboration, Conda and Make for reproducibility, and Quarto to generate our final report.

Our analyses are descriptive and do not attempt to establish causal relationships.

## 2. Data Sources

The police datasets were obtained from the [Berkeley Police Transparency Hub](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/).

- **Calls for Service:** Used in all four parts to study temporal, geographic, and category patterns.

- **Police Stop Data:** Used in Parts A, B, and D to examine police stop patterns.

- **Arrests Data:** Used in Part C to examine recorded charges and arrest types.

We also use Berkeley city boundary data and 2020 Census ZIP Code Tabulation Area (ZCTA) boundaries for geographic analysis.

The four parts use different study periods depending on their research questions. Part A examines 2024–2025, while Part B focuses on geographic comparisons in 2025. Part C uses a historical Calls for Service dataset and a separate 2026 Arrests sample. Part D examines calls from 2021–2025 and compares calls and police stops between 2024 and 2025.

The raw datasets and geographic files are stored in `data/`.

## 3. Project Structure

```text
final-project-2-team-30/
├── code/
│   ├── Temporal-Patterns/
│   │   ├── a1_weekday_weekend.R
│   │   ├── a2_hourly_concentration.R
│   │   ├── check_data.R
│   │   ├── clean_data.R
│   │   ├── plot_a1.R
│   │   ├── plot_a2.R
│   │   └── temporal_functions.R
│   ├── Geographic/
│   │   ├── check_sensitivity_2025.R
│   │   ├── clean_stops_2024_2025.R
│   │   ├── plot_area_gaps.R
│   │   ├── plot_concentration.R
│   │   ├── plot_helpers.R
│   │   ├── sensitivity_helpers.R
│   │   └── summarize_areas.R
│   ├── Category/
│   │   ├── analysis_functions.R
│   │   ├── calls_categories.R
│   │   ├── check_data.qmd
│   │   ├── check_data.html
│   │   ├── check_data_files/
│   │   ├── most_frequent.R
│   │   └── still_highest.R
│   └── Year-to-Year-Stability/
│       ├── analysis_functions.R
│       ├── check_d1_zip_sensitivity.R
│       ├── check_d2_zip_sensitivity.R
│       ├── clean_calls.R
│       ├── d1_calls_stability.R
│       └── d2_calls_stops.R
├── data/
│   ├── raw/
│   │   ├── Berkeley_PD_Stop_Data_2024-Current.csv
│   │   ├── callsforservice_csv.csv
│   │   ├── berkeley_city_boundary.geojson
│   │   └── berkeley_area_zcta_2020.geojson
│   │
│   ├── Temporal-Patterns/
│   │   ├── calls_clean.csv
│   │   └── stops_clean.csv
│   │
│   ├── Geographic/
│   │   └── stops_clean_2024_2025.csv
│   │
│   ├── Category/
│   │   ├── raw/
│   │   │   ├── Arrests_Log.csv
│   │   │   └── callsforservice_pst_15-19.csv
│   │   └── processed/
│   │       ├── arrests_clean.csv
│   │       └── calls_clean.csv
│   │
│   └── Year-to-Year-Stability/
│       └── calls_clean_2021_2025.csv
├── outcome/
│   ├── Temporal-Patterns/
│   │   ├── a1_calls_hourly.png
│   │   ├── a1_daily_summary.csv
│   │   ├── a1_hourly_summary.csv
│   │   ├── a1_stops_hourly.png
│   │   ├── a2_concentration_summary.csv
│   │   ├── a2_hhi_comparison.png
│   │   ├── a2_hourly_proportions.csv
│   │   └── a2_hourly_proportions.png
│   │
│   ├── Geographic/
│   │   ├── area_gaps_2025.png
│   │   ├── area_summary_2025.csv
│   │   ├── concentration_2025.png
│   │   ├── sensitivity_concentration_2025.csv
│   │   └── sensitivity_gaps_2025.csv
│   │
│   ├── Category/
│   │   ├── q1_category_composition.png
│   │   ├── q2_area_comparison.csv
│   │   ├── q2_area_shares_before_after.png
│   │   ├── q3_arrest_type_totals.csv
│   │   ├── q3_charge_comparison.csv
│   │   ├── q3_charge_count_boxplot.png
│   │   ├── q3_charge_count_distribution.csv
│   │   ├── q3_charge_count_distribution.png
│   │   ├── q3_charge_count_summary.csv
│   │   ├── q3_charge_counts.csv
│   │   ├── q3_charges_by_arrest_type.png
│   │   ├── q3_sample_size_by_arrest_type.png
│   │   └── q3_top_arrest_charges.png
│   │
│   └── Year-to-Year-Stability/
│       ├── d1_top3_share.png
│       ├── d1_zip_heatmap.png
│       └── d2_share_changes.png
├── tests/
│   ├── Temporal-Patterns/
│   │   └── test_temporal_functions.R
│   │
│   ├── Geographic/
│   │   ├── test_area_summary.R
│   │   ├── test_clean_stops.R
│   │   ├── test_plot_helpers.R
│   │   └── test_sensitivity_helpers.R
│   │
│   ├── Category/
│   │   ├── test_area_comparison.R
│   │   ├── test_arrest_charges.R
│   │   └── test_call_categories.R
│   │
│   └── Year-to-Year-Stability/
│       └── test_analysis_functions.R
├── website/
│   ├── assets/
│   │   ├── cat-logo.png
│   │   ├── custom.css
│   │   └── sidebar.md
│   ├── index.md
│   ├── data.md
│   ├── temporal.md
│   ├── geographic.md
│   ├── stability.md
│   ├── category.md
│   ├── conclusion.md
│   ├── eda.md
│   ├── notebook-temporal.md
│   ├── notebook-geographic.md
│   ├── notebook-category.md
│   ├── notebook-stability.md
│   ├── reproducibility.md
│   ├── contributions.md
│   ├── references.md
│   └── license.md
├── .github/
│   └── workflows/
│       └── deploy.yml
├── myst.yml
├── README.md
├── Makefile
├── environment.yml
├── report.qmd
├── report.html
├── report.pdf
├── LICENSE.md
├── ai-documentation.txt
├── author_contributions_reflections.qmd
├── instructions.md
└── .gitignore
```

## 4. Files and Folders

### data/

This folder contains the raw and cleaned datasets used in our analyses.

- `data/raw/` contains the shared Calls for Service and Police Stops datasets, along with the Berkeley city boundary and Census ZCTA geographic files.
- `data/Temporal-Patterns/` contains cleaned calls and stops data for Part A.
- `data/Geographic/` contains cleaned police stop records for Part B.
- `data/Category/` contains the original and processed Calls for Service and Arrests datasets for Part C.
- `data/Year-to-Year-Stability/` contains cleaned Calls for Service data from 2021 to 2025 for Part D.

Parts B and D share cleaned datasets to support consistent geographic comparisons.

### code/

This folder contains the R scripts and supporting files used for data cleaning, analysis, and visualization.

- `code/Temporal-Patterns/` contains scripts for weekday/weekend comparisons and hourly concentration analysis.
- `code/Geographic/` contains scripts for geographic data cleaning, concentration analysis, area-share comparisons, and sensitivity checks.
- `code/Category/` contains scripts for analyzing call categories and arrest charges, along with a Quarto data inspection document.
- `code/Year-to-Year-Stability/` contains scripts for annual geographic comparisons and sensitivity analyses.

### outcome/

This folder contains the generated figures, CSV summaries, and tables used in the final report. Outputs are organized into four folders corresponding to the research sections.

### tests/

This folder contains automated R tests for the reusable functions and selected calculations in each research section.

### website/

Contains the MyST website pages, including the project overview, data descriptions, four research sections, conclusion, reproducibility instructions, team contributions, references, and licensing information.

The root `myst.yml` contains the website configuration, and `.github/workflows/deploy.yml` defines the GitHub Pages deployment workflow.

### Other Files

- `README.md` provides the project overview, repository structure, and reproduction instructions.
- `Makefile` organizes the complete workflow, including data processing, analysis, testing, and report generation.
- `environment.yml` specifies the software and package dependencies for the shared Conda environment.
- `report.qmd` contains the integrated Quarto report with all four research sections.
- `report.html` and `report.pdf` are the rendered versions of the final report.
- `LICENSE.md` describes the licensing conditions for the project.
- `ai-documentation.txt` documents how AI tools were used throughout the project.
- `author_contributions_reflections.qmd` contains the team members' contributions and personal reflections.
- `instructions.md` contains the original project instructions.
- `.gitignore` excludes temporary and unnecessary files from version control.

## 5. Software and Packages

We used the following software and packages for this project:

- **R 4.4** for data cleaning, analysis, and visualization.
- **dplyr and tidyr** for data manipulation and cleaning.
- **ggplot2, ggrepel, and scales** for creating and formatting visualizations.
- **sf** for geographic data processing and spatial analysis.
- **testthat** for automated testing.
- **knitr, rmarkdown, and Quarto** for report preparation and rendering.
- **GNU Make** for managing the reproducible workflow.
- **Conda** for managing software dependencies.
- **Git and GitHub** for version control and collaboration.

All required software dependencies are listed in the root `environment.yml`. The shared Conda environment is named `stat159-final-project` and uses packages from `conda-forge`.

## 6. How to Reproduce the Project

All commands should be run from the root directory of the repository.

### 1. Clone the Repository

Clone the project from GitHub:

```bash
git clone https://github.com/UCB-stat159-f26/final-project-2-team-30.git
cd final-project-2-team-30
```

### 2. Create the Conda Environment

Create the shared environment using:

```bash
make env
```

This creates the `stat159-final-project` environment using `environment.yml`. If the environment already exists, the Makefile updates it.

The Makefile uses `conda run` to execute commands within this environment, so manual activation is not required.

#### Using an Existing R Environment (Optional)

All required R packages, including `testthat`, `IRkernel`,
and `IRdisplay`, are specified in `environment.yml`.

When using an existing computational environment, such as
Berkeley DataHub, some required R packages may not be
installed. If `testthat` is missing, install it using:

```bash
Rscript -e 'install.packages("testthat", repos="https://cloud.r-project.org")'
```

Verify the installation using:

```bash
Rscript -e 'library(testthat); packageVersion("testthat")'
```

This additional installation step is not required if all
dependencies have already been installed through the shared
Conda environment.

### 3. Run the Full Workflow

The workflow follows these steps:

```text
Raw datasets
     |
     v
Data cleaning and preparation
     |
     v
Run R analyses and automated tests
     |
     v
Generate CSV summaries and figures
     |
     v
Render the final Quarto report
     |
     v
Execute all five MyST notebooks
     |
     v
Build the final project website
```

To reproduce all four analyses, execute all five computational notebooks, and generate the integrated HTML report and project website, run:

```bash
make all
```

The Makefile runs Parts A, B, C, and D, including shared data preparation, analysis scripts, and automated tests. It then renders `report.qmd` into `report.html`, installs the pinned MyST version (1.10.1), clears the notebook execution cache, executes all five computational notebooks, and builds the website in `_build/html/`.

### 4. Run Individual Sections

Each research section can also be run separately:

```bash
make a    # Part A: Temporal Patterns
make b    # Part B: Geographic Distribution
make c    # Part C: Incident Categories
make d    # Part D: Year-to-Year Stability
```

Parts B and D use shared cleaned Calls for Service and Police Stops datasets. The `make b` target automatically prepares these shared datasets.

### 5. Generate the Final Report

To run the analyses and generate the HTML report, use:

```bash
make report
```

This executes all four sections before rendering the integrated report.

The final report files are located at the repository root:

- `report.qmd` — Quarto source document
- `report.html` — Rendered HTML report
- `report.pdf` — PDF version of the report

The current Makefile automatically generates the HTML report. The PDF is provided separately and is not generated by `make all`.

### 6. Run in Binder

For an environment where the required dependencies are already active, such as Binder, run:

```bash
make USE_ACTIVE_ENV=1 all
```

This uses the active environment instead of calling `conda run` for each command.

## 7. Testing and Validation

Automated tests are located in the `tests/` directory and organized by the four research sections.

The tests cover:

- **Part A — Temporal Patterns:** Temporal analysis functions and calculations.
- **Part B — Geographic Distribution:** Stop-data cleaning, area summaries, plotting helpers, and sensitivity analysis.
- **Part C — Incident Categories:** Call-category analysis, geographic comparisons, and arrest-charge calculations.
- **Part D — Year-to-Year Stability:** Geographic analysis functions and related calculations.

### Running Tests

All tests are included in the root Makefile workflow. To run the analyses and automated tests from the repository root, use:

```bash
make all
```

### Validation Results

The complete workflow was successfully executed using the shared `stat159-final-project` Conda environment. All four analysis sections completed, and the final HTML report was successfully generated. All five computational notebooks were also tested with an empty execution cache, and the website build completed successfully.

## 8. Reproducibility

We organized our analyses into four separate sections so that each team member could develop and test their work independently. We used Git branches and pull requests to collaborate, review changes, and merge our work into the main repository.

After completing the individual analyses, we consolidated the file paths, Conda environments, Makefiles, and Quarto reports into a shared workflow. We also included automated tests and sensitivity analyses to check selected calculations and data-cleaning decisions.

The repository contains the datasets, R scripts, generated outputs, and integrated report. Together with the root `Makefile` and `environment.yml`, these files allow others to reproduce the analyses and inspect the results.

The complete workflow was successfully tested using the shared Conda environment and the root make all command, including the generation of the final HTML report and website. Fresh execution of all five computational notebooks was also verified separately.

## 9. License and Documentation

The project's licensing conditions are described in [LICENSE.md](LICENSE.md). Third-party datasets and geographic data remain subject to their original providers' terms.

Our use of AI tools is documented in [ai-documentation.txt](ai-documentation.txt).

Team members' contributions and personal reflections are provided in [author_contributions_reflections.qmd](author_contributions_reflections.qmd).

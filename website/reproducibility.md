---
title: Reproducibility
---

## Overview

Reproducibility is an important part of this project. Our goal is to make the data preparation, statistical analyses, visualizations, and reported findings transparent and reproducible.

Each research section includes documented analysis code, a Conda software environment, a Makefile, automated tests, and detailed reproduction instructions.

The complete project materials are available in our [GitHub repository](https://github.com/UCB-stat159-f26/final-project-2-team-30).

## Repository Organization

The repository is organized by the purpose of each file, with separate subdirectories for the individual research sections.

| Directory | Description |
| --- | --- |
| `code/` | Data preparation, analysis scripts, and reusable functions |
| `data/` | Original and cleaned datasets |
| `figures/` | Generated visualizations |
| `outcome/` | Saved numerical results and additional figures |
| `report/` and `reports/` | Analysis reports and report source files |
| `tests/` | Automated tests |
| `environments/` | Conda software environment configurations |
| `makefiles/` | Automated reproduction workflows |
| `readmes/` | Detailed instructions for each research section |
| `licenses/` | Licensing information |
| `ai_documentation/` and `ai documentation/` | Documentation of AI assistance |
| `website/` | Source files for the group website |
| `myst.yml` | MyST website configuration and navigation |

The original datasets are preserved separately from the cleaned datasets. This allows the data preparation process to be repeated without modifying the original records.

## Getting Started

### Software Requirements

The following software is needed to reproduce the project:

- Git
- Conda
- GNU Make
- R
- Quarto
- MyST Markdown CLI for the group website

The R packages and analysis-specific dependencies are specified in the individual Conda environment files.

### Clone the Repository

Open a terminal and run:

```bash
git clone https://github.com/UCB-stat159-f26/final-project-2-team-30.git
cd final-project-2-team-30
```

All reproduction commands below should be executed from the repository root.

### Required Raw Data

The Temporal Patterns, Geographic Distribution, and Year-to-Year Stability analyses use the following shared data files:

```text
data/raw/
├── callsforservice_csv.csv
├── Berkeley_PD_Stop_Data_2024-Current.csv
├── berkeley_city_boundary.geojson
└── berkeley_area_zcta_2020.geojson
```

The Incident Category Analysis uses separate data snapshots:

```text
data/Category/raw/
├── callsforservice_pst_15-19.csv
└── Arrests_Log.csv
```

These original data snapshots should be used when reproducing the reported results. Downloading newer versions of the datasets may produce different results because the source datasets can be updated over time.

See the [Data Overview](data.md) page for additional information about the datasets, study periods, and preparation methods.

## Software Environments

Each research section has its own Conda environment to manage software dependencies.

| Research Section | Environment Name |
| --- | --- |
| A. Temporal Patterns | `stat159-temporal-patterns` |
| B. Geographic Distribution | `stat159-geographic` |
| D. Year-to-Year Stability | `stat159-year-to-year-stability` |
| C. Incident Category Analysis | `stat159-final-project` |

Using separate environments allows each analysis to maintain its own software requirements.

The environment configurations specify the required packages, although not every dependency version is fully pinned.

## Recommended Reproduction Order

The recommended execution order is:

1. A. Temporal Patterns
2. D. Year-to-Year Stability
3. B. Geographic Distribution
4. C. Incident Category Analysis

This execution order differs from the reading order of the website because some analyses share cleaned datasets.

The Year-to-Year Stability workflow prepares both the cleaned Calls for Service dataset and the cleaned Police Stops dataset. The Geographic Distribution workflow requires the cleaned Calls for Service dataset produced by the Year-to-Year Stability analysis.

The Temporal Patterns and Incident Category analyses use their own data preparation workflows.

## A. Temporal Patterns

### Create the Environment

```bash
make -f makefiles/Temporal-Patterns/Makefile env
conda activate stat159-temporal-patterns
```

### Reproduce the Complete Analysis

```bash
make -f makefiles/Temporal-Patterns/Makefile all
```

This command automatically:

1. Validates the original raw datasets.
2. Cleans the Calls for Service and Police Stops datasets.
3. Runs the automated tests.
4. Performs the weekday and weekend analysis.
5. Performs the hourly concentration analysis.
6. Generates all four figures.
7. Renders both Quarto reports to HTML.

### Run Tests Separately

```bash
make -f makefiles/Temporal-Patterns/Makefile test
```

This target also runs the data validation and cleaning steps required by the tests.

### Generated Outputs

| Directory | Contents |
| --- | --- |
| `data/Temporal-Patterns/` | Cleaned datasets |
| `figures/Temporal-Patterns/` | Four analysis figures |
| `outcome/Temporal-Patterns/` | Saved numerical results |
| `reports/Temporal-Patterns/` | A1 and A2 reports |

For detailed instructions, see the [Temporal Patterns README](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/readmes/Temporal-Patterns/README.md).

After completing this analysis, deactivate the environment:

```bash
conda deactivate
```

## D. Year-to-Year Stability

### Create the Environment

```bash
conda env create -f environments/Year-to-Year-Stability/environment.yml
```

If the environment already exists, update it instead:

```bash
conda env update -n stat159-year-to-year-stability -f environments/Year-to-Year-Stability/environment.yml
```

### Reproduce the Complete Analysis

```bash
make -f makefiles/Year-to-Year-Stability/Makefile all
```

The Makefile automatically executes the required commands using the corresponding Conda environment.

This workflow:

1. Cleans the Calls for Service dataset from 2021 to 2025.
2. Cleans the Police Stops dataset from 2024 to 2025.
3. Performs the D1 and D2 analyses.
4. Generates three figures.
5. Runs geographic ZIP code sensitivity checks.
6. Renders both Quarto reports to HTML.
7. Runs the automated function tests.

### Shared Cleaned Datasets

The workflow generates the following datasets:

| Dataset | Expected Records |
| --- | ---: |
| `data/Year-to-Year-Stability/calls_clean_2021_2025.csv` | 304,740 |
| `data/Geographic/stops_clean_2024_2025.csv` | 8,672 |

These datasets are also used in the Geographic Distribution analysis.

### Run Tests Separately

```bash
make -f makefiles/Year-to-Year-Stability/Makefile test
```

### Generated Outputs

| Directory | Contents |
| --- | --- |
| `data/Year-to-Year-Stability/` | Cleaned Calls for Service dataset |
| `data/Geographic/` | Shared cleaned Police Stops dataset |
| `figures/Year-to-Year-Stability/` | Three analysis figures |
| `reports/Year-to-Year-Stability/` | D1 and D2 reports |

For detailed instructions, see the [Year-to-Year Stability README](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/readmes/Year-to-Year-Stability/README.md).

## B. Geographic Distribution

### Create the Environment

```bash
conda env create -f environments/Geographic/environment.yml
```

If the environment already exists, update it instead:

```bash
conda env update -n stat159-geographic -f environments/Geographic/environment.yml
```

### Reproduce the Complete Analysis

Before running this workflow, make sure that the cleaned Calls for Service dataset generated by the Year-to-Year Stability analysis is available.

```bash
make -f makefiles/Geographic/Makefile all
```

This command automatically:

1. Checks that the cleaned Calls for Service dataset is available.
2. Cleans the Police Stops dataset.
3. Generates the 2025 geographic area summary.
4. Creates the geographic concentration and area gap figures.
5. Runs the geographic sensitivity analysis.
6. Renders the Quarto report to HTML.
7. Runs all four Geographic test scripts.

### Run Tests Separately

```bash
make -f makefiles/Geographic/Makefile test
```

### Generated Outputs

| Directory | Contents |
| --- | --- |
| `data/Geographic/` | Cleaned Police Stops dataset |
| `outcome/Geographic/` | Geographic figures, summaries, and sensitivity results |
| `report/Geographic/` | Geographic analysis report |

For detailed instructions, see the [Geographic Distribution README](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/readmes/Geographic/README.md).

## C. Incident Category Analysis

### Create the Environment

```bash
make -f makefiles/Category/Makefile env
```

This command creates or updates the `stat159-final-project` Conda environment.

The Makefile manages the environment directly, so manual activation is not required.

### Reproduce the Complete Analysis

```bash
make -f makefiles/Category/Makefile all
```

This command automatically:

1. Inspects and prepares the original Calls for Service and Arrests datasets.
2. Generates cleaned datasets.
3. Renders the data inspection document to HTML.
4. Analyzes call-category composition.
5. Compares geographic area shares before and after excluding the most common call category.
6. Examines arrest-charge composition across arrest types.
7. Generates figures and numerical summaries.
8. Runs all three automated test scripts.

### Run Tests Separately

```bash
make -f makefiles/Category/Makefile test
```

### Generated Outputs

| Directory | Contents |
| --- | --- |
| `data/Category/processed/` | Prepared Calls and Arrests datasets |
| `outcome/Category/` | Analysis figures and numerical summaries |
| `code/Category/` | Data inspection HTML and supporting resources |

The current automated workflow generates the analysis outputs and data inspection HTML. Rendering a separate final PDF report is not included in the current Makefile.

For detailed instructions, see the [Incident Category README](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/readmes/Category/README.md).

## Automated Testing

Automated tests are included to verify selected data preparation and statistical calculation functions.

| Research Section | Test Scripts | Main Purpose |
| --- | ---: | --- |
| Temporal Patterns | 1 | Temporal classification, data cleaning, and statistical calculations |
| Geographic Distribution | 4 | Stop cleaning, geographic summaries, plotting, and sensitivity calculations |
| Year-to-Year Stability | 1 | Geographic shares, rankings, and year-to-year changes |
| Incident Category Analysis | 3 | Category shares, area comparisons, and arrest-charge calculations |

In total, the project contains nine automated test scripts.

These tests help verify that selected functions behave as expected. However, passing the tests does not guarantee that every analytical assumption or interpretation is correct.

## Reproducibility Verification

The individual research section READMEs document successful execution of their analysis workflows and automated tests.

The Geographic Distribution and Year-to-Year Stability analyses also compared selected regenerated outputs against previously saved results.

Some visual outputs may have small differences when generated in different software environments. These differences may result from graphics rendering, package versions, or operating system differences.

The original data snapshots, documented software environments, reusable functions, and automated workflows help reduce these sources of variation.

## Reproducing the Website

The group website was developed using MyST Markdown.

The website integrates the four research sections, data descriptions, visualizations, overall conclusions, reproduction instructions, author contributions, and references.

The website source files are stored in `website/`, and the navigation and website configuration are defined in `myst.yml`.

### Install MyST

With Node.js and npm installed, install the MyST command-line interface if it is not already available:

```bash
npm install -g mystmd
```

### Preview the Website Locally

From the repository root, run:

```bash
myst start
```

Open the local website address displayed in the terminal.

### Build the Website

To generate a static HTML version of the website, run:

```bash
myst build --html
```

The website can be rebuilt from its source files and the saved analysis figures.

The statistical analysis workflows should be completed before rebuilding the website if any required figures or numerical results are missing.

## AI Documentation

The team used AI assistance during different stages of the project, including understanding code, debugging, reviewing analysis methods, and resolving technical issues.

Individual AI documentation files provide additional information about how AI was used in each research section.

| Research Section | AI Documentation |
| --- | --- |
| Temporal Patterns | [AI Documentation](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/ai_documentation/Temporal-Patterns/AI_Documentation.md) |
| Geographic Distribution | [AI Documentation](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/ai%20documentation/Geographic/ai_documentation.txt) |
| Year-to-Year Stability | [AI Documentation](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/ai_documentation/Year-to-Year-Stability/AI_Documentation.md) |
| Incident Category Analysis | [AI Documentation](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/ai%20documentation/Category/ai_documentation.txt) |

## Licensing

Licensing information is documented separately for each research section in the `licenses/` directory.

The original code, documentation, and visualizations are subject to the licenses specified by their respective contributors.

The original Berkeley Police Department datasets and externally sourced geographic materials remain subject to the terms of their original providers.

See the [Licenses Directory](https://github.com/UCB-stat159-f26/final-project-2-team-30/tree/main/licenses) for additional information.

## Summary

This project combines preserved raw datasets, documented data preparation, reusable R functions, automated testing, Conda environments, Makefiles, saved results, and an integrated research website.

These components make our analysis more transparent and allow other researchers to examine our methods, reproduce our findings, and build upon our work.


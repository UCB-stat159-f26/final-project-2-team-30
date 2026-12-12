---
title: Reproducibility
---

## Overview

This project emphasizes transparent and reproducible statistical research. Our data preparation, analysis scripts, statistical calculations, visualizations, and automated tests are organized within a unified project workflow.

All project materials are available in our [GitHub repository](https://github.com/UCB-stat159-f26/final-project-2-team-30).

## Repository Organization

| File or Directory | Description |
| --- | --- |
| `code/` | Data preparation, analysis scripts, and reusable functions |
| `data/` | Original and cleaned datasets |
| `outcome/` | Generated figures, tables, and numerical results |
| `tests/` | Automated tests |
| `website/` | Website source files and assets |
| `.github/workflows/` | Automated website deployment |
| `README.md` | Project overview and reproduction instructions |
| `ai-documentation.txt` | Consolidated team AI documentation |
| `author_contributions_reflections.qmd` | Author contributions and personal reflections |
| `instructions.md` | Original project instructions |
| `Makefile` | Unified project reproduction workflow |
| `environment.yml` | Unified Conda environment |
| `report.qmd` | Integrated Quarto report source |
| `report.html` | Integrated HTML report |
| `report.pdf` | Integrated PDF report |
| `LICENSE.md` | Unified team licensing policy |
| `myst.yml` | Website configuration and navigation |

The original datasets are preserved separately from the cleaned datasets so that data preparation can be repeated without modifying the original records.

## Getting Started

### Software Requirements

To reproduce the statistical analyses, install:

- Git
- Conda
- GNU Make

R, Quarto, Node.js, npm, Jupyter, and the required R packages are managed through the unified Conda environment.

### Clone the Repository

```bash
git clone https://github.com/UCB-stat159-f26/final-project-2-team-30.git
cd final-project-2-team-30
```

All commands below should be executed from the repository root.

### Required Raw Data

Parts A, B, and D use the following original data files:

```text
data/raw/
├── callsforservice_csv.csv
├── Berkeley_PD_Stop_Data_2024-Current.csv
├── berkeley_city_boundary.geojson
└── berkeley_area_zcta_2020.geojson
```

Part C uses separate data snapshots:

```text
data/Category/raw/
├── callsforservice_pst_15-19.csv
└── Arrests_Log.csv
```

The original data snapshots should be used to reproduce the reported findings. Downloading newer versions may produce different results.

See the [Data Overview](data.md) page for information about the datasets, study periods, and preparation methods.

## Reproduce the Complete Project

### Step 1: Create the Software Environment

```bash
make env
```

This command creates or updates the unified Conda environment named `stat159-final-project`.

The environment is defined in `environment.yml` and includes R 4.4, Quarto, Make, Git, Node.js 22, Jupyter, IRkernel, IRdisplay, and the required R packages.

### Step 2: Run the Complete Workflow

```bash
make all
```

The root Makefile automatically:

- Prepares and cleans the required datasets.
- Generates shared datasets for Parts B and D.
- Executes all four research analyses.
- Runs the automated tests.
- Generates figures and numerical results.
- Renders the integrated Quarto report to HTML.
- Registers the R kernel in the project environment.
- Installs the pinned MyST version (1.10.1).
- Clears the previous notebook execution cache.
- Executes all five computational notebooks, including EDA and Parts A, B, C, and D.
- Builds the static MyST website.

Manual activation of the Conda environment is not required because the Makefile manages the environment directly.

### Step 3: View the Results

The generated figures and numerical results are organized in:

```text
outcome/
├── Temporal-Patterns/
├── Geographic/
├── Year-to-Year-Stability/
└── Category/
```

The integrated report is generated as `report.html` in the repository root.

The complete static website, including all five executed computational notebooks, is generated in `_build/html/`.

The final report files are available in the repository:

- [Quarto source document](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/report.qmd)
- [HTML report file](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/report.html)
- [PDF report](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/report.pdf)

A PDF version, `report.pdf`, is also provided in the repository. The current root Makefile automatically renders the HTML report but does not regenerate the PDF version.

## Reproduce Individual Research Sections

After creating the unified environment, individual analyses can be reproduced using the following commands:

| Command | Research Section |
| --- | --- |
| `make a` | A. Temporal Patterns |
| `make b` | B. Geographic Distribution |
| `make d` | D. Year-to-Year Stability |
| `make c` | C. Incident Categories |
| `make shared-data` | Shared data preparation for Parts B and D |
| `make report` | All analyses and integrated HTML report |
| `make website` | All analyses, tests, integrated report, computational notebooks, and static website |

The Makefile manages the shared data dependencies for Parts B and D automatically.

Additional project documentation and reproduction instructions are available in the [unified README](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/README.md).

## Reproduce the Project Using Binder

Binder provides a browser-based environment for reproducing the project without manually installing the software environment on a local computer.

[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/UCB-stat159-f26/final-project-2-team-30/main)

The initial Binder launch may take several minutes because Binder needs to build the software environment and start a server. Subsequent launches may be faster if the environment has already been built.

After launching Binder, open a terminal in the repository root and run:

```bash
make USE_ACTIVE_ENV=1 all
```

This command uses the active Binder environment instead of creating a separate Conda environment.

## Automated Testing

The project contains nine automated test scripts that verify selected data preparation functions, statistical calculations, and analysis procedures.

| Research Section | Test Scripts | Main Purpose |
| --- | ---: | --- |
| Temporal Patterns | 1 | Temporal classification, data cleaning, and statistical calculations |
| Geographic Distribution | 4 | Stop cleaning, geographic summaries, plotting, and sensitivity calculations |
| Year-to-Year Stability | 1 | Geographic shares, rankings, and year-to-year changes |
| Incident Categories | 3 | Category shares, area comparisons, and arrest-charge calculations |
| **Total** | **9** | |

The automated tests are included in the unified reproduction workflow.

Passing these tests helps verify that selected functions behave as expected, but does not guarantee that every analytical assumption or interpretation is correct.

## Reproducibility Verification

The earlier analysis and report workflow was successfully tested in two separate computing environments. The workflow was subsequently extended to execute all five computational notebooks and generate the complete MyST website.

### Berkeley JupyterHub

The project was tested in a separate Git worktree using the unified `stat159-final-project` Conda environment.

The `make all` command completed successfully with exit status 0. All four research sections completed, all nine automated test scripts passed, and the integrated HTML report was successfully generated.

No tracked files were modified after completing the earlier reproduction test.

The expanded workflow was subsequently tested in Berkeley JupyterHub using the active project Conda environment. Running `make USE_ACTIVE_ENV=1 all` completed successfully with exit status 0. All four research analyses and nine automated test scripts passed, all five computational notebooks were executed after clearing the execution cache, and all 16 MyST website pages were successfully built.

### Binder

The earlier analysis and report workflow was also successfully reproduced in an independent Binder environment using R 4.4.3 and Quarto 1.11.9. The expanded workflow, including computational notebook execution, has not yet been independently verified in Binder.

Running `make USE_ACTIVE_ENV=1 all` completed successfully with exit status 0. All four research sections completed, all nine automated test scripts passed, the analytical outputs were regenerated, and the integrated HTML report was successfully rendered.

The key numerical results were consistent with those obtained in the original development environment.

### Reproducibility Limitations

The Geographic Distribution and Year-to-Year Stability analyses also compared selected regenerated outputs against previously saved results.

Small differences in visual outputs may occur because of package versions, graphics rendering, or operating system differences. Although the unified environment specifies the required dependencies, not every package version is fully pinned.

Using the original data snapshots, documented software environment, reusable functions, and automated workflows helps reduce these sources of variation.

## Reproducing the Website

The group website was developed using MyST Markdown. Its source files are stored in `website/`, and its configuration and navigation are defined in `myst.yml`.

### Install MyST

The Makefile automatically installs MyST 1.10.1 locally when running `make all` or `make website`. No separate MyST installation is required for the automated workflow.

For manual website preview, MyST can also be installed globally:

```bash
npm install -g mystmd@1.10.1
```

### Preview the Website

From the repository root, run:

```bash
myst start
```

Open the local website address displayed in the terminal.

### Build the Website

To reproduce the complete website, including all computational notebooks, run:

```bash
make website
```

The Makefile automatically registers the R kernel, installs MyST 1.10.1, clears the previous notebook execution cache, executes the notebooks, and builds the static website.

The generated website is stored in `_build/html/`.

### Website Deployment

The repository includes a GitHub Actions workflow that builds and deploys the website to GitHub Pages.

The generated `_build/` directory is excluded from Git because the website can be rebuilt from its source files and saved analysis outputs.

## AI Documentation

The team used AI assistance during different stages of the project, including understanding code, debugging, reviewing analysis methods, and resolving technical issues.

The team's complete AI usage documentation is available in [ai-documentation.txt](https://github.com/UCB-stat159-f26/final-project-2-team-30/blob/main/ai-documentation.txt).

See the [Team Contributions](contributions.md) page for individual contributions and personal reflections.

## Licensing

See the [License](license.md) page for the unified team licensing policy and third-party data terms.

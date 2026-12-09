# Part D: Year-to-Year Stability

## Overview

This part of the STAT 159 Final Project examines how stable
the geographic distribution of Berkeley police activity remained
over time.

We analyze Berkeley Police Department Calls for Service data
from 2021 to 2025 and compare the geographic distributions of
calls for service and police stops between 2024 and 2025.

The analysis uses cleaned datasets, reusable R functions,
visualizations, and Quarto reports.

## Research Questions

### D1: Geographic Stability of Calls for Service

Which geographic areas consistently account for the highest shares
of Berkeley calls for service from 2021 to 2025?

We calculate annual call shares by ZIP code and examine whether
the highest-ranked areas remain consistent across five years.

### D2: Changes in Calls and Police Stops

How did the geographic distributions of calls for service and
police stops change between 2024 and 2025, and which areas
showed changes in opposite directions?

We compare annual geographic shares and identify areas where
call shares increased while stop shares decreased, or vice versa.

## Data Sources and Cleaning

We use Berkeley Police Department Calls for Service and Police
Stops datasets. The original datasets are stored in `data/raw/`.
The cleaning scripts preserve the original files and generate
separate cleaned CSVs for analysis.

### Calls for Service (2021–2025)

**Cleaning script:** `code/Year-to-Year-Stability/clean_calls.R`

**Cleaned dataset:** `data/Year-to-Year-Stability/calls_clean_2021_2025.csv`

The original Calls dataset contains 351,184 records. We converted
UTC timestamps to Berkeley local time and retained records from
2021 to 2025 with City recorded as Berkeley and valid five-digit
ZIP codes. These initial filters retained 306,590 records.

We then excluded 1,847 records with nonempty
`NonBerkeley_Address` fields because their geographic assignments
were potentially inconsistent or uncertain. This included 20
records labeled as possible Berkeley addresses but with uncertain
ZIP assignments. We also excluded three records associated with
Santa Rita Jail, located outside Berkeley.

The final cleaned dataset contains **304,740 calls** across
13 ZIP codes.

### Police Stops (2024–2025)

**Cleaning script:** `code/Geographic/clean_stops_2024_2025.R`

**Cleaned dataset:** `data/Geographic/stops_clean_2024_2025.csv`

The Stops dataset was cleaned by the Geographic Distribution team.
Records were checked using their reported city, geographic
coordinates, and the Berkeley city boundary. Valid stops were
assigned to 2020 Census ZIP Code Tabulation Areas (ZCTAs).

The cleaned dataset contains:

| Year | Cleaned Stops |
|------|---------------|
| 2024 | 4,362 |
| 2025 | 4,310 |
| **Total** | **8,672** |

### Geographic Comparison

Calls are grouped by recorded ZIP code, while police stops are
assigned to 2020 Census ZCTAs. These geographic definitions are
similar but not identical.

For D2, we use the union of ZIP/ZCTA area codes represented in
the two cleaned datasets. This produces 13 study areas, with
zero counts assigned where a dataset has no records in an area.

## Project Structure

The following files are used for Part D.

```text

code/                                      # R scripts for data cleaning and analysis
├── Year-to-Year-Stability/               # Part D analysis code
│   ├── clean_calls.R                     # Clean Calls for Service data (2021–2025)
│   ├── analysis_functions.R              # Reusable functions for geographic analysis
│   ├── d1_calls_stability.R              # D1: Analyze annual geographic stability
│   ├── d2_calls_stops.R                  # D2: Compare changes in calls and stops
│   ├── check_d1_zip_sensitivity.R        # Test D1 rankings with selected ZIP exclusions
│   └── check_d2_zip_sensitivity.R        # Test D2 patterns with selected ZIP exclusions
└── Geographic/                           # Shared code from Geographic Distribution
    └── clean_stops_2024_2025.R           # Clean and assign police stops to ZCTAs

data/                                      # Raw and cleaned datasets
├── raw/                                  # Original data and geographic boundaries
│   ├── callsforservice_csv.csv           # Original Calls for Service records
│   ├── Berkeley_PD_Stop_Data_2024-Current.csv  # Original Police Stops records
│   ├── berkeley_city_boundary.geojson    # Berkeley city boundary
│   └── berkeley_area_zcta_2020.geojson   # 2020 Census ZCTA boundaries
├── Year-to-Year-Stability/               # Cleaned Calls data for Part D
│   └── calls_clean_2021_2025.csv         # Final cleaned Calls dataset
└── Geographic/                           # Cleaned Stops data shared by teammate
    └── stops_clean_2024_2025.csv         # Final cleaned Stops dataset

figures/                                   # Generated analysis visualizations
└── Year-to-Year-Stability/
    ├── d1_top3_share.png                 # Annual shares of the top 3 ZIP codes
    ├── d1_zip_heatmap.png                # Heatmap of annual shares by ZIP code
    └── d2_share_changes.png              # Scatter plot of calls and stops changes

reports/                                   # Quarto analysis reports
└── Year-to-Year-Stability/
    ├── d1_results.qmd                    # D1 methods, results, and limitations
    └── d2_results.qmd                    # D2 methods, results, and limitations

tests/                                     # Automated tests
└── Year-to-Year-Stability/
    └── test_analysis_functions.R         # Test reusable R functions

environments/                              # Reproducible software environments
└── Year-to-Year-Stability/
    └── environment.yml                   # Conda dependencies for Part D

makefiles/                                 # Automated reproduction workflows
└── Year-to-Year-Stability/
    └── Makefile                          # Run cleaning, analysis, reports, and tests

readmes/                                   # Project instructions
└── Year-to-Year-Stability/
    └── README.md                         # Part D overview and reproduction guide

ai_documentation/                          # Documentation of AI assistance
└── Year-to-Year-Stability/
    └── AI_Documentation.md               # AI usage, example prompts, and verification

licenses/                                 # Licensing information
└── Year-to-Year-Stability/
    └── LICENSE.md                       # Part D code, reports, and data license terms

```

The cleaning scripts prepare the datasets, while the D1 and D2
scripts perform the analyses and generate figures. The reusable
functions are stored in `analysis_functions.R`, with corresponding
tests in `test_analysis_functions.R`.

The Quarto files contain the written analysis and results.

## How to Reproduce

Run all commands from the root of the project repository.

### 1. Set Up the Environment

Create the Conda environment using the provided configuration:

```bash
conda env create -f environments/Year-to-Year-Stability/environment.yml
```

Activate the environment:

```bash
conda activate stat159-year-to-year-stability
```

The environment includes R, sf, ggplot2, ggrepel, and Quarto.

If JupyterLab has system-level R environment variables set, use
the following command pattern to run R scripts with the Conda
environment's R installation:

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript path/to/script.R
```

### 2. Clean the Data

Run the cleaning scripts after activating the Conda environment.

**Step 1: Clean Calls for Service (2021–2025)**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript code/Year-to-Year-Stability/clean_calls.R
```

This generates:

`data/Year-to-Year-Stability/calls_clean_2021_2025.csv`

Expected output: **304,740 cleaned calls**.

**Step 2: Clean Police Stops (2024–2025)**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript code/Geographic/clean_stops_2024_2025.R
```

This generates:

`data/Geographic/stops_clean_2024_2025.csv`

Expected output: **8,672 cleaned stops** (4,362 in 2024 and
4,310 in 2025).

Both cleaning scripts require the original datasets in `data/raw/`.
The Stops cleaning script additionally requires the Berkeley city
boundary and 2020 Census ZCTA boundary GeoJSON files.

Both cleaning scripts were tested using the Conda environment.
The regenerated CSV files were compared against the existing
cleaned datasets and found to be byte-for-byte identical.

### 3. Run the Analyses

After cleaning both datasets, run the D1 and D2 analysis scripts.

**D1: Year-to-Year Stability of Calls for Service**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript code/Year-to-Year-Stability/d1_calls_stability.R
```

This script calculates annual geographic shares and rankings of
calls for service from 2021 to 2025.

It generates two figures:

- `figures/Year-to-Year-Stability/d1_top3_share.png`
- `figures/Year-to-Year-Stability/d1_zip_heatmap.png`

**D2: Changes in Calls and Police Stops (2024–2025)**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript code/Year-to-Year-Stability/d2_calls_stops.R
```

This script compares the geographic shares of calls and police
stops between 2024 and 2025, including areas with changes in
opposite directions.

It generates:

- `figures/Year-to-Year-Stability/d2_share_changes.png`

Both analyses use the cleaned datasets generated in Step 2.

#### Geographic ZIP Code Sensitivity Checks

We conducted additional sensitivity checks to examine whether
selected ZIP codes commonly associated with neighboring cities
affected the main findings.

As a hypothetical test, we excluded calls assigned to ZIP codes
94608, 94609, and 94618. This does not mean that all records
in these areas were confirmed to be outside Berkeley.

**D1 Sensitivity Check**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript code/Year-to-Year-Stability/check_d1_zip_sensitivity.R
```

This excludes 287 calls across 2021–2025. The top three ZIP code
rankings remain unchanged in all five years.

**D2 Sensitivity Check**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript code/Year-to-Year-Stability/check_d2_zip_sensitivity.R
```

This excludes 145 calls from 2024–2025 while leaving the cleaned
Stops dataset unchanged. The opposite-direction classifications
remain unchanged across all 13 study areas.

These checks assess the robustness of the findings to this
specific exclusion. They do not independently verify individual
addresses or correct potentially inaccurate ZIP assignments.

### 4. Generate the Quarto Reports

After running the D1 and D2 analysis scripts, render the
Quarto reports to HTML.

**D1 Report**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  quarto render reports/Year-to-Year-Stability/d1_results.qmd --to html
```

**D2 Report**

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  quarto render reports/Year-to-Year-Stability/d2_results.qmd --to html
```

The generated reports are:

- `reports/Year-to-Year-Stability/d1_results.html`
- `reports/Year-to-Year-Stability/d2_results.html`

These reports summarize the methods, results, visualizations,
and limitations of the D1 and D2 analyses.

The HTML files are generated outputs and can be reproduced
from the Quarto source files.

### 5. Run the Automated Tests

Run the test script to verify the reusable analysis functions.

```bash
env -u R_HOME -u R_LIBS -u R_LIBS_USER -u R_LIBS_SITE \
  Rscript tests/Year-to-Year-Stability/test_analysis_functions.R
```

The test script checks the functions used to count records,
calculate annual geographic shares, rank areas by share,
and calculate year-to-year changes.

Expected output:

```text
All analysis function tests passed!
```

These tests help verify the analysis functions independently
from the full D1 and D2 workflows.

### 6. Reproduce Everything with Make

Alternatively, the entire Part D workflow can be reproduced
using the provided Makefile.

From the repository root, run:

```bash
make -f makefiles/Year-to-Year-Stability/Makefile all
```

This command automatically:

1. Cleans the Calls for Service dataset.
2. Cleans the Police Stops dataset.
3. Runs the D1 and D2 analyses.
4. Generates the three figures.
5. Runs the D1 and D2 geographic ZIP code sensitivity checks.
6. Renders both Quarto reports to HTML.
7. Runs the automated function tests.

The Makefile uses the `stat159-year-to-year-stability` Conda
environment and runs all steps in the required order.

The complete Makefile workflow was successfully tested with
the existing Conda environment.

## License

The licensing conditions for Part D are documented in [LICENSE.md](../../licenses/Year-to-Year-Stability/LICENSE.md).

The proposed licenses are:

- **MIT License:** Original R scripts, reusable functions, tests, and Makefile.
- **CC BY 4.0:** Original written reports, README documentation, and visualizations.
- **Third-Party Data:** Berkeley Police Department datasets and externally sourced geographic materials remain subject to their original providers' terms.

These licensing conditions apply only to the original materials created for Part D and are subject to confirmation by the relevant contributors.

## Personal Reflection

While working on Part D, one of the biggest challenges for me was deciding how to clean the Calls for Service data. At first, I thought filtering records by City and NonBerkeley_Address would be enough to identify Berkeley calls. However, my teammate later noticed that some ZIP codes in our results were commonly associated with neighboring cities. This made me question whether our filtering decisions were completely reliable. I realized that even when the code runs successfully and the results look reasonable, there may still be problems with the underlying data.

Instead of immediately removing those ZIP codes to make our results look more consistent with Berkeley's geographic boundaries, I decided to investigate the issue further. We conducted additional sensitivity checks by excluding selected ZIP codes and comparing the results with our original analysis. Although the main findings in D1 and D2 remained unchanged, I understood that this did not necessarily mean every geographic assignment was correct. This experience taught me that data cleaning involves making judgments, and those decisions should be clearly explained rather than hidden.

Another important thing I learned was the value of reproducibility. By organizing reusable R functions, automated tests, a Conda environment, and a Makefile, I was able to reproduce the analysis from the original data. In future projects, I would like to investigate potential data inconsistencies earlier instead of only checking whether my final results are correct. I also learned that discussing unexpected findings with teammates can reveal problems that I might not notice when working on my own.

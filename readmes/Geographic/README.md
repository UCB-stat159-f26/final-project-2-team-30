# Geographic Distribution of Calls and Police Stops

## Project Overview

This part of the STAT 159 Final Project studies the geographic distribution of calls for service and police stops in Berkeley in 2025. We used data from the Berkeley Police Department to compare how calls and stops were distributed across different ZIP code areas.

My teammate prepared the cleaned Calls for Service data, while I cleaned the Police Stops data and worked on the geographic analysis, visualizations, sensitivity checks, and tests.

We focused on two research questions:

- **B1:** Are calls for service more geographically concentrated than police stops?
- **B2:** Which areas show the largest differences between their shares of citywide calls for service and police stops?

## Project Structure

The files for this analysis are organized as follows:

```text
code/Geographic/
├── clean_stops_2024_2025.R
├── summarize_areas.R
├── plot_helpers.R
├── plot_concentration.R
├── plot_area_gaps.R
├── sensitivity_helpers.R
└── check_sensitivity_2025.R

data/
├── raw/
│   ├── Berkeley_PD_Stop_Data_2024-Current.csv
│   ├── callsforservice_csv.csv
│   ├── berkeley_city_boundary.geojson
│   └── berkeley_area_zcta_2020.geojson
├── Geographic/
│   └── stops_clean_2024_2025.csv
└── Year-to-Year-Stability/
    └── calls_clean_2021_2025.csv

outcome/Geographic/
├── area_summary_2025.csv
├── concentration_2025.png
├── area_gaps_2025.png
├── sensitivity_concentration_2025.csv
└── sensitivity_gaps_2025.csv

tests/Geographic/
├── test_clean_stops.R
├── test_area_summary.R
├── test_plot_helpers.R
└── test_sensitivity_helpers.R

environments/Geographic/
└── environment.yml

makefiles/Geographic/
└── Makefile

report/Geographic/
└── report.qmd

readmes/Geographic/
└── README.md

ai documentation/Geographic/
└── ai_documentation.txt

licenses/
└── Geographic/
    └── LICENSE.md
```

### Code

- `clean_stops_2024_2025.R` cleans the police stop records, counts each stop once, checks locations against the Berkeley city boundary, and assigns stops to Census ZCTAs.
- `summarize_areas.R` calculates the number and percentage of calls and stops in each area for 2025.
- `plot_helpers.R` contains reusable functions for the two geographic figures.
- `plot_concentration.R` creates the cumulative concentration plot.
- `plot_area_gaps.R` creates the bar chart comparing call and stop shares.
- `sensitivity_helpers.R` contains functions for calculating concentration measures and geographic gaps.
- `check_sensitivity_2025.R` compares the original results with two hypothetical ZIP code exclusion scenarios.

### Data and Outputs

The `data/raw/` folder contains the original police stop records and geographic boundary files. The cleaned Stops dataset is saved in `data/Geographic/`, while the cleaned Calls dataset is prepared by my teammate in `data/Year-to-Year-Stability/`.

The `outcome/Geographic/` folder contains the 2025 area summary, two figures, and sensitivity analysis results.

### Other Files

- `tests/Geographic/` contains four test scripts.
- `environments/Geographic/environment.yml` defines the Conda environment.
- `makefiles/Geographic/Makefile` automates the workflow.
- `report/Geographic/report.qmd` contains the geographic analysis report.
- `ai documentation/Geographic/ai_documentation.txt` explains how I used ChatGPT during the project.

## How to Reproduce

All commands should be run from the repository root.

### 1. Set Up the Environment

The analysis uses R, `sf`, `ggplot2`, `ggrepel`, Quarto, and Conda. The required dependencies are listed in `environments/Geographic/environment.yml`.

Create the environment:

```bash
conda env create -f environments/Geographic/environment.yml
```

This creates an environment named `stat159-geographic`.

### 2. Prepare the Data

The police stop cleaning script requires the original Stops CSV and two geographic boundary files in `data/raw/`.

The analysis also requires:

```text
data/Year-to-Year-Stability/calls_clean_2021_2025.csv
```

This Calls dataset is produced by my teammate's cleaning workflow. Both cleaned datasets are needed for the geographic analysis. The final merged repository should include the required files from both team members.

### 3. Run the Complete Analysis

Run:

```bash
make -f makefiles/Geographic/Makefile all
```

This command will:

1. Check that the cleaned Calls data is available.
2. Clean the police stop records for 2024–2025.
3. Create the 2025 area summary.
4. Generate the B1 and B2 figures.
5. Run the ZIP code sensitivity analysis.
6. Render the HTML report.
7. Run all four Geographic tests.

The results are saved in `outcome/Geographic/`. The generated HTML report is saved as `report/Geographic/report.html`.

### 4. Run Tests Separately

To run all four tests without rebuilding the complete analysis:

```bash
make -f makefiles/Geographic/Makefile test
```

The tests cover stop cleaning, area summaries, plotting functions, and sensitivity calculations. The Makefile runs the tests using the `stat159-geographic` Conda environment.

## Main Results

The 2025 analysis includes **59,369 calls for service and 4,310 unique police stops**, covering 13 geographic areas.

### B1. Geographic Concentration

![Geographic concentration of calls and police stops](../../outcome/Geographic/concentration_2025.png)

The figure shows the cumulative percentage of calls and stops as areas are added from highest to lowest count. Each series is ranked separately.

The top three areas accounted for 69.70% of police stops, compared with 63.37% of calls for service. The Herfindahl index (HHI) was also higher for stops (0.2044) than for calls (0.1757).

These results suggest that police stops were more geographically concentrated than calls for service in 2025.

### B2. Differences Between Call and Stop Shares

![Differences between call and stop shares](../../outcome/Geographic/area_gaps_2025.png)

For each area, I calculated its percentage of total calls and stops. I then subtracted the call percentage from the stop percentage.

A positive gap means that the area had a higher share of police stops, while a negative gap means that it had a higher share of calls for service.

Area 94704 had the largest positive gap. It accounted for 31.44% of stops and 25.87% of calls, giving a difference of +5.57 percentage points.

Area 94703 had the largest negative gap. It accounted for 20.80% of calls and 16.26% of stops, giving a difference of −4.53 percentage points.

These results show that calls and police stops were not distributed equally across all areas.

## Sensitivity Analysis

While reviewing the cleaned Calls for Service data, we noticed that some calls had ZIP codes commonly associated with neighboring cities, even though their recorded city was Berkeley.

Instead of immediately removing these records, I compared three scenarios:

1. The original cleaned data.
2. Excluding ZIP codes 94608, 94609, and 94618.
3. Excluding those three ZIP codes and 94706.

| Scenario | Calls Top 3 Share | Stops Top 3 Share |
|---|---:|---:|
| Original data | 63.37% | 69.70% |
| Exclude 94608, 94609, 94618 | 63.44% | 69.70% |
| Also exclude 94706 | 64.01% | 69.70% |

Police stops remained more geographically concentrated than calls across all three scenarios. Areas 94704 and 94703 also remained the largest positive and negative gaps.

These scenarios were hypothetical sensitivity checks. They do not prove that the excluded calls occurred outside Berkeley.

## Testing and Reproducibility

I wrote four test scripts to check different parts of the analysis:

- `test_clean_stops.R` uses synthetic data to check duplicate stops, missing coordinates, geographic boundaries, ZCTA assignments, and conflicting records.
- `test_area_summary.R` checks the area counts, percentages, and inclusion of all observed areas.
- `test_plot_helpers.R` checks cumulative shares, ranking, and geographic gap labels.
- `test_sensitivity_helpers.R` checks concentration measures and gap calculations using small examples.

All four tests passed in the `stat159-geographic` Conda environment.

I also ran `make all` to check the complete workflow. The four regenerated CSV files matched the previous outputs exactly. The two PNG files had small pixel differences between environments, but their dimensions, values, and visual content remained consistent.

The HTML report was generated successfully using Quarto.

## Limitations

Calls use recorded postal ZIP codes, while stops are assigned to 2020 Census ZCTAs using coordinates. ZIP codes and ZCTAs do not always have exactly the same boundaries, so the geographic comparison is approximate.

Calls were filtered using recorded city and address information rather than checking every call against the Berkeley city boundary. Some ZIP codes may also be incorrectly recorded.

The sensitivity analysis helps us understand whether selected ZIP code exclusions change the main results, but it does not resolve every geographic coding uncertainty.

## AI Documentation

I used ChatGPT to help review R scripts, debug data cleaning. I also used it to understand Git workflow issues.

More details and example prompts are recorded in:

`ai documentation/Geographic/ai_documentation.txt`

## License

The original code and documentation for the Geographic Distribution analysis (B1 and B2) are licensed under the MIT License. See `licenses/Geographic/LICENSE.md` for details.

Third-party datasets, geographic boundary files, and contributions from other team members are not covered by this license and remain subject to their own applicable terms.

## Personal Reflections

One of the biggest challenges in this project was realizing that my original data filtering method was not accurate enough. At first, I used 2024 because it was a complete year in the dataset, and the cleaned data could also be shared with my teammate. I had already finished the 2024 analysis, including data cleaning, calculations, and figures. However, when I reviewed my results, I noticed that the graphs included more ZIP codes than I expected for Berkeley. I looked up some of these ZIP codes and found that they were commonly associated with neighboring cities. This made me realize that filtering the data by the recorded city alone did not necessarily mean that every location was within Berkeley.

I decided to redo the geographic analysis instead of keeping the original results. Since I needed to clean the data, recalculate the summaries, and recreate the figures anyway, I started questioning why I was still using 2024. I realized that 2025 was also a complete year, while 2026 was incomplete. Therefore, I decided to use 2025, the most recent complete year. Although this meant repeating a large amount of work, I felt that it was important to correct the filtering method and improve the analysis rather than simply finish the project with the original results.

Another challenge was that calls and police stops used different geographic information. Calls had recorded ZIP codes, while stops had coordinates that could be checked against the Berkeley city boundary and assigned to Census ZCTAs. I also found some inconsistent ZIP codes in the Calls data. Instead of immediately removing these records, I used sensitivity analysis to check whether excluding them would change my conclusions. This taught me to investigate unexpected results and explain data limitations before making decisions.

I also learned more about automated testing and reproducibility. At first, I mainly focused on whether my code could run and produce the figures. Later, I wrote tests using synthetic data and created a Makefile and Conda environment to reproduce the full analysis. These steps helped me understand why getting a result once is not enough. I need to make sure the code works correctly and that other people can reproduce the results.

Finally, working with a teammate helped me improve my Git skills and understand the importance of collaboration. We worked on different branches and cleaned different datasets, but we both needed each other's data. Overall, this project taught me that data analysis is not only about writing code and making figures. It is also about questioning the results, finding mistakes, and being willing to redo the work when something is wrong.
---
title: D. Year-to-Year Stability
---

## Overview

This section examines whether the geographic distribution of recorded police activity in Berkeley remains consistent over time.

We first examine the stability of calls for service from 2021 to 2025 and then compare changes in the geographic distributions of calls for service and police stops between 2024 and 2025.

This analysis builds on the geographic distribution analysis by investigating whether the observed geographic patterns remain stable across years.

## Research Questions

::::{grid} 1 1 2 2

:::{card} D1. Stability of Calls for Service

Which areas consistently account for a large share of calls for service across complete years?
:::

:::{card} D2. Changes in Geographic Shares

How did the geographic distributions of calls for service and police stops change between 2024 and 2025, and which areas showed changes in opposite directions?
:::

::::

## Data and Preparation

The analyses use the following datasets:

- Berkeley Calls for Service
- Berkeley Police Stop Data

The study periods differ according to the research questions.

| Research Question | Dataset | Study Period |
| --- | --- | --- |
| D1 | Calls for Service | 2021–2025 |
| D2 | Calls for Service | 2024–2025 |
| D2 | Police Stop Data | 2024–2025 |

### Calls for Service

The original Calls for Service dataset contains 351,184 records.

Timestamps were converted to Berkeley local time before filtering records according to the study period, recorded city, and valid five-digit ZIP codes.

Additional geographic cleaning was performed to exclude records with potentially inconsistent or uncertain geographic assignments.

| Data Preparation Step | Remaining Records |
| --- | ---: |
| Original Dataset | 351,184 |
| Initial Filtering | 306,590 |
| Exclude Records with Uncertain Geographic Assignments | 304,743 |
| Exclude Santa Rita Jail Records | 304,740 |

A total of 1,847 records with potentially inconsistent or uncertain geographic assignments and three records associated with Santa Rita Jail were excluded during the additional geographic cleaning.

The final cleaned dataset contains 304,740 records for the 2021–2025 study period.

### Police Stops

Police stops are grouped using 2020 Census ZIP Code Tabulation Areas (ZCTAs) assigned using geographic coordinates.

The comparison between calls for service and police stops includes 13 study areas represented in either dataset.

| Year | Calls for Service | Unique Police Stops |
| --- | ---: | ---: |
| 2024 | 60,642 | 4,362 |
| 2025 | 59,369 | 4,310 |

Because the datasets contain different total numbers of records, we compare geographic shares rather than raw counts.

See the [Data Overview](data.md) for additional information about the datasets and data preparation.

## D1. Stability of Calls for Service

### Methodology

To examine whether geographic patterns remain stable over time, we calculate the annual share of calls for service for each ZIP code.

The annual geographic share is calculated as:

$$
p_{i,t} = \frac{n_{i,t}}{N_t} \times 100
$$

where:

- $p_{i,t}$ is the percentage of calls occurring in geographic area $i$ during year $t$.
- $n_{i,t}$ is the number of calls in geographic area $i$ during year $t$.
- $N_t$ is the total number of retained calls during year $t$.

For each year, we rank ZIP codes from the highest to the lowest number of calls.

We then compare the rankings and annual shares of the three highest-volume areas across all five years.

The average annual share for each geographic area is calculated as:

$$
\bar{p}_i = \frac{1}{5}\sum_{t=2021}^{2025}p_{i,t}
$$

This allows us to identify areas that consistently account for a large proportion of recorded calls for service.

### Annual Shares of the Top Three ZIP Codes

:::{figure} ../figures/Year-to-Year-Stability/d1_top3_share.png
:label: fig-stability-top3
:width: 100%
:alt: Annual shares of calls for service for the three highest-volume ZIP codes from 2021 to 2025.

Annual shares of calls for service for the top three ZIP codes, 2021–2025.
:::

The geographic distribution of calls for service remained relatively stable throughout the five-year study period.

The same three ZIP codes consistently ranked highest in every year.

### Comparison of the Highest-Volume Areas

| ZIP Code | Years in Top 3 | Average Annual Share |
| --- | ---: | ---: |
| 94704 | 5 | 25.96% |
| 94703 | 5 | 20.16% |
| 94710 | 5 | 17.37% |

ZIP code 94704 ranked first in all five years, followed by 94703 and 94710.

Together, these three areas accounted for an average of approximately 63.49% of annual calls.

Although their annual percentages changed slightly, their rankings remained unchanged.

### Geographic Distribution Across All ZIP Codes

:::{figure} ../figures/Year-to-Year-Stability/d1_zip_heatmap.png
:label: fig-stability-heatmap
:width: 100%
:alt: Heatmap showing annual geographic shares of calls for service across 13 ZIP codes from 2021 to 2025.

Annual geographic distribution of calls for service across 13 ZIP codes.
:::

The heatmap provides a broader comparison of geographic patterns across all 13 ZIP codes.

ZIP codes 94704, 94703, and 94710 consistently accounted for larger shares of calls, while most other areas accounted for smaller shares throughout the study period.

These findings suggest that the geographic concentration of recorded calls for service was relatively stable from 2021 to 2025.

### Sensitivity Analysis

We conducted two sensitivity checks to evaluate whether the main findings depended on specific data inclusion decisions.

#### Excluding Officer-Initiated Calls

First, we repeated the analysis after excluding records classified as Officer Initiated.

Although the total number of calls decreased, the same three ZIP codes remained the highest-ranked areas in the same order across all five years.

#### Excluding Selected ZIP Codes

Second, we hypothetically excluded records assigned to ZIP codes 94608, 94609, and 94618 because these ZIP codes are commonly associated with neighboring cities.

This removed 287 records from the cleaned dataset.

The geographic rankings remained unchanged after both sensitivity checks.

| Scenario | Highest-Ranked ZIP Codes | Ranking Changed? |
| --- | --- | --- |
| Original Cleaned Data | 94704, 94703, 94710 | No |
| Exclude Officer-Initiated Calls | 94704, 94703, 94710 | No |
| Exclude Selected ZIP Codes | 94704, 94703, 94710 | No |

These sensitivity checks support the stability of the main findings. However, they do not eliminate all possible geographic assignment errors.

:::{note} Key Finding — D1

ZIP codes 94704, 94703, and 94710 consistently ranked as the three highest-volume areas for calls for service from 2021 to 2025. Together, they accounted for approximately 63.49% of annual calls on average. Their rankings remained unchanged under both sensitivity checks.
:::

## D2. Changes in Geographic Shares

### Methodology

To compare changes in the geographic distributions of calls for service and police stops, we calculate each area's share of records in 2024 and 2025.

The change in call share is calculated as:

$$
\Delta C_i = C_{i,2025} - C_{i,2024}
$$

The change in police stop share is calculated as:

$$
\Delta S_i = S_{i,2025} - S_{i,2024}
$$

where:

- $C_{i,t}$ is the percentage of calls for service in geographic area $i$ during year $t$.
- $S_{i,t}$ is the percentage of police stops in geographic area $i$ during year $t$.
- $\Delta C_i$ is the change in call share.
- $\Delta S_i$ is the change in police stop share.

Both changes are measured in percentage points.

An area is classified as having opposite-direction changes when:

$$
\Delta C_i \times \Delta S_i < 0
$$

This means that one share increases while the other decreases.

| Change in Call Share | Change in Stop Share | Classification |
| --- | --- | --- |
| Increase | Increase | Same Direction |
| Decrease | Decrease | Same Direction |
| Increase | Decrease | Opposite Directions |
| Decrease | Increase | Opposite Directions |
| Either Share Unchanged | | No Opposite-Direction Change |

This approach allows us to examine whether changes in the geographic distributions of calls for service and police stops are aligned.

### Geographic Share Changes Between 2024 and 2025

:::{figure} ../figures/Year-to-Year-Stability/d2_share_changes.png
:label: fig-stability-share-changes
:width: 100%
:alt: Scatter plot comparing changes in geographic shares of calls for service and police stops between 2024 and 2025.

Percentage-point changes in geographic shares of calls for service and police stops between 2024 and 2025.
:::

Each point represents one geographic area.

The horizontal axis shows the change in call share, while the vertical axis shows the change in police stop share.

Red points represent areas with opposite-direction changes. Blue points represent areas with changes in the same direction or no change.

### Areas with Opposite-Direction Changes

Three of the 13 study areas showed opposite-direction changes.

| Area | Call Share Change (pp) | Stop Share Change (pp) |
| --- | ---: | ---: |
| 94702 | +0.367 | -2.042 |
| 94705 | +0.124 | -0.728 |
| 94720 | -0.008 | +0.334 |

Areas 94702 and 94705 experienced increases in their shares of calls for service but decreases in their shares of police stops.

Area 94720 showed the opposite pattern, with a small decrease in call share and an increase in stop share.

These results indicate that changes in calls for service and police stops were not always aligned across geographic areas.

### Area with the Largest Increase in Police Stop Share

In contrast to the three areas with opposite-direction changes, area 94704 experienced increases in both measures.

| Area | Call Share Change (pp) | Stop Share Change (pp) |
| --- | ---: | ---: |
| 94704 | +0.357 | +5.029 |

Its call share increased by 0.357 percentage points, while its stop share increased by 5.029 percentage points.

This represents the largest increase in police stop share among the 13 study areas.

Although both shares increased, the magnitude of the increase was substantially larger for police stops.

### Sensitivity Analysis

We repeated the analysis after hypothetically excluding calls assigned to ZIP codes 94608, 94609, and 94618 while keeping the cleaned police stops dataset unchanged.

This exclusion removed 145 calls from the 2024–2025 dataset.

After recalculating geographic shares, the opposite-direction classifications remained unchanged across all 13 study areas.

| Scenario | Areas with Opposite-Direction Changes |
| --- | --- |
| Original Cleaned Data | 94702, 94705, 94720 |
| Exclude Selected ZIP Codes | 94702, 94705, 94720 |

Areas 94702, 94705, and 94720 continued to show opposite-direction changes.

This suggests that the main findings are robust to this particular geographic exclusion.

:::{note} Key Finding — D2

Three areas, 94702, 94705, and 94720, showed opposite-direction changes in call and police stop shares between 2024 and 2025. Area 94704 experienced the largest increase in police stop share, at 5.029 percentage points. The opposite-direction classifications remained unchanged after the geographic sensitivity check.
:::

## Discussion

Together, the two analyses provide different perspectives on the stability of geographic patterns in recorded police activity.

The first analysis shows that the highest-volume areas for calls for service remained consistent over five complete years.

The second analysis shows that changes in the geographic shares of calls for service and police stops were not always aligned between 2024 and 2025.

These findings suggest that stable geographic rankings for calls for service can coexist with changes in the relative distribution of police stops.

The sensitivity analyses also demonstrate the importance of examining how geographic data preparation and record inclusion decisions may affect the results.

Although the main findings remained consistent under the tested scenarios, additional information would be needed to explain the reasons behind the observed geographic patterns.

## Limitations

- Calls for service use recorded postal ZIP codes, while police stops use Census ZCTAs. These geographic boundaries are not identical, so comparisons are approximate.
- Geographic cleaning may exclude some records that represent actual activity in Berkeley.
- ZIP code areas differ in population and geographic size.
- A higher share of calls does not necessarily indicate a higher crime rate or greater public safety risk.
- Changes in geographic shares may reflect changes in recorded activity, reporting practices, or other unobserved factors.
- An increase in an area's share does not necessarily mean that its total number of records increased.
- The comparison between calls for service and police stops covers only two complete years.
- The results are descriptive and do not establish a causal relationship between calls for service and police stops.

Although the sensitivity analyses support the main findings, they do not eliminate all possible geographic measurement uncertainties.

## Conclusion

The geographic distribution of calls for service remained relatively stable in Berkeley from 2021 to 2025.

ZIP codes 94704, 94703, and 94710 consistently ranked as the three highest-volume areas and together accounted for approximately 63.49% of annual calls on average.

Their geographic rankings remained unchanged after excluding officer-initiated calls and conducting additional geographic sensitivity checks.

However, changes in the geographic distributions of calls for service and police stops were not always aligned between 2024 and 2025.

Three areas, 94702, 94705, and 94720, showed opposite-direction changes, while area 94704 experienced the largest increase in police stop share.

Overall, this analysis complements the geographic distribution analysis by showing that some geographic patterns remain stable across years, while the relative distributions of different types of police activity can change over time.

## Reproducibility

The year-to-year stability analysis was conducted using R, with documented data preparation, reusable functions, automated tests, sensitivity analyses, and saved results.

The workflow is managed through a dedicated Conda environment and Makefile.

| Resource | Description |
| --- | --- |
| `code/Year-to-Year-Stability/` | Data preparation and analysis code |
| `figures/Year-to-Year-Stability/` | Generated figures |
| `reports/Year-to-Year-Stability/` | Detailed analysis reports |
| `tests/Year-to-Year-Stability/` | Analysis tests |
| `environments/Year-to-Year-Stability/` | Software environment |
| `makefiles/Year-to-Year-Stability/` | Automated analysis workflow |
| `readmes/Year-to-Year-Stability/` | Reproduction instructions |

For the complete project materials, visit the [GitHub repository](https://github.com/UCB-stat159-f26/final-project-2-team-30).

See the [Reproducibility](reproducibility.md) page for additional information about the project workflow.

---
title: B. Geographic Distribution
---

## Overview

This section examines where recorded police activity occurs in Berkeley, California, during 2025.

We compare calls for service and police stops to understand whether police activity is concentrated in particular geographic areas and whether the geographic distributions of the two event types are similar.

## Research Questions

::::{grid} 1 1 2 2

:::{card} B1. Geographic Concentration

Are calls for service more geographically concentrated than police stops?
:::

:::{card} B2. Differences Between Call and Stop Shares

Which areas show the largest differences between their shares of citywide calls for service and police stops?
:::

::::

## Data and Preparation

Both analyses use the following datasets:

- Berkeley Calls for Service
- Berkeley Police Stop Data

The study period is January 1, 2025, through December 31, 2025.

| Dataset | Number of Records |
| --- | ---: |
| Calls for Service | 59,369 |
| Unique Police Stops | 4,310 |
| Geographic Areas | 13 |

For calls for service, we used cleaned Berkeley records with valid ZIP codes and excluded addresses flagged as being outside Berkeley.

For police stops, we counted each stop ID only once, filtered locations using the Berkeley city boundary, and assigned each stop to a 2020 Census ZIP Code Tabulation Area (ZCTA) based on its geographic coordinates.

Because calls and stops have different total counts, we compared their percentage distributions rather than their raw counts.

See the [Data Overview](data.md) for additional information about the datasets and data preparation.

## B1. Geographic Concentration

### Methodology

To compare geographic concentration, we calculate the proportion of total records occurring in each geographic area:

$$
p_i = \frac{n_i}{N}
$$

where:

- $p_i$ is the proportion of records in geographic area $i$.
- $n_i$ is the number of records in geographic area $i$.
- $N$ is the total number of records for the corresponding event type.

For each event type, geographic areas are ranked separately from the highest to the lowest number of records. We then calculate the cumulative percentage as additional areas are included.

We use two measures of geographic concentration:

- The percentage of records accounted for by the three highest-volume areas.
- The Herfindahl-Hirschman Index (HHI).

#### Herfindahl-Hirschman Index

The HHI is calculated as:

$$
HHI = \sum_{i=1}^{K} p_i^2
$$

where $K$ is the number of geographic areas.

A higher HHI indicates that records are more concentrated in a smaller number of areas, while a lower HHI indicates a more even geographic distribution.

### Cumulative Geographic Distribution

:::{figure} ../outcome/Geographic/concentration_2025.png
:label: fig-geographic-concentration
:width: 100%
:alt: Cumulative geographic distribution of calls for service and police stops in 2025.

Cumulative geographic distribution of calls for service and police stops in Berkeley in 2025. Areas are ranked separately for each event type from highest to lowest count.
:::

The figure compares how quickly the cumulative percentage increases as additional geographic areas are included.

A faster increase indicates greater geographic concentration.

### Comparison of Geographic Concentration

| Concentration Measure | Calls for Service | Police Stops |
| --- | ---: | ---: |
| Top Three Areas | 63.37% | 69.70% |
| HHI | 0.1757 | 0.2044 |

The three areas with the highest number of calls for service were 94704, 94703, and 94710.

The three highest-volume areas for police stops were 94704, 94710, and 94702.

Area 94704 had the largest number of both calls for service and police stops.

The three highest-volume areas accounted for 69.70% of police stops, compared with 63.37% of calls for service. This represents a difference of 6.33 percentage points.

Police stops also had a higher HHI than calls for service.

Both measures indicate that police stops were more geographically concentrated, while calls for service were more widely distributed.

:::{note} Key Finding — B1

Police stops were more geographically concentrated than calls for service in Berkeley in 2025, based on both the top-three-area share and the Herfindahl-Hirschman Index.
:::

## B2. Differences Between Call and Stop Shares

### Methodology

For each geographic area, we calculate its percentage of total calls for service and its percentage of total police stops.

The call share is calculated as:

$$
\text{Call Share}_i =
\frac{\text{Calls in Area }i}{\text{Total Calls}}
\times 100
$$

The stop share is calculated as:

$$
\text{Stop Share}_i =
\frac{\text{Stops in Area }i}{\text{Total Stops}}
\times 100
$$

The difference between the two percentages is calculated as:

$$
\text{Gap}_i =
\text{Stop Share}_i - \text{Call Share}_i
$$

where $i$ represents the geographic area.

- A positive gap indicates that an area accounts for a larger share of police stops than calls for service.
- A negative gap indicates that an area accounts for a larger share of calls for service than police stops.
- A gap close to zero indicates that the two shares are similar.

The differences are measured in percentage points.

The absolute difference is used to identify the areas with the largest differences.

### Geographic Differences Between Call and Stop Shares

:::{figure} ../outcome/Geographic/area_gaps_2025.png
:label: fig-geographic-gaps
:width: 100%
:alt: Percentage-point differences between police stop shares and call shares across Berkeley geographic areas.

Differences between police stop shares and call shares across geographic areas in Berkeley in 2025. Positive values indicate higher stop shares, while negative values indicate higher call shares.
:::

The results show that the geographic distribution of police stops did not always match the geographic distribution of calls for service.

Some areas accounted for a larger proportion of police stops, while other areas accounted for a larger proportion of calls for service.

### Areas with the Largest Differences

| Area | Call Share | Stop Share | Gap (Percentage Points) |
| --- | ---: | ---: | ---: |
| 94704 | 25.87% | 31.44% | +5.57 |
| 94703 | 20.80% | 16.26% | -4.53 |
| 94702 | 15.54% | 19.12% | +3.58 |
| 94705 | 9.62% | 6.26% | -3.36 |
| 94720 | 0.03% | 3.04% | +3.01 |

Area 94704 had the largest positive gap. It accounted for 31.44% of police stops but only 25.87% of calls for service.

Area 94703 had the largest negative gap. It accounted for 20.80% of calls for service but only 16.26% of police stops.

Other areas with relatively large differences included 94702, 94705, and 94720.

However, these differences do not establish why certain areas account for larger shares of police stops relative to their call shares.

:::{note} Key Finding — B2

The geographic distributions of calls for service and police stops were not identical. Area 94704 had the largest positive difference between stop and call shares, while area 94703 had the largest negative difference.
:::

## Sensitivity Analysis

During data preparation, we identified some calls with recorded ZIP codes commonly associated with neighboring cities, even though the recorded city was Berkeley.

Rather than immediately removing these records, we conducted a sensitivity analysis to examine whether excluding selected ZIP codes would change our main findings.

We compared three scenarios:

1. The original cleaned dataset.
2. Excluding ZIP codes 94608, 94609, and 94618 from the calls data.
3. Excluding those three ZIP codes and 94706 from the calls data.

### Comparison of Concentration Measurements

| Scenario | Calls: Top 3 Share | Stops: Top 3 Share | Calls HHI | Stops HHI |
| --- | ---: | ---: | ---: | ---: |
| Original Data | 63.37% | 69.70% | 0.1757 | 0.2044 |
| Exclude Selected 946xx Codes | 63.44% | 69.70% | 0.1761 | 0.2044 |
| Also Exclude 94706 | 64.01% | 69.70% | 0.1791 | 0.2044 |

Police stops remained more geographically concentrated than calls for service across all three scenarios.

The five areas with the largest absolute differences also remained the same, although 94702 and 94705 switched positions in the most restrictive scenario.

Areas 94704 and 94703 continued to have the largest positive and negative gaps, respectively.

These results suggest that the main geographic findings are reasonably stable under the tested ZIP code exclusions.

The sensitivity scenarios are hypothetical checks and do not establish that the excluded calls actually occurred outside Berkeley.

:::{note} Key Finding — Sensitivity Analysis

The main geographic findings remained consistent across all three scenarios. Police stops continued to show greater geographic concentration than calls for service.
:::

## Discussion

Together, the two analyses show that recorded police activity is not evenly distributed across geographic areas in Berkeley.

Although some areas account for large shares of both calls for service and police stops, their relative shares are not always similar.

Differences in population, land use, traffic patterns, reporting practices, and police enforcement activities may contribute to these geographic patterns.

However, the available datasets do not allow us to determine whether these factors caused the observed differences.

The sensitivity analysis also demonstrates the importance of examining geographic inconsistencies during data preparation rather than relying entirely on recorded ZIP codes.

## Limitations

- Calls for service are grouped using recorded postal ZIP codes, while police stops are assigned to Census ZCTAs using geographic coordinates. These geographic boundaries do not always match exactly.
- Calls were filtered using recorded city and address information rather than checking every call against the Berkeley city boundary.
- Some recorded ZIP codes may contain geographic inconsistencies.
- Geographic areas differ in population and geographic size.
- The analysis focuses on 2025 and does not establish whether these geographic patterns remain consistent across other years.
- Recorded police activity should not be interpreted directly as a measure of crime rates or community safety.
- The analyses are descriptive and do not establish causal relationships.

Although the sensitivity analysis supports the stability of our main findings, it does not eliminate all geographic measurement uncertainties.

## Conclusion

Police stops were more geographically concentrated than calls for service in Berkeley in 2025.

The three highest-volume areas accounted for 69.70% of police stops and 63.37% of calls for service.

Area 94704 had the largest positive difference between stop and call shares, while area 94703 had the largest negative difference.

The main findings remained consistent across the three sensitivity analysis scenarios.

Overall, the geographic analysis demonstrates that police stops and calls for service were distributed differently across Berkeley. These findings complement the temporal analysis by providing additional information about where recorded police activity occurs.

## Reproducibility

The geographic analysis was conducted using R, with automated data preparation, analysis, visualization, sensitivity checks, and testing.

The workflow is managed through a dedicated Conda environment and Makefile.

The analysis includes four test scripts covering data cleaning, geographic summaries, plotting functions, and sensitivity calculations.

| Resource | Description |
| --- | --- |
| `code/Geographic/` | Data preparation and analysis code |
| `data/Geographic/` | Geographic analysis data |
| `outcome/Geographic/` | Generated figures and saved results |
| `report/Geographic/` | Detailed geographic analysis report |
| `tests/Geographic/` | Analysis tests |
| `environments/Geographic/` | Software environment |
| `makefiles/Geographic/` | Automated analysis workflow |
| `readmes/Geographic/` | Reproduction instructions |

For the complete project materials, visit the [GitHub repository](https://github.com/UCB-stat159-f26/final-project-2-team-30).

See the [Reproducibility](reproducibility.md) page for additional information about the project workflow.

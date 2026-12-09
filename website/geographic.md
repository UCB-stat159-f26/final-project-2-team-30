---
title: B. Geographic Distribution
---

## Overview

This section examines the geographic distribution of calls for service and police stops in Berkeley in 2025. We investigate whether police activity is concentrated in particular geographic areas and whether the distribution of police stops follows the distribution of calls for service.

Unlike the temporal analysis, which examines when police activity occurs, this section focuses on where police activity occurs.

## Data and Preparation

The geographic analysis includes:

- **Study period:** January–December 2025
- **Calls for service:** 59,369 records
- **Police stops:** 4,310 unique stops
- **Geographic coverage:** 13 area codes

For calls for service, we used cleaned Berkeley records with valid ZIP codes and excluded addresses flagged as being outside Berkeley.

For police stops, we counted each stop ID only once, filtered locations using the Berkeley city boundary, and assigned each stop to a 2020 Census ZIP Code Tabulation Area (ZCTA) based on its geographic coordinates.

Because calls and stops have different total counts, we compared their percentage distributions rather than their raw counts.

## B1. Geographic Concentration

### Research Question

**Are calls for service more geographically concentrated than police stops?**

### Methodology

To compare geographic concentration, we calculated the percentage of total calls and police stops in each area.

For each event type, geographic areas were ranked separately from the highest to the lowest number of records. We then calculated the cumulative percentage as additional areas were included.

We used two measures of geographic concentration:

- The percentage of records accounted for by the three highest-volume areas.
- The Herfindahl-Hirschman Index (HHI).

The HHI is calculated as:

$$
HHI = \sum_{i=1}^{K} p_i^2
$$

where $p_i$ is the proportion of records in geographic area $i$, and $K$ is the number of geographic areas.

A higher HHI indicates that records are more concentrated in a smaller number of areas.

### Results

```{figure} ../outcome/Geographic/concentration_2025.png
:name: fig-geographic-concentration
:width: 90%
:align: center

Cumulative geographic distribution of calls for service and police stops in Berkeley in 2025. Areas are ranked separately for each event type from highest to lowest count.
```

The figure compares how quickly the cumulative percentage increases as additional geographic areas are included. A faster increase indicates greater geographic concentration.

| Concentration measure | Calls for service | Police stops |
|---|---:|---:|
| Top three areas | 63.37% | 69.70% |
| HHI | 0.1757 | 0.2044 |

The three areas with the highest number of calls for service were 94704, 94703, and 94710.

The three areas with the highest number of police stops were 94704, 94710, and 94702.

Area 94704 had the largest number of both calls for service and police stops.

### Interpretation

Police stops were more geographically concentrated than calls for service in 2025.

The three highest-volume areas accounted for 69.70% of police stops, compared with 63.37% of calls for service. This represents a difference of 6.33 percentage points.

The higher HHI for police stops also supports this finding. Both measures suggest that police stops were concentrated in fewer geographic areas, while calls for service were more widely distributed.

## B2. Differences Between Call and Stop Shares

### Research Question

**Which areas show the largest differences between their shares of citywide calls for service and police stops?**

### Methodology

For each geographic area, we calculated its percentage of total calls for service and its percentage of total police stops.

The call share was calculated as:

$$
\text{Call Share}_i =
\frac{\text{Calls in Area }i}{\text{Total Calls}}
\times 100
$$

The stop share was calculated as:

$$
\text{Stop Share}_i =
\frac{\text{Stops in Area }i}{\text{Total Stops}}
\times 100
$$

We then calculated the difference between the two percentages:

$$
\text{Gap}_i =
\text{Stop Share}_i - \text{Call Share}_i
$$

- A positive gap indicates that an area accounts for a larger share of police stops than calls for service.
- A negative gap indicates that an area accounts for a larger share of calls for service than police stops.
- A gap close to zero indicates that the two shares are similar.

The differences are measured in percentage points.

### Results

```{figure} ../outcome/Geographic/area_gaps_2025.png
:name: fig-geographic-gaps
:width: 90%
:align: center

Differences between police stop shares and call shares across geographic areas in Berkeley in 2025. Positive values indicate higher stop shares, while negative values indicate higher call shares.
```

The following table summarizes the five areas with the largest absolute differences.

| Area | Call share | Stop share | Gap (percentage points) |
|---|---:|---:|---:|
| 94704 | 25.87% | 31.44% | +5.57 |
| 94703 | 20.80% | 16.26% | -4.53 |
| 94702 | 15.54% | 19.12% | +3.58 |
| 94705 | 9.62% | 6.26% | -3.36 |
| 94720 | 0.03% | 3.04% | +3.01 |

Area 94704 had the largest positive gap. It accounted for 31.44% of police stops but only 25.87% of calls for service.

Area 94703 had the largest negative gap. It accounted for 20.80% of calls for service but only 16.26% of police stops.

Other areas with relatively large differences included 94702, 94705, and 94720.

### Interpretation

The results show that the geographic distribution of police stops did not always match the geographic distribution of calls for service.

Some areas accounted for a larger proportion of police stops, while other areas accounted for a larger proportion of calls for service.

However, these differences do not establish why police stops occur more frequently in certain areas relative to their call shares. Additional information would be needed to understand the factors contributing to these differences.

## Sensitivity Analysis

During data preparation, we identified some calls with recorded ZIP codes commonly associated with neighboring cities, even though the recorded city was Berkeley.

Rather than immediately removing these records, we conducted a sensitivity analysis to examine whether excluding selected ZIP codes would change our main findings.

We compared three scenarios:

1. The original cleaned dataset.
2. Excluding ZIP codes 94608, 94609, and 94618 from the calls data.
3. Excluding those three ZIP codes and 94706 from the calls data.

| Scenario | Calls: Top 3 share | Stops: Top 3 share | Calls HHI | Stops HHI |
|---|---:|---:|---:|---:|
| Original data | 63.37% | 69.70% | 0.1757 | 0.2044 |
| Exclude selected 946xx codes | 63.44% | 69.70% | 0.1761 | 0.2044 |
| Also exclude 94706 | 64.01% | 69.70% | 0.1791 | 0.2044 |

Police stops remained more geographically concentrated than calls for service across all three scenarios.

The five areas with the largest absolute differences also remained the same, although 94702 and 94705 switched positions in the most restrictive scenario.

Areas 94704 and 94703 continued to have the largest positive and negative gaps, respectively.

These results suggest that our main geographic findings are reasonably stable under the tested ZIP code exclusions.

The sensitivity scenarios are hypothetical checks and do not establish that the excluded calls actually occurred outside Berkeley.

## Limitations

Several limitations should be considered when interpreting these findings.

- Calls for service are grouped using recorded postal ZIP codes, while police stops are assigned to Census ZCTAs using geographic coordinates. These geographic boundaries do not always match exactly.
- Calls were filtered using recorded city and address information rather than checking every call against the Berkeley city boundary.
- Some recorded ZIP codes may contain geographic inconsistencies.
- The analysis focuses on 2025 and does not establish whether these geographic patterns remain consistent across other years.
- The analysis is descriptive and does not establish causal relationships or explain the reasons behind geographic differences in police activity.

Although the sensitivity analysis supports the stability of our main findings, it does not eliminate all geographic measurement uncertainties.

## Key Findings

- Police stops were more geographically concentrated than calls for service in 2025.
- The three highest-volume areas accounted for 69.70% of police stops and 63.37% of calls for service.
- Area 94704 had the largest positive difference between stop and call shares.
- Area 94703 had the largest negative difference between stop and call shares.
- The main findings remained consistent across the three sensitivity analysis scenarios.

Overall, the geographic analysis demonstrates that police stops and calls for service were distributed differently across Berkeley. These findings complement the temporal analysis by providing additional information about where police activity occurs.

## Reproducibility

The geographic analysis was conducted using R, with automated data preparation, analysis, visualization, sensitivity checks, and testing.

The workflow is managed through a dedicated Conda environment and Makefile.

The analysis includes four test scripts covering data cleaning, geographic summaries, plotting functions, and sensitivity calculations.

Additional instructions for reproducing this analysis are provided in the Reproducibility section of this website.


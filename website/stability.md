---
title: D. Year-to-Year Stability
---

This section examines whether the geographic distribution of police activity in Berkeley remains consistent over time. We first examine the stability of calls for service from 2021 to 2025 and then compare changes in the geographic distributions of calls for service and police stops between 2024 and 2025.

## Research Question 1: Which areas consistently account for a large share of calls for service across complete years?

### Data and Methodology

We use the Berkeley Police Department's Calls for Service dataset from 2021 to 2025.

The original dataset contains 351,184 records. After converting timestamps to Berkeley local time and filtering for the study period, Berkeley locations, and valid five-digit ZIP codes, 306,590 records remained.

Additional geographic cleaning excluded 1,847 records with potentially inconsistent or uncertain geographic assignments and three records associated with Santa Rita Jail. The final cleaned dataset contains 304,740 records.

For each year, we calculate each ZIP code's share of calls for service by dividing its number of calls by the total number of retained calls in that year. We then rank the ZIP codes and compare the top three areas across all five years.

### Results and Interpretation

```{figure} ../figures/Year-to-Year-Stability/d1_top3_share.png
:name: fig-stability-top3
:width: 100%

Annual shares of calls for service for the top three ZIP codes, 2021–2025.
```

The geographic distribution of calls for service remained relatively stable throughout the five-year study period. The same three ZIP codes consistently ranked highest in every year.

| ZIP Code | Years in Top 3 | Average Annual Share |
|---|---:|---:|
| 94704 | 5 | 25.96% |
| 94703 | 5 | 20.16% |
| 94710 | 5 | 17.37% |

ZIP code 94704 ranked first in all five years, followed by 94703 and 94710. Together, these three areas accounted for an average of approximately 63.49% of annual calls.

Although their annual percentages changed slightly, their rankings remained unchanged.

### Geographic Distribution Across All ZIP Codes

```{figure} ../figures/Year-to-Year-Stability/d1_zip_heatmap.png
:name: fig-stability-heatmap
:width: 100%

Annual geographic distribution of calls for service across 13 ZIP codes.
```

The heatmap provides a broader comparison of geographic patterns across all 13 ZIP codes. ZIP codes 94704, 94703, and 94710 consistently accounted for larger shares of calls, while most other areas accounted for smaller shares throughout the study period.

These findings suggest that the geographic concentration of recorded calls for service was relatively stable from 2021 to 2025.

### Sensitivity Analysis

We conducted two sensitivity checks to evaluate whether the main findings depended on specific data inclusion decisions.

First, we repeated the analysis after excluding records classified as Officer Initiated. Although the total number of calls decreased, the same three ZIP codes remained the highest-ranked areas in the same order across all five years.

Second, we hypothetically excluded records assigned to ZIP codes 94608, 94609, and 94618 because these ZIP codes are commonly associated with neighboring cities. This removed 287 records from the cleaned dataset.

The geographic rankings remained unchanged after both sensitivity checks. However, these checks do not eliminate all possible geographic assignment errors.

## Research Question 2: How did the geographic distributions of calls for service and police stops change between 2024 and 2025, and which areas showed changes in opposite directions?

### Data and Methodology

We compare the cleaned Calls for Service and Police Stops datasets across 2024 and 2025.

The calls dataset uses recorded ZIP codes, while the police stops dataset uses 2020 Census ZIP Code Tabulation Areas (ZCTAs) assigned using geographic coordinates.

The analysis includes 13 study areas represented in either dataset.

| Year | Calls for Service | Police Stops |
|---|---:|---:|
| 2024 | 60,642 | 4,362 |
| 2025 | 59,369 | 4,310 |

For each dataset, we calculate the annual share of records in each geographic area. We then subtract the 2024 share from the 2025 share to measure changes in percentage points.

An area is classified as having opposite-direction changes when its call share increases while its stop share decreases, or when its call share decreases while its stop share increases.

### Results and Interpretation

```{figure} ../figures/Year-to-Year-Stability/d2_share_changes.png
:name: fig-stability-share-changes
:width: 100%

Percentage-point changes in geographic shares of calls for service and police stops between 2024 and 2025.
```

Each point represents one geographic area. The horizontal axis shows the change in call share, while the vertical axis shows the change in police stop share.

Red points represent areas with opposite-direction changes. Blue points represent areas with changes in the same direction or no change.

Three of the 13 study areas showed opposite-direction changes.

| Area | Call Share Change (pp) | Stop Share Change (pp) |
|---|---:|---:|
| 94702 | +0.367 | -2.042 |
| 94705 | +0.124 | -0.728 |
| 94720 | -0.008 | +0.334 |

Areas 94702 and 94705 experienced increases in their shares of calls for service but decreases in their shares of police stops.

Area 94720 showed the opposite pattern, with a small decrease in call share and an increase in stop share.

In contrast, area 94704 experienced increases in both measures. Its call share increased by 0.357 percentage points, while its stop share increased by 5.029 percentage points, representing the largest increase in stop share among the 13 study areas.

These results suggest that changes in the geographic distributions of calls for service and police stops were not always aligned.

### Sensitivity Analysis

We repeated the analysis after hypothetically excluding calls assigned to ZIP codes 94608, 94609, and 94618 while keeping the cleaned police stops dataset unchanged.

This exclusion removed 145 calls from the 2024–2025 dataset. After recalculating geographic shares, the opposite-direction classifications remained unchanged across all 13 study areas.

Areas 94702, 94705, and 94720 continued to show opposite-direction changes. This suggests that the main findings are robust to this particular geographic exclusion.

## Limitations

Several limitations should be considered when interpreting these results.

- Calls for service use recorded postal ZIP codes, while police stops use Census ZCTAs. These geographic boundaries are not identical, so comparisons are approximate.
- Geographic cleaning may exclude some records that represent actual activity in Berkeley.
- ZIP code areas differ in population and geographic size. A higher share of calls does not necessarily indicate a higher crime rate or greater public safety risk.
- Changes in geographic shares may reflect changes in recorded activity, reporting practices, or other unobserved factors.
- An increase in an area's share does not necessarily mean that its total number of records increased.
- The results are descriptive and do not establish a causal relationship between calls for service and police stops.

## Key Findings

- ZIP codes 94704, 94703, and 94710 consistently ranked as the three highest-volume areas for calls for service from 2021 to 2025.
- Together, these areas accounted for an average of approximately 63.49% of annual calls.
- The geographic rankings remained unchanged after excluding officer-initiated calls and conducting additional geographic sensitivity checks.
- Three areas, 94702, 94705, and 94720, showed opposite-direction changes in call and police stop shares between 2024 and 2025.
- Area 94704 experienced the largest increase in police stop share, at 5.029 percentage points.
- Geographic concentration remained relatively stable over time, but changes in calls for service and police stops were not always aligned.

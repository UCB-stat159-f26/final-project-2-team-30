---
title: C. Incident Categories
---

## Overview

This section examines how the composition of recorded police activity varies across geographic areas and arrest types in Berkeley.

We investigate the composition of police calls across high-volume ZIP areas, whether geographic concentration remains after excluding the most common call category, and how recorded charge patterns differ across arrest types.

This analysis complements the geographic distribution and year-to-year stability analyses by providing additional information about the types of recorded police activity.

## Research Questions

::::{grid} 1 1 2 2

:::{card} C1. Call Category Composition

How does call category composition differ across high-volume areas? (How does call category composition differ between the three highest-volume ZIP areas and the overall eligible Calls for Service sample?)
:::

:::{card} C2. Geographic Prominence

Do high-volume areas remain prominent after excluding the most common call category?
:::

:::{card} C3. Arrest Charge Patterns

How do charge patterns differ across arrest types? (Which charge descriptions occur most frequently, and how do charge patterns and the number of distinct charges per record differ across arrest types?)
:::

::::

## Data and Preparation

The analyses use the following datasets:

- Berkeley Calls for Service
- Berkeley Arrest Records

The study periods differ according to the research questions and available data snapshots.

| Research Question | Dataset | Observed Date Range |
| --- | --- | --- |
| C1 | Calls for Service | January 1, 2016 – December 30, 2021 |
| C2 | Calls for Service | January 1, 2016 – December 30, 2021 |
| C3 | Arrest Records | October 31 – November 25, 2026 |

### Calls for Service

The processed Calls for Service dataset contains 429,619 records. After restricting the analysis to Berkeley-labeled records with known ZIP codes and call categories, 428,489 records remain. Observed nonmissing dates range from January 1, 2016, to December 30, 2021. The eligible sample includes 90 records with missing dates.

We identified the three highest-volume ZIP areas using Berkeley-labeled calls with recorded ZIP codes:

- 94704
- 94703
- 94710

Area selection required a known ZIP code, while category composition analysis additionally required a known call category. Therefore, the number of records used to select high-volume areas may differ slightly from the number used to calculate category percentages. The overall eligible sample is included as a reference when comparing call category composition and is labeled Citywide in the figure. This baseline includes the three selected ZIP areas and does not represent all police activity in Berkeley or only the remaining ZIP areas.
For the category composition analysis, the ten most common categories in the eligible sample are retained, while all remaining categories are combined into an "Other" group.

### Arrest Records

The arrest analysis uses records with displayed dates from October 31 to November 25, 2026.

Of the 176 original arrest records, one record without a usable charge description is excluded, leaving 175 records for analysis.

| Arrest Type | Number of Records |
| --- | ---: |
| On-View Arrest | 132 |
| Summoned/Cited | 26 |
| Taken into Custody | 17 |
| Total | 175 |

Charge descriptions are separated at semicolons, and surrounding whitespace is removed. Each distinct charge description is counted once within each arrest ID and arrest type combination. The original recorded descriptions are retained without combining synonymous or legally similar labels.

Because an arrest record may contain multiple distinct charges, the total number of record-charge combinations can exceed the total number of arrest records. The analysis contains 402 distinct record-charge combinations.

Unlike Sections A, B, and D, this section uses different data snapshots and study periods. Therefore, its findings provide complementary information rather than direct comparisons across the same time period.

See the [Data Overview](data.md) for additional information about the datasets.

## C1. Call Category Composition

### Methodology

To understand whether high-volume areas experience similar types of police calls, we compare the composition of call categories across ZIP codes 94703, 94704, and 94710.

The proportion of calls belonging to category $c$ in geographic area $i$ is calculated as:

$$
p_{i,c} = \frac{n_{i,c}}{N_i} \times 100
$$

where:

- $p_{i,c}$ is the percentage of calls belonging to category $c$ in area $i$.
- $n_{i,c}$ is the number of calls belonging to category $c$ in area $i$.
- $N_i$ is the total number of calls in area $i$.

The citywide percentage for each call category is calculated as:

$$
p_c = \frac{n_c}{N} \times 100
$$

where:

- $n_c$ is the total number of citywide calls belonging to category $c$.
- $N$ is the total number of citywide calls included in the analysis.

Comparing percentages instead of raw counts allows us to examine differences in call composition across areas with different total call volumes.

### Call Category Composition Across Geographic Areas

:::{figure} ../outcome/Category/q1_category_composition.png
:label: fig-category-composition
:width: 100%
:alt: Comparison of call category composition across three high-volume ZIP areas and the citywide distribution.

Call category composition across three high-volume ZIP areas compared with the citywide distribution.
:::

The composition of police calls differs across the three high-volume ZIP areas.

Traffic stops account for 10.2% of calls citywide, compared with 12.3% in ZIP code 94703 and 13.5% in ZIP code 94710.

Here, Traffic Stop refers to a recorded call category in the Calls for Service dataset, rather than records from the separate Police Stops dataset used in Parts A, B, and D.

### Comparison of Selected Call Categories

| Call Category | 94703 | 94704 | 94710 | Citywide |
| --- | ---: | ---: | ---: | ---: |
| Traffic Stop | 12.3% | 7.8% | 13.5% | 10.2% |
| Disturbance | 8.1% | 12.8% | 6.4% | 9.4% |
| Security Check | 8.0% | 5.3% | 8.3% | 5.6% |
| Audible Alarm | 2.7% | 3.4% | 8.0% | 5.4% |
| Noise Disturbance | 3.0% | 7.4% | 1.3% | 4.0% |
| Other | 49.6% | 45.6% | 47.3% | 47.9% |

ZIP code 94704 has a higher proportion of disturbance calls (12.8%) and noise disturbance calls (7.4%) than the citywide proportions of 9.4% and 4.0%, respectively.

ZIP code 94710 also has a higher proportion of audible alarm calls (8.0%) compared with the citywide proportion of 5.4%.

### Interpretation

These findings suggest that high-volume areas do not necessarily have the same composition of police calls.

Some areas have higher proportions of traffic stops, while others have higher proportions of disturbances, noise disturbances, or audible alarms.

Examining call categories provides additional context that cannot be obtained from geographic call volumes alone.

However, these differences describe recorded calls for service and should not be interpreted directly as differences in crime rates.

:::{note} Key Finding — C1

High-volume ZIP areas have different call category compositions. ZIP code 94704 has relatively high proportions of disturbance and noise disturbance calls, while ZIP codes 94703 and 94710 have higher proportions of traffic stops than the citywide distribution.
:::

## C2. Geographic Rankings After Excluding Traffic Stops

### Methodology

Traffic Stop is the most common individual call category in the eligible sample. It refers to a category recorded in the Calls for Service dataset, not the separate Police Stops dataset used in other sections.

To examine whether the prominence of the three highest-volume ZIP areas depends on the most common call category, we compare geographic shares and rankings before and after excluding Traffic Stop records. Removing 43,858 Traffic Stop records reduces the eligible sample from 428,489 to 384,631 records.

The original geographic share for area $i$ is calculated as:

$$
p_i = \frac{n_i}{N} \times 100
$$

where:

- $n_i$ is the number of calls in area $i$.
- $N$ is the total number of calls included in the analysis.

After excluding traffic stops, the geographic share is calculated as:

$$
p_i^{*} = \frac{n_i-T_i}{N-T} \times 100
$$

where:

- $T_i$ is the number of traffic stop calls in area $i$.
- $T$ is the total number of traffic stop calls across all included areas.
- $p_i^{*}$ is the geographic share after excluding traffic stops.

The change in geographic share is calculated as:

$$
\Delta p_i = p_i^{*} - p_i
$$

The change is measured in percentage points.

We then compare the geographic shares and rankings before and after the exclusion.

### Geographic Shares Before and After Exclusion

:::{figure} ../outcome/Category/q2_area_shares_before_after.png
:label: fig-category-area-comparison
:width: 100%
:alt: Geographic shares of calls for service before and after excluding traffic stops.

Geographic distribution of calls before and after excluding traffic stops.
:::

The three highest-volume ZIP areas remain the same after excluding traffic stops.

### Comparison of the Highest-Volume Areas

| ZIP Code | Before Exclusion | After Exclusion | Rank Before | Rank After |
| --- | ---: | ---: | ---: | ---: |
| 94704 | 26.54% | 27.25% | 1 | 1 |
| 94703 | 21.19% | 20.71% | 2 | 2 |
| 94710 | 16.54% | 15.94% | 3 | 3 |

ZIP code 94704 remains the area with the largest share of calls.

Its share increases slightly after traffic stops are removed, even though its absolute call count decreases. This occurs because both the area's call count and the total number of eligible calls decrease after the exclusion.

The shares of ZIP codes 94703 and 94710 decrease slightly, but their rankings remain unchanged.

### Changes in Geographic Shares

Changes in geographic shares are calculated using unrounded percentages and then rounded for presentation.

| ZIP Code | Change in Share (pp) | Ranking Changed? |
| --- | ---: | --- |
| 94704 | +0.71 | No |
| 94703 | -0.48 | No |
| 94710 | -0.60 | No |

Although the geographic shares change slightly, the three highest-volume ZIP areas remain in the same order.

### Interpretation

These results suggest that the geographic prominence of the three highest-volume ZIP areas is not explained solely by Traffic Stop records.

All three areas retain their original rankings after the most common individual call category is excluded.

However, unchanged rankings do not imply that geographic shares or overall concentration remain unchanged.

This comparison complements the findings discussed in [Geographic Distribution](geographic.md) by examining whether geographic concentration persists after excluding the most common call category.

However, because the two sections use different study periods, this analysis should not be interpreted as a direct sensitivity check of the 2025 geographic results.

:::{note} Key Finding — C2

ZIP codes 94704, 94703, and 94710 remain the three highest-volume areas in the same order after excluding Traffic Stop records. Their geographic prominence is therefore not explained solely by the most common individual call category. This finding is specific to the exclusion examined here.
:::

## C3. Arrest Charge Patterns

### Methodology

To examine how recorded charge patterns differ across arrest types, we analyze arrest records with usable charge descriptions.

The analysis focuses on three arrest types:

- On-View Arrest
- Summoned/Cited
- Taken into Custody

We compare the most frequently recorded charges, the composition of charges within each arrest type, and the number of distinct charges per arrest record.

The percentage of arrest records containing charge $c$ within arrest type $a$ is calculated as:

$$
p_{a,c} = \frac{n_{a,c}}{N_a} \times 100
$$

where:

- $n_{a,c}$ is the number of arrest records of type $a$ containing charge $c$.
- $N_a$ is the total number of arrest records of type $a$ included in the analysis.
- $p_{a,c}$ is the percentage of arrest records containing charge $c$ within arrest type $a$.

These percentages represent the proportion of eligible arrest records containing each charge description, rather than mutually exclusive shares of all recorded charges. Because one arrest record may contain multiple distinct charges, the percentages across charge categories do not necessarily sum to 100%. The denominator includes all eligible records within each arrest type, not only records containing one of the ten displayed charges.

We also calculate the average number of distinct charges per arrest record:

$$
\bar{x}_a = \frac{1}{N_a}\sum_{j=1}^{N_a}x_{a,j}
$$

where:

- $x_{a,j}$ is the number of distinct charges in arrest record $j$ of arrest type $a$.
- $\bar{x}_a$ is the average number of distinct charges per arrest record within arrest type $a$.

### Most Frequent Charges

:::{figure} ../outcome/Category/q3_top_arrest_charges.png
:label: fig-category-top-charges
:width: 100%
:alt: Ten most frequently recorded charges among arrest records included in the analysis.

Ten most frequent charges among the arrest records included in the analysis.
:::

Possession of unlawful paraphernalia is the most frequently recorded charge.

| Charge | Number of Arrest Records |
| --- | ---: |
| Possession of Unlawful Paraphernalia | 34 |
| Probation Violation | 29 |
| Contempt of Court | 27 |
| Burglary | 22 |
| Conspiracy | 19 |

### Charge Composition by Arrest Type

:::{figure} ../outcome/Category/q3_charges_by_arrest_type.png
:label: fig-category-charge-types
:width: 100%
:alt: Percentage of arrest records containing common charges across different arrest types.

Percentage of arrest records containing each common charge, grouped by arrest type.
:::

The distribution of recorded charges differs across arrest types.

Among on-view arrests, probation violations and contempt of court appear in 21.2% and 20.5% of records, respectively.

Among summoned or cited records, possession of unlawful paraphernalia appears in 50.0% of records.

Among records classified as taken into custody, outside warrant misdemeanors and outside warrant felonies appear in 41.2% and 35.3% of records, respectively.

| Arrest Type | Selected Charge | Percentage |
| --- | --- | ---: |
| On-View Arrest | Probation Violation | 21.2% |
| On-View Arrest | Contempt of Court | 20.5% |
| Summoned/Cited | Possession of Unlawful Paraphernalia | 50.0% |
| Taken into Custody | Outside Warrant Misdemeanor | 41.2% |
| Taken into Custody | Outside Warrant Felony | 35.3% |

These findings show that different arrest types have different recorded charge compositions.

However, the percentages are descriptive and do not establish a causal relationship between charge type and arrest type.

### Charge Count Distribution by Arrest Type

:::{figure} ../outcome/Category/q3_charge_count_distribution.png
:label: fig-category-charge-distribution
:width: 100%
:alt: Distribution of one, two, and three or more distinct charges per arrest record across arrest types.

Percentage of arrest records containing one, two, or three or more distinct charges, grouped by arrest type.
:::

The distribution of distinct charge counts differs across arrest types.

| Arrest Type | Records with Three or More Distinct Charges |
| --- | ---: |
| On-View Arrest | 43.9% |
| Summoned/Cited | 7.7% |
| Taken into Custody | 5.9% |

These results suggest that on-view arrest records tend to contain more distinct charges than records in the other two arrest categories. A higher number of recorded charges does not necessarily indicate greater offense severity. Unlike individual charge descriptions, the one-, two-, and three-or-more-charge groups are mutually exclusive. Their percentages therefore sum to 100% within each arrest type, subject to rounding.

### Number of Charges per Arrest Record

:::{figure} ../outcome/Category/q3_charge_count_boxplot.png
:label: fig-category-charge-boxplot
:width: 100%
:alt: Boxplots comparing the number of distinct charges per arrest record across arrest types.

Distribution of the number of distinct charges per arrest record across arrest types.
:::

| Arrest Type | Records | Mean Charges | Median Charges | Maximum Charges |
| --- | ---: | ---: | ---: | ---: |
| On-View Arrest | 132 | 2.58 | 2 | 7 |
| Summoned/Cited | 26 | 1.42 | 1 | 5 |
| Taken into Custody | 17 | 1.47 | 1 | 3 |

On-view arrests have a higher average number of distinct charges and a wider distribution of charge counts than the other two arrest types.

The median number of distinct charges is two for on-view arrests and one for both summoned or cited records and records classified as taken into custody.

### Sample Size Considerations

:::{figure} ../outcome/Category/q3_sample_size_by_arrest_type.png
:label: fig-category-arrest-sample
:width: 100%
:alt: Number of arrest records with usable charge descriptions across the three arrest types.

Number of arrest records with usable charge descriptions by arrest type.
:::

The sample sizes shown above are unequal.

Because the latter two groups have relatively small sample sizes, their percentages may be more sensitive to individual observations.

Therefore, comparisons across arrest types should be interpreted cautiously.

:::{note} Key Finding — C3

Recorded charge composition differs across arrest types. On-view arrest records contain more distinct charges on average, and 43.9% contain three or more distinct charges. However, unequal sample sizes and the availability of usable charge descriptions limit the interpretation of these findings.
:::

## Discussion

Call volumes alone conceal differences in the types of recorded activity. Category composition and arrest-charge distributions provide complementary context, but the different data snapshots prevent direct comparisons across a common study period.

## Limitations

- The Calls for Service analysis uses historical records from 2016 to 2021, rather than the more recent study periods used in Sections A, B, and D.
- The arrest analysis covers a relatively short period from October 31 to November 25, 2026.
- Only arrest records with usable charge descriptions are included.
- Sample sizes differ substantially across arrest types.
- The "Other" group represents approximately 46%–50% of calls across the displayed areas and overall sample, potentially hiding differences among individual categories.
- Calls for service and arrest records are not linked at the individual-record level.
- Recorded charges do not necessarily represent convictions.
- Excluding traffic stops does not account for every possible factor contributing to geographic concentration.
- Recorded police calls and arrest charges should not be interpreted directly as measures of crime rates or community safety.
- The analyses are descriptive and do not establish causal relationships.
- Records with missing dates may remain in the Calls analysis when the required ZIP code and call category information is available.
- Recorded ZIP codes are not independently verified geographic coordinates, and the analysis does not adjust for differences in population or geographic exposure across areas.

## Reproducibility

| Resource | Description |
| --- | --- |
| `code/Category/` | Data preparation and analysis code |
| `outcome/Category/` | Generated figures and result tables |
| `report.qmd` | Integrated Quarto report |
| `tests/Category/` | Analysis tests |
| `environment.yml` | Unified Conda environment |
| `Makefile` | Unified reproduction workflow |
| `README.md` | Project documentation and reproduction instructions |

After setting up the unified environment with `make env`, run `make c` from the repository root to reproduce this section.

See the [Reproducibility](reproducibility.md) page for the complete project workflow.

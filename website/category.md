---
title: C. Category Composition
---

This section examines the composition of police calls across different ZIP areas in Berkeley, whether high-volume areas remain prominent after excluding the most common call category, and how charge patterns differ across arrest types.

The Calls for Service analysis uses historical records with valid dates ranging from January 1, 2016, to December 30, 2021. The Arrests analysis uses records with displayed dates from October 31 to November 25, 2026.

Unlike Sections A, B, and D, this section uses different data snapshots and study periods. Therefore, its findings provide complementary information about recorded police activity rather than direct comparisons across the same time period.

## Research Question 1: How does call category composition differ across high-volume areas?

To understand whether high-volume areas experience similar types of police calls, we compare the ten most common citywide call categories across ZIP codes 94703, 94704, and 94710. All remaining categories are combined into an "Other" group. The citywide distribution is included as a reference.

```{figure} ../outcome/Category/q1_category_composition.png
:name: fig-category-composition
:width: 100%

Call category composition across three high-volume ZIP areas compared with the citywide distribution.
```

### Results and Interpretation

The composition of police calls differs across the three high-volume ZIP areas.

Traffic stops account for 10.2% of calls citywide, compared with 12.3% in ZIP code 94703 and 13.5% in ZIP code 94710. However, traffic stops account for only 7.8% of calls in ZIP code 94704.

ZIP code 94704 has a higher proportion of disturbance calls (12.8%) and noise disturbance calls (7.4%) than the citywide proportions of 9.4% and 4.0%, respectively.

ZIP code 94710 also has a higher proportion of audible alarm calls (8.0%) compared with the citywide proportion of 5.4%.

| Call category | 94703 | 94704 | 94710 | Citywide |
|---|---:|---:|---:|---:|
| Traffic Stop | 12.3% | 7.8% | 13.5% | 10.2% |
| Disturbance | 8.1% | 12.8% | 6.4% | 9.4% |
| Security Check | 8.0% | 5.3% | 8.3% | 5.6% |
| Audible Alarm | 2.7% | 3.4% | 8.0% | 5.4% |
| Noise Disturbance | 3.0% | 7.4% | 2.8% | 4.0% |

These findings suggest that high-volume areas do not necessarily have the same composition of police calls. Different areas may experience different types of demand for police services.

However, these differences describe recorded calls for service and should not be interpreted directly as differences in crime rates.

## Research Question 2: Do high-volume areas remain prominent after excluding the most common call category?

Traffic stops are the most common individual call category citywide. To examine whether the geographic concentration of calls is mainly driven by traffic stops, we compare the share of calls in each ZIP area before and after removing this category.

```{figure} ../outcome/Category/q2_area_shares_before_after.png
:name: fig-category-area-comparison
:width: 100%

Geographic distribution of calls before and after excluding traffic stops.
```

### Results and Interpretation

The three highest-volume ZIP areas remain the same after excluding traffic stops.

| ZIP code | Before exclusion | After exclusion | Rank before | Rank after |
|---|---:|---:|---:|---:|
| 94704 | 26.54% | 27.25% | 1 | 1 |
| 94703 | 21.19% | 20.71% | 2 | 2 |
| 94710 | 16.54% | 15.94% | 3 | 3 |

ZIP code 94704 remains the area with the largest share of calls, and its share increases slightly after traffic stops are removed. The shares of ZIP codes 94703 and 94710 decrease slightly, but their rankings remain unchanged.

These results suggest that the geographic concentration of police calls is not driven solely by traffic stops. The highest-volume areas remain prominent even when the most common individual call category is excluded.

This comparison complements the geographic findings discussed in Section B by examining whether geographic concentration persists after excluding the most common call category. However, because the two sections use different study periods, this analysis should not be interpreted as a direct sensitivity check of the 2025 geographic results.

## Research Question 3: How do charge patterns differ across arrest types?

We examine arrest records with usable charge descriptions to identify the most frequent charges and compare the number and types of charges across different arrest categories.

### Most Frequent Charges

```{figure} ../outcome/Category/q3_top_arrest_charges.png
:name: fig-category-top-charges
:width: 100%

Ten most frequent charges among the arrest records included in the analysis.
```

The most frequently recorded charge is possession of unlawful paraphernalia, appearing in 34 arrest records. This is followed by probation violation (29 records), contempt of court (27 records), and burglary (22 records).

Each distinct charge is counted once per arrest record. Since a record may contain multiple charges, the total number of charges can exceed the number of arrest records.

### Charge Composition by Arrest Type

```{figure} ../outcome/Category/q3_charges_by_arrest_type.png
:name: fig-category-charge-types
:width: 100%

Percentage of arrest records containing each common charge, grouped by arrest type.
```

The distribution of charges differs across arrest types.

Among on-view arrests, probation violations and contempt of court appear in 21.2% and 20.5% of records, respectively.

Among summoned or cited records, possession of unlawful paraphernalia appears in 50.0% of records.

Among records classified as taken into custody, outside warrant misdemeanors and outside warrant felonies appear in 41.2% and 35.3% of records, respectively.

These findings show that different arrest types have different recorded charge compositions. However, the percentages are descriptive and do not establish a causal relationship between charge type and arrest type.

### Charge Count Distribution by Arrest Type

```{figure} ../outcome/Category/q3_charge_count_distribution.png
:name: fig-category-charge-distribution
:width: 100%

Percentage of arrest records containing one, two, or three or more distinct charges, grouped by arrest type.
```

The distribution of distinct charge counts differs across arrest types.

Approximately 43.9% of on-view arrest records contain three or more distinct charges, compared with 7.7% of summoned or cited records and 5.9% of records classified as taken into custody.

These results suggest that on-view arrest records tend to contain more distinct charges than records in the other two arrest categories. However, the differences are descriptive and should be interpreted cautiously because the sample sizes differ across arrest types.

### Number of Charges per Arrest Record

```{figure} ../outcome/Category/q3_charge_count_boxplot.png
:name: fig-category-charge-boxplot
:width: 100%

Distribution of the number of distinct charges per arrest record across arrest types.
```

| Arrest type | Records | Mean charges | Median charges | Maximum charges |
|---|---:|---:|---:|---:|
| On-View Arrest | 132 | 2.58 | 2 | 7 |
| Summoned/Cited | 26 | 1.42 | 1 | 5 |
| Taken into Custody | 17 | 1.47 | 1 | 3 |

On-view arrests have a higher average number of distinct charges and a wider distribution of charge counts than the other two arrest types.

### Sample Size and Limitations

```{figure} ../outcome/Category/q3_sample_size_by_arrest_type.png
:name: fig-category-arrest-sample
:width: 100%

Number of arrest records with usable charge descriptions by arrest type.
```

The analysis includes 175 arrest records with usable charge descriptions. However, the sample sizes are unequal across arrest types, with 132 on-view arrests, 26 summoned or cited records, and 17 records classified as taken into custody.

Because the latter two groups have relatively small sample sizes, their percentages may be more sensitive to individual observations. Therefore, comparisons across arrest types should be interpreted cautiously.

## Key Findings

- High-volume ZIP areas have different compositions of police calls.
- The three highest-volume ZIP areas remain unchanged after excluding traffic stops.
- Recorded charge composition differs across arrest types.
- On-view arrests generally contain more distinct charges per record than the other arrest types in the analysis sample.
- Unequal sample sizes and the availability of usable charge descriptions limit the interpretation of the arrest analysis.

Overall, this section shows that examining call and charge categories provides additional context for understanding the geographic distribution of police activity in Berkeley.

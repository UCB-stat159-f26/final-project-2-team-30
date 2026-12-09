---
title: A. Temporal Patterns
---

## Overview

This section examines when recorded police activity occurs in Berkeley, California, during 2024 and 2025.

We compare calls for service and police stops to understand how police activity varies between weekdays and weekends and how events are distributed across different hours of the day.

## Research Questions

::::{grid} 1 1 2 2

:::{card} A1. Weekday and Weekend Patterns

How do the hourly patterns of calls for service and police stops differ between weekdays and weekends in Berkeley during 2024 and 2025?

Which hours of the day show the largest differences?
:::

:::{card} A2. Hourly Concentration

Are police stops more concentrated during certain hours of the day than calls for service?

How does the hourly concentration of each event type change between 2024 and 2025?
:::

::::

## Data and Preparation

Both analyses use the following datasets:

- Berkeley Calls for Service
- Berkeley Police Stop Data

The study period is January 1, 2024, through December 31, 2025.

Calls for service timestamps were converted from UTC to Berkeley local time. Repeated person-level records belonging to the same police stop were removed so that each unique police stop was counted only once.

Each event was classified by its year, hour of the day, and day type.

- Weekdays: Monday through Friday.
- Weekends: Saturday and Sunday.

Calls for service include both requests for service and officer-initiated activity. Therefore, they should not be interpreted as only requests made by the public.

See the [Data Overview](data.md) for additional information about the datasets and data preparation.

## A1. Weekday and Weekend Temporal Patterns

### Methodology

Since there are more weekdays than weekend days in a year, comparing total event counts directly would not provide a fair comparison.

Instead, we calculate the average number of events occurring during each hour by dividing the total number of events during that hour by the number of calendar days in the corresponding year and day type.

$$
\text{Average hourly count}
=
\frac{\text{Number of events during the hour}}
{\text{Number of calendar days}}
$$

The difference between weekday and weekend activity is calculated as:

$$
D_h = \bar{Y}_{h,\text{weekday}} -
\bar{Y}_{h,\text{weekend}}
$$

where $h$ represents the hour of the day.

A positive difference indicates higher average weekday activity, while a negative difference indicates higher average weekend activity.

The absolute difference is used to identify the hours with the largest differences.

### Average Daily Activity

| Event Type | Year | Weekday | Weekend |
| --- | ---: | ---: | ---: |
| Calls for Service | 2024 | 173.19 | 153.22 |
| Calls for Service | 2025 | 171.39 | 146.23 |
| Police Stops | 2024 | 13.10 | 9.43 |
| Police Stops | 2025 | 12.99 | 9.13 |

Both calls for service and police stops had higher average daily counts on weekdays than on weekends in both years.

Although police stops occurred less frequently than calls for service, their proportional weekday and weekend differences were larger.

### Hourly Patterns of Calls for Service

:::{figure} ../figures/Temporal-Patterns/a1_calls_hourly.png
:label: fig-temporal-calls-hourly
:width: 100%
:alt: Average hourly calls for service by year and day type.

Average hourly calls for service by year and day type in Berkeley during 2024 and 2025.
:::

The hourly patterns show that differences between weekdays and weekends vary throughout the day.

In 2024, the largest difference occurred at 12 PM, when there were approximately 10.68 calls per weekday compared to 7.31 calls per weekend day.

In 2025, the largest difference occurred at 4 PM, with approximately 11.78 calls per weekday compared to 7.90 calls per weekend day.

These results suggest that weekday and weekend differences in calls for service are especially noticeable during daytime hours.

### Hourly Patterns of Police Stops

:::{figure} ../figures/Temporal-Patterns/a1_stops_hourly.png
:label: fig-temporal-stops-hourly
:width: 100%
:alt: Average hourly police stops by year and day type.

Average hourly police stops by year and day type in Berkeley during 2024 and 2025.
:::

Police stops also showed differences between weekdays and weekends.

In 2024, the largest difference occurred at 12 PM, with approximately 0.89 stops per weekday compared to 0.29 stops per weekend day.

In 2025, the largest difference occurred at 1 PM, with approximately 0.93 stops per weekday compared to 0.31 stops per weekend day.

The largest differences in police stops were generally observed during the morning and around midday.

### Hours with the Largest Differences

| Event Type | Year | Hour | Weekday | Weekend |
| --- | ---: | --- | ---: | ---: |
| Calls for Service | 2024 | 12 PM | 10.68 | 7.31 |
| Calls for Service | 2025 | 4 PM | 11.78 | 7.90 |
| Police Stops | 2024 | 12 PM | 0.89 | 0.29 |
| Police Stops | 2025 | 1 PM | 0.93 | 0.31 |

Although the exact hours changed between the two years, the largest differences were consistently observed during daytime hours.

All three of the largest absolute differences within each year and event type were positive, indicating higher weekday activity during those hours.

:::{note} Key Finding — A1

Both calls for service and police stops had higher average daily activity on weekdays than on weekends in 2024 and 2025. The largest differences generally occurred during daytime hours.
:::

## A2. Hourly Concentration of Police Activity

### Methodology

Since the total number of calls for service is much larger than the total number of police stops, comparing raw event counts would not provide a fair comparison of their hourly distributions.

Instead, we calculate the proportion of annual events occurring during each hour:

$$
p_h = \frac{n_h}{N}
$$

where:

- $p_h$ is the proportion of events occurring during hour $h$.
- $n_h$ is the number of events occurring during hour $h$.
- $N$ is the total number of events in the corresponding year and event type.

If events were distributed equally across all 24 hours, each hour would contain approximately 4.17% of annual events.

#### Herfindahl-Hirschman Index

We use the Herfindahl-Hirschman Index (HHI) to measure the concentration of events across the 24 hours of the day.

$$
HHI = \sum_{h=0}^{23} p_h^2
$$

The minimum possible HHI occurs when events are distributed equally across all 24 hours:

$$
HHI_{\min} = \frac{1}{24} \approx 0.04167
$$

The maximum possible HHI is 1, which occurs when all events are concentrated in a single hour.

A higher HHI indicates greater hourly concentration, while a lower HHI indicates a more even distribution.

We also compare the busiest hour, the percentage of annual events during that hour, and the combined percentage during the four busiest hours.

### Hourly Distribution of Events

:::{figure} ../figures/Temporal-Patterns/a2_hourly_proportions.png
:label: fig-temporal-hourly-proportions
:width: 100%
:alt: Hourly distribution of calls for service and police stops.

Hourly distribution of calls for service and police stops in Berkeley during 2024 and 2025.
:::

Both calls for service and police stops occurred less frequently during the early morning hours.

Activity increased during the morning and remained relatively high throughout the afternoon.

Calls for service reached their highest hourly percentage at 4 PM in both years, while police stops reached their highest hourly percentage at 1 PM in both years.

Although the two event types followed similar overall patterns, their busiest hours were different.

### Comparison of Hourly Concentration

:::{figure} ../figures/Temporal-Patterns/a2_hhi_comparison.png
:label: fig-temporal-hhi
:width: 100%
:alt: Comparison of hourly concentration using HHI.

Comparison of hourly concentration using the Herfindahl-Hirschman Index in 2024 and 2025.
:::

Police stops had a higher HHI than calls for service in both years.

This indicates that police stops were slightly more concentrated during certain hours of the day.

However, all four HHI values were relatively close to the minimum possible value of 0.04167. Therefore, neither event type showed extreme hourly concentration.

### Summary of Concentration Measurements

| Event Type | Year | HHI | Peak Hour | Peak Hour (%) | Top Four Hours (%) |
| --- | ---: | ---: | --- | ---: | ---: |
| Calls for Service | 2024 | 0.04719 | 4 PM | 6.14 | 23.68 |
| Calls for Service | 2025 | 0.04760 | 4 PM | 6.50 | 24.49 |
| Police Stops | 2024 | 0.04947 | 1 PM | 6.84 | 24.16 |
| Police Stops | 2025 | 0.04885 | 1 PM | 6.36 | 24.08 |

The four busiest hours accounted for approximately 24% of annual events for both event types.

Although police stops had a higher HHI in both years, they did not always have a higher peak-hour percentage or top-four-hour percentage.

This shows that different concentration measurements capture different characteristics of the hourly distribution.

HHI considers the distribution across all 24 hours rather than only the busiest hours.

The difference in HHI between the two event types also became smaller in 2025.

:::{note} Key Finding — A2

Police stops were slightly more concentrated across hours of the day than calls for service in both years, based on HHI. However, both event types showed similar general temporal patterns.
:::

## Discussion

Together, the two analyses show that recorded police activity varies by both day type and hour of the day.

One possible explanation for higher weekday activity is that work, school, and commuting schedules may influence daily activities.

Police staffing, enforcement schedules, and traffic patterns may also influence the hourly distribution of police stops.

However, the available datasets do not allow us to determine whether these factors caused the observed differences.

The similar patterns across 2024 and 2025 suggest that the observed temporal patterns were not limited to a single year.

## Limitations

- The analyses are descriptive and do not establish causal relationships.
- Calls for service do not necessarily represent all criminal activity.
- Police stops may be influenced by enforcement practices and police staffing.
- Public holidays were classified according to their day of the week.
- The calculations assume complete data coverage during the study period.
- The analyses do not adjust for seasonal changes, special events, traffic volume, population differences, or changes in police staffing.
- No statistical significance test was conducted for the hourly concentration comparison.

## Conclusion

Both calls for service and police stops had higher average daily counts on weekdays than on weekends in Berkeley during 2024 and 2025.

The largest weekday and weekend differences generally occurred during daytime hours.

Police stops also showed slightly greater hourly concentration than calls for service, although neither event type showed extreme concentration.

Overall, the results demonstrate consistent temporal patterns across the two years while also showing differences between the two types of recorded police activity.

## Reproducibility

The complete analysis, documented R code, reusable functions, tests, software environment, Makefile, original reports, and saved results are available in the project repository.

| Resource | Description |
| --- | --- |
| `code/Temporal-Patterns/` | Data preparation and analysis code |
| `data/Temporal-Patterns/` | Cleaned datasets |
| `figures/Temporal-Patterns/` | Generated figures |
| `outcome/Temporal-Patterns/` | Saved numerical results |
| `reports/Temporal-Patterns/` | Detailed A1 and A2 reports |
| `tests/Temporal-Patterns/` | Analysis tests |
| `environments/Temporal-Patterns/` | Software environment |
| `makefiles/Temporal-Patterns/` | Automated analysis workflow |
| `readmes/Temporal-Patterns/` | Reproduction instructions |

For the complete project materials, visit the [GitHub repository](https://github.com/UCB-stat159-f26/final-project-2-team-30).

See the [Reproducibility](reproducibility.md) page for additional information about the project workflow.


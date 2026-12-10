---
title: Understanding Police Activity in Berkeley
authors:
  - name: Karen Liu Yau
  - name: Zhixin Xie
  - name: Peishan Zhou
  - name: Siyu Lin
---

**STAT 159: Reproducible and Collaborative Statistical Data Science**

**UC Berkeley | Fall 2026 | Team 30**

[![Binder](https://mybinder.org/badge_logo.svg)](https://mybinder.org/v2/gh/UCB-stat159-f26/final-project-2-team-30/main)

## Project Overview

Police records provide an opportunity to understand how
reported incidents and police activities vary across time,
geographic areas, and different categories of events.

In this project, we examine publicly available police
records from the City of Berkeley to better understand
when and where police activity occurs, whether geographic
patterns remain stable over time, and how different
categories contribute to the observed patterns.

Rather than focusing on a single aspect of police activity,
we approach the topic from four complementary perspectives.

## Research Objective

Our main objective is to identify and describe patterns
in Berkeley police records through reproducible statistical
analysis and data visualization.

We investigate four main dimensions: time, geography,
year-to-year stability, and category composition.

## Research Areas

::::{grid} 1 1 2 2

:::{card} A. Temporal Patterns
:link: temporal.md

**When does police activity occur?**

Examines weekday and weekend patterns and the hourly
concentration of calls for service and police stops.
:::

:::{card} B. Geographic Distribution
:link: geographic.md

**Where is police activity concentrated?**

Examines the geographic distribution and concentration
of police activity across Berkeley.
:::

:::{card} D. Year-to-Year Stability
:link: stability.md

**Do geographic patterns remain stable over time?**

Builds on the geographic analysis by examining whether
the distribution of police activity changes across years.
:::

:::{card} C. Category Composition
:link: category.md

**What types of activity contribute to these patterns?**

Examines call category composition, geographic
differences, and charge categories in arrest records.
:::

::::

## Data Sources

Our project uses publicly available datasets from the
City of Berkeley, including:

- Calls for Service
- Police Stop Data
- Arrest Records

The study period and data processing procedures vary
across research sections according to their objectives
and available data.

See the [Data Overview](data.md) for additional details.

## Reproducibility

This project emphasizes reproducible and collaborative
statistical research. Our analysis includes documented
R scripts, reusable functions, unit tests, software
environments, automated workflows, and saved results.

All project materials are available in our
[GitHub repository](https://github.com/UCB-stat159-f26/final-project-2-team-30).

## Interpretation

Our analyses are descriptive. Patterns observed in police
records should not be interpreted as direct measures of
crime rates, community safety, or causal relationships.

Differences in reporting practices, police activity,
data coverage, and geographic definitions may influence
the observed results.

## License

Original project source code is licensed under the MIT License.
Original reports, figures, and documentation are licensed under
CC BY 4.0.

Third-party data remain subject to their original providers'
terms and conditions.

See our [License](license.md) page for more information.

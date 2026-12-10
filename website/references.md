---
title: References
---

## Primary Data Sources

The primary datasets used in this project were obtained from the Berkeley Police Department through the Berkeley Police Transparency Hub.

**Berkeley Police Department. Berkeley Police Transparency Hub.**

[https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/)

### Calls for Service

Berkeley Police Department. *Calls for Service.*

[Official Calls for Service Data Page](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/cfs-stats)

This dataset contains recorded calls for service, including timestamps, call categories, sources, dispositions, and geographic information.

Two different data snapshots were used in this project:

| Local Dataset | Research Sections | Analysis Period |
| --- | --- | --- |
| `data/raw/callsforservice_csv.csv` | A, B, and D | 2021–2025, depending on the research question |
| `data/Category/raw/callsforservice_pst_15-19.csv` | C | 2016–2021 |

The original filenames do not necessarily represent the actual date coverage of the datasets. Study periods were determined by inspecting the recorded dates and applying the relevant analytical filters.

### Police Stop Data

Berkeley Police Department. *Police Stop Data.*

[Official Police Stop Data Page](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/stop-data)

Local dataset:

`data/raw/Berkeley_PD_Stop_Data_2024-Current.csv`

This dataset provides information about recorded police stops, including stop identifiers, timestamps, and geographic coordinates.

The Temporal Patterns, Geographic Distribution, and Year-to-Year Stability analyses use records from 2024 and 2025, depending on the research question.

### Arrests Data

Berkeley Police Department. *Crime Data.*

[Official Crime Data Page](https://bpd-transparency-initiative-berkeleypd.hub.arcgis.com/pages/crimes)

Local dataset:

`data/Category/raw/Arrests_Log.csv`

The arrest records used in the Incident Category Analysis contain displayed dates from October 31 to November 25, 2026.

This dataset provides information about recorded arrests, arrest types, statutes, and charge descriptions.

The Calls for Service, Police Stops, and Arrests datasets represent different aspects of recorded police activity and should not be interpreted as interchangeable measures of crime.

## Geographic Data Sources

The Geographic Distribution and Year-to-Year Stability analyses use geographic boundary files to validate police stop locations and assign stops to geographic areas.

### Berkeley City Boundary

City of Berkeley. *City of Berkeley Boundary.* ArcGIS Feature Service. Source credits: Alameda County Registrar of Voters.

- [Official Source Page](https://services1.arcgis.com/IYiCpZoSIq9lAxi8/ArcGIS/rest/services/CoB_Boundary/FeatureServer/3)
- [GeoJSON Export Link](https://services1.arcgis.com/IYiCpZoSIq9lAxi8/ArcGIS/rest/services/CoB_Boundary/FeatureServer/3/query?where=1%3D1&outFields=CityName&returnGeometry=true&outSR=4326&f=geojson)

Local file:

`data/raw/berkeley_city_boundary.geojson`

This geographic boundary file is used to filter police stops based on their recorded coordinates and retain locations within the Berkeley city boundary.

The geographic data were exported in GeoJSON format using the WGS 84 coordinate reference system (EPSG:4326) and saved under a project-specific filename.

### 2020 Census ZIP Code Tabulation Areas

U.S. Census Bureau. *2020 Census ZIP Code Tabulation Areas (ZCTAs).* TIGERweb, Census 2020.

- [Official Source Page](https://tigerweb.geo.census.gov/arcgis/rest/services/TIGERweb/tigerWMS_Census2020/MapServer/84)
- [GeoJSON Export Link](https://tigerweb.geo.census.gov/arcgis/rest/services/TIGERweb/tigerWMS_Census2020/MapServer/84/query?geometry=-122.36,37.80,-122.22,37.95&geometryType=esriGeometryEnvelope&inSR=4326&spatialRel=esriSpatialRelIntersects&outFields=GEOID&returnGeometry=true&outSR=4326&f=geojson)

Local file:

`data/raw/berkeley_area_zcta_2020.geojson`

This geographic boundary file is used to assign police stops to 2020 Census ZIP Code Tabulation Areas based on their recorded geographic coordinates.

The geographic data were exported using a bounding box covering Berkeley and surrounding areas, with the following parameters:

| Parameter | Value |
| --- | --- |
| Western longitude | -122.36 |
| Southern latitude | 37.80 |
| Eastern longitude | -122.22 |
| Northern latitude | 37.95 |
| Coordinate reference system | EPSG:4326 |
| Geographic identifier | GEOID |
| File format | GeoJSON |

The exported data were saved under a project-specific filename.

Postal ZIP codes and Census ZCTAs are related but are not identical geographic units. This distinction is considered when interpreting comparisons between calls for service and police stops.

The original geographic data snapshots are retained in the project repository to support reproducibility. The export links document how the geographic data can be retrieved, although externally hosted data may change over time.

### Berkeley City Boundary

Local file:

`data/raw/berkeley_city_boundary.geojson`

This geographic boundary file is used to determine whether recorded police stop coordinates fall within the Berkeley city boundary.

The original download source and version require confirmation.

### 2020 Census ZIP Code Tabulation Areas

Local file:

`data/raw/berkeley_area_zcta_2020.geojson`

This file contains geographic boundaries representing 2020 Census ZIP Code Tabulation Areas (ZCTAs) used in the Berkeley-area analysis.

For background information about ZCTAs, see the [U.S. Census Bureau](https://www.census.gov/).

The original download source and any preprocessing applied to this geographic file require confirmation.

Postal ZIP codes and Census ZCTAs are related but are not identical geographic units. This distinction is considered when interpreting comparisons between calls for service and police stops.

## Statistical Methods

The project uses descriptive statistical methods to examine temporal patterns, geographic concentration, year-to-year stability, and incident-category composition.

The main methods include:

- Daily and hourly averages.
- Relative frequencies and percentage shares.
- Weekday and weekend comparisons.
- Geographic rankings.
- Cumulative concentration measures.
- Herfindahl–Hirschman Index (HHI).
- Percentage-point differences.
- Year-to-year changes in geographic shares.
- Category composition comparisons.
- Sensitivity analyses.

The Herfindahl–Hirschman Index is calculated as the sum of squared proportional shares. In this project, it is adapted to measure the concentration of recorded police activity across hours of the day and geographic areas.

Detailed definitions, calculations, and interpretations are provided in the individual research sections.

The analyses are descriptive and do not establish causal relationships.

## Software and Tools

The following software and tools were used to develop, reproduce, and present the research.

| Software | Purpose | Documentation |
| --- | --- | --- |
| R | Data preparation, statistical analysis, testing, and visualization | [R Project](https://www.r-project.org/) |
| Conda | Software environment and dependency management | [Conda Documentation](https://docs.conda.io/) |
| GNU Make | Automated reproduction workflows | [GNU Make](https://www.gnu.org/software/make/) |
| Quarto | Reproducible analysis reports | [Quarto Documentation](https://quarto.org/) |
| MyST Markdown | Group research website | [MyST Documentation](https://mystmd.org/) |
| Git | Version control and branch management | [Git Documentation](https://git-scm.com/) |
| GitHub | Collaborative repository management | [GitHub Documentation](https://docs.github.com/) |
| JupyterHub | Interactive research and development environment | [JupyterHub Documentation](https://jupyterhub.readthedocs.io/) |

## R Packages

The following R packages are included in the software environments used across the research sections.

| Package | Purpose | Documentation |
| --- | --- | --- |
| `sf` | Spatial data processing and geographic operations | [sf](https://cran.r-project.org/package=sf) |
| `ggplot2` | Statistical visualization | [ggplot2](https://cran.r-project.org/package=ggplot2) |
| `ggrepel` | Improved positioning of plot labels | [ggrepel](https://cran.r-project.org/package=ggrepel) |
| `dplyr` | Data manipulation and grouped summaries | [dplyr](https://cran.r-project.org/package=dplyr) |
| `tidyr` | Data restructuring and preparation | [tidyr](https://cran.r-project.org/package=tidyr) |
| `knitr` | Execution of R code within research documents | [knitr](https://cran.r-project.org/package=knitr) |
| `rmarkdown` | Support for reproducible R-based documents | [rmarkdown](https://cran.r-project.org/package=rmarkdown) |
| `testthat` | Testing package included in the Category software environment | [testthat](https://cran.r-project.org/package=testthat) |

Base R functions were also used for data preparation, statistical calculations, visualization, and automated testing.

The software environment files and individual research READMEs provide additional information about the dependencies required for each analysis.

See the [Reproducibility](reproducibility.md) page for detailed installation and execution instructions.

## Project Repository

Liu Yau, Karen; Xie, Zhixin; Zhou, Peishan; and Lin, Siyu. (2026).

*Understanding Police Activity in Berkeley.*

STAT 159: Reproducible and Collaborative Statistical Data Science.

University of California, Berkeley.

[Project GitHub Repository](https://github.com/UCB-stat159-f26/final-project-2-team-30)

The repository contains the original data snapshots, cleaned datasets, analysis code, reusable functions, automated tests, software environment configurations, Makefiles, visualizations, numerical results, research reports, and website source files.

## AI Assistance

AI assistance was used during different stages of the project, including code explanation, troubleshooting, reviewing analytical methods, and resolving technical issues.

Documentation of AI usage is provided separately for each research section.

Additional information and links to the individual AI documentation files are available on the [Reproducibility](reproducibility.md) page.

## Licensing and Data Attribution

The original code, documentation, and visualizations created for this project are subject to the licenses specified by their respective contributors.

Licensing information is available in the [Licenses Directory](https://github.com/UCB-stat159-f26/final-project-2-team-30/tree/main/licenses).

The original police datasets and externally sourced geographic materials remain subject to the terms and conditions of their original providers.

The research findings and interpretations presented on this website are the work of the project team and do not represent official conclusions of the Berkeley Police Department or the University of California, Berkeley.

---
title: "Exploratory Data Analysis"
kernelspec:
  name: ir
  display_name: R
  language: R
---

## 1. Introduction

This notebook introduces the datasets used in Parts A–D of **Beyond the Numbers: Patterns in Berkeley Police Activity**. Detailed cleaning and analysis are in the individual notebooks.

Run cells in order in a connected R session. Tables and figures below are generated during execution; previews omit identifiers and precise locations. The original scripts may write output files.

## 2. Imports and Load Data

```{code-cell} r
:tags: [hide-input]

# Website execution setup (added; original analysis code is unchanged).
repo_root <- normalizePath(getwd(), mustWork = TRUE)
while (!file.exists(file.path(repo_root, "myst.yml")) ||
       !dir.exists(file.path(repo_root, "data"))) {
  parent <- dirname(repo_root)
  if (identical(parent, repo_root)) stop("Open this notebook from the project repository.")
  repo_root <- parent
}
setwd(repo_root)

source("website/assets/notebook-display.R")
```

### Shared Calls for Service and Police Stops

```{code-cell} r
:tags: [hide-input]

calls <- read.csv("data/raw/callsforservice_csv.csv", check.names = FALSE)

stops <- read.csv("data/raw/Berkeley_PD_Stop_Data_2024-Current.csv", check.names = FALSE)

cat("Calls:", dim(calls), "\n")
cat("Stops:", dim(stops), "\n")

# Website-only output (computed from the objects above).
show_dims(calls, stops, labels = c("Calls", "Stops"))
show_preview(calls, c("Call_Type", "Source", "Priority", "City"), "calls: selected fields (first five rows)")
show_preview(stops, c("City", "TypeOfStopDesc", "LocationType"), "stops: selected fields (first five rows)")
```

## 3. Datasets Used in Parts A–D

### Part A — Temporal Patterns

```{code-cell} r
:tags: [hide-input]

calls <- read.csv("data/Temporal-Patterns/calls_clean.csv")

stops <- read.csv("data/Temporal-Patterns/stops_clean.csv")

# Website-only output (computed from the objects above).
eda_a <- data.frame(Dataset = c("A: calls", "A: stops"), Rows = c(nrow(calls), nrow(stops)), Columns = c(ncol(calls), ncol(stops)))
show_table(eda_a)
show_preview(calls, c("year", "hour", "day_type", "source"), "calls: selected fields (first five rows)")
show_preview(stops, c("year", "hour", "day_type"), "stops: selected fields (first five rows)")
```

```{code-cell} r
:tags: [hide-input]

print(table(calls$year))
print(table(stops$year))

# Website-only output (computed from the objects above).
show_counts(table(calls$year), "Calls by year")
show_counts(table(stops$year), "Stops by year")
```

### Part B — Geographic Distribution

```{code-cell} r
:tags: [hide-input]

calls <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)
stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)
call_areas <- calls$ZIP_Code[calls$Year == 2025]
stop_areas <- stops$area[stops$year == 2025]

# Website-only output (computed from the objects above).
eda_b <- data.frame(Dataset = c("B: calls 2025", "B: stops 2025"), Rows = c(sum(calls$Year == 2025, na.rm = TRUE), sum(stops$year == 2025, na.rm = TRUE)), Columns = c(ncol(calls), ncol(stops)))
show_table(eda_b)
show_preview(calls[calls$Year == 2025, ], c("Year", "ZIP_Code", "Call_Type", "Source"), "calls[calls$Year == 2025, ]: selected fields (first five rows)")
show_preview(stops[stops$year == 2025, ], c("year", "area", "area_source"), "stops[stops$year == 2025, ]: selected fields (first five rows)")
```

#### Geographic boundaries

```{code-cell} r
:tags: [hide-input]

suppressPackageStartupMessages(library(sf))
city <- st_read("data/raw/berkeley_city_boundary.geojson", quiet = TRUE)
zctas <- st_read("data/raw/berkeley_area_zcta_2020.geojson", quiet = TRUE)

# Website-only output (computed from the objects above).
show_table(data.frame(Boundary = c("City", "ZCTA"), Features = c(nrow(city), nrow(zctas)), Geometry = c(paste(unique(st_geometry_type(city)), collapse = ", "), paste(unique(st_geometry_type(zctas)), collapse = ", "))))
```

### Part C — Incident Categories

```{code-cell} r
:tags: [hide-input]

# Preserve the original Category raw-data paths.
setwd(file.path(repo_root, "code/Category"))

calls <- read.csv(
  "../../data/Category/raw/callsforservice_pst_15-19.csv",
  check.names = FALSE
)
arrests <- read.csv(
  "../../data/Category/raw/Arrests_Log.csv",
  check.names = FALSE,
  colClasses = "character",
  stringsAsFactors = FALSE
)
dim(calls)
dim(arrests)

# Website-only output (computed from the objects above).
show_dims(calls, arrests, labels = c("Historical calls", "Arrests"))
show_preview(calls, c("Source", "Priority", "City"), "calls: selected fields (first five rows)")
show_preview(arrests, c("Arrest_Type", "Statute_Type"), "arrests: selected fields (first five rows)")
```

```{code-cell} r
:tags: [hide-input]

setwd(repo_root)
```

#### Date coverage

```{code-cell} r
:tags: [hide-input]

call_dates <- as.Date(
  substr(calls[["CreateDatetime"]], 1, 10),
  format = "%Y-%m-%d"
)
arrest_dates <- as.Date(
  substr(arrests[["Date_and_Time"]], 1, 10),
  format = "%Y/%m/%d"
)
sum(is.na(call_dates))
sum(is.na(arrest_dates))
range(call_dates, na.rm = TRUE)
range(arrest_dates, na.rm = TRUE)

# Website-only output (computed from the objects above).
show_table(data.frame(Dataset = c("Historical calls", "Arrests"), First = c(min(call_dates, na.rm=TRUE), min(arrest_dates, na.rm=TRUE)), Last = c(max(call_dates, na.rm=TRUE), max(arrest_dates, na.rm=TRUE)), Invalid = c(sum(is.na(call_dates)), sum(is.na(arrest_dates)))))
```

#### Prepared datasets

```{code-cell} r
:tags: [hide-input]

calls_clean <- read.csv(
	"data/Category/processed/calls_clean.csv",
    colClasses = "character",
    na.strings = "",
    stringsAsFactors = FALSE
)
arrests_clean <- read.csv(
	"data/Category/processed/arrests_clean.csv",
	colClasses = "character",
	na.strings = "",
	stringsAsFactors = FALSE
)

# Website-only output (computed from the objects above).
eda_c <- data.frame(Dataset = c("C: prepared calls", "C: prepared arrests"), Rows = c(nrow(calls_clean), nrow(arrests_clean)), Columns = c(ncol(calls_clean), ncol(arrests_clean)))
show_table(eda_c)
show_preview(calls_clean, c("category", "source", "city", "year"), "calls_clean: selected fields (first five rows)")
show_preview(arrests_clean, c("arrest_type", "statute_type", "year"), "arrests_clean: selected fields (first five rows)")
```

#### Missing values

```{code-cell} r
:tags: [hide-input]

colSums(is.na(calls_clean))
colSums(is.na(arrests_clean))

# Website-only output (computed from the objects above).
show_table(
  data.frame(
    Variable = names(calls_clean),
    Missing = colSums(is.na(calls_clean))
  ),
  n = ncol(calls_clean),
  caption = "Calls missing values"
)
show_table(
  data.frame(
    Variable = names(arrests_clean),
    Missing = colSums(is.na(arrests_clean))
  ),
  n = ncol(arrests_clean),
  caption = "Arrests missing values"
)
```

### Part D — Year-to-Year Stability

```{code-cell} r
:tags: [hide-input]

calls_clean <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)
print(table(calls_clean$Year))

# Website-only output (computed from the objects above).
show_counts(table(calls_clean$Year), "Annual geographic calls")
```

```{code-cell} r
:tags: [hide-input]

# Read the shared cleaned geographic stops dataset.
stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)

# Read the shared cleaned geographic stops dataset.
stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)

```

## 4. Dataset Summary

```{code-cell} r
:tags: [hide-input]

eda_d <- data.frame(Dataset = c("D: calls", "D: stops"),
                    Rows = c(nrow(calls_clean), nrow(stops)),
                    Columns = c(ncol(calls_clean), ncol(stops)))
show_table(
  rbind(eda_a, eda_b, eda_c, eda_d),
  n = 8,
  caption = "Datasets used in Parts A–D"
)
```

The samples overlap across sections and should not be added together. These records describe reported police activity, not crime rates or causal effects. See the individual analysis pages for cleaning criteria and limitations.

---
title: "Part B Output — Geographic Distribution"
kernelspec:
  name: ir
  display_name: R
  language: R
---

## 1. Introduction

We compare the geographic concentration of calls and stops in 2025 and identify areas with the largest differences in their shares.

Run cells in order in a connected R session. Tables and figures below are generated during execution; previews omit identifiers and precise locations. The original scripts may write output files.

## 2. Data Preparation

### 2.1 Imports and Load Data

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

```{code-cell} r
:tags: [hide-input]

suppressPackageStartupMessages(library(sf))
#' Count records for each study year.
#'
#' Use a fixed year order so the audit table includes both years even
#' when a cleaning step excludes zero records in one of them.
#'
#' @param years A vector containing one year per record.
#' @return An integer vector with the 2024 count followed by the 2025 count.
#' @examples
#' count_by_year(c(2025L, 2025L))  # Returns c(0L, 2L).
count_by_year <- function(years) {
  as.integer(table(factor(years, levels = c(2024L, 2025L))))
}
```

```{code-cell} r
:tags: [hide-input]

# 1. Read the raw stop records and the two local boundary files.
# Keep stop IDs as text because they identify events.
raw <- read.csv(
  "data/raw/Berkeley_PD_Stop_Data_2024-Current.csv",
  colClasses = c(LEA_Record_ID = "character"),
  stringsAsFactors = FALSE
)

city <- st_read("data/raw/berkeley_city_boundary.geojson", quiet = TRUE)
zctas <- st_read("data/raw/berkeley_area_zcta_2020.geojson", quiet = TRUE)

# Website-only output (computed from the objects above).
show_table(data.frame(Dataset=c("Raw stops","City boundary","ZCTA boundary"), Rows=c(nrow(raw),nrow(city),nrow(zctas))))
show_preview(raw, c("City", "TypeOfStopDesc", "LocationType"), "raw: selected fields (first five rows)")
```

### 2.2 Geographic Data Inspection

```{code-cell} r
:tags: [hide-input]

stopifnot(
  nrow(city) == 1L,
  identical(as.character(city$CityName), "Berkeley"),
  "GEOID" %in% names(zctas)
)

# 2. Select stops recorded in Berkeley during 2024 or 2025.
# City describes the stop location. CityOfResidence describes the person.
raw$StopDate <- as.Date(raw$StopDate, format = "%m/%d/%Y")
raw$year <- as.integer(format(raw$StopDate, "%Y"))
stop_city <- toupper(trimws(raw$City))

selected <- which(raw$year %in% c(2024L, 2025L) & stop_city == "BERKELEY")
records <- raw[
  selected,
  c("LEA_Record_ID", "StopDate", "year", "Longitude", "Latitude")
]

records$LEA_Record_ID <- trimws(records$LEA_Record_ID)
stopifnot(all(!is.na(records$LEA_Record_ID) & nzchar(records$LEA_Record_ID)))

# 3. Count each stop once. A stop involving multiple people can occupy
# several raw rows with the same LEA_Record_ID.
events <- unique(records[c("LEA_Record_ID", "StopDate", "year")])

if (anyDuplicated(events$LEA_Record_ID)) {
  stop("A stop ID has conflicting dates. Review the raw records.")
}

# Website-only output (computed from the objects above).
show_counts(table(events$year), "Unique selected stops by year")
```

### 2.3 ZCTA Assignment and Validation

```{code-cell} r
:tags: [hide-input]

# Check all rows of a stop for usable coordinates. This preserves a stop
# when one person's row has missing coordinates and another has a location.
valid_xy <- with(
  records,
  is.finite(Longitude) & abs(Longitude) <= 180 &
    is.finite(Latitude) & abs(Latitude) <= 90
)
located <- unique(records[valid_xy, ])

if (anyDuplicated(located$LEA_Record_ID)) {
  stop("A stop ID has conflicting coordinates. Review the raw records.")
}

# 4. Check the coordinates against the Berkeley city boundary.
# Some stops labeled BERKELEY have coordinates outside the city.
# Use California Albers for all geometry comparisons. A point on the
# city boundary is included.
points <- st_as_sf(
  located,
  coords = c("Longitude", "Latitude"),
  crs = 4326,
  remove = FALSE
)

points <- st_transform(points, 3310)
city <- st_make_valid(st_transform(city, 3310))
zctas <- st_make_valid(st_transform(zctas, 3310))

in_city <- lengths(st_intersects(points, city)) > 0L
inside <- points[in_city, ]

# 5. Assign each retained stop to a 2020 Census ZCTA.
# A point on a shared ZCTA border can match two areas. Count unmatched
# or ambiguous stops in the audit so no stop contributes to two areas.
matches <- st_intersects(inside, zctas)
n_matches <- lengths(matches)
assigned <- n_matches == 1L
zcta_rows <- unlist(matches[assigned], use.names = FALSE)

clean <- st_drop_geometry(inside[assigned, ])
clean$area <- as.character(zctas$GEOID[zcta_rows])
clean$area_source <- "2020 Census ZCTA"

clean <- clean[order(clean$year, clean$StopDate, clean$LEA_Record_ID), ]
stopifnot(
  !anyDuplicated(clean$LEA_Record_ID),
  !anyNA(clean$area),
  all(grepl("^[0-9]{5}$", clean$area))
)

# Website-only output (computed from the objects above).
show_preview(clean, c("year", "area", "area_source"), "clean: selected fields (first five rows)")
show_counts(table(clean$year), "Assigned stops by year")
```

```{code-cell} r
:tags: [hide-input]

# 6. Report how many stops were excluded at each step.
# The exclusion counts and the final count must add up to all unique
# stops initially selected for each year.
audit <- data.frame(
  year = c(2024L, 2025L),
  source_rows = count_by_year(records$year),
  unique_stops = count_by_year(events$year),
  no_valid_coordinates = count_by_year(events$year) - count_by_year(located$year),
  outside_city = count_by_year(points$year[!in_city]),
  no_zcta = count_by_year(inside$year[n_matches == 0L]),
  multiple_zctas = count_by_year(inside$year[n_matches > 1L]),
  clean_stops = count_by_year(clean$year)
)

accounted_for <- with(
  audit,
  no_valid_coordinates + outside_city + no_zcta + multiple_zctas + clean_stops
)
stopifnot(all(audit$unique_stops == accounted_for))
print(audit, row.names = FALSE)

# 7. Save the shared stop-level dataset after the checks pass.
output <- "data/Geographic/stops_clean_2024_2025.csv"
dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
write.csv(clean, output, row.names = FALSE)

cat("Saved", nrow(clean), "stops to", output, "\n")

# Website-only output (computed from the objects above).
show_table(audit)
```

### 2.4 Prepare Shared Calls

The original calls-cleaning script applies Berkeley, year, ZIP and address filters. The detailed code is shown in [Part D](notebook-stability.md).

```{code-cell} r
:tags: [hide-input]

invisible(capture.output(source("code/Year-to-Year-Stability/clean_calls.R")))
show_counts(table(calls_clean$Year), "Final calls by year")
show_preview(calls_clean, c("Year", "ZIP_Code", "Call_Type", "Source"),
             "Cleaned calls: selected fields")
```

## 3. B1 — Geographic Concentration

### 3.1 Calculate Geographic Shares

$$s_i=100n_i/N,\qquad C_k=\sum_{i=1}^k s_{(i)}$$

```{code-cell} r
:tags: [hide-input]

# Summarize the geographic distribution of calls and police stops in 2025.
# Each output row represents an area observed in either cleaned dataset.
#
# Run from the project root:
#   Rscript code/Geographic/summarize_areas.R

# Read area codes as text to preserve their five-digit format.
calls <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)
stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)

# Calls use recorded postal ZIP codes. Stops use coordinate-based ZCTAs.
# The two cleaning scripts use different capitalization for the year column.
call_areas <- calls$ZIP_Code[calls$Year == 2025]
stop_areas <- stops$area[stops$year == 2025]

stopifnot(
  length(call_areas) > 0L, length(stop_areas) > 0L,
  !anyNA(call_areas), !anyNA(stop_areas),
  all(grepl("^[0-9]{5}$", call_areas)),
  all(grepl("^[0-9]{5}$", stop_areas))
)

# Use the union so an area with calls and zero stops, or vice versa,
# still appears in the comparison.
areas <- sort(union(call_areas, stop_areas))

#' Count records in each area using a common order.
#'
#' @param observed Area codes for individual calls or stops.
#' @param areas Ordered area codes to include in the summary.
#' @return An integer count for each area, including zero for absent areas.
count_by_area <- function(observed, areas) {
  as.integer(table(factor(observed, levels = areas)))
}

area_summary <- data.frame(
  area = areas,
  calls = count_by_area(call_areas, areas),
  stops = count_by_area(stop_areas, areas)
)

# Each share uses its own 2025 total. Compute the gap before rounding.
area_summary$call_pct <- 100 * area_summary$calls / length(call_areas)
area_summary$stop_pct <- 100 * area_summary$stops / length(stop_areas)
area_summary$gap_pp <- area_summary$stop_pct - area_summary$call_pct

# Check that every record was counted and that both sets of shares sum to 100.
stopifnot(
  sum(area_summary$calls) == length(call_areas),
  sum(area_summary$stops) == length(stop_areas),
  isTRUE(all.equal(sum(area_summary$call_pct), 100)),
  isTRUE(all.equal(sum(area_summary$stop_pct), 100))
)

# Show the largest gaps first, regardless of direction.
area_summary <- area_summary[order(-abs(area_summary$gap_pp)), ]

output <- "outcome/Geographic/area_summary_2025.csv"
dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
write.csv(area_summary, output, row.names = FALSE)

print(area_summary, row.names = FALSE, digits = 4)
cat("Total calls:", sum(area_summary$calls), "\n")
cat("Total stops:", sum(area_summary$stops), "\n")
cat("Saved:", output, "\n")

# Website-only output (computed from the objects above).
show_table(
  area_summary,
  n = nrow(area_summary),
  caption = "Geographic shares of calls and police stops in 2025"
)
```

### 3.2 Visualization

```{code-cell} r
:tags: [hide-input]

# Plot the geographic concentration of Berkeley calls and police stops in 2025.
# Run from the project root: Rscript code/Geographic/plot_concentration.R

suppressPackageStartupMessages(library(ggplot2))
suppressPackageStartupMessages(source("code/Geographic/plot_helpers.R"))
areas <- read.csv("outcome/Geographic/area_summary_2025.csv",
                  colClasses = c(area = "character"))

# Each curve uses its own total. Keep areas with zero calls or zero stops.
stopifnot(
  nrow(areas) > 0L,
  !anyDuplicated(areas$area),
  isTRUE(all.equal(sum(areas$call_pct), 100)),
  isTRUE(all.equal(sum(areas$stop_pct), 100))
)
curves <- concentration_by_rank(areas)

p <- ggplot(curves, aes(x = rank, y = share, color = series, linetype = series)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  scale_color_manual(values = c("Calls for service" = "#0072B2",
                                "Police stops" = "#D55E00")) +
  scale_x_continuous(breaks = 0:nrow(areas)) +
  scale_y_continuous(breaks = seq(0, 100, 20),
                     labels = scales::label_percent(scale = 1)) +
  labs(
    title = "Geographic concentration of calls and police stops",
    subtitle = "Berkeley, 2025 | Areas ranked separately for each series",
    x = "Number of highest-volume areas included",
    y = "Cumulative share of 2025 records",
    color = NULL,
    linetype = NULL
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

output <- "outcome/Geographic/concentration_2025.png"
ggsave(output, plot = p, width = 8, height = 5, dpi = 300, bg = "white")

# Print the values used to compare the top three areas in the report.
top_three <- curves[curves$rank == 3, ]
print(transform(top_three, share = round(share, 2)), row.names = FALSE)
message("Saved: ", output)

# Website-only output (computed from the objects above).
show_table(top_three)

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Geographic/concentration_2025.png")
```

## 4. B2 — Geographic Differences

Compare the percentage-point gap between stop and call shares.

$$Gap_i=StopShare_i-CallShare_i$$

```{code-cell} r
:tags: [hide-input]

# Plot differences between area shares of Berkeley police stops and calls in 2025.
# Run from the project root: Rscript code/Geographic/plot_area_gaps.R

suppressPackageStartupMessages(library(ggplot2))
suppressPackageStartupMessages(source("code/Geographic/plot_helpers.R"))
areas <- read.csv("outcome/Geographic/area_summary_2025.csv",
                  colClasses = c(area = "character"))

# Check the direction before plotting. A positive gap means a higher stop share.
stopifnot(isTRUE(all.equal(areas$gap_pp, areas$stop_pct - areas$call_pct)))
areas <- prepare_gap_plot(areas)

p <- ggplot(areas, aes(x = gap_pp, y = area, fill = higher_share)) +
  geom_col(width = 0.7) +
  geom_vline(xintercept = 0, color = "grey30", linewidth = 0.5) +
  scale_fill_manual(values = c("Calls for service" = "#0072B2",
                               "Police stops" = "#D55E00",
                               "Equal shares" = "grey60")) +
  labs(
    title = "Where do stop shares and call shares differ most?",
    subtitle = "Berkeley, 2025",
    x = "Stop share minus call share (percentage points)",
    y = "Area (ZIP code or ZCTA)",
    fill = "Higher share"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom", panel.grid.major.y = element_blank())

output <- "outcome/Geographic/area_gaps_2025.png"
ggsave(output, plot = p, width = 8, height = 5.5, dpi = 300, bg = "white")

# Print the largest gap in each direction. Round only for display.
extremes <- areas[c(which.max(areas$gap_pp), which.min(areas$gap_pp)),
                  c("area", "call_pct", "stop_pct", "gap_pp")]
print(transform(extremes, call_pct = round(call_pct, 2),
                stop_pct = round(stop_pct, 2), gap_pp = round(gap_pp, 2)),
      row.names = FALSE)
message("Saved: ", output)

# Website-only output (computed from the objects above).
show_table(extremes)

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Geographic/area_gaps_2025.png")
```

## 5. Sensitivity Check

```{code-cell} r
:tags: [hide-input]


# Check the sensitivity of the 2025 geographic analysis to ZIP exclusions.
# The baseline data remain unchanged.
#
# Run from the project root:
#   Rscript code/Geographic/check_sensitivity_2025.R

suppressPackageStartupMessages(source("code/Geographic/sensitivity_helpers.R"))
calls <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)

stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)

# Select only 2025 records.
call_areas <- calls$ZIP_Code[calls$Year == 2025]
stop_areas <- stops$area[stops$year == 2025]

stopifnot(
  length(call_areas) > 0,
  length(stop_areas) > 0,
  !anyNA(call_areas),
  !anyNA(stop_areas)
)

# Exclusions are hypothetical sensitivity checks, not boundary filters.
scenarios <- list(
  Baseline = character(0),
  Exclude_946xx = c("94608", "94609", "94618"),
  Exclude_946xx_94706 = c("94608", "94609", "94618", "94706")
)

metrics_list <- list()
gaps_list <- list()

for (name in names(scenarios)) {
  selected <- call_areas[!call_areas %in% scenarios[[name]]]

  call_result <- concentration(selected)
  stop_result <- concentration(stop_areas)
  gaps <- area_gaps(selected, stop_areas)

  metrics_list[[name]] <- data.frame(
    scenario = name,
    total_calls = length(selected),
    total_stops = length(stop_areas),
    calls_top3_pct = unname(call_result["top3_pct"]),
    stops_top3_pct = unname(stop_result["top3_pct"]),
    calls_hhi = unname(call_result["hhi"]),
    stops_hhi = unname(stop_result["hhi"])
  )

  gaps$scenario <- name
  gaps$rank <- seq_len(nrow(gaps))
  gaps_list[[name]] <- gaps

  cat("\n---", name, "---\n")
  print(metrics_list[[name]], row.names = FALSE, digits = 5)
  cat("\nTop 5 geographic gaps:\n")
  print(head(gaps[, c("area", "calls", "stops", "gap_pp")], 5),
        row.names = FALSE, digits = 6)
}

# Save reproducible sensitivity results.
output_dir <- "outcome/Geographic"
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

write.csv(
  do.call(rbind, metrics_list),
  file.path(output_dir, "sensitivity_concentration_2025.csv"),
  row.names = FALSE
)

write.csv(
  do.call(rbind, gaps_list),
  file.path(output_dir, "sensitivity_gaps_2025.csv"),
  row.names = FALSE
)

cat("\nSensitivity results saved to", output_dir, "\n")

# Website-only output (computed from the objects above).
# Website-only output (computed from the objects above).
show_table(
  do.call(rbind, metrics_list),
  caption = "Sensitivity metrics"
)

for (scenario in names(gaps_list)) {
  show_table(
    gaps_list[[scenario]],
    n = 5,
    caption = paste("Top five geographic gaps:", scenario)
  )
}
```

## Conclusion

Police stops were more geographically concentrated than calls in 2025. Geographic share differences were especially noticeable in 94704 and 94703; the main findings remained similar in sensitivity checks.

For detailed findings, interpretation, and limitations, see the [Research Analysis](geographic.md).


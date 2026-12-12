---
title: "Part D Output — Year-to-Year Stability"
kernelspec:
  name: ir
  display_name: R
  language: R
---

## 1. Introduction

We examine which areas remain prominent in 2021–2025 and whether call and stop shares change in opposite directions between 2024 and 2025.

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

# STAT 159 Final Project
# Clean Berkeley Calls for Service data (2021-2025)
# This script preserves the original raw dataset.

# 1. Load raw Calls data
calls <- read.csv(
  "data/raw/callsforservice_csv.csv",
  colClasses = c(ZIP_Code = "character")
)

cat("Original records:", nrow(calls), "\n")

# Website-only output (computed from the objects above).
show_table(data.frame(Rows=nrow(calls),Columns=ncol(calls)))
show_preview(calls, c("Call_Type", "Source", "Priority", "City"), "calls: selected fields (first five rows)")
```

### 2.2 Data Cleaning and Validation

```{code-cell} r
:tags: [hide-input]

# 2. Standardize city and ZIP code
calls$City <- toupper(trimws(calls$City))
calls$ZIP_Code <- trimws(calls$ZIP_Code)

cat("City and ZIP_Code standardized.\n")

# 3. Convert UTC timestamps to Berkeley local time
datetime_utc <- as.POSIXct(
  sub("\\+00$", "", calls$CreateDatetime),
  format = "%Y/%m/%d %H:%M:%S",
  tz = "UTC"
)

calls$Year <- as.integer(
  format(datetime_utc, "%Y", tz = "America/Los_Angeles")
)

cat("\nRecords by local year:\n")
print(table(calls$Year, useNA = "ifany"))

# 4. Identify valid five-digit ZIP codes
valid_zip <- !is.na(calls$ZIP_Code) &
  grepl("^[0-9]{5}$", calls$ZIP_Code)

# Website-only output (computed from the objects above).
show_counts(table(calls$Year, useNA="ifany"), "Local year")
show_table(data.frame(Valid_ZIP=sum(valid_zip,na.rm=TRUE), Invalid_ZIP=sum(!valid_zip,na.rm=TRUE)))
```

```{code-cell} r
:tags: [hide-input]

# 5. Apply basic Berkeley, year, and ZIP filters
calls_basic <- calls[
  !is.na(calls$City) &
    calls$City == "BERKELEY" &
    calls$Year %in% 2021:2025 &
    valid_zip,
]

cat("\nRecords after basic filtering:", nrow(calls_basic), "\n")
cat("\nRecords by year after basic filtering:\n")
print(table(calls_basic$Year))

# 6. Identify records with a NonBerkeley_Address
address <- trimws(calls_basic$NonBerkeley_Address)

calls_basic$Has_NonBerkeley_Address <- !is.na(address) &
  nzchar(address)

cat("\nRecords flagged by NonBerkeley_Address:\n")
print(table(
  calls_basic$Year,
  calls_basic$Has_NonBerkeley_Address
))

cat("\nTotal flagged records:",
    sum(calls_basic$Has_NonBerkeley_Address), "\n")

# 7. Examine city names in flagged addresses
flagged_addresses <- toupper(trimws(
  calls_basic$NonBerkeley_Address[
    calls_basic$Has_NonBerkeley_Address
  ]
))

address_city <- trimws(sub(".*,", "", flagged_addresses))

cat("\nFlagged records by address city:\n")
print(sort(table(address_city), decreasing = TRUE))

# Website-only output (computed from the objects above).
show_counts(table(calls_basic$Year), "Basic eligible calls")
show_counts(table(calls_basic$Has_NonBerkeley_Address), "Address flag")
```

```{code-cell} r
:tags: [hide-input]

# 8. Classify flagged geographic addresses
calls_basic$Address_Status <- "No_address_flag"

calls_basic$Address_Status[
  calls_basic$Has_NonBerkeley_Address
] <- "Other_city_label"

# Identify possible Berkeley addresses requiring review
city_label <- toupper(trimws(
  sub(".*,", "", calls_basic$NonBerkeley_Address)
))

possible_berkeley <- calls_basic$Has_NonBerkeley_Address &
  city_label %in% c("BERKELEY", "BERKLEY")

calls_basic$Address_Status[
  possible_berkeley
] <- "Berkeley_label_uncertain_ZIP"

cat("\nGeographic address classification:\n")
print(table(calls_basic$Address_Status))

# 8b. Exclude Santa Rita Jail records located in Dublin
santa_rita <- calls_basic$ZIP_Code == "94568" &
  toupper(trimws(calls_basic$Block_Address)) == "SANTA RITA JAIL"
calls_basic$Address_Status[santa_rita] <- "Outside_Berkeley_location"

# 9. Keep records with no geographic address flag
calls_clean <- calls_basic[
  calls_basic$Address_Status == "No_address_flag",
]

# Verify final dataset
stopifnot(nrow(calls_clean) == 304740)

cat("\nFinal cleaned records:", nrow(calls_clean), "\n")
cat("\nFinal records by year:\n")
print(table(calls_clean$Year))

# 10. Export cleaned Calls dataset
output_file <- "data/Year-to-Year-Stability/calls_clean_2021_2025.csv"

write.csv(
  calls_clean,
  output_file,
  row.names = FALSE
)

cat("\nCleaned CSV saved to:", output_file, "\n")

# Report the number of Santa Rita Jail records excluded
cat("\nSanta Rita Jail records excluded:", sum(santa_rita), "\n")

# Website-only output (computed from the objects above).
show_counts(table(calls_basic$Address_Status), "Classification")
show_counts(table(calls_clean$Year), "Final calls")
show_preview(calls_clean, c("Year", "ZIP_Code", "Call_Type", "Source"), "calls_clean: selected fields (first five rows)")
```

### 2.3 Shared Geographic Stops

The original spatial-cleaning script assigns unique stops to Census ZCTAs and checks exclusions. Its detailed code is shown in [Part B](notebook-geographic.md).

```{code-cell} r
:tags: [hide-input]

invisible(capture.output(suppressPackageStartupMessages(
  source("code/Geographic/clean_stops_2024_2025.R")
)))
show_table(audit, caption = "Spatial cleaning audit")
show_preview(clean, c("year", "area", "area_source"),
             "Cleaned stops: selected fields")
```

## 3. D1 — Annual Geographic Stability

### 3.1 Calculate Annual Shares and Rankings

$$Share_{i,t}=100n_{i,t}/N_t$$

```{code-cell} r
:tags: [hide-input]

# STAT 159 Final Project
# Part D: Year-to-Year Stability
# D1: Geographic stability of calls for service

# Load reusable analysis functions
suppressPackageStartupMessages(source("code/Year-to-Year-Stability/analysis_functions.R"))
# 1. Load cleaned Calls data
# Generated by code/Year-to-Year-Stability/clean_calls.R
calls_clean <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)

# 2. Verify cleaned data
stopifnot(
  all(calls_clean$Year %in% 2021:2025),
  all(grepl("^[0-9]{5}$", calls_clean$ZIP_Code))
)

cat("Prepared records:", nrow(calls_clean), "\n")
cat("\nRecords by year:\n")
print(table(calls_clean$Year))

cat("\nZIP codes included:\n")
print(sort(unique(calls_clean$ZIP_Code)))

# 7. Count calls by year and ZIP Code
annual_counts <- count_records_by_area(
  data = calls_clean,
  years = 2021:2025,
  areas = sort(unique(calls_clean$ZIP_Code))
)

# 8. Calculate each ZIP area's share within each year
annual_counts <- calculate_annual_shares(annual_counts)

# 9. Display the results
print(head(annual_counts, 15))

# Check that shares sum to 100% for each year
cat("\nTotal share by year:\n")
print(
  aggregate(Share ~ Year, data = annual_counts, FUN = sum)
)

# 10. Rank ZIP codes by their annual call shares
annual_ranked <- rank_annual_areas(annual_counts)

# 11. Select the top 3 ZIP codes for each year
top3 <- annual_ranked[
  annual_ranked$Rank <= 3,
  c("Year", "ZIP_Code", "Calls", "Share", "Rank")
]

# Sort by year and rank
top3 <- top3[order(top3$Year, top3$Rank), ]

rownames(top3) <- NULL

cat("\nTop 3 ZIP codes for each year:\n")
print(top3)

# Website-only output (computed from the objects above).
show_table(
  annual_counts,
  n = 5,
  caption = "Preview of annual call counts"
)

show_table(
  top3,
  n = nrow(top3),
  caption = "Top three ZIP codes by year"
)
```

```{code-cell} r
:tags: [hide-input]

# 12. Count how many years each ZIP code appears in the top 3
top3_frequency <- aggregate(
  Rank ~ ZIP_Code,
  data = top3,
  FUN = length
)

names(top3_frequency)[2] <- "Years_in_Top3"

# 13. Calculate average annual share for each ZIP code
average_share <- aggregate(
  Share ~ ZIP_Code,
  data = annual_counts,
  FUN = mean
)

names(average_share)[2] <- "Average_Share"

# 14. Combine the two summaries
stability_summary <- merge(
  top3_frequency,
  average_share,
  by = "ZIP_Code"
)

# Sort by consistency and average share
stability_summary <- stability_summary[
  order(
    -stability_summary$Years_in_Top3,
    -stability_summary$Average_Share
  ),
]

stability_summary$Average_Share <- round(
  stability_summary$Average_Share, 2
)

cat("\nGeographic Stability Summary:\n")
print(stability_summary)

# Website-only output (computed from the objects above).
show_table(stability_summary)
```

### 3.2 Visualizations

```{code-cell} r
:tags: [hide-input]

# 15. Visualize annual shares for the top 3 ZIP codes
suppressPackageStartupMessages(library(ggplot2))
# Create output directory
dir.create(
  "outcome/Year-to-Year-Stability",
  recursive = TRUE,
  showWarnings = FALSE
)

# Create line chart
p1 <- ggplot(
  top3,
  aes(
    x = as.integer(as.character(Year)),
    y = Share,
    color = ZIP_Code,
    group = ZIP_Code
  )
) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  scale_x_continuous(breaks = 2021:2025) +
  scale_y_continuous(
    limits = c(0, 30),
    breaks = seq(0, 30, 5),
    labels = function(x) paste0(x, "%")
  ) +
  labs(
    title = "Annual Share of Calls for Service",
    subtitle = "Top 3 ZIP Codes in Berkeley, 2021-2025",
    x = "Year",
    y = "Share of Citywide Calls",
    color = "ZIP Code",
    caption = "Based on cleaned calls; excludes geographically uncertain or out-of-city records."
  ) +
  theme_minimal(base_size = 13)

# Save figure
ggsave(
  "outcome/Year-to-Year-Stability/d1_top3_share.png",
  plot = p1,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nD1 line chart saved successfully.\n")

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Year-to-Year-Stability/d1_top3_share.png")
```

```{code-cell} r
:tags: [hide-input]

# 16. Create heatmap of annual call shares by ZIP code

p2 <- ggplot(
  annual_counts,
  aes(
    x = Year,
    y = ZIP_Code,
    fill = Share
  )
) +
  geom_tile(
    color = "white",
    linewidth = 0.5
  ) +
  scale_fill_gradient(
    low = "white",
    high = "steelblue4"
  ) +
  labs(
    title = "Geographic Distribution of Calls for Service",
    subtitle = "Annual Share by ZIP Code, 2021-2025",
    x = "Year",
    y = "ZIP Code",
    fill = "Share (%)",
    caption = "Based on cleaned calls; excludes geographically uncertain or out-of-city records."
  ) +
  theme_minimal(base_size = 13)

# Save heatmap
ggsave(
  "outcome/Year-to-Year-Stability/d1_zip_heatmap.png",
  plot = p2,
  width = 9,
  height = 6,
  dpi = 300
)

cat("\nD1 heatmap saved successfully.\n")

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Year-to-Year-Stability/d1_zip_heatmap.png")
```

### 3.3 Sensitivity Checks

```{code-cell} r
:tags: [hide-input]

# 17. Sensitivity check: exclude Officer Initiated records

# Keep calls not classified as Officer Initiated
calls_non_officer <- calls_clean[
  is.na(calls_clean$Source) |
    trimws(calls_clean$Source) != "Officer Initiated",
]

# Count calls by year and ZIP code
non_officer_counts <- as.data.frame(
  table(
    Year = calls_non_officer$Year,
    ZIP_Code = calls_non_officer$ZIP_Code
  )
)

names(non_officer_counts)[3] <- "Calls"

# Rank ZIP codes by number of calls within each year
non_officer_counts <- non_officer_counts[
  order(
    non_officer_counts$Year,
    -non_officer_counts$Calls,
    non_officer_counts$ZIP_Code
  ),
]

# Get the top 3 ZIP codes for each year
top3_non_officer <- do.call(
  rbind,
  lapply(
    split(non_officer_counts, non_officer_counts$Year),
    head,
    n = 3
  )
)

cat("\nTop 3 ZIP Codes excluding Officer Initiated:\n")

print(
  top3_non_officer[, c("Year", "ZIP_Code", "Calls")],
  row.names = FALSE
)

# Website-only output (computed from the objects above).
show_table(
  top3_non_officer,
  n = nrow(top3_non_officer),
  caption = "Top three ZIP codes by year excluding Officer Initiated"
)
```

```{code-cell} r
:tags: [hide-input]

# D1 Geographic Sensitivity Check
# Compare original results with results excluding selected ZIP codes.
# This is a hypothetical exclusion, not a correction of the raw data.

suppressPackageStartupMessages(source("code/Year-to-Year-Stability/analysis_functions.R"))
calls <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)

excluded_zips <- c("94608", "94609", "94618")

get_top3 <- function(data) {
  counts <- count_records_by_area(
    data,
    years = 2021:2025,
    areas = sort(unique(data$ZIP_Code))
  )

  counts <- calculate_annual_shares(counts)
  ranked <- rank_annual_areas(counts)

  top3 <- ranked[ranked$Rank <= 3,
                 c("Year", "Rank", "ZIP_Code")]

  top3[order(top3$Year, top3$Rank), ]
}

baseline <- get_top3(calls)

sensitivity_calls <- calls[
  !calls$ZIP_Code %in% excluded_zips,
]

sensitivity <- get_top3(sensitivity_calls)

comparison <- merge(
  baseline,
  sensitivity,
  by = c("Year", "Rank"),
  suffixes = c("_Baseline", "_Sensitivity")
)

comparison <- comparison[
  order(comparison$Year, comparison$Rank),
]

comparison$Same_ZIP <- with(
  comparison,
  ZIP_Code_Baseline == ZIP_Code_Sensitivity
)

cat("Records excluded:",
    nrow(calls) - nrow(sensitivity_calls), "\n\n")

print(comparison, row.names = FALSE)

stopifnot(nrow(comparison) == 15, all(comparison$Same_ZIP))

cat("\nSensitivity check passed: Top 3 rankings unchanged.\n")

# Website-only output (computed from the objects above).
show_table(
  comparison,
  n = nrow(comparison),
  caption = "D1 sensitivity comparison of annual ZIP rankings"
)
```

## 4. D2 — Changes in Geographic Shares

### 4.1 Calculate Year-to-Year Changes

```{code-cell} r
:tags: [hide-input]

# STAT 159 Final Project
# Part D: Year-to-Year Stability
# D2: Geographic changes in calls for service and police stops

# Load reusable analysis functions
suppressPackageStartupMessages(source("code/Year-to-Year-Stability/analysis_functions.R"))
# 1. Load cleaned Police Stops (2024-2025)
# Generated by code/Geographic/clean_stops_2024_2025.R
stops_clean <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(
    LEA_Record_ID = "character",
    area = "character"
  )
)

stops_2024 <- stops_clean[stops_clean$year == 2024, ]
stops_2025 <- stops_clean[stops_clean$year == 2025, ]

# 2. Load cleaned Calls (2021-2025)
calls_clean <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)

# 3. Define the union of Calls ZIP and Stops ZCTA areas
study_areas <- sort(unique(c(
  stops_clean$area,
  calls_clean$ZIP_Code[calls_clean$Year %in% c(2024, 2025)]
)))

study_areas <- study_areas[
  !is.na(study_areas) & nzchar(study_areas)
]

cat("Number of study areas:", length(study_areas), "\n")
print(study_areas)

# 4. Select 2024-2025 Calls from cleaned data
calls_d2 <- calls_clean[
  calls_clean$Year %in% c(2024, 2025) &
    calls_clean$ZIP_Code %in% study_areas,
]

# 14. Check prepared records
cat("\nD2 Calls for Service by year:\n")
print(table(calls_d2$Year))

# Website-only output (computed from the objects above).
show_counts(table(calls_d2$Year), "Calls by year")
show_counts(table(stops_clean$year), "Stops by year")
```

```{code-cell} r
:tags: [hide-input]

# 15. Count Calls for Service by year and area
call_2024 <- table(factor(
  calls_d2$ZIP_Code[calls_d2$Year == 2024],
  levels = study_areas
))

call_2025 <- table(factor(
  calls_d2$ZIP_Code[calls_d2$Year == 2025],
  levels = study_areas
))

# 16. Count Police Stops by year and area
stop_2024 <- table(factor(
  stops_2024$area,
  levels = study_areas
))

stop_2025 <- table(factor(
  stops_2025$area,
  levels = study_areas
))

# 17. Combine both datasets into one table
d2_yearly <- data.frame(
  ZIP_Code = rep(study_areas, 2),
  Year = rep(c(2024, 2025), each = length(study_areas)),
  Calls = c(as.integer(call_2024), as.integer(call_2025)),
  Stops = c(as.integer(stop_2024), as.integer(stop_2025))
)

# 18. Calculate annual geographic shares
d2_yearly$Call_Share <- ave(
  d2_yearly$Calls,
  d2_yearly$Year,
  FUN = function(x) 100 * x / sum(x)
)

d2_yearly$Stop_Share <- ave(
  d2_yearly$Stops,
  d2_yearly$Year,
  FUN = function(x) 100 * x / sum(x)
)

# 19. Verify annual totals
cat("\nD2 Annual Totals:\n")

print(aggregate(
  cbind(Calls, Stops, Call_Share, Stop_Share) ~ Year,
  data = d2_yearly,
  FUN = sum
))

# 20. Preview selected areas
cat("\nSelected Geographic Areas:\n")

print(
  d2_yearly[
    d2_yearly$ZIP_Code %in%
      c("94704", "94703", "94710", "94608"),
  ],
  row.names = FALSE
)

# Website-only output (computed from the objects above).
show_table(
  d2_yearly,
  n = nrow(d2_yearly),
  caption = "Geographic counts and shares in 2024 and 2025"
)
```

Calculate the percentage-point change for each measure; opposite directions satisfy $\Delta Calls_i\,\Delta Stops_i<0$.

```{code-cell} r
:tags: [hide-input]

# 21. Separate 2024 and 2025 geographic shares
shares_2024 <- d2_yearly[
  d2_yearly$Year == 2024,
  c("ZIP_Code", "Call_Share", "Stop_Share")
]

shares_2025 <- d2_yearly[
  d2_yearly$Year == 2025,
  c("ZIP_Code", "Call_Share", "Stop_Share")
]

# 22-24. Calculate geographic share changes
# and identify opposite-direction changes
share_changes <- calculate_share_changes(
  shares_2024,
  shares_2025
)

# 25. Display changes for all areas
cat("\nGeographic Share Changes (2024-2025):\n")

print(
  data.frame(
    ZIP_Code = share_changes$ZIP_Code,
    Call_Change_pp = round(share_changes$Call_Change_pp, 3),
    Stop_Change_pp = round(share_changes$Stop_Change_pp, 3),
    Opposite_Direction = share_changes$Opposite_Direction
  ),
  row.names = FALSE
)

# 26. Display only opposite-direction changes
cat("\nAreas With Opposite-Direction Changes:\n")

print(
  share_changes[
    share_changes$Opposite_Direction,
    c("ZIP_Code", "Call_Change_pp", "Stop_Change_pp")
  ],
  row.names = FALSE
)

# Website-only output (computed from the objects above).
show_table(
  share_changes,
  n = nrow(share_changes),
  caption = "Geographic share changes from 2024 to 2025"
)

show_table(
  share_changes[share_changes$Opposite_Direction, ],
  caption = "Areas with opposite-direction changes"
)
```

### 4.2 Visualization

```{code-cell} r
:tags: [hide-input]

# 27. Visualize changes in Calls and Stops shares

suppressPackageStartupMessages(library(ggplot2))
# Create output directory
dir.create(
  "outcome/Year-to-Year-Stability",
  recursive = TRUE,
  showWarnings = FALSE
)

# Create scatter plot
p_d2 <- ggplot(
  share_changes,
  aes(
    x = Call_Change_pp,
    y = Stop_Change_pp,
    color = Opposite_Direction
  )
) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed",
    color = "gray60"
  ) +
  geom_vline(
    xintercept = 0,
    linetype = "dashed",
    color = "gray60"
  ) +
  geom_point(size = 3) +
  # Automatically position labels for other ZIP codes
  ggrepel::geom_text_repel(
    data = subset(share_changes, ZIP_Code != "94704"),
    aes(label = ZIP_Code),
    size = 3.5,
    box.padding = 0.5,
    point.padding = 0.3,
    max.overlaps = Inf,
    min.segment.length = 0,
    seed = 159,
    show.legend = FALSE
) +
  # Manually position 94704 to the left of its point
  ggrepel::geom_text_repel(
    data = subset(share_changes, ZIP_Code == "94704"),
    aes(label = ZIP_Code),
    nudge_x = -0.03,
    direction = "x",
    hjust = 1,
    size = 3.5,
    box.padding = 0.3,
    point.padding = 0.2,
    segment.color = "steelblue",
    segment.size = 0.6,
    min.segment.length = 0,
    seed = 159,
    show.legend = FALSE
) +
  scale_color_manual(
    values = c(
      "TRUE" = "firebrick",
      "FALSE" = "steelblue"
    ),
    labels = c(
      "FALSE" = "Same direction or no change",
      "TRUE" = "Opposite directions"
    )
  ) +
  labs(
    title = "Changes in Calls and Police Stop Shares",
    subtitle = "Berkeley ZIP/ZCTA Areas, 2024-2025",
    x = "Change in Call Share (percentage points)",
    y = "Change in Stop Share (percentage points)",
    color = "Change Pattern",
    caption = "Changes are 2025 minus 2024. Shares use 13 study areas."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom"
  )

# Save the figure
ggsave(
  "outcome/Year-to-Year-Stability/d2_share_changes.png",
  plot = p_d2,
  width = 10,
  height = 6,
  dpi = 300
)

cat("\nD2 scatter plot saved successfully.\n")

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Year-to-Year-Stability/d2_share_changes.png")
```

### 4.3 Sensitivity Check

```{code-cell} r
:tags: [hide-input]

# D2 Geographic ZIP Code Sensitivity Check
# Hypothetical exclusion, not a correction of the raw dataset.

suppressPackageStartupMessages(source("code/Year-to-Year-Stability/analysis_functions.R"))
calls <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)

stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)

excluded_zips <- c("94608", "94609", "94618")

study_areas <- sort(unique(c(
  calls$ZIP_Code[calls$Year %in% c(2024, 2025)],
  stops$area[stops$year %in% c(2024, 2025)]
)))

study_areas <- study_areas[
  !is.na(study_areas) & nzchar(study_areas)
]

get_changes <- function(call_data) {
  yearly <- do.call(rbind, lapply(c(2024, 2025), function(y) {
    call_counts <- as.integer(table(factor(
      call_data$ZIP_Code[call_data$Year == y],
      levels = study_areas
    )))

    stop_counts <- as.integer(table(factor(
      stops$area[stops$year == y],
      levels = study_areas
    )))

    data.frame(
      ZIP_Code = study_areas,
      Year = y,
      Call_Share = 100 * call_counts / sum(call_counts),
      Stop_Share = 100 * stop_counts / sum(stop_counts)
    )
  }))

  calculate_share_changes(
    yearly[yearly$Year == 2024,
           c("ZIP_Code", "Call_Share", "Stop_Share")],
    yearly[yearly$Year == 2025,
           c("ZIP_Code", "Call_Share", "Stop_Share")]
  )
}

baseline <- get_changes(calls)

filtered_calls <- calls[
  !calls$ZIP_Code %in% excluded_zips,
]

sensitivity <- get_changes(filtered_calls)

comparison <- merge(
  baseline[, c("ZIP_Code", "Call_Change_pp",
               "Opposite_Direction")],
  sensitivity[, c("ZIP_Code", "Call_Change_pp",
                  "Opposite_Direction")],
  by = "ZIP_Code",
  suffixes = c("_Baseline", "_Sensitivity")
)

comparison$Same_Pattern <-
  comparison$Opposite_Direction_Baseline ==
  comparison$Opposite_Direction_Sensitivity

cat("D2 records excluded:",
    sum(calls$Year %in% c(2024, 2025) &
        calls$ZIP_Code %in% excluded_zips), "\n\n")

print(comparison, row.names = FALSE)

stopifnot(all(comparison$Same_Pattern))

cat("\nD2 sensitivity check passed: Opposite-direction patterns unchanged.\n")

# Website-only output (computed from the objects above).
show_table(
  comparison,
  n = nrow(comparison),
  caption = "D2 sensitivity comparison of geographic share changes"
)
```

## Conclusion

The same three ZIP codes ranked highest for calls in all five years. Three of the 13 study areas showed opposite-direction changes in call and stop shares between 2024 and 2025.

For detailed findings, interpretation, and limitations, see the [Research Analysis](stability.md).


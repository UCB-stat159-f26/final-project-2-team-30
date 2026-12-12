---
title: "Part A Output — Temporal Patterns"
kernelspec:
  name: ir
  display_name: R
  language: R
---

## 1. Introduction

Compare weekday and weekend hourly patterns and hourly concentration of calls and police stops in Berkeley during 2024–2025.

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

# 1. Load raw datasets
calls <- read.csv("data/raw/callsforservice_csv.csv", check.names = FALSE)

stops <- read.csv("data/raw/Berkeley_PD_Stop_Data_2024-Current.csv", check.names = FALSE)

# Website-only output (computed from the objects above).
show_dims(calls, stops, labels = c("Calls", "Stops"))
show_preview(calls, c("Call_Type", "Source", "Priority", "City"), "calls: selected fields (first five rows)")
show_preview(stops, c("City", "TypeOfStopDesc", "LocationType"), "stops: selected fields (first five rows)")
```

### 2.2 Data Inspection and Cleaning

```{code-cell} r
:tags: [hide-input]

# 3. Convert timestamps to Berkeley local dates
# Calls are recorded in UTC, so convert them to local time
# before identifying the date, hour, and day of the week.
call_time <- as.POSIXct(calls$CreateDatetime, format = "%Y/%m/%d %H:%M:%S", tz = "UTC")

call_date <- as.Date(call_time, tz = "America/Los_Angeles")

# Stop dates are recorded separately from stop times.
stop_date <- as.Date(stops$StopDate, format = "%m/%d/%Y")


# 4. Check missing or invalid dates
cat("\n--- Missing or invalid dates ---\n")

cat("Calls:", sum(is.na(call_date)), "\n")
cat("Stops:", sum(is.na(stop_date)), "\n")


# 5. Filter records to Berkeley during 2024-2025
# Use the same city definition as the geographic analysis
# to maintain consistency across the group project.
calls_keep <- !is.na(call_date) & calls$City == "BERKELEY" & format(call_date, "%Y") %in% c("2024", "2025")

stops_keep <- !is.na(stop_date) & stops$City == "BERKELEY" & format(stop_date, "%Y") %in% c("2024", "2025")

calls_keep[is.na(calls_keep)] <- FALSE
stops_keep[is.na(stops_keep)] <- FALSE

calls_filtered <- calls[calls_keep, ]
stops_filtered <- stops[stops_keep, ]

# Website-only output (computed from the objects above).
show_dims(calls_filtered, stops_filtered, labels = c("Calls", "Stops"))
show_table(data.frame(Dataset=c("Calls","Stops"), Invalid_dates=c(sum(is.na(call_date)),sum(is.na(stop_date)))))
```

```{code-cell} r
:tags: [hide-input]

# 6. Check the number of records by year
cat("\n--- Berkeley calls by year ---\n")
print(table(format(call_date[calls_keep], "%Y")))

cat("\n--- Berkeley stop rows by year ---\n")
print(table(format(stop_date[stops_keep], "%Y")))


# 7. Check missing and duplicate identifiers
# Multiple rows may represent different people involved
# in the same police stop.

cat("\n--- Identifier checks ---\n")

cat("Call records:", nrow(calls_filtered), "\n")

cat("Unique call IDs:", length(unique(calls_filtered$Incident_Number)), "\n")

cat("Missing call IDs:", sum(is.na(calls_filtered$Incident_Number) | trimws(calls_filtered$Incident_Number) == ""), "\n")

cat("Stop rows:", nrow(stops_filtered), "\n")

cat("Unique stop IDs:", length(unique(stops_filtered$LEA_Record_ID)), "\n")

cat("Missing stop IDs:", sum(is.na(stops_filtered$LEA_Record_ID) | trimws(stops_filtered$LEA_Record_ID) == ""), "\n")

cat("Additional stop rows:", sum(duplicated(stops_filtered$LEA_Record_ID)), "\n")

# Website-only output (computed from the objects above).
show_counts(table(format(call_date[calls_keep], "%Y")), "Eligible calls")
show_counts(table(format(stop_date[stops_keep], "%Y")), "Eligible stop rows")
```

```{code-cell} r
:tags: [hide-input]

# 8. Check stop time formats
# A valid stop time should follow the 24-hour HH:MM format.
valid_stop_time <- !is.na(stops_filtered$StopTime) & grepl("^([01][0-9]|2[0-3]):[0-5][0-9]$", stops_filtered$StopTime)

cat("\n--- Stop time validation ---\n")

cat("Invalid or missing stop times:", sum(!valid_stop_time), "\n")


# 9. Check calendar date coverage
# Daily averages require knowing which calendar days
# are represented in the study period.
expected_dates <- seq(as.Date("2024-01-01"), as.Date("2025-12-31"), by = "day")

cat("\n--- Calendar coverage ---\n")

cat("Expected days:", length(expected_dates), "\n")

cat("Days represented in calls:", length(unique(call_date[calls_keep])), "\n")

cat("Days represented in stops:", length(unique(stop_date[stops_keep])), "\n")

cat("Days without call records:", sum(!expected_dates %in% call_date[calls_keep]), "\n")

cat("Days without stop records:", sum(!expected_dates %in% stop_date[stops_keep]), "\n")


# 10. Inspect call sources
# Calls for service may include both public requests
# and officer-initiated activity.
cat("\n--- Call sources ---\n")
print(table(calls_filtered$Source, useNA = "ifany"))

cat("\nData inspection completed.\n")

# Website-only output (computed from the objects above).
show_counts(table(calls_filtered$Source, useNA="ifany"), "Call sources")
show_table(data.frame(Expected_days=length(expected_dates), Invalid_stop_times=sum(!valid_stop_time), Call_days=length(unique(call_date[calls_keep])), Stop_days=length(unique(stop_date[stops_keep]))))
```

```{code-cell} r
:tags: [hide-input]

# 1. Load reusable cleaning functions.
suppressPackageStartupMessages(source("code/Temporal-Patterns/temporal_functions.R"))
# 2. Load the shared raw datasets.
calls <- read.csv("data/raw/callsforservice_csv.csv", check.names = FALSE)

stops <- read.csv("data/raw/Berkeley_PD_Stop_Data_2024-Current.csv", check.names = FALSE)


# 3. Clean both datasets.
calls_clean <- clean_calls(calls)
stops_clean <- clean_stops(stops)

# Website-only output (computed from the objects above).
show_dims(calls_clean, stops_clean, labels = c("Calls", "Stops"))
show_preview(calls_clean, c("year", "hour", "day_type", "source"), "calls_clean: selected fields (first five rows)")
show_preview(stops_clean, c("year", "hour", "day_type"), "stops_clean: selected fields (first five rows)")
```

```{code-cell} r
:tags: [hide-input]

# 4. Validate the cleaned datasets.
# These counts were established in check_data.R.
stopifnot(nrow(calls_clean) == 121253)
stopifnot(nrow(stops_clean) == 8752)

# Verify that all hours are between 0 and 23.
stopifnot(all(calls_clean$hour %in% 0:23))
stopifnot(all(stops_clean$hour %in% 0:23))

# Verify that all records belong to the study period.
stopifnot(all(calls_clean$year %in% c(2024, 2025)))
stopifnot(all(stops_clean$year %in% c(2024, 2025)))

# Verify that day classifications are valid.
stopifnot(all(calls_clean$day_type %in% c("Weekday", "Weekend")))

stopifnot(all(stops_clean$day_type %in% c("Weekday", "Weekend")))


# 5. Create the output directory if necessary.
dir.create("data/Temporal-Patterns", recursive = TRUE, showWarnings = FALSE)


# 6. Save cleaned datasets.
write.csv(calls_clean, "data/Temporal-Patterns/calls_clean.csv", row.names = FALSE)

write.csv(stops_clean, "data/Temporal-Patterns/stops_clean.csv", row.names = FALSE)

# Website-only output (computed from the objects above).
show_dims(calls_clean, stops_clean, labels = c("Calls", "Stops"))
```

### 2.3 Cleaned Dataset Preview

```{code-cell} r
:tags: [hide-input]

show_counts(table(calls_clean$year, calls_clean$day_type), "Calls by year and day type")
show_counts(table(stops_clean$year, stops_clean$day_type), "Stops by year and day type")
```

## 3. A1 — Weekday and Weekend Patterns

### 3.1 Calculate Hourly Averages

Divide the number of events in each hour by the number of calendar days of the corresponding day type.

$$\bar{Y}_h=n_h/N_{days}$$

```{code-cell} r
:tags: [hide-input]

# 1. Load reusable functions
suppressPackageStartupMessages(source("code/Temporal-Patterns/temporal_functions.R"))
# 2. Load cleaned datasets
calls <- read.csv("data/Temporal-Patterns/calls_clean.csv")

stops <- read.csv("data/Temporal-Patterns/stops_clean.csv")


# 3. Calculate average hourly counts
calls_hourly <- calculate_hourly_average(calls)

stops_hourly <- calculate_hourly_average(stops)


# 4. Identify the event type
calls_hourly$event_type <- "Calls for Service"

stops_hourly$event_type <- "Police Stops"


# 5. Combine hourly summaries
hourly_summary <- rbind(calls_hourly, stops_hourly)


# 6. Validate hourly summaries
# Each dataset should contain 2 years, 2 day types and 24 hours.
stopifnot(nrow(calls_hourly) == 96)
stopifnot(nrow(stops_hourly) == 96)
stopifnot(nrow(hourly_summary) == 192)

# Verify that all events are included in the summaries.
stopifnot(sum(calls_hourly$n_events) == nrow(calls))
stopifnot(sum(stops_hourly$n_events) == nrow(stops))

# Verify that average counts are valid.
stopifnot(all(is.finite(hourly_summary$average_count)))
stopifnot(all(hourly_summary$average_count >= 0))

# Website-only output (computed from the objects above).
show_table(hourly_summary, n=5, caption = "Hourly average preview")
```

```{code-cell} r
:tags: [hide-input]

# 7. Inspect calendar day counts
cat("\n--- Calendar day counts ---\n")

print(unique(hourly_summary[c("year", "day_type", "n_days")]))


# 8. Inspect hourly summaries
cat("\n--- Calls for service hourly summary ---\n")
print(head(calls_hourly))

cat("\n--- Police stops hourly summary ---\n")
print(head(stops_hourly))

# Website-only output (computed from the objects above).
show_table(unique(hourly_summary[c("year", "day_type", "n_days")]))
show_table(calls_hourly, n=5)
show_table(stops_hourly, n=5)
```

```{code-cell} r
:tags: [hide-input]

# 9. Calculate average total events per day
# Sum the 24 hourly averages for each year and day type.
daily_summary <- aggregate(average_count ~ year + day_type + event_type, data = hourly_summary, FUN = sum)

names(daily_summary)[4] <- "average_daily_count"

cat("\n--- Average daily event counts ---\n")
print(daily_summary)


# 10. Create output directory
dir.create("outcome/Temporal-Patterns", recursive = TRUE, showWarnings = FALSE)


# 11. Save summary tables
write.csv(hourly_summary, "outcome/Temporal-Patterns/a1_hourly_summary.csv", row.names = FALSE)

write.csv(daily_summary, "outcome/Temporal-Patterns/a1_daily_summary.csv", row.names = FALSE)

cat("\nA1 temporal analysis completed successfully.\n")

# Website-only output (computed from the objects above).
show_table(
  daily_summary,
  n = nrow(daily_summary),
  caption = "Average daily event counts by year and day type"
)

```

```{code-cell} r
:tags: [hide-input]

# Read the hourly and daily summary results generated
# by the A1 analysis script.

hourly <- read.csv("outcome/Temporal-Patterns/a1_hourly_summary.csv")

daily <- read.csv("outcome/Temporal-Patterns/a1_daily_summary.csv")

```

```{code-cell} r
:tags: [hide-input]

# Separate weekday and weekend hourly averages.

weekday <- hourly[hourly$day_type == "Weekday", c("year", "event_type", "hour", "average_count")]

weekend <- hourly[hourly$day_type == "Weekend", c("year", "event_type", "hour", "average_count")]

# Rename the average count columns.

names(weekday)[4] <- "Weekday"
names(weekend)[4] <- "Weekend"

# Match weekday and weekend observations.

differences <- merge(weekday, weekend, by = c("year", "event_type", "hour"))

# Calculate signed and absolute differences.

differences$difference <- differences$Weekday - differences$Weekend

differences$absolute_difference <- abs(differences$difference)

# Separate observations by year and event type.

groups <- split(differences, list(differences$year, differences$event_type), drop = TRUE)

# Function: select_top_hours
# Purpose: Identify the three largest absolute hourly
# differences within a group.
# Input: A data frame containing hourly differences.
# Output: Three rows with the largest absolute differences.
# Ties are ordered by hour.

select_top_hours <- function(group) {

    group <- group[order(-group$absolute_difference, group$hour), ]

    return(head(group, 3))
}

# Apply the function to each year and event type.

top_differences <- do.call(rbind, lapply(groups, select_top_hours))

rownames(top_differences) <- NULL

# Convert numeric hours to a readable time format.

top_differences$hour <- sprintf("%02d:00", top_differences$hour)

# Display the three largest differences for each group.


# Website-only output (computed from the objects above).
show_table(
  top_differences,
  n = nrow(top_differences),
  caption = "Three largest hourly differences by year and event type"
)
```

### 3.2 Visualizations

```{code-cell} r
:tags: [hide-input]

# 1. Load hourly summary data
hourly_summary <- read.csv("outcome/Temporal-Patterns/a1_hourly_summary.csv")


# 2. Create the figure directory
dir.create("outcome/Temporal-Patterns", recursive = TRUE, showWarnings = FALSE)


# 3. Define a reusable plotting function
# Purpose: Compare weekday and weekend hourly patterns across years.
# Input:
# data: A data frame containing hourly summary results.
# event: A character string identifying the event type.
# output_file: A character string containing the output file path.
# Output: A PNG figure containing hourly patterns for 2024 and 2025.

plot_hourly_patterns <- function(data, event, output_file) {

  # Select the requested event type.
  selected <- data[data$event_type == event, ]

  stopifnot(nrow(selected) == 96)

  # Use the same y-axis range for both years.
  y_max <- max(selected$average_count) * 1.1

  # Set colors for weekdays and weekends.
  weekday_color <- "#0072B2"
  weekend_color <- "#D55E00"

  # Create a high-resolution PNG figure.
  png(output_file, width = 2400, height = 1200, res = 200)

  # Close the graphics device when the function finishes.
  on.exit(dev.off(), add = TRUE)

  # Arrange the two years side by side.
  par(mfrow = c(1, 2), mar = c(5, 5, 3, 1), oma = c(2, 0, 4, 0))

  # Create one panel for each year.
  for (yr in c(2024, 2025)) {

    year_data <- selected[selected$year == yr, ]

    weekday <- year_data[year_data$day_type == "Weekday", ]
    weekend <- year_data[year_data$day_type == "Weekend", ]

    # Sort records by hour before drawing the lines.
    weekday <- weekday[order(weekday$hour), ]
    weekend <- weekend[order(weekend$hour), ]

    # Verify that both groups contain all 24 hours.
    stopifnot(all(weekday$hour == 0:23))
    stopifnot(all(weekend$hour == 0:23))

    # Create an empty plot with consistent axis limits.
    plot(weekday$hour, weekday$average_count, type = "n",
         xlim = c(0, 23), ylim = c(0, y_max),
         xlab = "Hour of day", ylab = "Average events per day at this hour",
         main = yr, xaxt = "n")

    # Label the horizontal axis using local clock time.
    axis(1, at = c(0, 4, 8, 12, 16, 20, 23),
         labels = c("00:00", "04:00", "08:00", "12:00", "16:00", "20:00", "23:00"))

    # Add horizontal reference lines.
    abline(h = axTicks(2), col = "gray90", lty = 1)

    # Draw weekday and weekend hourly patterns.
    lines(weekday$hour, weekday$average_count, col = weekday_color, lwd = 2.5)

    lines(weekend$hour, weekend$average_count, col = weekend_color, lwd = 2.5, lty = 2)

    # Add a legend to identify both groups.
    legend("topright", legend = c("Weekday", "Weekend"),
           col = c(weekday_color, weekend_color),
           lty = c(1, 2), lwd = 2.5, bty = "n")
  }

  # Add an overall title and study area.
  mtext(paste("Hourly Patterns of", event), side = 3, outer = TRUE, line = 2, font = 2, cex = 1.4)

  mtext("Berkeley, California | 2024-2025", side = 3, outer = TRUE, line = 0.5)

  # Explain how the hourly averages were calculated.
  mtext("Hourly counts divided by the number of corresponding calendar days.", side = 1, outer = TRUE, line = 0.5, cex = 0.8)
}
```

```{code-cell} r
:tags: [hide-input]

# 4. Plot calls for service
plot_hourly_patterns(hourly_summary, "Calls for Service", "outcome/Temporal-Patterns/a1_calls_hourly.png")

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Temporal-Patterns/a1_calls_hourly.png")
```

```{code-cell} r
:tags: [hide-input]

# 5. Plot police stops
plot_hourly_patterns(hourly_summary, "Police Stops", "outcome/Temporal-Patterns/a1_stops_hourly.png")

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Temporal-Patterns/a1_stops_hourly.png")
```

```{code-cell} r
:tags: [hide-input]

# 6. Confirm that both figures were generated
stopifnot(file.exists("outcome/Temporal-Patterns/a1_calls_hourly.png"))

stopifnot(file.exists("outcome/Temporal-Patterns/a1_stops_hourly.png"))

cat("\nA1 figures generated successfully.\n")
```

## 4. A2 — Hourly Concentration

### 4.1 Calculate Hourly Proportions and HHI

$$p_h=n_h/N,\qquad HHI=\sum_{h=0}^{23}p_h^2$$

```{code-cell} r
:tags: [hide-input]

# 1. Load reusable functions
suppressPackageStartupMessages(source("code/Temporal-Patterns/temporal_functions.R"))
# 2. Load cleaned datasets
calls <- read.csv("data/Temporal-Patterns/calls_clean.csv")

stops <- read.csv("data/Temporal-Patterns/stops_clean.csv")


# 3. Calculate hourly proportions
# Calculate proportions separately for each year
# and each type of police activity.
calls_hourly <- calculate_hourly_proportions(calls, "Calls for Service")

stops_hourly <- calculate_hourly_proportions(stops, "Police Stops")

hourly_proportions <- rbind(calls_hourly, stops_hourly)


# 4. Validate hourly proportions
# The proportions should sum to one for each year
# and event type.
proportion_totals <- aggregate(proportion ~ year + event_type, data = hourly_proportions, FUN = sum)

cat("\n--- Hourly proportion totals ---\n")

print(proportion_totals)

stopifnot(all(abs(proportion_totals$proportion - 1) < 1e-8))

stopifnot(nrow(hourly_proportions) == 96)

# Website-only output (computed from the objects above).
show_table(proportion_totals)
show_table(hourly_proportions, n=5)
```

```{code-cell} r
:tags: [hide-input]

# 5. Calculate hourly concentration statistics
# A larger HHI indicates that events are more
# concentrated during certain hours of the day.
concentration_summary <- summarize_hourly_concentration(hourly_proportions)


# 6. Validate concentration results
# The minimum possible HHI is 1/24 when events
# are distributed equally across all 24 hours.
stopifnot(all(concentration_summary$hhi >= 1/24 - 1e-8))

stopifnot(all(concentration_summary$hhi <= 1))

stopifnot(nrow(concentration_summary) == 4)


# 7. Display hourly proportions
cat("\n--- Calls for service hourly proportions ---\n")

print(head(calls_hourly))

cat("\n--- Police stops hourly proportions ---\n")

print(head(stops_hourly))


# 8. Display concentration results
cat("\n--- Hourly concentration summary ---\n")

print(concentration_summary)

cat("\n--- Minimum possible HHI ---\n")

print(1/24)


# 9. Save analysis results
dir.create("outcome/Temporal-Patterns", recursive = TRUE, showWarnings = FALSE)

write.csv(hourly_proportions, "outcome/Temporal-Patterns/a2_hourly_proportions.csv", row.names = FALSE)

write.csv(concentration_summary, "outcome/Temporal-Patterns/a2_concentration_summary.csv", row.names = FALSE)

cat("\nA2 temporal analysis completed successfully.\n")

# Website-only output (computed from the objects above).
show_table(concentration_summary)
```

### 4.2 Visualizations

```{code-cell} r
:tags: [hide-input]

# 1. Load analysis results
hourly <- read.csv("outcome/Temporal-Patterns/a2_hourly_proportions.csv")

concentration <- read.csv("outcome/Temporal-Patterns/a2_concentration_summary.csv")


# 2. Create the figure directory
dir.create("outcome/Temporal-Patterns", recursive = TRUE, showWarnings = FALSE)


# 3. Define plot settings
calls_color <- "#0072B2"

stops_color <- "#D55E00"

years <- c(2024, 2025)

uniform_percentage <- 100 / 24

minimum_hhi <- 1 / 24


# Function 1: plot_hourly_proportions
# Purpose: Compare hourly percentages of calls and stops for one year.
# Input:
# data: A data frame containing hourly proportions.
# selected_year: The year to visualize.
# Output: A line plot comparing hourly percentages.
plot_hourly_proportions <- function(data, selected_year) {

    # Select records for the specified year.
    calls <- subset(data, year == selected_year & event_type == "Calls for Service")

    stops <- subset(data, year == selected_year & event_type == "Police Stops")

    # Sort observations by hour.
    calls <- calls[order(calls$hour), ]
    stops <- stops[order(stops$hour), ]

    # Use the same vertical axis for both years.
    y_max <- ceiling(max(data$percentage))

    # Create the plotting area.
    plot(calls$hour, calls$percentage, type = "n", xlim = c(0, 23), ylim = c(0, y_max), xaxt = "n", xlab = "Hour of day", ylab = "Percentage of annual events (%)", main = selected_year)

    # Add horizontal grid lines.
    abline(h = seq(0, y_max, by = 1), col = "gray90", lwd = 1)

    # Add the reference line for an equal hourly distribution.
    abline(h = uniform_percentage, col = "gray50", lty = 3, lwd = 1.5)

    # Draw the hourly distributions.
    lines(calls$hour, calls$percentage, col = calls_color, lwd = 2.5)

    lines(stops$hour, stops$percentage, col = stops_color, lwd = 2.5, lty = 2)

    # Format the horizontal axis.
    axis(1, at = seq(0, 20, by = 4), labels = sprintf("%02d:00", seq(0, 20, by = 4)))

    # Add a legend.
    legend("topleft", legend = c("Calls for Service", "Police Stops", "Equal distribution"), col = c(calls_color, stops_color, "gray50"), lty = c(1, 2, 3), lwd = c(2.5, 2.5, 1.5), bty = "n", cex = 0.85)
}


# 4. Generate hourly proportion visualization
png("outcome/Temporal-Patterns/a2_hourly_proportions.png", width = 1800, height = 900, res = 150)

par(mfrow = c(1, 2), mar = c(5, 5, 3, 2), oma = c(3, 0, 5, 0))

plot_hourly_proportions(hourly, 2024)

plot_hourly_proportions(hourly, 2025)

mtext("Hourly Distribution of Calls for Service and Police Stops", side = 3, outer = TRUE, line = 3, font = 2, cex = 1.5)

mtext("Berkeley, California | 2024-2025", side = 3, outer = TRUE, line = 1.5, cex = 1.1)

mtext("The dotted reference line represents an equal distribution across 24 hours (4.17% per hour).", side = 1, outer = TRUE, line = 1, cex = 0.85)

dev.off()

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Temporal-Patterns/a2_hourly_proportions.png")
```

```{code-cell} r
:tags: [hide-input]

# 5. Prepare HHI values for comparison
calls_hhi <- subset(concentration, event_type == "Calls for Service")

stops_hhi <- subset(concentration, event_type == "Police Stops")

calls_hhi <- calls_hhi[order(calls_hhi$year), ]

stops_hhi <- stops_hhi[order(stops_hhi$year), ]

hhi_matrix <- rbind(calls_hhi$hhi, stops_hhi$hhi)

colnames(hhi_matrix) <- years

rownames(hhi_matrix) <- c("Calls for Service", "Police Stops")


# 6. Generate HHI comparison visualization
png("outcome/Temporal-Patterns/a2_hhi_comparison.png", width = 1500, height = 1000, res = 150)

par(mar = c(5, 5, 4, 2), oma = c(3, 0, 3, 0))

# Create a grouped bar chart using a zero baseline.
bar_positions <- barplot(hhi_matrix, beside = TRUE, col = c(calls_color, stops_color), border = NA, ylim = c(0, 0.065), xlab = "Year", ylab = "Herfindahl-Hirschman Index (HHI)")

# Add the minimum possible HHI reference line.
abline(h = minimum_hhi, col = "gray35", lty = 2, lwd = 2)

# Label each bar with its actual HHI value.
text(bar_positions, hhi_matrix, labels = sprintf("%.5f", hhi_matrix), pos = 3, cex = 0.9)

# Add a legend.
legend("top", legend = c("Calls for Service", "Police Stops"), fill = c(calls_color, stops_color), border = NA, bty = "n", horiz = TRUE, cex = 0.9)

# Add titles and explanatory notes.
mtext("Hourly Concentration of Police Activity", side = 3, outer = TRUE, line = 1, font = 2, cex = 1.5)

mtext("Berkeley, California | 2024-2025", side = 3, line = 1, cex = 1.1)

mtext("Dashed line: minimum possible HHI (1/24 = 0.04167). Higher values indicate greater concentration.", side = 1, outer = TRUE, line = 1, cex = 0.85)

dev.off()


cat("\nA2 figures generated successfully.\n")

# Website display of newly generated figure (added).
IRdisplay::display_png(file = "outcome/Temporal-Patterns/a2_hhi_comparison.png")
```

## Conclusion

Both calls for service and police stops had higher average daily counts on weekdays than on weekends in 2024 and 2025. Calls for service peaked at 4 PM, while police stops peaked at 1 PM in both years. Police stops had slightly higher hourly concentration than calls for service in both years, although all four HHI values were relatively close to the uniform benchmark of 1/24.

For detailed findings, interpretation, and limitations, see the [Research Analysis](temporal.md).


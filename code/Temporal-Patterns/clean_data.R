# STAT 159 Project 3
# Section A: Temporal Patterns
# Purpose: Clean and save datasets for temporal analysis.


# 1. Load reusable cleaning functions.
source("code/Temporal-Patterns/temporal_functions.R")


# 2. Load the shared raw datasets.
calls <- read.csv("data/raw/callsforservice_csv.csv", check.names = FALSE)

stops <- read.csv("data/raw/Berkeley_PD_Stop_Data_2024-Current.csv", check.names = FALSE)


# 3. Clean both datasets.
calls_clean <- clean_calls(calls)
stops_clean <- clean_stops(stops)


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


# 7. Display cleaning results.
cat("\n--- Cleaned dataset dimensions ---\n")

cat("Calls:", dim(calls_clean), "\n")
cat("Stops:", dim(stops_clean), "\n")

cat("\n--- First six cleaned call records ---\n")
print(head(calls_clean))

cat("\n--- First six cleaned stop records ---\n")
print(head(stops_clean))

cat("\n--- Calls by year ---\n")
print(table(calls_clean$year))

cat("\n--- Unique stops by year ---\n")
print(table(stops_clean$year))

cat("\n--- Calls by year and day type ---\n")
print(table(calls_clean$year, calls_clean$day_type))

cat("\n--- Stops by year and day type ---\n")
print(table(stops_clean$year, stops_clean$day_type))

cat("\nData cleaning completed successfully.\n")

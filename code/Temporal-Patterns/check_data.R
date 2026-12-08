# STAT 159 Project 3
# Temporal Patterns
# Purpose: Inspect and validate the raw datasets before analysis.
# Study period: 2024-2025
# Study area: Berkeley, California


# 1. Load raw datasets
calls <- read.csv("data/raw/callsforservice_csv.csv", check.names = FALSE)

stops <- read.csv("data/raw/Berkeley_PD_Stop_Data_2024-Current.csv", check.names = FALSE)


# 2. Inspect dataset dimensions and column names
cat("\n--- Dataset dimensions ---\n")

cat("Calls:", dim(calls), "\n")
cat("Stops:", dim(stops), "\n")

cat("\n--- Calls column names ---\n")
print(names(calls))

cat("\n--- Stops column names ---\n")
print(names(stops))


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
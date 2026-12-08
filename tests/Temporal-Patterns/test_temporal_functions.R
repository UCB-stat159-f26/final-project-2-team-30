# STAT 159 Project 3
# Section A: Temporal Patterns
# Purpose: Test reusable temporal cleaning and analysis functions.
# Study period: 2024-2025
# Study area: Berkeley, California

source("code/Temporal-Patterns/temporal_functions.R")


# Test 1: classify_day
# Verify that weekdays and weekends are classified correctly.
test_dates <- as.Date(c("2024-01-01", "2024-01-05", "2024-01-06", "2024-01-07"))

expected_days <- c("Weekday", "Weekday", "Weekend", "Weekend")

stopifnot(identical(classify_day(test_dates), expected_days))

cat("Test 1 passed: classify_day\n")


# Test 2: clean_calls
# Verify time zone conversion, year filtering and city filtering.
test_calls <- data.frame(Incident_Number = c("C1", "C2", "C3", "C4"), CreateDatetime = c("2024/01/02 02:00:00", "2024/01/06 20:00:00", "2024/01/02 12:00:00", "2023/06/01 12:00:00"), City = c("BERKELEY", "BERKELEY", "OAKLAND", "BERKELEY"), Source = rep("Test", 4), stringsAsFactors = FALSE)

cleaned_calls <- clean_calls(test_calls)

stopifnot(nrow(cleaned_calls) == 2)
stopifnot(identical(cleaned_calls$incident_id, c("C1", "C2")))
stopifnot(identical(cleaned_calls$hour, c(18L, 12L)))
stopifnot(cleaned_calls$date[1] == as.Date("2024-01-01"))
stopifnot(identical(cleaned_calls$day_type, c("Weekday", "Weekend")))

cat("Test 2 passed: clean_calls\n")


# Test 3: clean_stops
# Verify duplicate removal, date filtering and hour extraction.
test_stops <- data.frame(LEA_Record_ID = c("S1", "S1", "S2", "S3", "S4"), StopDate = c("01/01/2024", "01/01/2024", "01/06/2024", "01/06/2024", "01/01/2023"), StopTime = c("08:30", "08:30", "15:45", "10:00", "12:00"), City = c("BERKELEY", "BERKELEY", "BERKELEY", "OAKLAND", "BERKELEY"), stringsAsFactors = FALSE)

cleaned_stops <- clean_stops(test_stops)

stopifnot(nrow(cleaned_stops) == 2)
stopifnot(identical(cleaned_stops$stop_id, c("S1", "S2")))
stopifnot(identical(cleaned_stops$hour, c(8L, 15L)))
stopifnot(identical(cleaned_stops$day_type, c("Weekday", "Weekend")))
stopifnot(anyDuplicated(cleaned_stops$stop_id) == 0)

cat("Test 3 passed: clean_stops\n")


# Test 4: calculate_hourly_average
# Verify calendar day counts, hourly averages and zero-event hours.
test_hourly <- data.frame(year = c(2024, 2024, 2024, 2025), hour = c(8, 8, 12, 8), day_type = c("Weekday", "Weekday", "Weekend", "Weekday"))

hourly_result <- calculate_hourly_average(test_hourly)

# Two years, two day types and 24 hours.
stopifnot(nrow(hourly_result) == 96)

weekday_result <- subset(hourly_result, year == 2024 & day_type == "Weekday" & hour == 8)

stopifnot(weekday_result$n_events == 2)
stopifnot(weekday_result$n_days == 262)
stopifnot(abs(weekday_result$average_count - 2/262) < 1e-8)

weekend_result <- subset(hourly_result, year == 2024 & day_type == "Weekend" & hour == 12)

stopifnot(weekend_result$n_days == 104)
stopifnot(abs(weekend_result$average_count - 1/104) < 1e-8)

zero_result <- subset(hourly_result, year == 2024 & day_type == "Weekday" & hour == 0)

stopifnot(zero_result$n_events == 0)
stopifnot(zero_result$average_count == 0)
stopifnot(sum(hourly_result$n_events) == nrow(test_hourly))

cat("Test 4 passed: calculate_hourly_average\n")


# Test 5: calculate_hourly_proportions
# Verify hourly proportions, percentages and yearly totals.
test_events <- data.frame(year = c(2024, 2024, 2024, 2024, 2025, 2025), hour = c(8, 8, 12, 16, 10, 10))

proportion_result <- calculate_hourly_proportions(test_events, "Test Events")

stopifnot(nrow(proportion_result) == 48)
stopifnot(all(proportion_result$event_type == "Test Events"))

year_totals <- aggregate(proportion ~ year, data = proportion_result, FUN = sum)

stopifnot(all(abs(year_totals$proportion - 1) < 1e-8))

hour_eight <- subset(proportion_result, year == 2024 & hour == 8)

stopifnot(hour_eight$n_events == 2)
stopifnot(hour_eight$total_events == 4)
stopifnot(abs(hour_eight$proportion - 0.5) < 1e-8)
stopifnot(abs(hour_eight$percentage - 50) < 1e-8)

cat("Test 5 passed: calculate_hourly_proportions\n")


# Test 6: calculate_hhi
# Verify HHI under equal, complete and partial concentration.
# Equal distribution across all 24 hours.
equal_proportions <- rep(1/24, 24)

stopifnot(abs(calculate_hhi(equal_proportions) - 1/24) < 1e-8)

# All events occur during one hour.
complete_concentration <- c(1, rep(0, 23))

stopifnot(abs(calculate_hhi(complete_concentration) - 1) < 1e-8)

# Events are equally distributed across two hours.
partial_concentration <- c(0.5, 0.5, rep(0, 22))

stopifnot(abs(calculate_hhi(partial_concentration) - 0.5) < 1e-8)

# Invalid proportions should produce an error.
invalid_hhi <- try(calculate_hhi(rep(0.1, 24)), silent = TRUE)

stopifnot(inherits(invalid_hhi, "try-error"))

cat("Test 6 passed: calculate_hhi\n")


# Test 7: summarize_hourly_concentration
# Verify HHI, peak hours and top four hour percentages.
concentration_result <- summarize_hourly_concentration(proportion_result)

stopifnot(nrow(concentration_result) == 2)

result_2024 <- subset(concentration_result, year == 2024)
result_2025 <- subset(concentration_result, year == 2025)

# In 2024, the hourly proportions are 0.5, 0.25 and 0.25.
# Expected HHI = 0.5^2 + 0.25^2 + 0.25^2 = 0.375.

stopifnot(abs(result_2024$hhi - 0.375) < 1e-8)
stopifnot(result_2024$peak_hour == "8")
stopifnot(abs(result_2024$peak_percentage - 50) < 1e-8)
stopifnot(abs(result_2024$top_four_percentage - 100) < 1e-8)

# In 2025, all events occur at hour 10.

stopifnot(abs(result_2025$hhi - 1) < 1e-8)
stopifnot(result_2025$peak_hour == "10")
stopifnot(abs(result_2025$peak_percentage - 100) < 1e-8)

cat("Test 7 passed: summarize_hourly_concentration\n")


cat("\nAll seven temporal function tests passed successfully.\n")
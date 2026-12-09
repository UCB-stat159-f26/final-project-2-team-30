# STAT 159 Project 3
# Temporal Patterns
# Purpose: Compare hourly patterns between weekdays and weekends.
# Research question: A1
# Study period: 2024-2025
# Study area: Berkeley, California


# 1. Load reusable functions
source("code/Temporal-Patterns/temporal_functions.R")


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


# 7. Inspect calendar day counts
cat("\n--- Calendar day counts ---\n")

print(unique(hourly_summary[c("year", "day_type", "n_days")]))


# 8. Inspect hourly summaries
cat("\n--- Calls for service hourly summary ---\n")
print(head(calls_hourly))

cat("\n--- Police stops hourly summary ---\n")
print(head(stops_hourly))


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

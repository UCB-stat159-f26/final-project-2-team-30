# STAT 159 Project 3
# Temporal Patterns
# Purpose: Compare hourly concentration of calls for service
# and police stops.
# Research question: A2
# Study period: 2024-2025
# Study area: Berkeley, California


# 1. Load reusable functions
source("code/Temporal-Patterns/temporal_functions.R")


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
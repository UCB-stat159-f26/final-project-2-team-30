# Verify the 2025 area summary against the two cleaned input files.
# Run from the project root after running code/Geographic/summarize_areas.R.
# All checks use local files and base R.

# Read area codes as text so five-digit labels keep any leading zeros.
calls <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)
stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)
summary_2025 <- read.csv(
  "outcome/Geographic/area_summary_2025.csv",
  colClasses = c(area = "character")
)

# Check the column names first so a renamed input produces a clear failure.
stopifnot(
  "Calls must contain Year and ZIP_Code" =
    all(c("Year", "ZIP_Code") %in% names(calls)),
  "Stops must contain year and area" =
    all(c("year", "area") %in% names(stops)),
  "The summary must contain counts, shares, and percentage-point gaps" =
    all(c("area", "calls", "stops", "call_pct", "stop_pct", "gap_pp") %in%
          names(summary_2025))
)

# Select 2025 independently from each input. The cleaned files span
# different year ranges, so using every input row would give wrong totals.
call_areas <- calls$ZIP_Code[which(calls$Year == 2025)]
stop_areas <- stops$area[which(stops$year == 2025)]

stopifnot(
  "Both cleaned inputs must contain 2025 records" =
    length(call_areas) > 0 && length(stop_areas) > 0,
  "Every included call must have a five-digit ZIP" =
    all(!is.na(call_areas) & grepl("^[0-9]{5}$", call_areas)),
  "Every included stop must have a five-digit ZCTA" =
    all(!is.na(stop_areas) & grepl("^[0-9]{5}$", stop_areas))
)

# Each area observed in either input should appear exactly once.
# This catches an accidental inner join that drops call-only areas.
expected_areas <- union(call_areas, stop_areas)

stopifnot(
  "Each area must appear once in the summary" =
    anyDuplicated(summary_2025$area) == 0L,
  "The summary must include all areas observed in either input" =
    setequal(summary_2025$area, expected_areas)
)

# Count records directly for each output row. An area absent from one
# input naturally gets a zero for that series.
expected_calls <- vapply(
  summary_2025$area, function(code) sum(call_areas == code), integer(1)
)
expected_stops <- vapply(
  summary_2025$area, function(code) sum(stop_areas == code), integer(1)
)

stopifnot(
  "Every area's call count must match its 2025 input records" =
    all(summary_2025$calls == expected_calls),
  "Every area's stop count must match its 2025 input records" =
    all(summary_2025$stops == expected_stops)
)

# Give calls and stops their own citywide denominators. Compare at full
# precision because the report rounds only after calculating the gaps.
expected_call_pct <- 100 * unname(expected_calls) / length(call_areas)
expected_stop_pct <- 100 * unname(expected_stops) / length(stop_areas)

stopifnot(
  "Call shares must use the total number of included 2025 calls" =
    isTRUE(all.equal(summary_2025$call_pct, expected_call_pct)),
  "Stop shares must use the total number of included 2025 stops" =
    isTRUE(all.equal(summary_2025$stop_pct, expected_stop_pct)),
  "Each gap must equal stop share minus call share in percentage points" =
    isTRUE(all.equal(summary_2025$gap_pp,
                     expected_stop_pct - expected_call_pct))
)

cat("All 2025 area summary checks passed.\n")
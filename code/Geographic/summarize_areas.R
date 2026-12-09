# Summarize the geographic distribution of calls and police stops in 2025.
# Each output row represents an area observed in either cleaned dataset.
#
# Run from the project root:
#   Rscript code/Geographic/summarize_areas_2025.R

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
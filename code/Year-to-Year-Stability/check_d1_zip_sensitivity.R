# D1 Geographic Sensitivity Check
# Compare original results with results excluding selected ZIP codes.
# This is a hypothetical exclusion, not a correction of the raw data.

source("code/Year-to-Year-Stability/analysis_functions.R")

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

# D2 Geographic ZIP Code Sensitivity Check
# Hypothetical exclusion, not a correction of the raw dataset.

source("code/Year-to-Year-Stability/analysis_functions.R")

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


# Check the sensitivity of the 2025 geographic analysis to ZIP exclusions.
# The baseline data remain unchanged.
#
# Run from the project root:
#   Rscript code/Geographic/check_sensitivity_2025.R

calls <- read.csv(
  "data/Year-to-Year-Stability/calls_clean_2021_2025.csv",
  colClasses = c(ZIP_Code = "character")
)

stops <- read.csv(
  "data/Geographic/stops_clean_2024_2025.csv",
  colClasses = c(area = "character")
)

# Select only 2025 records.
call_areas <- calls$ZIP_Code[calls$Year == 2025]
stop_areas <- stops$area[stops$year == 2025]

stopifnot(
  length(call_areas) > 0,
  length(stop_areas) > 0,
  !anyNA(call_areas),
  !anyNA(stop_areas)
)

#' Calculate geographic concentration measures.
#'
#' @param areas ZIP or ZCTA codes for individual records.
#' @return Top-three share (%) and Herfindahl index (HHI).
concentration <- function(areas) {
  shares <- sort(as.numeric(table(areas)) / length(areas),
                 decreasing = TRUE)
  c(top3_pct = 100 * sum(head(shares, 3)),
    hhi = sum(shares^2))
}

#' Calculate geographic gaps for one sensitivity scenario.
#'
#' @param selected ZIP codes for calls retained in the scenario.
#' @param stops ZCTA codes for 2025 stops.
#' @return Area counts, shares, and percentage-point gaps.
area_gaps <- function(selected, stops) {
  areas <- sort(union(selected, stops))
  result <- data.frame(
    area = areas,
    calls = as.integer(table(factor(selected, levels = areas))),
    stops = as.integer(table(factor(stops, levels = areas)))
  )
  result$call_pct <- 100 * result$calls / length(selected)
  result$stop_pct <- 100 * result$stops / length(stops)
  result$gap_pp <- result$stop_pct - result$call_pct
  result[order(-abs(result$gap_pp)), ]
}

# Exclusions are hypothetical sensitivity checks, not boundary filters.
scenarios <- list(
  Baseline = character(0),
  Exclude_946xx = c("94608", "94609", "94618"),
  Exclude_946xx_94706 = c("94608", "94609", "94618", "94706")
)

metrics_list <- list()
gaps_list <- list()

for (name in names(scenarios)) {
  selected <- call_areas[!call_areas %in% scenarios[[name]]]

  call_result <- concentration(selected)
  stop_result <- concentration(stop_areas)
  gaps <- area_gaps(selected, stop_areas)

  metrics_list[[name]] <- data.frame(
    scenario = name,
    total_calls = length(selected),
    total_stops = length(stop_areas),
    calls_top3_pct = unname(call_result["top3_pct"]),
    stops_top3_pct = unname(stop_result["top3_pct"]),
    calls_hhi = unname(call_result["hhi"]),
    stops_hhi = unname(stop_result["hhi"])
  )

  gaps$scenario <- name
  gaps$rank <- seq_len(nrow(gaps))
  gaps_list[[name]] <- gaps

  cat("\n---", name, "---\n")
  print(metrics_list[[name]], row.names = FALSE, digits = 5)
  cat("\nTop 5 geographic gaps:\n")
  print(head(gaps[, c("area", "calls", "stops", "gap_pp")], 5),
        row.names = FALSE, digits = 6)
}

# Save reproducible sensitivity results.
output_dir <- "outcome/Geographic"
dir.create(output_dir, recursive = TRUE, showWarnings = FALSE)

write.csv(
  do.call(rbind, metrics_list),
  file.path(output_dir, "sensitivity_concentration_2025.csv"),
  row.names = FALSE
)

write.csv(
  do.call(rbind, gaps_list),
  file.path(output_dir, "sensitivity_gaps_2025.csv"),
  row.names = FALSE
)

cat("\nSensitivity results saved to", output_dir, "\n")

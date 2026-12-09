
# Reusable functions for the 2025 geographic sensitivity analysis.

#' Calculate geographic concentration measures.
#'
#' @param areas Character vector of ZIP or ZCTA codes for individual records.
#' @return Named numeric vector containing the top-three share
#'   (percentage) and the Herfindahl index (HHI).
concentration <- function(areas) {
	if (!is.character(areas) || length(areas) == 0L ||
		anyNA(areas) || any(trimws(areas) == "")) {
    stop("areas must contain valid, non-empty area codes.",
         call. = FALSE)
}
  shares <- sort(as.numeric(table(areas)) / length(areas),
                 decreasing = TRUE)
  c(top3_pct = 100 * sum(head(shares, 3)),
    hhi = sum(shares^2))
}

#' Calculate geographic gaps for one sensitivity scenario.
#'
#' @param selected Character vector of ZIP codes for retained calls.
#' @param stops Character vector of ZCTA codes for retained stops.
#' @return Data frame with area counts, percentage shares,
#'   and stop-share minus call-share gaps in percentage points.
area_gaps <- function(selected, stops) {

	if (!is.character(selected) || length(selected) == 0L ||
      anyNA(selected) || any(trimws(selected) == "")) {
    stop("selected must contain valid, non-empty call area codes.",
         call. = FALSE)
}
	if (!is.character(stops) || length(stops) == 0L ||
      anyNA(stops) || any(trimws(stops) == "")) {
    stop("stops must contain valid, non-empty stop area codes.",
         call. = FALSE)
}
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

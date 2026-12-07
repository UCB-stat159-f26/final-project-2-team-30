# Helper functions for the Berkeley geographic analysis.

#' Calculate cumulative shares for calls and police stops.
#'
#' @param areas A data frame with one row per area and two numeric columns,
#'   call_pct and stop_pct. Each column contains percentages that sum to 100.
#' @return A data frame with rank (number of areas included), share
#'   (cumulative percentage), and series (calls or stops).
concentration_by_rank <- function(areas) {
  # Rank each series separately because its highest-volume areas can differ.
  call_shares <- sort(areas$call_pct, decreasing = TRUE)
  stop_shares <- sort(areas$stop_pct, decreasing = TRUE)
  ranks <- 0:nrow(areas)

  # Both curves start at zero because rank zero includes no areas.
  data.frame(
    rank = rep(ranks, times = 2),
    share = c(0, cumsum(call_shares), 0, cumsum(stop_shares)),
    series = rep(c("Calls for service", "Police stops"), each = length(ranks))
  )
}

#' Order areas and identify the larger share for the gap plot.
#'
#' @param areas A data frame with one row per area, a character column
#'   named area, and a numeric column named gap_pp. Each gap equals the
#'   area's stop share minus its call share, measured in percentage points.
#' @return The input data frame with area ordered by gap_pp and a new
#'   higher_share column identifying calls, stops, or an exact tie.
prepare_gap_plot <- function(areas) {
  # The largest positive gap appears at the top of the horizontal bar chart.
  areas$area <- reorder(factor(areas$area), areas$gap_pp)

  areas$higher_share <- rep("Equal shares", nrow(areas))
  areas$higher_share[areas$gap_pp > 0] <- "Police stops"
  areas$higher_share[areas$gap_pp < 0] <- "Calls for service"

  areas
}
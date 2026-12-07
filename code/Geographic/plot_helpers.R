#' Calculate cumulative shares after ranking areas by volume.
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

  # Rank zero includes no areas, so both curves start at zero percent.
  data.frame(
    rank = rep(ranks, times = 2),
    share = c(0, cumsum(call_shares), 0, cumsum(stop_shares)),
    series = rep(c("Calls for service", "Police stops"), each = length(ranks))
  )
}

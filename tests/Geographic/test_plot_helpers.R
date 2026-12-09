# Test the two functions used to create the 2025 geographic figures.
# Run from the project root with Rscript tests/Geographic/test_plot_helpers.R.

source("code/Geographic/plot_helpers.R")

# Calls and stops have different leading areas. The third area has equal
# shares, and the fourth has stops but no calls.
areas <- data.frame(
  area     = c("00001", "00002", "00003", "00004"),
  call_pct = c(50, 30, 20, 0),
  stop_pct = c(0, 65, 20, 15)
)
areas$gap_pp <- areas$stop_pct - areas$call_pct

# Question 1: Each series should rank its own areas from largest to smallest.
# Rank zero starts at 0%, and including every area brings each curve to 100%.
curves <- concentration_by_rank(areas)
calls <- curves[curves$series == "Calls for service", ]
stops <- curves[curves$series == "Police stops", ]

stopifnot(
  "Call ranks should run from 0 to 4" =
    identical(calls$rank, 0:4),
  "Stop ranks should run from 0 to 4" =
    identical(stops$rank, 0:4),
  "Calls should accumulate in descending call-share order" =
    isTRUE(all.equal(calls$share, c(0, 50, 80, 100, 100))),
  "Stops should accumulate in descending stop-share order" =
    isTRUE(all.equal(stops$share, c(0, 65, 85, 100, 100)))
)

# Question 2: A positive gap means a higher stop share. A negative gap
# means a higher call share. An exact tie should keep its own label.
gaps <- prepare_gap_plot(areas)

# Match by area so this check still works if the function reorders rows.
labels <- as.character(gaps$higher_share[match(areas$area, gaps$area)])
expected_labels <- c(
  "Calls for service", "Police stops", "Equal shares", "Police stops"
)

stopifnot(
  "Each area should have the correct gap label" =
    identical(labels, expected_labels)
)

cat("All geographic plot helper tests passed.\n")
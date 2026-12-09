# Tests for reusable analysis functions

source("code/Year-to-Year-Stability/analysis_functions.R")


# Test 1: Annual shares are calculated correctly
test_data <- data.frame(
  Year = c(2024, 2024, 2025, 2025),
  Calls = c(30, 70, 40, 60)
)

result <- calculate_annual_shares(test_data)

stopifnot(
  isTRUE(all.equal(result$Share, c(30, 70, 40, 60))),
  isTRUE(all.equal(result$Year_Total, c(100, 100, 100, 100)))
)


# Test 2: Annual shares sum to 100%
yearly_shares <- aggregate(
  Share ~ Year,
  data = result,
  FUN = sum
)

stopifnot(
  all(abs(yearly_shares$Share - 100) < 1e-8)
)


# Test 3: Reject years with zero total calls
zero_data <- data.frame(
  Year = c(2024, 2024),
  Calls = c(0, 0)
)

error_detected <- tryCatch(
  {
    calculate_annual_shares(zero_data)
    FALSE
  },
  error = function(e) TRUE
)

stopifnot(error_detected)


# Test 4: Rank ZIP Codes within each year
rank_test_data <- data.frame(
  Year = c(2025, 2024, 2024, 2025, 2024),
  ZIP_Code = c("94710", "94704", "94703", "94704", "94702"),
  Share = c(40, 40, 40, 60, 20)
)

rank_result <- rank_annual_areas(rank_test_data)

# Check the 2024 ranking, including tied shares
rank_2024 <- subset(rank_result, Year == 2024)

stopifnot(
  identical(as.character(rank_2024$ZIP_Code),
            c("94703", "94704", "94702")),
  identical(rank_2024$Rank, 1:3)
)

# Check the 2025 ranking
rank_2025 <- subset(rank_result, Year == 2025)

stopifnot(
  identical(as.character(rank_2025$ZIP_Code),
            c("94704", "94710")),
  identical(rank_2025$Rank, 1:2)
)


# Test 5: Calculate share changes and opposite directions

shares_2024 <- data.frame(
  ZIP_Code = c("94702", "94704", "94705"),
  Call_Share = c(20, 25, 15),
  Stop_Share = c(15, 20, 10)
)

shares_2025 <- data.frame(
  ZIP_Code = c("94702", "94704", "94705"),
  Call_Share = c(22, 26, 14),
  Stop_Share = c(12, 23, 11)
)

change_result <- calculate_share_changes(
  shares_2024,
  shares_2025
)

# Expected call changes: +2, +1, -1 percentage points
stopifnot(
  isTRUE(all.equal(change_result$Call_Change_pp, c(2, 1, -1)))
)

# Expected stop changes: -3, +3, +1 percentage points
stopifnot(
  isTRUE(all.equal(change_result$Stop_Change_pp, c(-3, 3, 1)))
)

# Opposite directions: TRUE, FALSE, TRUE
stopifnot(
  identical(
    change_result$Opposite_Direction,
    c(TRUE, FALSE, TRUE)
  )
)


# Test 6: Count records by year and geographic area

count_test_data <- data.frame(
  Year = c(2024, 2024, 2024, 2025, 2025),
  ZIP_Code = c("94702", "94702", "94704", "94704", "94704")
)

count_result <- count_records_by_area(
  data = count_test_data,
  years = c(2024, 2025),
  areas = c("94702", "94704", "94705")
)

# Check that all year-area combinations are included
stopifnot(nrow(count_result) == 6)

# Check the counts, including areas with zero records
expected_counts <- c(2L, 0L, 1L, 2L, 0L, 0L)

stopifnot(
  identical(as.integer(count_result$Calls), expected_counts),
  sum(count_result$Calls) == nrow(count_test_data)
)


cat("All analysis function tests passed!\n")

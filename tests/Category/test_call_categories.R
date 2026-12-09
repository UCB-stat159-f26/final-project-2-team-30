# Load the calculation functions.
source("code/Category/analysis_functions.R")

# ZIP 94704: Traffic=2, Noise=1.
# ZIP 94703: Noise=1.
# The record with a missing category should be excluded.

sample_data <- data.frame(
  city = rep("BERKELEY", 5),
  zip_code = c("94704", "94704", "94704", "94704", "94703"),
  category = c("Traffic", "Traffic", "Noise", NA, "Noise")
)

result <- category_shares(sample_data)

# Check Traffic in ZIP 94704: 2 records out of 3 valid records.
traffic <- subset(
  result,
  zip_code == "94704" & category == "Traffic"
)

stopifnot(nrow(traffic) == 1)
stopifnot(traffic$n == 2)
stopifnot(abs(traffic$percentage-100*2/3)<0.000001)

# Check that percentages sum to 100 within each ZIP.
totals <- aggregate(percentage ~ zip_code, result, sum)

stopifnot(all(abs(totals$percentage-100)<0.000001))

# Only four records have usable categories.
stopifnot(sum(result$n)==4)

cat("Q1 tests passed.")
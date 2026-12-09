# Load the calculation functions.
source("code/Category/analysis_functions.R")

# Before exclusion:
# 94704 has 3 records; 94703 has 2; 94710 has 1.
# After excluding Traffic:
# 94704 has 1 record; 94703 has 2; 94710 has 0.

sample_data <- data.frame(
  city = rep("BERKELEY", 6),
  zip_code = c(
    "94704", "94704", "94704",
    "94703", "94703", "94710"
  ),
  category = c(
    "Traffic", "Traffic", "Noise",
    "Noise", "Noise", "Traffic"
  )
)

result <- compare_area_shares(sample_data, "Traffic")

# Check counts and rankings for ZIP 94704.
area <- subset(result, zip_code == "94704")

stopifnot(nrow(area) == 1)
stopifnot(area$calls_before == 3)
stopifnot(area$calls_after == 1)
stopifnot(area$rank_before == 1)
stopifnot(area$rank_after == 2)

# Before: 3/6 = 50%. After: 1/3 = approximately 33.33%.
stopifnot(area$share_before==50)
stopifnot(abs(area$share_after-100/3)<0.000001)

# An area with no remaining calls should still appear with zero.
empty_area <- subset(result, zip_code == "94710")

stopifnot(nrow(empty_area) == 1)
stopifnot(empty_area$calls_after == 0)
stopifnot(empty_area$share_after == 0)

cat("Q2 tests passed.")
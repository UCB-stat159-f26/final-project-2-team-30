# Load the calculation functions.
source("code/Category/analysis_functions.R")

# Record 1 repeats Theft, so it has only two distinct charges.
# Record 2 has three distinct charges.
# Record 3 has one charge.
# Record 4 has no usable description.
sample_data <- data.frame(
  arrest_id = c("1", "2", "3", "4"),
  arrest_type = c("On-View", "On-View", "Cited", "Cited"),
  charge_description = c(
    "Theft; Theft; Noise",
    "Theft; Noise; Other",
    " Noise ",
    NA
  )
)

charges <- split_arrest_charges(sample_data)

# Check duplicate removal and exclusion of missing descriptions.
stopifnot(sum(charges$arrest_id == "1") == 2)
stopifnot(sum(charges$charge == "Theft") == 2)
stopifnot(!any(charges$arrest_id == "4"))
stopifnot(nrow(charges) == 6)

# Calculate the distribution of charge counts.
result <- charge_count_distribution(charges)

# Half of the On-View records have three or more charges.
on_view_three <- subset(
  result,
  arrest_type == "On-View" & charge_group == "3+"
)

stopifnot(nrow(on_view_three) == 1)
stopifnot(on_view_three$n == 1)
stopifnot(on_view_three$percentage == 50)

# The only Cited record has one charge.
cited_one <- subset(
  result,
  arrest_type == "Cited" & charge_group == "1"
)

stopifnot(nrow(cited_one) == 1)
stopifnot(cited_one$percentage == 100)

# Percentages should sum to 100 within each arrest type.
totals <- aggregate(percentage ~ arrest_type, result, sum)

stopifnot(all(abs(totals$percentage-100)<0.000001))

cat("Q3 tests passed.")
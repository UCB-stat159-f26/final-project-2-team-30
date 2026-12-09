# STAT 159 Final Project
# Clean Berkeley Calls for Service data (2021-2025)
# This script preserves the original raw dataset.

# 1. Load raw Calls data
calls <- read.csv(
  "data/raw/callsforservice_csv.csv",
  colClasses = c(ZIP_Code = "character")
)

cat("Original records:", nrow(calls), "\n")

# 2. Standardize city and ZIP code
calls$City <- toupper(trimws(calls$City))
calls$ZIP_Code <- trimws(calls$ZIP_Code)

cat("City and ZIP_Code standardized.\n")

# 3. Convert UTC timestamps to Berkeley local time
datetime_utc <- as.POSIXct(
  sub("\\+00$", "", calls$CreateDatetime),
  format = "%Y/%m/%d %H:%M:%S",
  tz = "UTC"
)

calls$Year <- as.integer(
  format(datetime_utc, "%Y", tz = "America/Los_Angeles")
)

cat("\nRecords by local year:\n")
print(table(calls$Year, useNA = "ifany"))

# 4. Identify valid five-digit ZIP codes
valid_zip <- !is.na(calls$ZIP_Code) &
  grepl("^[0-9]{5}$", calls$ZIP_Code)

# 5. Apply basic Berkeley, year, and ZIP filters
calls_basic <- calls[
  !is.na(calls$City) &
    calls$City == "BERKELEY" &
    calls$Year %in% 2021:2025 &
    valid_zip,
]

cat("\nRecords after basic filtering:", nrow(calls_basic), "\n")
cat("\nRecords by year after basic filtering:\n")
print(table(calls_basic$Year))

# 6. Identify records with a NonBerkeley_Address
address <- trimws(calls_basic$NonBerkeley_Address)

calls_basic$Has_NonBerkeley_Address <- !is.na(address) &
  nzchar(address)

cat("\nRecords flagged by NonBerkeley_Address:\n")
print(table(
  calls_basic$Year,
  calls_basic$Has_NonBerkeley_Address
))

cat("\nTotal flagged records:",
    sum(calls_basic$Has_NonBerkeley_Address), "\n")

# 7. Examine city names in flagged addresses
flagged_addresses <- toupper(trimws(
  calls_basic$NonBerkeley_Address[
    calls_basic$Has_NonBerkeley_Address
  ]
))

address_city <- trimws(sub(".*,", "", flagged_addresses))

cat("\nFlagged records by address city:\n")
print(sort(table(address_city), decreasing = TRUE))

# 8. Classify flagged geographic addresses
calls_basic$Address_Status <- "No_address_flag"

calls_basic$Address_Status[
  calls_basic$Has_NonBerkeley_Address
] <- "Other_city_label"

# Identify possible Berkeley addresses requiring review
city_label <- toupper(trimws(
  sub(".*,", "", calls_basic$NonBerkeley_Address)
))

possible_berkeley <- calls_basic$Has_NonBerkeley_Address &
  city_label %in% c("BERKELEY", "BERKLEY")

calls_basic$Address_Status[
  possible_berkeley
] <- "Berkeley_label_uncertain_ZIP"

cat("\nGeographic address classification:\n")
print(table(calls_basic$Address_Status))

# 8b. Exclude Santa Rita Jail records located in Dublin
santa_rita <- calls_basic$ZIP_Code == "94568" &
  toupper(trimws(calls_basic$Block_Address)) == "SANTA RITA JAIL"
calls_basic$Address_Status[santa_rita] <- "Outside_Berkeley_location"

# 9. Keep records with no geographic address flag
calls_clean <- calls_basic[
  calls_basic$Address_Status == "No_address_flag",
]

# Verify final dataset
stopifnot(nrow(calls_clean) == 304740)

cat("\nFinal cleaned records:", nrow(calls_clean), "\n")
cat("\nFinal records by year:\n")
print(table(calls_clean$Year))

# 10. Export cleaned Calls dataset
output_file <- "data/Year-to-Year-Stability/calls_clean_2021_2025.csv"

write.csv(
  calls_clean,
  output_file,
  row.names = FALSE
)

cat("\nCleaned CSV saved to:", output_file, "\n")

# Report the number of Santa Rita Jail records excluded
cat("\nSanta Rita Jail records excluded:", sum(santa_rita), "\n")

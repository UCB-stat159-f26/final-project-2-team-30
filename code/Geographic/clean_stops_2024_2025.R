# Clean Berkeley police stop records for 2024 and 2025.
#
# Inputs:
#   data/raw/Berkeley_PD_Stop_Data_2024-Current.csv
#   data/raw/berkeley_city_boundary.geojson
#   data/raw/berkeley_area_zcta_2020.geojson
#
# Output:
#   data/Geographic/stops_clean_2024_2025.csv
#
# Each output row represents one unique police stop inside or on the
# Berkeley city boundary. The area column contains the five-digit
# 2020 Census ZIP Code Tabulation Area (ZCTA) assigned to that stop.
#
# Run from the project root:
#   Rscript code/Geographic/clean_stops_2024_2025.R

library(sf)

#' Count records for each study year.
#'
#' Use a fixed year order so the audit table includes both years even
#' when a cleaning step excludes zero records in one of them.
#'
#' @param years A vector containing one year per record.
#' @return An integer vector with the 2024 count followed by the 2025 count.
#' @examples
#' count_by_year(c(2025L, 2025L))  # Returns c(0L, 2L).
count_by_year <- function(years) {
  as.integer(table(factor(years, levels = c(2024L, 2025L))))
}

# 1. Read the raw stop records and the two local boundary files.
# Keep stop IDs as text because they identify events.
raw <- read.csv(
  "data/raw/Berkeley_PD_Stop_Data_2024-Current.csv",
  colClasses = c(LEA_Record_ID = "character"),
  stringsAsFactors = FALSE
)

city <- st_read("data/raw/berkeley_city_boundary.geojson", quiet = TRUE)
zctas <- st_read("data/raw/berkeley_area_zcta_2020.geojson", quiet = TRUE)

stopifnot(
  nrow(city) == 1L,
  identical(as.character(city$CityName), "Berkeley"),
  "GEOID" %in% names(zctas)
)

# 2. Select stops recorded in Berkeley during 2024 or 2025.
# City describes the stop location. CityOfResidence describes the person.
raw$StopDate <- as.Date(raw$StopDate, format = "%m/%d/%Y")
raw$year <- as.integer(format(raw$StopDate, "%Y"))
stop_city <- toupper(trimws(raw$City))

selected <- which(raw$year %in% c(2024L, 2025L) & stop_city == "BERKELEY")
records <- raw[
  selected,
  c("LEA_Record_ID", "StopDate", "year", "Longitude", "Latitude")
]

records$LEA_Record_ID <- trimws(records$LEA_Record_ID)
stopifnot(all(!is.na(records$LEA_Record_ID) & nzchar(records$LEA_Record_ID)))

# 3. Count each stop once. A stop involving multiple people can occupy
# several raw rows with the same LEA_Record_ID.
events <- unique(records[c("LEA_Record_ID", "StopDate", "year")])

if (anyDuplicated(events$LEA_Record_ID)) {
  stop("A stop ID has conflicting dates. Review the raw records.")
}

# Check all rows of a stop for usable coordinates. This preserves a stop
# when one person's row has missing coordinates and another has a location.
valid_xy <- with(
  records,
  is.finite(Longitude) & abs(Longitude) <= 180 &
    is.finite(Latitude) & abs(Latitude) <= 90
)
located <- unique(records[valid_xy, ])

if (anyDuplicated(located$LEA_Record_ID)) {
  stop("A stop ID has conflicting coordinates. Review the raw records.")
}

# 4. Check the coordinates against the Berkeley city boundary.
# Some stops labeled BERKELEY have coordinates outside the city.
# Use California Albers for all geometry comparisons. A point on the
# city boundary is included.
points <- st_as_sf(
  located,
  coords = c("Longitude", "Latitude"),
  crs = 4326,
  remove = FALSE
)

points <- st_transform(points, 3310)
city <- st_make_valid(st_transform(city, 3310))
zctas <- st_make_valid(st_transform(zctas, 3310))

in_city <- lengths(st_intersects(points, city)) > 0L
inside <- points[in_city, ]

# 5. Assign each retained stop to a 2020 Census ZCTA.
# A point on a shared ZCTA border can match two areas. Count unmatched
# or ambiguous stops in the audit so no stop contributes to two areas.
matches <- st_intersects(inside, zctas)
n_matches <- lengths(matches)
assigned <- n_matches == 1L
zcta_rows <- unlist(matches[assigned], use.names = FALSE)

clean <- st_drop_geometry(inside[assigned, ])
clean$area <- as.character(zctas$GEOID[zcta_rows])
clean$area_source <- "2020 Census ZCTA"

clean <- clean[order(clean$year, clean$StopDate, clean$LEA_Record_ID), ]
stopifnot(
  !anyDuplicated(clean$LEA_Record_ID),
  !anyNA(clean$area),
  all(grepl("^[0-9]{5}$", clean$area))
)

# 6. Report how many stops were excluded at each step.
# The exclusion counts and the final count must add up to all unique
# stops initially selected for each year.
audit <- data.frame(
  year = c(2024L, 2025L),
  source_rows = count_by_year(records$year),
  unique_stops = count_by_year(events$year),
  no_valid_coordinates = count_by_year(events$year) - count_by_year(located$year),
  outside_city = count_by_year(points$year[!in_city]),
  no_zcta = count_by_year(inside$year[n_matches == 0L]),
  multiple_zctas = count_by_year(inside$year[n_matches > 1L]),
  clean_stops = count_by_year(clean$year)
)

accounted_for <- with(
  audit,
  no_valid_coordinates + outside_city + no_zcta + multiple_zctas + clean_stops
)
stopifnot(all(audit$unique_stops == accounted_for))
print(audit, row.names = FALSE)

# 7. Save the shared stop-level dataset after the checks pass.
output <- "data/Geographic/stops_clean_2024_2025.csv"
dir.create(dirname(output), recursive = TRUE, showWarnings = FALSE)
write.csv(clean, output, row.names = FALSE)

cat("Saved", nrow(clean), "stops to", output, "\n")

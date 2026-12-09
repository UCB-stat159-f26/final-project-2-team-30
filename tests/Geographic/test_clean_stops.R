# Test the production stop-cleaning script with small, offline inputs.
# Run from the project root with Rscript tests/Geographic/test_clean_stops.R.

library(sf)

# Resolve the real script before switching to the temporary project.
cleaner <- normalizePath("code/Geographic/clean_stops_2024_2025.R")
sandbox <- tempfile("geographic-stop-test-")
raw_dir <- file.path(sandbox, "data", "raw")
dir.create(raw_dir, recursive = TRUE)

#' Create a rectangular boundary for a spatial test.
#'
#' @param west,south,east,north Numeric longitude and latitude limits in degrees.
#' @return An sf geometry vector containing one polygon in EPSG:4326.
rectangle <- function(west, south, east, north) {
  bounds <- c(xmin = west, ymin = south, xmax = east, ymax = north)
  st_as_sfc(st_bbox(bounds, crs = st_crs(4326)))
}

#' Run the production cleaner on a supplied set of test records.
#'
#' @param rows A data frame with the raw stop fields used by the cleaner.
#' @param project Character path to the temporary project directory.
#' @param script Absolute character path to the production cleaning script.
#' @return The annual audit data frame calculated by the cleaning script.
run_cleaner <- function(rows, project, script) {
  previous_dir <- setwd(project)
  on.exit(setwd(previous_dir))

  write.csv(rows, "data/raw/Berkeley_PD_Stop_Data_2024-Current.csv",
            row.names = FALSE)

  run <- new.env(parent = globalenv())
  sys.source(script, envir = run)
  run$audit
}

# The two synthetic ZCTAs share an edge. Part of the city lies outside
# both ZCTAs, and part of the first ZCTA extends beyond the city.
city <- st_sf(
  CityName = "Berkeley",
  geometry = rectangle(-122.30, 37.80, -122.20, 37.90)
)
zctas <- st_sf(
  GEOID = c("01234", "05678"),
  geometry = c(
    rectangle(-122.32, 37.82, -122.25, 37.92),
    rectangle(-122.25, 37.82, -122.23, 37.92)
  )
)

st_write(city, file.path(raw_dir, "berkeley_city_boundary.geojson"),
         quiet = TRUE)
st_write(zctas, file.path(raw_dir, "berkeley_area_zcta_2020.geojson"),
         quiet = TRUE)

# 0002 has three person rows, including one without coordinates.
# 0003 is a different stop at the same location as 0002.
# 0004 is exactly on a city vertex. 0008 is on a shared ZCTA vertex.
# 0009 tests the stop city versus the person's city of residence.
rows <- read.csv(
  text = "LEA_Record_ID,PersonNum,StopDate,City,CityOfResidence,Longitude,Latitude
0001,1,12/31/2024,BERKELEY,OAKLAND,-122.28,37.86
0002,1,01/01/2025,Berkeley,OAKLAND,NA,37.86
0002,2,01/01/2025,Berkeley,OAKLAND,-122.24,37.86
0002,3,01/01/2025,Berkeley,OAKLAND,-122.24,37.86
0003,1,01/01/2025,BERKELEY,OAKLAND,-122.24,37.86
0004,1,01/01/2025,BERKELEY,OAKLAND,-122.30,37.90
0005,1,01/01/2025,BERKELEY,OAKLAND,NA,NA
0006,1,01/01/2025,BERKELEY,OAKLAND,-122.31,37.86
0007,1,01/01/2025,BERKELEY,OAKLAND,-122.21,37.86
0008,1,01/01/2025,BERKELEY,OAKLAND,-122.25,37.82
0009,1,01/01/2025,OAKLAND,BERKELEY,-122.28,37.86
0010,1,12/31/2023,BERKELEY,OAKLAND,-122.28,37.86
0011,1,01/01/2025,BERKELEY,OAKLAND,181,37.86",
  colClasses = c(LEA_Record_ID = "character")
)

# Test 1: Check exactly which stops survived and which ZCTA each received.
audit <- run_cleaner(rows, sandbox, cleaner)
clean <- read.csv(
  file.path(sandbox, "data/Geographic/stops_clean_2024_2025.csv"),
  colClasses = c(LEA_Record_ID = "character", area = "character")
)

expected_ids <- c("0001", "0002", "0003", "0004")
index <- match(expected_ids, clean$LEA_Record_ID)

stopifnot(
  "Exactly the four expected stops should survive" =
    nrow(clean) == 4L && !anyNA(index),
  "Each retained stop should have the expected five-digit ZCTA" =
    identical(clean$area[index], c("01234", "05678", "05678", "01234")),
  "Each retained stop should have the correct year" =
    identical(clean$year[index], c(2024L, 2025L, 2025L, 2025L))
)

# Test 2: Verify each exclusion reason. In 2025, ten selected person rows
# represent eight stops. Three survive, and five are excluded.
expected_audit <- data.frame(
  year                 = c(2024L, 2025L),
  source_rows          = c(1L, 10L),
  unique_stops         = c(1L, 8L),
  no_valid_coordinates = c(0L, 2L),
  outside_city         = c(0L, 1L),
  no_zcta              = c(0L, 1L),
  multiple_zctas       = c(0L, 1L),
  clean_stops          = c(1L, 3L)
)

stopifnot(
  "Annual counts must match the expected counts for every exclusion reason" =
    isTRUE(all.equal(audit, expected_audit))
)

# Tests 3 and 4: Reuse an existing ID with a conflicting date or location.
# Each case must produce the specific error intended for that conflict.
different_date <- rows[1, ]
different_date$StopDate <- "01/02/2025"

different_location <- rows[1, ]
different_location$Longitude <- -122.29

conflicts <- list(
  "conflicting dates" = different_date,
  "conflicting coordinates" = different_location
)

for (reason in names(conflicts)) {
  bad_rows <- rbind(rows, conflicts[[reason]])
  error_text <- tryCatch({
    run_cleaner(bad_rows, sandbox, cleaner)
    ""
  }, error = conditionMessage)

  if (!grepl(reason, error_text, fixed = TRUE)) {
    stop("Expected an error containing '", reason,
         "'. Actual result: ", if (nzchar(error_text)) error_text else "no error")
  }
}

cat("All stop-cleaning tests passed.\n")
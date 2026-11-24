library(sf)

# Download ZIP area boundaries around Berkeley
url <- paste0(
  "https://tigerweb.geo.census.gov/arcgis/rest/services/TIGERweb/",
  "tigerWMS_Census2020/MapServer/84/query?",
  "geometry=-122.36,37.80,-122.22,37.95",
  "&geometryType=esriGeometryEnvelope&inSR=4326",
  "&spatialRel=esriSpatialRelIntersects&outFields=GEOID",
  "&returnGeometry=true&outSR=4326&f=geojson"
)

boundary_file <- "data/raw/berkeley_area_zcta_2020.geojson"
download.file(url, boundary_file, mode = "wb")

# Read the boundaries and check which areas were returned
areas <- st_read(boundary_file, quiet = TRUE)
print(sort(areas$GEOID))

# Keep one location per Berkeley stop in 2024
stops <- read.csv("data/raw/Berkeley_PD_Stop_Data_2024-Current.csv")
stop_date <- as.Date(stops$StopDate, format = "%m/%d/%Y")

locations <- subset(stops,
  City == "BERKELEY" & format(stop_date, "%Y") == "2024" &
    !is.na(Longitude) & !is.na(Latitude),
  select = c(LEA_Record_ID, Longitude, Latitude)
)
locations <- unique(locations)
stopifnot(!anyDuplicated(locations$LEA_Record_ID))

# Find which Census ZIP area contains each stop
points <- st_as_sf(locations, coords = c("Longitude", "Latitude"), crs = 4326)
# Use California projected coordinates and repair the area boundaries
areas_ca <- st_make_valid(st_transform(areas, 3310))
points_ca <- st_transform(points, 3310)
matches <- st_intersects(points_ca, areas_ca)
n_matches <- lengths(matches)

# Assign a ZCTA only when the stop matches exactly one area
locations$ZCTA <- NA_character_
one_match <- n_matches == 1
locations$ZCTA[one_match] <- areas$GEOID[unlist(matches[one_match])]

cat("Stops checked:", nrow(locations), "\n")
cat("Matched to one area:", sum(one_match), "\n")
cat("No matching area:", sum(n_matches == 0), "\n")
cat("Multiple matching areas:", sum(n_matches > 1), "\n")

write.csv(locations, "data/Geographic/stop_areas_2024.csv", row.names = FALSE)
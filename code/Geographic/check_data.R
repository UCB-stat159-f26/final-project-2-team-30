calls <- read.csv("data/raw/callsforservice_csv.csv", check.names = FALSE)
stops <- read.csv("data/raw/Berkeley_PD_Stop_Data_2024-Current.csv", check.names = FALSE)

dim(calls)
dim(stops)

# Convert call times from UTC to Berkeley local dates
call_time <- as.POSIXct(calls$CreateDatetime,
                        format = "%Y/%m/%d %H:%M:%S", tz = "UTC")
call_date <- as.Date(call_time, tz = "America/Los_Angeles")
stop_date <- as.Date(stops$StopDate, format = "%m/%d/%Y")

# Keep 2024 records where the event took place in Berkeley
calls_2024 <- subset(calls, City == "BERKELEY" & format(call_date, "%Y") == "2024")
stops_2024 <- subset(stops, City == "BERKELEY" & format(stop_date, "%Y") == "2024")

cat("Call records:", nrow(calls_2024), "\n")
cat("Stop records:", nrow(stops_2024), "\n")
cat("Unique stops:", length(unique(stops_2024$LEA_Record_ID)), "\n")

# Count calls with a recorded ZIP code
has_zip <- !is.na(calls_2024$ZIP_Code) & trimws(calls_2024$ZIP_Code) != ""
cat("Calls with ZIP code:", sum(has_zip), "\n")

# Count unique stops with both latitude and longitude
has_coords <- !is.na(stops_2024$Latitude) & !is.na(stops_2024$Longitude)
stop_ids_with_coords <- unique(stops_2024$LEA_Record_ID[has_coords])
cat("Unique stops with coordinates:", length(stop_ids_with_coords), "\n")
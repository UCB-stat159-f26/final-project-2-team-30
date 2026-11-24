source("code/Geographic/check_data.R")
stop_areas <- read.csv("data/Geographic/stop_areas_2024.csv",
                       colClasses = c(ZCTA = "character"))

# Use the recorded ZIP for calls and the matched ZCTA for stops
call_zip <- as.character(calls_2024$ZIP_Code[has_zip])
stop_zip <- stop_areas$ZCTA[!is.na(stop_areas$ZCTA)]

# Keep every area that appears in either dataset
area_codes <- sort(union(call_zip, stop_zip))
area_summary <- data.frame(
  area = area_codes,
  calls = as.integer(table(factor(call_zip, levels = area_codes))),
  stops = as.integer(table(factor(stop_zip, levels = area_codes)))
)

# Calculate each area's share and the difference in percentage points
area_summary$call_pct <- 100 * area_summary$calls / sum(area_summary$calls)
area_summary$stop_pct <- 100 * area_summary$stops / sum(area_summary$stops)
area_summary$gap_pp <- area_summary$stop_pct - area_summary$call_pct

# Show the largest gaps first, in either direction
area_summary <- area_summary[order(-abs(area_summary$gap_pp)), ]
write.csv(area_summary, "outcome/Geographic/area_summary_2024.csv",
          row.names = FALSE)

print(head(area_summary, 5), digits = 3, row.names = FALSE)
print(colSums(area_summary[c("calls", "stops")]))
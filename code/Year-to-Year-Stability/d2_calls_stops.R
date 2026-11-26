# STAT 159 Final Project
# Part D: Year-to-Year Stability
# D2: Geographic changes in calls for service and police stops

library(sf)

# 1. Load raw Police Stop Data
stops <- read.csv(
  "data/raw/Berkeley_PD_Stop_Data_2024-Current.csv"
)

# 2. Convert stop dates
stop_date <- as.Date(
  stops$StopDate,
  format = "%m/%d/%Y"
)

# 3. Keep Berkeley stops in 2025 with coordinates
city <- toupper(trimws(stops$City))

locations <- stops[
  !is.na(stop_date) &
    format(stop_date, "%Y") == "2025" &
    !is.na(city) &
    city == "BERKELEY" &
    is.finite(stops$Longitude) &
    is.finite(stops$Latitude),
  c("LEA_Record_ID", "Longitude", "Latitude")
]

# 4. Remove duplicate ID-coordinate combinations
locations <- unique(locations)

# Confirm each stop ID has only one location
stopifnot(!anyDuplicated(locations$LEA_Record_ID))

# 5. Load partner's Census ZCTA boundaries
areas <- st_read(
  "data/raw/berkeley_area_zcta_2020.geojson",
  quiet = TRUE
)

# 6. Convert stops to spatial points
points <- st_as_sf(
  locations,
  coords = c("Longitude", "Latitude"),
  crs = 4326
)

# 7. Match using partner's geographic method
areas_ca <- st_make_valid(st_transform(areas, 3310))
points_ca <- st_transform(points, 3310)

matches <- st_intersects(points_ca, areas_ca)
n_matches <- lengths(matches)

# 8. Assign ZCTA when exactly one area matches
locations$ZCTA <- NA_character_

one_match <- n_matches == 1

locations$ZCTA[one_match] <- as.character(
  areas$GEOID[unlist(matches[one_match])]
)

# 9. Check matching results
cat("Unique stops checked:", nrow(locations), "\n")
cat("Matched to one ZCTA:", sum(one_match), "\n")
cat("No matching ZCTA:", sum(n_matches == 0), "\n")
cat("Multiple matching ZCTAs:", sum(n_matches > 1), "\n")

cat("\nStops by ZCTA:\n")
print(table(locations$ZCTA, useNA = "ifany"))

# 10. Save 2025 matching results
dir.create(
  "data/Year-to-Year-Stability",
  recursive = TRUE,
  showWarnings = FALSE
)

write.csv(
  locations,
  "data/Year-to-Year-Stability/stop_areas_2025.csv",
  row.names = FALSE
)

# 11. Define the common geographic study areas
stops_2024 <- read.csv(
  "data/Geographic/stop_areas_2024.csv",
  colClasses = c(ZCTA = "character")
)

study_areas <- sort(unique(c(
  stops_2024$ZCTA,
  locations$ZCTA
)))

study_areas <- study_areas[
  !is.na(study_areas) & study_areas != ""
]

cat("\nNumber of study areas:", length(study_areas), "\n")
print(study_areas)


# 12. Load Calls for Service data
calls <- read.csv(
  "data/raw/callsforservice_csv.csv",
  colClasses = c(ZIP_Code = "character")
)

# Convert UTC timestamps to Berkeley local year
datetime_utc <- as.POSIXct(
  sub("\\+00$", "", calls$CreateDatetime),
  format = "%Y/%m/%d %H:%M:%S",
  tz = "UTC"
)

calls$Year <- as.integer(
  format(datetime_utc, "%Y", tz = "America/Los_Angeles")
)

# Clean ZIP codes
calls$ZIP_Code <- trimws(calls$ZIP_Code)

# 13. Keep 2024-2025 Berkeley calls in the study areas
calls_d2 <- calls[
  !is.na(calls$Year) &
    calls$Year %in% c(2024, 2025) &
    !is.na(calls$City) &
    toupper(trimws(calls$City)) == "BERKELEY" &
    !is.na(calls$ZIP_Code) &
    calls$ZIP_Code %in% study_areas,
]

# 14. Check prepared records
cat("\nD2 Calls for Service by year:\n")
print(table(calls_d2$Year))


# 15. Count Calls for Service by year and area
call_2024 <- table(factor(
  calls_d2$ZIP_Code[calls_d2$Year == 2024],
  levels = study_areas
))

call_2025 <- table(factor(
  calls_d2$ZIP_Code[calls_d2$Year == 2025],
  levels = study_areas
))

# 16. Count Police Stops by year and area
stop_2024 <- table(factor(
  stops_2024$ZCTA,
  levels = study_areas
))

stop_2025 <- table(factor(
  locations$ZCTA,
  levels = study_areas
))

# 17. Combine both datasets into one table
d2_yearly <- data.frame(
  ZIP_Code = rep(study_areas, 2),
  Year = rep(c(2024, 2025), each = length(study_areas)),
  Calls = c(as.integer(call_2024), as.integer(call_2025)),
  Stops = c(as.integer(stop_2024), as.integer(stop_2025))
)

# 18. Calculate annual geographic shares
d2_yearly$Call_Share <- ave(
  d2_yearly$Calls,
  d2_yearly$Year,
  FUN = function(x) 100 * x / sum(x)
)

d2_yearly$Stop_Share <- ave(
  d2_yearly$Stops,
  d2_yearly$Year,
  FUN = function(x) 100 * x / sum(x)
)

# 19. Verify annual totals
cat("\nD2 Annual Totals:\n")

print(aggregate(
  cbind(Calls, Stops, Call_Share, Stop_Share) ~ Year,
  data = d2_yearly,
  FUN = sum
))

# 20. Preview selected areas
cat("\nSelected Geographic Areas:\n")

print(
  d2_yearly[
    d2_yearly$ZIP_Code %in%
      c("94704", "94703", "94710", "94608"),
  ],
  row.names = FALSE
)


# 21. Separate 2024 and 2025 geographic shares
shares_2024 <- d2_yearly[
  d2_yearly$Year == 2024,
  c("ZIP_Code", "Call_Share", "Stop_Share")
]

shares_2025 <- d2_yearly[
  d2_yearly$Year == 2025,
  c("ZIP_Code", "Call_Share", "Stop_Share")
]

# 22. Combine both years by ZIP Code
share_changes <- merge(
  shares_2024,
  shares_2025,
  by = "ZIP_Code",
  suffixes = c("_2024", "_2025")
)

# 23. Calculate percentage-point changes
share_changes$Call_Change_pp <-
  share_changes$Call_Share_2025 -
  share_changes$Call_Share_2024

share_changes$Stop_Change_pp <-
  share_changes$Stop_Share_2025 -
  share_changes$Stop_Share_2024

# 24. Identify areas with opposite-direction changes
share_changes$Opposite_Direction <-
  share_changes$Call_Change_pp *
  share_changes$Stop_Change_pp < 0

# 25. Display changes for all areas
cat("\nGeographic Share Changes (2024-2025):\n")

print(
  data.frame(
    ZIP_Code = share_changes$ZIP_Code,
    Call_Change_pp = round(share_changes$Call_Change_pp, 3),
    Stop_Change_pp = round(share_changes$Stop_Change_pp, 3),
    Opposite_Direction = share_changes$Opposite_Direction
  ),
  row.names = FALSE
)

# 26. Display only opposite-direction changes
cat("\nAreas With Opposite-Direction Changes:\n")

print(
  share_changes[
    share_changes$Opposite_Direction,
    c("ZIP_Code", "Call_Change_pp", "Stop_Change_pp")
  ],
  row.names = FALSE
)


# 27. Visualize changes in Calls and Stops shares

library(ggplot2)

# Create output directory
dir.create(
  "figures/Year-to-Year-Stability",
  recursive = TRUE,
  showWarnings = FALSE
)

# Create scatter plot
p_d2 <- ggplot(
  share_changes,
  aes(
    x = Call_Change_pp,
    y = Stop_Change_pp,
    color = Opposite_Direction
  )
) +
  geom_hline(
    yintercept = 0,
    linetype = "dashed",
    color = "gray60"
  ) +
  geom_vline(
    xintercept = 0,
    linetype = "dashed",
    color = "gray60"
  ) +
  geom_point(size = 3) +
  # Automatically position labels for other ZIP codes
  ggrepel::geom_text_repel(
    data = subset(share_changes, ZIP_Code != "94704"),
    aes(label = ZIP_Code),
    size = 3.5,
    box.padding = 0.5,
    point.padding = 0.3,
    max.overlaps = Inf,
    min.segment.length = 0,
    seed = 159,
    show.legend = FALSE
) +
  # Manually position 94704 to the left of its point
  ggrepel::geom_text_repel(
    data = subset(share_changes, ZIP_Code == "94704"),
    aes(label = ZIP_Code),
    nudge_x = -0.03,
    direction = "x",
    hjust = 1,
    size = 3.5,
    box.padding = 0.3,
    point.padding = 0.2,
    segment.color = "steelblue",
    segment.size = 0.6,
    min.segment.length = 0,
    seed = 159,
    show.legend = FALSE
) +
  scale_color_manual(
    values = c(
      "TRUE" = "firebrick",
      "FALSE" = "steelblue"
    ),
    labels = c(
      "FALSE" = "Same direction or no change",
      "TRUE" = "Opposite directions"
    )
  ) +
  labs(
    title = "Changes in Calls and Police Stop Shares",
    subtitle = "Berkeley ZIP/ZCTA Areas, 2024-2025",
    x = "Change in Call Share (percentage points)",
    y = "Change in Stop Share (percentage points)",
    color = "Change Pattern",
    caption = "Changes are 2025 minus 2024. Shares use 13 study areas."
  ) +
  theme_minimal(base_size = 12) +
  theme(
    legend.position = "bottom"
  )

# Save the figure
ggsave(
  "figures/Year-to-Year-Stability/d2_share_changes.png",
  plot = p_d2,
  width = 10,
  height = 6,
  dpi = 300
)

cat("\nD2 scatter plot saved successfully.\n")

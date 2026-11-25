# STAT 159 Final Project
# Part D: Year-to-Year Stability
# D1: Geographic stability of calls for service

# 1. Load raw data
calls <- read.csv(
  "data/raw/callsforservice_csv.csv",
  colClasses = c(ZIP_Code = "character")
)

# 2. Standardize city and ZIP code
calls$City <- toupper(trimws(calls$City))
calls$ZIP_Code <- trimws(calls$ZIP_Code)

# 3. Convert UTC timestamps to Berkeley local time
datetime_utc <- as.POSIXct(
  sub("\\+00$", "", calls$CreateDatetime),
  format = "%Y/%m/%d %H:%M:%S",
  tz = "UTC"
)

# Extract year in Berkeley local time
calls$Year <- as.integer(
  format(datetime_utc, "%Y", tz = "America/Los_Angeles")
)

# 4. Identify records with valid five-digit ZIP codes
valid_zip <- !is.na(calls$ZIP_Code) &
  grepl("^[0-9]{5}$", calls$ZIP_Code)

# 5. Keep Berkeley records from 2021 to 2025
calls_clean <- calls[
  !is.na(calls$City) &
    calls$City == "BERKELEY" &
    calls$Year %in% 2021:2025 &
    valid_zip,
]

# 6. Check the prepared data
cat("Original records:", nrow(calls), "\n")
cat("Prepared records:", nrow(calls_clean), "\n")

cat("\nRecords by year:\n")
print(table(calls_clean$Year))

cat("\nZIP codes included:\n")
print(sort(unique(calls_clean$ZIP_Code)))

# 7. Count calls by year and ZIP Code
annual_counts <- as.data.frame(
  table(
    Year = calls_clean$Year,
    ZIP_Code = calls_clean$ZIP_Code
  )
)

names(annual_counts)[3] <- "Calls"

# 8. Calculate each ZIP area's share within each year
annual_counts$Year_Total <- ave(
  annual_counts$Calls,
  annual_counts$Year,
  FUN = sum
)

annual_counts$Share <- (
  annual_counts$Calls / annual_counts$Year_Total
) * 100

# 9. Display the results
print(head(annual_counts, 15))

# Check that shares sum to 100% for each year
cat("\nTotal share by year:\n")
print(
  aggregate(Share ~ Year, data = annual_counts, FUN = sum)
)

# 10. Rank ZIP codes by their annual call shares
annual_ranked <- do.call(
  rbind,
  lapply(split(annual_counts, annual_counts$Year), function(df) {

    # Sort from highest to lowest share
    df <- df[order(-df$Share, df$ZIP_Code), ]

    # Assign annual rankings
    df$Rank <- seq_len(nrow(df))

    return(df)
  })
)

# 11. Select the top 3 ZIP codes for each year
top3 <- annual_ranked[
  annual_ranked$Rank <= 3,
  c("Year", "ZIP_Code", "Calls", "Share", "Rank")
]

# Sort by year and rank
top3 <- top3[order(top3$Year, top3$Rank), ]

rownames(top3) <- NULL

cat("\nTop 3 ZIP codes for each year:\n")
print(top3)

# 12. Count how many years each ZIP code appears in the top 3
top3_frequency <- aggregate(
  Rank ~ ZIP_Code,
  data = top3,
  FUN = length
)

names(top3_frequency)[2] <- "Years_in_Top3"

# 13. Calculate average annual share for each ZIP code
average_share <- aggregate(
  Share ~ ZIP_Code,
  data = annual_counts,
  FUN = mean
)

names(average_share)[2] <- "Average_Share"

# 14. Combine the two summaries
stability_summary <- merge(
  top3_frequency,
  average_share,
  by = "ZIP_Code"
)

# Sort by consistency and average share
stability_summary <- stability_summary[
  order(
    -stability_summary$Years_in_Top3,
    -stability_summary$Average_Share
  ),
]

stability_summary$Average_Share <- round(
  stability_summary$Average_Share, 2
)

cat("\nGeographic Stability Summary:\n")
print(stability_summary)

# 15. Visualize annual shares for the top 3 ZIP codes
library(ggplot2)

# Create output directory
dir.create(
  "figures/Year-to-Year-Stability",
  recursive = TRUE,
  showWarnings = FALSE
)

# Create line chart
p1 <- ggplot(
  top3,
  aes(
    x = as.integer(as.character(Year)),
    y = Share,
    color = ZIP_Code,
    group = ZIP_Code
  )
) +
  geom_line(linewidth = 1) +
  geom_point(size = 2.5) +
  scale_x_continuous(breaks = 2021:2025) +
  scale_y_continuous(
    limits = c(0, 30),
    breaks = seq(0, 30, 5),
    labels = function(x) paste0(x, "%")
  ) +
  labs(
    title = "Annual Share of Calls for Service",
    subtitle = "Top 3 ZIP Codes in Berkeley, 2021-2025",
    x = "Year",
    y = "Share of Citywide Calls",
    color = "ZIP Code",
    caption = "Shares based on records with valid ZIP codes."
  ) +
  theme_minimal(base_size = 13)

# Save figure
ggsave(
  "figures/Year-to-Year-Stability/d1_top3_share.png",
  plot = p1,
  width = 9,
  height = 5,
  dpi = 300
)

cat("\nD1 line chart saved successfully.\n")

# 16. Create heatmap of annual call shares by ZIP code

p2 <- ggplot(
  annual_counts,
  aes(
    x = Year,
    y = ZIP_Code,
    fill = Share
  )
) +
  geom_tile(
    color = "white",
    linewidth = 0.5
  ) +
  scale_fill_gradient(
    low = "white",
    high = "steelblue4"
  ) +
  labs(
    title = "Geographic Distribution of Calls for Service",
    subtitle = "Annual Share by ZIP Code, 2021-2025",
    x = "Year",
    y = "ZIP Code",
    fill = "Share (%)",
    caption = "Shares based on Berkeley records with valid ZIP codes."
  ) +
  theme_minimal(base_size = 13)

# Save heatmap
ggsave(
  "figures/Year-to-Year-Stability/d1_zip_heatmap.png",
  plot = p2,
  width = 9,
  height = 6,
  dpi = 300
)

cat("\nD1 heatmap saved successfully.\n")

# 17. Sensitivity check: exclude Officer Initiated records

# Keep calls not classified as Officer Initiated
calls_non_officer <- calls_clean[
  is.na(calls_clean$Source) |
    trimws(calls_clean$Source) != "Officer Initiated",
]

# Count calls by year and ZIP code
non_officer_counts <- as.data.frame(
  table(
    Year = calls_non_officer$Year,
    ZIP_Code = calls_non_officer$ZIP_Code
  )
)

names(non_officer_counts)[3] <- "Calls"

# Rank ZIP codes by number of calls within each year
non_officer_counts <- non_officer_counts[
  order(
    non_officer_counts$Year,
    -non_officer_counts$Calls,
    non_officer_counts$ZIP_Code
  ),
]

# Get the top 3 ZIP codes for each year
top3_non_officer <- do.call(
  rbind,
  lapply(
    split(non_officer_counts, non_officer_counts$Year),
    head,
    n = 3
  )
)

cat("\nTop 3 ZIP Codes excluding Officer Initiated:\n")

print(
  top3_non_officer[, c("Year", "ZIP_Code", "Calls")],
  row.names = FALSE
)
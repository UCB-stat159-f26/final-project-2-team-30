# Calculate annual shares for calls for service.
#
# Input:
#   counts: A data frame containing:
#     Year  - integer or numeric year
#     Calls - numeric count of calls in each area
#
# Output:
#   A data frame with two additional columns:
#     Year_Total - total calls in each year
#     Share      - percentage of annual calls in each area

calculate_annual_shares <- function(counts) {

  counts$Year_Total <- ave(
    counts$Calls,
    counts$Year,
    FUN = sum
  )

  if (any(counts$Year_Total <= 0)) {
    stop("Each year must have a positive total.")
  }

  counts$Share <- (
    counts$Calls / counts$Year_Total
  ) * 100

  return(counts)
}


# Rank geographic areas by their annual shares.
#
# Input:
#   counts: A data frame containing:
#     Year     - integer or numeric year
#     ZIP_Code - character geographic area identifier
#     Share    - numeric annual percentage share
#
# Output:
#   A data frame sorted by year and descending share,
#   with an additional Rank column.
#
# Ties are broken by ZIP_Code in ascending order.

rank_annual_areas <- function(counts) {

  ranked <- do.call(
    rbind,
    lapply(split(counts, counts$Year), function(df) {

      # Sort by share from highest to lowest
      df <- df[order(-df$Share, df$ZIP_Code), ]

      # Assign rankings within each year
      df$Rank <- seq_len(nrow(df))

      return(df)
    })
  )

  return(ranked)
}


# Calculate geographic share changes between two years.
#
# Input:
#   shares_2024: A data frame containing:
#     ZIP_Code   - character geographic area identifier
#     Call_Share - numeric percentage share of calls in 2024
#     Stop_Share - numeric percentage share of stops in 2024
#
#   shares_2025: A data frame with the same columns for 2025.
#
# Output:
#   A data frame containing shares from both years and:
#     Call_Change_pp    - change in call share (percentage points)
#     Stop_Change_pp    - change in stop share (percentage points)
#     Opposite_Direction - TRUE if changes have opposite signs

calculate_share_changes <- function(shares_2024, shares_2025) {

  # Match geographic areas across the two years
  changes <- merge(
    shares_2024,
    shares_2025,
    by = "ZIP_Code",
    suffixes = c("_2024", "_2025")
  )

  # Calculate percentage-point changes
  changes$Call_Change_pp <-
    changes$Call_Share_2025 -
    changes$Call_Share_2024

  changes$Stop_Change_pp <-
    changes$Stop_Share_2025 -
    changes$Stop_Share_2024

  # Identify changes in opposite directions
  changes$Opposite_Direction <-
    changes$Call_Change_pp *
    changes$Stop_Change_pp < 0

  return(changes)
}


# Count records by year and geographic area.
#
# Input:
#   data: A data frame containing:
#     Year     - integer or numeric year
#     ZIP_Code - character geographic area identifier
#
#   years: Integer or numeric vector of years to include.
#   areas: Character vector of geographic areas to include.
#
# Output:
#   A data frame with:
#     Year     - year
#     ZIP_Code - geographic area
#     Calls    - number of records in that year and area
#
# Areas with zero records are retained.

count_records_by_area <- function(data, years, areas) {

  counts <- as.data.frame(
    table(
      Year = factor(data$Year, levels = years),
      ZIP_Code = factor(data$ZIP_Code, levels = areas)
    )
  )

  names(counts)[3] <- "Calls"
  counts$Year <- as.integer(as.character(counts$Year))
  counts$ZIP_Code <- as.character(counts$ZIP_Code)

  return(counts)
}

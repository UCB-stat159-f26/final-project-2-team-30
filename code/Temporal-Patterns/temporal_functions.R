# STAT 159 Project 3
# Section A: Temporal Patterns
# Purpose: Reusable functions for cleaning temporal data.
# Study period: 2024-2025
# Study area: Berkeley, California


# --------------------------------------------------
# Function 1: classify_day
# --------------------------------------------------
# Purpose:
# Classify each date as a weekday or weekend.
#
# Input:
# dates: A vector of Date objects.
#
# Output:
# A character vector containing "Weekday" or "Weekend".

classify_day <- function(dates) {

    # Sunday = 0 and Saturday = 6.
    day_number <- as.POSIXlt(dates)$wday

    ifelse(day_number %in% c(0, 6), "Weekend", "Weekday")
}


# --------------------------------------------------
# Function 2: clean_calls
# --------------------------------------------------
# Purpose:
# Clean calls for service data and extract temporal
# variables for Berkeley during 2024-2025.
#
# Input:
# calls: A data frame containing raw call records.
#
# Output:
# A cleaned data frame containing one row per call
# with its ID, date, year, hour, day type and source.

clean_calls <- function(calls) {

    # Parse timestamps recorded in UTC.
    call_time <- as.POSIXct(calls$CreateDatetime, format = "%Y/%m/%d %H:%M:%S", tz = "UTC")

    # Convert UTC timestamps to Berkeley local dates.
    call_date <- as.Date(call_time, tz = "America/Los_Angeles")

    # Extract the hour in Berkeley local time.
    call_hour <- as.integer(format(call_time, "%H", tz = "America/Los_Angeles"))

    # Keep valid Berkeley records from 2024 and 2025.
    keep <- !is.na(call_date) & calls$City == "BERKELEY" & format(call_date, "%Y") %in% c("2024", "2025")

    keep[is.na(keep)] <- FALSE

    # Create a data frame containing relevant variables.
    cleaned <- data.frame(incident_id = as.character(calls$Incident_Number[keep]), date = call_date[keep], year = as.integer(format(call_date[keep], "%Y")), hour = call_hour[keep], day_type = classify_day(call_date[keep]), source = calls$Source[keep], stringsAsFactors = FALSE)

    # Verify that call identifiers are valid and unique.
    stopifnot(!anyNA(cleaned$incident_id), all(trimws(cleaned$incident_id) != ""), anyDuplicated(cleaned$incident_id) == 0)

    return(cleaned)
}


# --------------------------------------------------
# Function 3: clean_stops
# --------------------------------------------------
# Purpose:
# Clean police stop data and remove repeated
# person-level records belonging to the same stop.
#
# Input:
# stops: A data frame containing raw police stop records.
#
# Output:
# A cleaned data frame containing one row per unique
# stop with its ID, date, year, hour and day type.

clean_stops <- function(stops) {

    # Convert stop dates to Date objects.
    stop_date <- as.Date(stops$StopDate, format = "%m/%d/%Y")

    # Keep Berkeley records from 2024 and 2025.
    keep <- !is.na(stop_date) & stops$City == "BERKELEY" & format(stop_date, "%Y") %in% c("2024", "2025")

    keep[is.na(keep)] <- FALSE

    selected <- stops[keep, ]
    selected_dates <- stop_date[keep]

    # Validate the stop time format before extracting hours.
    valid_time <- !is.na(selected$StopTime) & grepl("^([01][0-9]|2[0-3]):[0-5][0-9]$", selected$StopTime)

    stopifnot(all(valid_time))

    # Extract the hour from the HH:MM time format.
    stop_hour <- as.integer(substr(selected$StopTime, 1, 2))

    # Create a data frame containing relevant variables.
    cleaned <- data.frame(stop_id = as.character(selected$LEA_Record_ID), date = selected_dates, year = as.integer(format(selected_dates, "%Y")), hour = stop_hour, day_type = classify_day(selected_dates), stringsAsFactors = FALSE)

    # Verify that stop identifiers are not missing.
    stopifnot(!anyNA(cleaned$stop_id), all(trimws(cleaned$stop_id) != ""))

    # Check whether repeated stop IDs have conflicting times.
    stop_times <- unique(data.frame(stop_id = cleaned$stop_id, date = cleaned$date, time = selected$StopTime))

    if (anyDuplicated(stop_times$stop_id) > 0) {
        stop("Repeated stop IDs have conflicting dates or times.")
    }

    # Keep one record per unique police stop.
    cleaned <- cleaned[!duplicated(cleaned$stop_id), ]

    rownames(cleaned) <- NULL

    return(cleaned)
}

# STAT 159 Project 3
# Section A: Temporal Patterns
# Purpose: Reusable functions for cleaning and analyzing temporal data.
# Study period: 2024-2025
# Study area: Berkeley, California


# Function 1: classify_day
# Purpose: Classify each date as a weekday or weekend.
# Input:
# dates: A vector of Date objects.
# Output: A character vector containing "Weekday" or "Weekend",
# with missing dates preserved as NA.
classify_day <- function(dates) {

    # Sunday = 0 and Saturday = 6.
    day_number <- as.POSIXlt(dates)$wday

    # Classify valid dates and preserve missing values.
    ifelse(is.na(day_number), NA_character_, ifelse(day_number %in% c(0, 6), "Weekend", "Weekday"))
}


# Function 2: clean_calls
# Purpose: Clean calls for service data and extract temporal variables for Berkeley during 2024-2025.
# Input: 
# calls: A data frame containing raw call records.
# Output: A cleaned data frame containing one row per call with its ID, date, year, hour, day type and source.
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


# Function 3: clean_stops
# Purpose: Clean police stop data and remove repeated person-level records belonging to the same stop.
# Input: 
# stops: A data frame containing raw police stop records.
# Output: A cleaned data frame containing one row per unique stop with its ID, date, year, hour and day type.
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


# Function 4: Calculate average hourly counts
# Purpose: Calculate average hourly event counts by year and day type.
# Input: data, a cleaned data frame containing year, hour and day_type.
# Output: A data frame containing event counts, calendar day counts and average hourly counts for each year and day type.
calculate_hourly_average <- function(data) {

    # Create all calendar dates in the study period.
    dates <- seq(as.Date("2024-01-01"), as.Date("2025-12-31"), by = "day")

    # Identify the year and day type of each calendar date.
    calendar <- data.frame(date = dates, year = as.integer(format(dates, "%Y")), day_type = classify_day(dates))

    # Count the number of calendar days by year and day type.
    day_counts <- aggregate(date ~ year + day_type, data = calendar, FUN = length)

    names(day_counts)[3] <- "n_days"

    # Count events for every year, day type and hour.
    hourly_counts <- as.data.frame(table(year = factor(data$year, levels = c(2024, 2025)), day_type = factor(data$day_type, levels = c("Weekday", "Weekend")), hour = factor(data$hour, levels = 0:23)))

    names(hourly_counts)[4] <- "n_events"

    # Convert factor variables to their appropriate types.
    hourly_counts$year <- as.integer(as.character(hourly_counts$year))
    hourly_counts$hour <- as.integer(as.character(hourly_counts$hour))
    hourly_counts$day_type <- as.character(hourly_counts$day_type)

    # Combine hourly event counts with calendar day counts.
    hourly_summary <- merge(hourly_counts, day_counts, by = c("year", "day_type"))

    # Calculate average events per calendar day for each hour.
    hourly_summary$average_count <- hourly_summary$n_events / hourly_summary$n_days

    # Sort results by year, day type and hour.
    hourly_summary <- hourly_summary[order(hourly_summary$year, hourly_summary$day_type, hourly_summary$hour), ]

    rownames(hourly_summary) <- NULL

    return(hourly_summary)
}

# Function 5: calculate_hourly_proportions
# Purpose: Calculate the proportion of events occurring during each hour.
# Input:
# data: A cleaned data frame containing year and hour columns.
# event_type: A character string identifying the type of event.
# Output: A data frame containing hourly event counts and proportions for each year.
calculate_hourly_proportions <- function(data, event_type) {

    stopifnot(all(c("year", "hour") %in% names(data)))
    stopifnot(all(data$hour %in% 0:23))
    stopifnot(all(data$year %in% c(2024, 2025)))

    hourly_counts <- as.data.frame(table(year = factor(data$year, levels = c(2024, 2025)), hour = factor(data$hour, levels = 0:23)))

    names(hourly_counts)[3] <- "n_events"

    hourly_counts$year <- as.integer(as.character(hourly_counts$year))
    hourly_counts$hour <- as.integer(as.character(hourly_counts$hour))

    hourly_counts$total_events <- ave(hourly_counts$n_events, hourly_counts$year, FUN = sum)

    stopifnot(all(hourly_counts$total_events > 0))

    hourly_counts$proportion <- hourly_counts$n_events / hourly_counts$total_events

    hourly_counts$percentage <- hourly_counts$proportion * 100

    hourly_counts$event_type <- event_type

    hourly_counts <- hourly_counts[order(hourly_counts$year, hourly_counts$hour), ]

    rownames(hourly_counts) <- NULL

    return(hourly_counts)
}


# Function 6: calculate_hhi
# Purpose: Calculate the Herfindahl-Hirschman Index (HHI) to measure hourly concentration.
# Input:
# proportions: A numeric vector of 24 nonnegative hourly proportions that sum to 1.
# Output: A numeric concentration value between 1/24 and 1.
calculate_hhi <- function(proportions) {

    stopifnot(length(proportions) == 24)
    stopifnot(all(is.finite(proportions)))
    stopifnot(all(proportions >= 0))
    stopifnot(abs(sum(proportions) - 1) < 1e-8)

    hhi <- sum(proportions^2)

    return(hhi)
}


# Function 7: summarize_hourly_concentration
# Purpose: Summarize hourly concentration by year and event type.
# Input:
# data: A data frame containing hourly event counts and proportions.
# Output: A data frame containing HHI, peak hours, peak percentages and top four hour percentages.
summarize_hourly_concentration <- function(data) {

    groups <- split(data, list(data$year, data$event_type), drop = TRUE)

    # Purpose: Calculate concentration statistics for one year and event type.
    # Input: A data frame containing year, event type, hour, proportion and percentage.
    # Output: A one-row data frame containing HHI, peak hours, peak percentage
    # and the combined percentage of the four busiest hours.
    summarize_group <- function(group) {
        
        hhi <- calculate_hhi(group$proportion)

        peak_hours <- group$hour[group$proportion == max(group$proportion)]

        peak_percentage <- max(group$percentage)

        top_four_percentage <- sum(head(sort(group$percentage, decreasing = TRUE), 4))

        result <- data.frame(year = group$year[1], event_type = group$event_type[1], hhi = hhi, peak_hour = paste(peak_hours, collapse = ", "), peak_percentage = peak_percentage, top_four_percentage = top_four_percentage)

        return(result)
    }

    summary <- do.call(rbind, lapply(groups, summarize_group))

    rownames(summary) <- NULL

    return(summary)
}
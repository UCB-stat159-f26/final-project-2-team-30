# STAT 159 Project 3
# Temporal Patterns
# Purpose: Visualize weekday and weekend hourly patterns.
# Research question: A1
# Study period: 2024-2025
# Study area: Berkeley, California


# 1. Load hourly summary data
hourly_summary <- read.csv("outcome/Temporal-Patterns/a1_hourly_summary.csv")


# 2. Create the figure directory
dir.create("figures/Temporal-Patterns", recursive = TRUE, showWarnings = FALSE)


# 3. Define a reusable plotting function
# Purpose: Compare weekday and weekend hourly patterns across years.
# Input:
# data: A data frame containing hourly summary results.
# event: A character string identifying the event type.
# output_file: A character string containing the output file path.
# Output: A PNG figure containing hourly patterns for 2024 and 2025.

plot_hourly_patterns <- function(data, event, output_file) {

  # Select the requested event type.
  selected <- data[data$event_type == event, ]

  stopifnot(nrow(selected) == 96)

  # Use the same y-axis range for both years.
  y_max <- max(selected$average_count) * 1.1

  # Set colors for weekdays and weekends.
  weekday_color <- "#0072B2"
  weekend_color <- "#D55E00"

  # Create a high-resolution PNG figure.
  png(output_file, width = 2400, height = 1200, res = 200)

  # Close the graphics device when the function finishes.
  on.exit(dev.off(), add = TRUE)

  # Arrange the two years side by side.
  par(mfrow = c(1, 2), mar = c(5, 5, 3, 1), oma = c(2, 0, 4, 0))

  # Create one panel for each year.
  for (yr in c(2024, 2025)) {

    year_data <- selected[selected$year == yr, ]

    weekday <- year_data[year_data$day_type == "Weekday", ]
    weekend <- year_data[year_data$day_type == "Weekend", ]

    # Sort records by hour before drawing the lines.
    weekday <- weekday[order(weekday$hour), ]
    weekend <- weekend[order(weekend$hour), ]

    # Verify that both groups contain all 24 hours.
    stopifnot(all(weekday$hour == 0:23))
    stopifnot(all(weekend$hour == 0:23))

    # Create an empty plot with consistent axis limits.
    plot(weekday$hour, weekday$average_count, type = "n",
         xlim = c(0, 23), ylim = c(0, y_max),
         xlab = "Hour of day", ylab = "Average events per day at this hour",
         main = yr, xaxt = "n")

    # Label the horizontal axis using local clock time.
    axis(1, at = c(0, 4, 8, 12, 16, 20, 23),
         labels = c("00:00", "04:00", "08:00", "12:00", "16:00", "20:00", "23:00"))

    # Add horizontal reference lines.
    abline(h = axTicks(2), col = "gray90", lty = 1)

    # Draw weekday and weekend hourly patterns.
    lines(weekday$hour, weekday$average_count, col = weekday_color, lwd = 2.5)

    lines(weekend$hour, weekend$average_count, col = weekend_color, lwd = 2.5, lty = 2)

    # Add a legend to identify both groups.
    legend("topright", legend = c("Weekday", "Weekend"),
           col = c(weekday_color, weekend_color),
           lty = c(1, 2), lwd = 2.5, bty = "n")
  }

  # Add an overall title and study area.
  mtext(paste("Hourly Patterns of", event), side = 3, outer = TRUE, line = 2, font = 2, cex = 1.4)

  mtext("Berkeley, California | 2024-2025", side = 3, outer = TRUE, line = 0.5)

  # Explain how the hourly averages were calculated.
  mtext("Hourly counts divided by the number of corresponding calendar days.", side = 1, outer = TRUE, line = 0.5, cex = 0.8)
}


# 4. Plot calls for service
plot_hourly_patterns(hourly_summary, "Calls for Service", "figures/Temporal-Patterns/a1_calls_hourly.png")


# 5. Plot police stops
plot_hourly_patterns(hourly_summary, "Police Stops", "figures/Temporal-Patterns/a1_stops_hourly.png")


# 6. Confirm that both figures were generated
stopifnot(file.exists("figures/Temporal-Patterns/a1_calls_hourly.png"))

stopifnot(file.exists("figures/Temporal-Patterns/a1_stops_hourly.png"))

cat("\nA1 figures generated successfully.\n")

# STAT 159 Project 3
# Section A: Temporal Patterns
# Purpose: Visualize hourly proportions and concentration of police activity.
# Research question: A2
# Study period: 2024-2025
# Study area: Berkeley, California


# 1. Load analysis results
hourly <- read.csv("outcome/Temporal-Patterns/a2_hourly_proportions.csv")

concentration <- read.csv("outcome/Temporal-Patterns/a2_concentration_summary.csv")


# 2. Create the figure directory
dir.create("outcome/Temporal-Patterns", recursive = TRUE, showWarnings = FALSE)


# 3. Define plot settings
calls_color <- "#0072B2"

stops_color <- "#D55E00"

years <- c(2024, 2025)

uniform_percentage <- 100 / 24

minimum_hhi <- 1 / 24


# Function 1: plot_hourly_proportions
# Purpose: Compare hourly percentages of calls and stops for one year.
# Input:
# data: A data frame containing hourly proportions.
# selected_year: The year to visualize.
# Output: A line plot comparing hourly percentages.
plot_hourly_proportions <- function(data, selected_year) {

    # Select records for the specified year.
    calls <- subset(data, year == selected_year & event_type == "Calls for Service")

    stops <- subset(data, year == selected_year & event_type == "Police Stops")

    # Sort observations by hour.
    calls <- calls[order(calls$hour), ]
    stops <- stops[order(stops$hour), ]

    # Use the same vertical axis for both years.
    y_max <- ceiling(max(data$percentage))

    # Create the plotting area.
    plot(calls$hour, calls$percentage, type = "n", xlim = c(0, 23), ylim = c(0, y_max), xaxt = "n", xlab = "Hour of day", ylab = "Percentage of annual events (%)", main = selected_year)

    # Add horizontal grid lines.
    abline(h = seq(0, y_max, by = 1), col = "gray90", lwd = 1)

    # Add the reference line for an equal hourly distribution.
    abline(h = uniform_percentage, col = "gray50", lty = 3, lwd = 1.5)

    # Draw the hourly distributions.
    lines(calls$hour, calls$percentage, col = calls_color, lwd = 2.5)

    lines(stops$hour, stops$percentage, col = stops_color, lwd = 2.5, lty = 2)

    # Format the horizontal axis.
    axis(1, at = seq(0, 20, by = 4), labels = sprintf("%02d:00", seq(0, 20, by = 4)))

    # Add a legend.
    legend("topleft", legend = c("Calls for Service", "Police Stops", "Equal distribution"), col = c(calls_color, stops_color, "gray50"), lty = c(1, 2, 3), lwd = c(2.5, 2.5, 1.5), bty = "n", cex = 0.85)
}


# 4. Generate hourly proportion visualization
png("outcome/Temporal-Patterns/a2_hourly_proportions.png", width = 1800, height = 900, res = 150)

par(mfrow = c(1, 2), mar = c(5, 5, 3, 2), oma = c(3, 0, 5, 0))

plot_hourly_proportions(hourly, 2024)

plot_hourly_proportions(hourly, 2025)

mtext("Hourly Distribution of Calls for Service and Police Stops", side = 3, outer = TRUE, line = 3, font = 2, cex = 1.5)

mtext("Berkeley, California | 2024-2025", side = 3, outer = TRUE, line = 1.5, cex = 1.1)

mtext("The dotted reference line represents an equal distribution across 24 hours (4.17% per hour).", side = 1, outer = TRUE, line = 1, cex = 0.85)

dev.off()


# 5. Prepare HHI values for comparison
calls_hhi <- subset(concentration, event_type == "Calls for Service")

stops_hhi <- subset(concentration, event_type == "Police Stops")

calls_hhi <- calls_hhi[order(calls_hhi$year), ]

stops_hhi <- stops_hhi[order(stops_hhi$year), ]

hhi_matrix <- rbind(calls_hhi$hhi, stops_hhi$hhi)

colnames(hhi_matrix) <- years

rownames(hhi_matrix) <- c("Calls for Service", "Police Stops")


# 6. Generate HHI comparison visualization
png("outcome/Temporal-Patterns/a2_hhi_comparison.png", width = 1500, height = 1000, res = 150)

par(mar = c(5, 5, 4, 2), oma = c(3, 0, 3, 0))

# Create a grouped bar chart using a zero baseline.
bar_positions <- barplot(hhi_matrix, beside = TRUE, col = c(calls_color, stops_color), border = NA, ylim = c(0, 0.065), xlab = "Year", ylab = "Herfindahl-Hirschman Index (HHI)")

# Add the minimum possible HHI reference line.
abline(h = minimum_hhi, col = "gray35", lty = 2, lwd = 2)

# Label each bar with its actual HHI value.
text(bar_positions, hhi_matrix, labels = sprintf("%.5f", hhi_matrix), pos = 3, cex = 0.9)

# Add a legend.
legend("top", legend = c("Calls for Service", "Police Stops"), fill = c(calls_color, stops_color), border = NA, bty = "n", horiz = TRUE, cex = 0.9)

# Add titles and explanatory notes.
mtext("Hourly Concentration of Police Activity", side = 3, outer = TRUE, line = 1, font = 2, cex = 1.5)

mtext("Berkeley, California | 2024-2025", side = 3, line = 1, cex = 1.1)

mtext("Dashed line: minimum possible HHI (1/24 = 0.04167). Higher values indicate greater concentration.", side = 1, outer = TRUE, line = 1, cex = 0.85)

dev.off()


cat("\nA2 figures generated successfully.\n")
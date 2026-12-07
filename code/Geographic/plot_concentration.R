# Plot the geographic concentration of Berkeley calls and police stops in 2025.
# Run from the project root: Rscript code/Geographic/plot_concentration.R

library(ggplot2)
source("code/Geographic/plot_helpers.R")

areas <- read.csv("outcome/Geographic/area_summary_2025.csv",
                  colClasses = c(area = "character"))

# Each curve uses its own total. Keep areas with zero calls or zero stops.
stopifnot(
  nrow(areas) > 0L,
  !anyDuplicated(areas$area),
  isTRUE(all.equal(sum(areas$call_pct), 100)),
  isTRUE(all.equal(sum(areas$stop_pct), 100))
)
curves <- concentration_by_rank(areas)

p <- ggplot(curves, aes(x = rank, y = share, color = series, linetype = series)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  scale_color_manual(values = c("Calls for service" = "#0072B2",
                                "Police stops" = "#D55E00")) +
  scale_x_continuous(breaks = 0:nrow(areas)) +
  scale_y_continuous(breaks = seq(0, 100, 20),
                     labels = scales::label_percent(scale = 1)) +
  labs(
    title = "Geographic concentration of calls and police stops",
    subtitle = "Berkeley, 2025 | Areas ranked separately for each series",
    x = "Number of highest-volume areas included",
    y = "Cumulative share of 2025 records",
    color = NULL,
    linetype = NULL
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

output <- "outcome/Geographic/concentration_2025.png"
ggsave(output, plot = p, width = 8, height = 5, dpi = 300, bg = "white")

# Print the values used to compare the top three areas in the report.
top_three <- curves[curves$rank == 3, ]
print(transform(top_three, share = round(share, 2)), row.names = FALSE)
message("Saved: ", output)
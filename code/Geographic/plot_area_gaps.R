# Plot differences between area shares of Berkeley police stops and calls in 2025.
# Run from the project root: Rscript code/Geographic/plot_area_gaps.R

library(ggplot2)
source("code/Geographic/plot_helpers.R")

areas <- read.csv("outcome/Geographic/area_summary_2025.csv",
                  colClasses = c(area = "character"))

# Check the direction before plotting. A positive gap means a higher stop share.
stopifnot(isTRUE(all.equal(areas$gap_pp, areas$stop_pct - areas$call_pct)))
areas <- prepare_gap_plot(areas)

p <- ggplot(areas, aes(x = gap_pp, y = area, fill = higher_share)) +
  geom_col(width = 0.7) +
  geom_vline(xintercept = 0, color = "grey30", linewidth = 0.5) +
  scale_fill_manual(values = c("Calls for service" = "#0072B2",
                               "Police stops" = "#D55E00",
                               "Equal shares" = "grey60")) +
  labs(
    title = "Where do stop shares and call shares differ most?",
    subtitle = "Berkeley, 2025",
    x = "Stop share minus call share (percentage points)",
    y = "Area (ZIP code or ZCTA)",
    fill = "Higher share"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom", panel.grid.major.y = element_blank())

output <- "outcome/Geographic/area_gaps_2025.png"
ggsave(output, plot = p, width = 8, height = 5.5, dpi = 300, bg = "white")

# Print the largest gap in each direction. Round only for display.
extremes <- areas[c(which.max(areas$gap_pp), which.min(areas$gap_pp)),
                  c("area", "call_pct", "stop_pct", "gap_pp")]
print(transform(extremes, call_pct = round(call_pct, 2),
                stop_pct = round(stop_pct, 2), gap_pp = round(gap_pp, 2)),
      row.names = FALSE)
message("Saved: ", output)
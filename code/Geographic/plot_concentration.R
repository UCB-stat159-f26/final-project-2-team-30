library(ggplot2)

areas <- read.csv("outcome/Geographic/area_summary_2024.csv")

# Rank areas separately for calls and stops, then add up their shares
n <- nrow(areas)
concentration <- data.frame(
  rank = rep(0:n, 2),
  share = c(
    0, cumsum(sort(areas$call_pct, decreasing = TRUE)),
    0, cumsum(sort(areas$stop_pct, decreasing = TRUE))
  ),
  series = rep(c("Calls for service", "Police stops"), each = n + 1)
)

p <- ggplot(concentration, aes(rank, share, color = series, linetype = series)) +
  geom_line(linewidth = 1) +
  geom_point(size = 2) +
  scale_color_manual(values = c("Calls for service" = "#0072B2",
                                "Police stops" = "#D55E00")) +
  scale_x_continuous(breaks = 0:n) +
  scale_y_continuous(breaks = seq(0, 100, 20),
                     labels = function(x) paste0(x, "%")) +
  labs(
    title = "Geographic concentration of calls and police stops",
    subtitle = "Berkeley, 2024 | Areas ranked separately for each series",
    x = "Number of highest-volume ZIP areas included",
    y = "Cumulative share of records with a known area",
    color = NULL, linetype = NULL
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom")

ggsave("outcome/Geographic/concentration_2024.png", p,
       width = 8, height = 5, dpi = 300)
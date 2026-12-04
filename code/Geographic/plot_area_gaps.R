library(ggplot2)

areas <- read.csv("outcome/Geographic/area_summary_2024.csv",
                  colClasses = c(area = "character"))

# Order ZIP areas by the difference between stop share and call share
areas$area <- reorder(areas$area, areas$gap_pp)
areas$higher_share <- ifelse(areas$gap_pp > 0, "Police stops", "Calls for service")

p <- ggplot(areas, aes(x = gap_pp, y = area, fill = higher_share)) +
  geom_col(width = 0.7) +
  geom_vline(xintercept = 0, color = "grey30", linewidth = 0.5) +
  scale_fill_manual(values = c("Calls for service" = "#0072B2",
                               "Police stops" = "#D55E00")) +
  labs(
    title = "Where do stop shares and call shares differ most?",
    subtitle = "Berkeley, 2024 | Records with a known ZIP area",
    x = "Stop share minus call share (percentage points)",
    y = "ZIP area",
    fill = "Higher share"
  ) +
  theme_minimal(base_size = 12) +
  theme(legend.position = "bottom",
        panel.grid.major.y = element_blank())
  
ggsave("outcome/Geographic/area_gaps_2024.png", p,
       width = 8, height = 5.5, dpi = 300, bg = "white")
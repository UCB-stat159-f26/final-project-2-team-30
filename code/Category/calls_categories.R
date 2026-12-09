## Question 1: Call Categories in High-Volume Areas
### Which call categories make up a larger share of calls in high-volume areas than they do citywide?

# Load libraries for data preparation and visualization.
library(dplyr)
library(ggplot2)

# Preserve identifiers and ZIP codes as character values.
calls_clean <- read.csv(
	"data/Category/processed/calls_clean.csv",
    colClasses = "character",
    na.strings = "",
    stringsAsFactors = FALSE
)

# Restore the date type after reading the CSV.
calls_clean$date <- as.Date(calls_clean$date)

# Count calls in each recorded ZIP area.
area_counts <- calls_clean |>
	filter(city == "BERKELEY", !is.na(zip_code)) |>
    count(zip_code, name = "total_calls", sort = TRUE)

area_counts

# Define top 3 highest-volume ZIP areas.
high_volume_areas <- head(area_counts, 3)

# Extract the three high-volume ZIP codes.
top3_zip <- high_volume_areas$zip_code
# Count and rank call categories within each high-volume ZIP area.
area_categories <- calls_clean |>
	filter(
		city == "BERKELEY",
        zip_code %in% top3_zip,
        !is.na(category)
  ) |>
	group_by(zip_code, category) |>
    summarise(n = n(), .groups = "drop") |>
    group_by(zip_code) |>
    mutate(percentage = 100*n/sum(n)) |>
    arrange(desc(n),.by_group = TRUE) |>
    ungroup()

# Display the ten most common categories in each ZIP area.
area_categories |>
	group_by(zip_code) |>
    slice_head(n = 10) |>
    print(n = 30)

# Calculate category counts and percentages for the citywide sample.
city_categories <- calls_clean |>
	filter(
		# Make sure there are no NA values in zip_code and 
		# category, and filter the records that are from Berkeley.
		city == "BERKELEY",
        !is.na(zip_code),
        !is.na(category)) |>
	count(category, name = "city_n") |>
	mutate(city_percentage = 100 * city_n / sum(city_n))

# Define top10_categories by using the cleaned dataset and count the 
# number of records in each group of category and get the top 10 categories.
top10_categories <- calls_clean |>
	filter(
		# Make sure there are no NA values in zip_code and 
		# category, and filter the records that are from Berkeley.
		city == "BERKELEY",
        !is.na(zip_code),
        !is.na(category)) |>
	count(category, sort = TRUE) |>
	head(10) |>
	pull(category)

# Combine area and citywide shares, grouping remaining categories as Other.
stacked_data <- bind_rows(
	area_categories |>
	select(zip_code, category, percentage),
	city_categories |>
	transmute(
      zip_code = "Citywide",
      category,
      percentage = city_percentage
    )
) |>
	mutate(
		category = ifelse(
			category %in% top10_categories,
			as.character(category),
			"Other")) |>
	group_by(zip_code, category) |>
	summarise(percentage = sum(percentage), .groups = "drop")

# Keep category order consistent across bars.
stacked_data$category <- factor(
	stacked_data$category,
	levels = c(top10_categories, "Other")
)

# Plot the top ten categories and Other.
call_categories_in_high_volume <- ggplot(
	stacked_data,
	aes(x = zip_code, y = percentage, fill = category)
) + 
	geom_col(width = 0.7) +
    geom_text(
      aes(label = ifelse(
        percentage >= 2,
        sprintf("%.1f%%", percentage),
        ""
      )),
		position = position_stack(vjust = 0.5),
		size = 3
  ) +
	scale_fill_manual(
	  values = setNames(
		  c(hcl.colors(10, "Set 3"), "gray80"),
		  c(top10_categories, "Other")
    )
  ) +
	labs(
	  title = "Call Category Composition in High-Volume Areas",
      subtitle = "Top ten categories citywide and Other",
      x = "ZIP Area / Overall Baseline",
      y = "Share of calls (%)",
      fill = "Call category"
  ) +
	theme_minimal()

call_categories_in_high_volume

# Create the output directory if needed.
dir.create("outcome/Category", showWarnings = FALSE)

# Save the stacked bar chart as a high-resolution PNG.
ggsave(
	filename = "outcome/Category/q1_category_composition.png",
    plot = call_categories_in_high_volume,
    width = 14,
    height = 9,
    units = "in",
    dpi = 300
)
# Question 3: Most frequent charge categories
## Main Research Question: Which charge categories appear most frequently in arrest records, and how does their composition differ across arrest types?
# This Question will be discussed by making 5 plots with corresponding tables. 

# Load libraries for data visualization and summary table generate.
library(dplyr)
library(tidyr)
library(ggplot2)

# Read prepared arrest records.
arrests_clean <- read.csv(
	"data/Category/processed/arrests_clean.csv",
	colClasses = "character",
	na.strings = "",
	stringsAsFactors = FALSE
)

# 1. The charge categories that appear most frequently in Crime Data.

# Split multiple charges and standardize the text in the column called charge_description.
arrest_charges <- arrests_clean |>
    # Filter out the NA values.
    filter(!is.na(charge_description)) |>
    # Separate the charges for better grouping of the dataset and count the charges by ";".
	separate_rows(charge_description, sep = ";") |>
    # Add a new column to record the charges.
    mutate(charge = trimws(charge_description)) |>
    distinct(arrest_id, arrest_type, charge)

# Each accusation appears in the number of arrest records, sorted by quantity and save the table as a separate table in outcome/Category/.
charge_counts <- arrest_charges |>
	count(charge, name = "arrest_count", sort = TRUE)
# Check top 10 charges for making plots showing top 10 charges with their record counts.
top10_charges <- head(charge_counts, 10)

# Plot the ten most frequent individual charges.
arrest_charge_plot <- ggplot(
	top10_charges,
    aes(x = arrest_count, y = reorder(charge, arrest_count))
) +
    geom_col(fill = "#3182BD") +
    geom_text(aes(label = arrest_count), hjust = -0.2) +
    scale_x_continuous(expand = expansion(mult = c(0, 0.15))) +
    labs(
      title = "Ten Most Frequent Charges in Crime Data",
      subtitle = "Each charge is counted once per arrest record",
      x = "Number of arrest records",
      y = NULL
  ) +
	theme_minimal()

arrest_charge_plot

# Save the figure and complete charge counts in outcome/Category/ folder.
dir.create("outcome/Category", showWarnings = FALSE)

ggsave(
	"outcome/Category/q3_top_arrest_charges.png",
    plot = arrest_charge_plot,
    width = 12,
    height = 7,
    dpi = 300
)

write.csv(
	charge_counts,
    "outcome/Category/q3_charge_counts.csv",
    row.names = FALSE
)


# 2. Heatmap showing how charge composition differs across arrest types. Making the table charge_comparison showing the number of records of each charge in each arrest method, the total number of valid samples, and the corresponding percentage.

# Count arrest records with usable charges within each arrest type.
type_totals <- arrest_charges |>
	distinct(arrest_id, arrest_type) |>
    count(arrest_type, name = "total_arrests")

# Count records with charge in top10_charges and aggregate by counts.
charge_comparison <- arrest_charges |>
	filter(charge %in% top10_charges$charge) |>
    count(arrest_type, charge, name = "n") |>
    complete(
      arrest_type=type_totals$arrest_type,
      charge = top10_charges$charge,
      fill = list(n = 0)
  ) |>
    # Join the type_totals table and aggregated counts by 
    # charge type table to better calculate the percentages 
    # in each arrest_type and charge. 
    left_join(type_totals, by = "arrest_type") |>
    mutate(percentage =(100*n)/total_arrests)

# Set the order of charges consistently with the first chart.
charge_comparison$charge <- factor(
    charge_comparison$charge,
    levels = rev(top10_charges$charge)
)

# Compare charge percentages across arrest types.
charge_heatmap <- ggplot(
	charge_comparison,
    aes(x = arrest_type, y = charge, fill = percentage)
) +
	geom_tile(color = "white") +
    geom_text(
      aes(label = sprintf("%.1f%%", percentage)),
      size = 3
  ) + scale_fill_gradient(
		low = "white",
        high = "#3182BD",
        limits = c(0, 100)
  ) +labs(
		title = "Common Charges by Arrest Type",
        subtitle = "Percentage of arrest records with usable charge descriptions",
        x = NULL,
        y = NULL,
        fill = "Records (%)",
        caption = "Records may contain multiple charges; percentages need not sum to 100%."
  ) +
	theme_minimal()

# Save the heatmap and the question supporting numerical results in outcome/Category/ folder.
ggsave(
    "outcome/Category/q3_charges_by_arrest_type.png",
    plot = charge_heatmap,
    width = 13,
    height = 8,
    dpi = 300
)

write.csv(
	charge_comparison,
    "outcome/Category/q3_charge_comparison.csv",
    row.names = FALSE
)

write.csv(
    type_totals,
    "outcome/Category/q3_arrest_type_totals.csv",
    row.names = FALSE
)

# 3. Side-by-side Bar Chart showing the number of distinct charges per arrest record differs across arrest types.

# Count distinct charges in each arrest record.
charges_per_arrest <- arrest_charges |>
	count(arrest_id, arrest_type, name = "charge_count")

# Sort the arrest records by charge_count, group by arrest_type, and calculate the percentage of each charge_group in different arrest types.
charge_distribution <- charges_per_arrest |>
	mutate(
		charge_group = ifelse(
			charge_count >= 3, "3 or more", as.character(charge_count))) |>
    count(arrest_type, charge_group, name = "n") |>
    complete(
      arrest_type,
      charge_group = c("1", "2", "3+"),
      fill = list(n = 0)
    ) |>
    group_by(arrest_type) |>
    mutate(percentage = (100*n) / sum(n)) |>
    ungroup()

# Making bar plot to compare the number of charges across arrest types.
charge_count_plot <- ggplot(
	charge_distribution,
	aes(x = arrest_type, y = percentage, fill = charge_group)
) + geom_col(
	position = position_dodge(width = 0.9)
) + geom_text(
	aes(label = sprintf("%.1f%%", percentage)),
	position = position_dodge(width = 0.9),
	vjust = -0.4,
    size = 3
  ) + scale_y_continuous(
	expand = expansion(mult = c(0, 0.15))
  ) +
	scale_fill_manual(
		values = c("1" = "#A6CEE3", "2" = "#3182BD", "3+" = "#08519C")
  ) + labs(
		title = "Number of Charges per Arrest Record",
        subtitle = "Records with usable charge descriptions only",
        x = NULL,
        y = "Share within arrest type (%)",
        fill = "Distinct charges"
  ) +
	theme_minimal()

# Save the figure and numerical results.
ggsave(
	"outcome/Category/q3_charge_count_distribution.png",
    plot = charge_count_plot,
    width = 11,
    height = 7,
    dpi = 300
)

write.csv(
	charge_distribution,
	"outcome/Category/q3_charge_count_distribution.csv",
	row.names = FALSE
)

# 4. Box Plot

# Show the distribution of distinct charge counts by arrest type.
charge_boxplot <- ggplot(
	charges_per_arrest,
    aes(x = arrest_type, y = charge_count)
) +
    geom_boxplot(
      width = 0.5,
      fill = "#A6CEE3",
      outlier.shape = NA
  ) +
	geom_point(
      position = position_jitter(width = 0.12, height = 0, seed = 159),
      alpha = 0.5,
      size = 2
  ) +
	labs(
      title = "Distribution of Charge Counts by Arrest Type",
      subtitle = "Each point represents one arrest record with usable charges",
      x = NULL,
      y = "Number of distinct charges"
  ) +
    theme_minimal()

print(charge_boxplot)

# Save the figure in the outcome/Category/ folder.
ggsave(
    "outcome/Category/q3_charge_count_boxplot.png",
    plot = charge_boxplot,
    width = 11,
    height = 7,
    dpi = 300
)

# Summarize charge counts within each arrest type by using each arrest_type group's mean, median, and max and do comparison.
charge_summary <- charges_per_arrest |>
	group_by(arrest_type) |>
    summarise(
      records = n(),
      median_charges = median(charge_count),
      mean_charges = mean(charge_count),
      max_charges = max(charge_count),
      .groups = "drop"
	)

charge_summary

write.csv(
    charge_summary,
    "outcome/Category/q3_charge_count_summary.csv",
    row.names = FALSE
)

# 5. Bar Plot showing the comparison of the number of arrest records with usable charge descriptions included in each arrest type.

# Display the sample size used for each arrest type.
sample_size_plot <- ggplot(
	type_totals,
    aes(
      x = total_arrests,
      y = reorder(arrest_type, total_arrests)
	)
) +
	geom_col(fill = "#3182BD") +
	geom_text(
		aes(label = total_arrests),
        hjust = -0.2) +
	scale_x_continuous(
		expand = expansion(mult = c(0, 0.15))
	) +
	labs(
		title = "Analysis Sample Size by Arrest Type",
        subtitle = "Records with usable charge descriptions",
        x = "Number of arrest records",
        y = NULL
	) +
	theme_minimal()

# Check the Bar Plot.
print(sample_size_plot)

# Save the sample-size chart.
ggsave(
    "outcome/Category/q3_sample_size_by_arrest_type.png",
    plot = sample_size_plot,
    width = 10,
    height = 5,
    dpi = 300
)
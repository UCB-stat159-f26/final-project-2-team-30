## Question 2: Whether the most highest category remained highest when common call category is excluded.
### Do the areas with the highest shares of calls remain prominent after the most common call category is excluded?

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
# Find the most common category citywide
most_common_category <- calls_clean |>
	filter(
		# Make sure there are no NA values in zip_code and 
		# category, and filter the records that are from Berkeley.
		city == "BERKELEY",
        !is.na(zip_code),
        !is.na(category)
  )|>
    # Identify the most common category across the full analysis sample.
    count(category, sort = TRUE) |>
    head(1) |>
    pull(category)
# Check the most_common_category table.
most_common_category

# Calculate area counts, shares, and ranks before exclusion.
before <- calls_clean |>
    # Make sure there are no NA values in zip_code and category, and filter
    # the records are from Berkeley.
	filter(
		city == "BERKELEY",
        !is.na(zip_code),
        !is.na(category)
  )|>
	# Group the records by zip_codes, and calculate the shares 
    # and rank before exclusion.
	count(zip_code, name = "calls_before") |>
	mutate(
		share_before = (100*calls_before)/sum(calls_before),
		rank_before = min_rank(desc(calls_before))
  )

# Calculate the same measures after excluding the most common category.
after <- calls_clean |>
    # Make sure there are no NA values in zip_code and category, and filter
    # the records are from Berkeley
	filter(
		city == "BERKELEY",
        !is.na(zip_code),
        !is.na(category)
	)|>
	# Filter out the records with category in most_common_category as 
    # the calls_after and aggregate the number of records by grouping 
    # in zip_code.
	filter(category != most_common_category) |>
    count(zip_code, name = "calls_after")

# Combine results and retain areas with zero remaining calls.
q2_results <- before |>
	left_join(after, by = "zip_code") |>
	mutate(
		# Calculate the calls and share after exclusion, and share 
		# change and rank change between the two stages including after
		# excluding the most common category and before excluding the most
		# common category.
		calls_after = coalesce(calls_after, 0L),
        share_after = (100*calls_after)/sum(calls_after),
        rank_after = min_rank(desc(calls_after)),
        share_change = share_after - share_before,
        rank_change = rank_before - rank_after
	) |>
	arrange(rank_before)

# Binding the rows in Before and After tables to prepare before-and-after shares for plotting.
q2_plot_data <- bind_rows(
	q2_results |>
	transmute(zip_code, period = "Before", share = share_before),
	q2_results |>
	transmute(zip_code, period = "After", share = share_after)
)

# Display areas in their original volume ranking (Convenient for showing in the graph and comparison).

# Display the regions based on their original call volume rankings.
q2_plot_data$zip_code <- factor(
	q2_plot_data$zip_code,
	levels = rev(q2_results$zip_code)
)
# Fixed the order of Before and After. 
q2_plot_data$period <- factor(
	q2_plot_data$period,
    levels = c("Before", "After")
)

# Making the bar plot to compare area shares before and after category exclusion.
q2_plot <- ggplot(
	q2_plot_data,
    aes(x = share, y = zip_code, fill = period)
) +
	geom_col(position = "dodge") +
	labs(
		title = "Do High-Volume Areas Remain Prominent?",
        subtitle = paste("Excluded category:", most_common_category),
        x = "Share of analysis-sample calls (%)",
        y = "Recorded ZIP code",
        fill = NULL
  ) +
	scale_fill_manual(values = c("Before" = "#3182BD", "After" = "#FDAE6B")) +
	theme_minimal()

# Check whether the original top-three areas remain highly ranked by making its table and better used for making website. 
q2_results |>
	filter(rank_before <= 3) |>
	select(
		zip_code, share_before, share_after,
        rank_before, rank_after, share_change
  )

# Save the figure and numerical results in outputs.
ggsave(
	"outcome/Category/q2_area_shares_before_after.png",
    plot = q2_plot,
    width = 10,
    height = 7,
    dpi = 300
)

write.csv(
    q2_results,
    "outcome/Category/q2_area_comparison.csv",
    row.names = FALSE
)
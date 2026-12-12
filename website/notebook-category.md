---
title: "Part C Output — Incident Categories"
kernelspec:
  name: ir
  display_name: R
  language: R
---

## 1. Introduction

Examine call category composition in high-volume areas, geographic prominence after excluding the most frequent category, and charge patterns across arrest types.

Run cells in order in a connected R session. Tables and figures below are generated during execution; previews omit identifiers and precise locations. The original scripts may write output files.

## 2. Data Preparation

### 2.1 Imports and Load Data

```{code-cell} r
:tags: [hide-input]

# Website execution setup (added; original analysis code is unchanged).
repo_root <- normalizePath(getwd(), mustWork = TRUE)
while (!file.exists(file.path(repo_root, "myst.yml")) ||
       !dir.exists(file.path(repo_root, "data"))) {
  parent <- dirname(repo_root)
  if (identical(parent, repo_root)) stop("Open this notebook from the project repository.")
  repo_root <- parent
}
setwd(repo_root)

source("website/assets/notebook-display.R")
```

```{code-cell} r
:tags: [hide-input]

# Preserve the original Category QMD working directory.
setwd(file.path(repo_root, "code/Category"))

# Read the original Calls data.
calls <- read.csv(
  "../../data/Category/raw/callsforservice_pst_15-19.csv",
  check.names = FALSE
)

# Read the original Arrests data.
arrests <- read.csv(
  "../../data/Category/raw/Arrests_Log.csv",
  check.names = FALSE,
  colClasses = "character",
  stringsAsFactors = FALSE
)

# Website-only output (added).
show_table(data.frame(Dataset = c("Calls for Service", "Arrests"), Rows = c(nrow(calls), nrow(arrests)), Columns = c(ncol(calls), ncol(arrests))))
show_preview(calls, c("Call Type", "Source", "Priority", "City"), "Calls: selected non-identifying fields")
show_preview(arrests, c("Arrest_Type", "Statute_Type"), "Arrests: selected non-identifying fields")
```

### 2.2 Data Inspection and Cleaning

```{code-cell} r
:tags: [hide-input]

# Inspect dimensions, variable names, example records, and data types.

# calls dataset
invisible(capture.output(dim(calls)))
invisible(capture.output(names(calls)))
invisible(capture.output(head(calls, 3)))
invisible(capture.output(str(calls)))

# arrest dataset
invisible(capture.output(dim(arrests)))
invisible(capture.output(names(arrests)))
invisible(capture.output(str(arrests)))

# Website-only output (added).
show_table(data.frame(Variable = names(calls), Type = vapply(calls, function(x) paste(class(x), collapse = "/"), character(1))), caption = "Calls variable schema")
show_table(data.frame(Variable = names(arrests), Type = vapply(arrests, function(x) paste(class(x), collapse = "/"), character(1))), caption = "Arrests variable schema")
```

```{code-cell} r
:tags: [hide-input]

# Extract the calendar date as recorded in the original timestamp.
# This preserves its displayed local date without changing time zones.

call_dates <- as.Date(
  substr(calls[["CreateDatetime"]], 1, 10),
  format = "%Y-%m-%d"
)

# Extract the date as displayed in the original dataset.
arrest_dates <- as.Date(
  substr(arrests[["Date_and_Time"]], 1, 10),
  format = "%Y/%m/%d"
)

# Website-only output (added).
show_table(data.frame(Dataset = c("Calls", "Arrests"), First = c(as.character(min(call_dates, na.rm = TRUE)), as.character(min(arrest_dates, na.rm = TRUE))), Last = c(as.character(max(call_dates, na.rm = TRUE)), as.character(max(arrest_dates, na.rm = TRUE)))))
```

```{code-cell} r
:tags: [hide-input]

# Count missing or unparseable dates.
invisible(capture.output(sum(is.na(call_dates))))
invisible(capture.output(sum(is.na(arrest_dates))))

# Website-only output (added).
show_table(data.frame(Dataset = c("Calls", "Arrests"), Invalid_dates = c(sum(is.na(call_dates)), sum(is.na(arrest_dates)))))
```

```{code-cell} r
:tags: [hide-input]

# Display the earliest and latest valid dates.
invisible(capture.output(range(call_dates, na.rm = TRUE)))

# Count records by year and month to check temporal coverage.
invisible(capture.output(table(format(call_dates, "%Y"))))
invisible(capture.output(table(format(call_dates, "%Y-%m"))))

# Check for original timestamps that couldn't be included.
invisible(capture.output(table(arrests[["Date_and_Time"]][is.na(arrest_dates)])))

# Display the date range and record counts by year and month.
invisible(capture.output(range(arrest_dates, na.rm = TRUE)))
invisible(capture.output(table(format(arrest_dates, "%Y"))))
invisible(capture.output(table(format(arrest_dates, "%Y-%m"))))

# Website-only output (added).
show_counts(table(format(call_dates, "%Y")), "Calls by year")
show_counts(table(format(call_dates, "%Y-%m")), "Calls by month")
show_counts(table(format(arrest_dates, "%Y")), "Arrests by year")
show_counts(table(format(arrest_dates, "%Y-%m")), "Arrests by month")
```

```{code-cell} r
:tags: [hide-input]

# Calls records.
# Count and remove duplicate Calls records.
invisible(sum(duplicated(calls)))
calls_unique <- calls[!duplicated(calls), ]

# Website-only output (added).
show_table(data.frame(Raw = nrow(calls), Unique = nrow(calls_unique), Duplicate = sum(duplicated(calls))))
```

```{code-cell} r
:tags: [hide-input]

# Arrests dataset.
# Count and remove exact duplicate rows.
invisible(sum(duplicated(arrests)))
arrests_unique <- arrests[!duplicated(arrests), ]

# Website-only output (added).
show_table(data.frame(Raw = nrow(arrests), Unique = nrow(arrests_unique), Duplicate = sum(duplicated(arrests))))
```

```{code-cell} r
:tags: [hide-input]

# Select the variables needed for the three research questions.
calls_clean <- data.frame(
    # Use trimws R function to delete the spaces before and after the column names.
    incident_id = trimws(as.character(calls[["Incident Number"]])),
    date = as.Date(
    substr(calls[["CreateDatetime"]], 1, 10),
    format = "%Y-%m-%d"
  ),
  category = trimws(as.character(calls[["Call Type"]])),
  source = trimws(as.character(calls[["Source"]])),
  city = toupper(trimws(as.character(calls[["City"]]))),
  zip_code = trimws(as.character(calls[["ZIP Code"]])),
  stringsAsFactors = FALSE
)

arrests_clean <- data.frame(
  arrest_id = trimws(arrests_unique[["Arrest_Number"]]),
  case_id = trimws(arrests_unique[["Case_Number"]]),
  timestamp_original = trimws(arrests_unique[["Date_and_Time"]]),
  arrest_type = trimws(arrests_unique[["Arrest_Type"]]),
  statute = trimws(arrests_unique[["Statute"]]),
  charge_description = trimws(arrests_unique[["Statute_Description"]]),
  statute_type = trimws(arrests_unique[["Statute_Type"]]),
  stringsAsFactors = FALSE
)

# Website-only output (added).
```

```{code-cell} r
:tags: [hide-input]

# Change the blank values in text_columns into missing values.
text_columns <- c(
  "incident_id", "category", "source", "city", "zip_code"
)
# Iterate the calls_clean's columns to convert the empty values into NA.
for (column in text_columns) {
  calls_clean[[column]][calls_clean[[column]] == ""] <- NA_character_
}

# # Iterate the arrests_clean's columns to convert the empty values into NA
for (column in names(arrests_clean)) {
  arrests_clean[[column]][
    !is.na(arrests_clean[[column]]) & arrests_clean[[column]] == ""
  ] <- NA_character_
}

# Add Calls dataset the column "year".
calls_clean$year <- as.integer(format(calls_clean$date, "%Y"))

# Add Arrests dataset the columns "date" and "year".
arrests_clean$date <- as.Date(
  substr(arrests_clean$timestamp_original, 1, 10),
  format = "%Y/%m/%d"
)

arrests_clean$year <- as.integer(format(arrests_clean$date, "%Y"))

# Website-only output (added).
```

### 2.3 Cleaned Dataset Preview

```{code-cell} r
:tags: [hide-input]

# Inspect missing values.
invisible(capture.output(colSums(is.na(calls_clean))))
invisible(capture.output(colSums(is.na(arrests_clean))))

# Preview the prepared data.
invisible(capture.output(head(calls_clean)))
invisible(capture.output(head(arrests_clean)))

# Website-only output (added).
show_missing(calls_clean, "Calls missing values")
show_missing(arrests_clean, "Arrests missing values")
show_preview(calls_clean, c("category", "source", "city", "year"), "Calls preview")
show_preview(arrests_clean, c("arrest_type", "statute_type", "year"), "Arrests preview")
```

```{code-cell} r
:tags: [hide-input]

# Save the cleaned calls dataset.
write.csv(
  calls_clean,
  "../../data/Category/processed/calls_clean.csv",
  row.names = FALSE,
  na = ""
)

# Save the cleaned crime dataset.
write.csv(
  arrests_clean,
  "../../data/Category/processed/arrests_clean.csv",
  row.names = FALSE,
  na = ""
)

# Website-only output (added).
```

```{code-cell} r
:tags: [hide-input]

setwd(repo_root)

#| label: setup
#| include: false

# Render with --execute-dir report/Category.
# R calculations will then use the repository root.
# Find the project root.
if (file.exists("code/Category/analysis_functions.R")) {
  project_root <- normalizePath(".")
} else if (file.exists("../../code/Category/analysis_functions.R")) {
  project_root <- normalizePath("../..")
} else {
  stop("Cannot find the project files.")
}

knitr::opts_knit$set(root.dir = project_root)

suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(tidyr))
suppressPackageStartupMessages(library(ggplot2))

suppressPackageStartupMessages(source(file.path(
  project_root,
  "code/Category/analysis_functions.R"
)))
```

```{code-cell} r
:tags: [hide-input]

#| label: load-prepared-data

calls_clean <- read.csv(
  file.path(
    project_root,
    "data/Category/processed/calls_clean.csv"
  ),
  colClasses = "character",
  na.strings = "",
  stringsAsFactors = FALSE
)

arrests_clean <- read.csv(
  file.path(
    project_root,
    "data/Category/processed/arrests_clean.csv"
  ),
  colClasses = "character",
  na.strings = "",
  stringsAsFactors = FALSE
)

calls_clean$date <- as.Date(calls_clean$date)

dataset_overview <- data.frame(
  Dataset = c("Calls for Service", "Arrests"),
  Records = c(nrow(calls_clean), nrow(arrests_clean)),
  Variables = c(ncol(calls_clean), ncol(arrests_clean))
)

show_table(
  dataset_overview,
  caption = "Dimensions of the prepared datasets."
)
```

### Analytical samples

```{code-cell} r
:tags: [hide-input]

#| label: define-calls-samples

city_calls <- calls_clean |>
  filter(city == "BERKELEY")

area_selection_calls <- city_calls |>
  filter(!is.na(zip_code))

eligible_calls <- area_selection_calls |>
  filter(!is.na(category))

calls_sample_audit <- data.frame(
  Stage = c(
    "Prepared Calls",
    "Berkeley-labeled records",
    "Known ZIP: area-selection sample",
    "Known ZIP and category: category-analysis sample"
  ),
  Records = c(
    nrow(calls_clean),
    nrow(city_calls),
    nrow(area_selection_calls),
    nrow(eligible_calls)
  )
)

show_table(
  calls_sample_audit,
  caption = "Construction of the Calls analytical samples."
)
```

```{code-cell} r
:tags: [hide-input]

#| label: define-arrests-sample

eligible_arrests <- arrests_clean |>
  filter(
    !is.na(charge_description),
    nzchar(trimws(charge_description))
  )

arrests_sample_audit <- data.frame(
  Stage = c(
    "Prepared Arrests",
    "Records with usable charge descriptions",
    "Records excluded for missing or blank descriptions"
  ),
  Records = c(
    nrow(arrests_clean),
    nrow(eligible_arrests),
    nrow(arrests_clean) - nrow(eligible_arrests)
  )
)

show_table(
  arrests_sample_audit,
  caption = "Construction of the arrest-charge analytical sample."
)

show_table(
  eligible_arrests |>
    count(arrest_type, name = "records", sort = TRUE),
  caption = "Eligible arrest records by recorded arrest type."
)
```

## 3. C1 — Call Category Composition

### 3.1 Identify High-Volume Areas

```{code-cell} r
:tags: [hide-input]

#| label: q1-select-areas

area_counts <- area_selection_calls |>
  count(
    zip_code,
    name = "total_calls",
    sort = TRUE
  )

top3_zip <- head(area_counts$zip_code, 3)

show_table(
  head(area_counts, 10),
  caption = "Ten ZIP areas with the most records in the area-selection sample."
)
```

### 3.2 Calculate Category Composition and Visualize

$$p_{i,c}=100n_{i,c}/N_i$$

```{code-cell} r
:tags: [hide-input]

## Question 1: Call Categories in High-Volume Areas
### Which call categories make up a larger share of calls in high-volume areas than they do citywide?

# Load libraries for data preparation and visualization.
suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(ggplot2))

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

invisible(area_counts)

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
    show_table(caption = "Ten most frequent categories in each selected ZIP")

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

invisible(call_categories_in_high_volume)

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

# Website-only output (added).
show_table(stacked_data, caption = "Shares used in the stacked bar chart")
IRdisplay::display_png(file = "outcome/Category/q1_category_composition.png")
```

```{code-cell} r
:tags: [hide-input]

#| label: q1-category-differences

q1_comparison <- area_categories |>
  select(zip_code, category, n) |>
  tidyr::complete(
    zip_code = top3_zip,
    category = city_categories$category,
    fill = list(n = 0L)
  ) |>
  group_by(zip_code) |>
  mutate(
    percentage = 100 * n / sum(n)
  ) |>
  ungroup() |>
  left_join(city_categories, by = "category") |>
  mutate(
    difference_pp = percentage - city_percentage
  )

q1_largest_differences <- q1_comparison |>
  filter(difference_pp > 0) |>
  group_by(zip_code) |>
  slice_max(
    difference_pp,
    n = 5,
    with_ties = FALSE
  ) |>
  ungroup() |>
  select(
    zip_code,
    category,
    percentage,
    city_percentage,
    difference_pp
  )

show_table(
  q1_largest_differences,
  digits = 2,
  caption = "Five largest positive category-share differences within each selected ZIP."
)
```

## 4. C2 — Geographic Prominence after Exclusion

### 4.1 Identify the Category to Exclude

```{code-cell} r
:tags: [hide-input]

#| label: q2-select-category

q2_category_counts <- eligible_calls |>
  count(category, name = "records", sort = TRUE)

most_common_category <- q2_category_counts$category[1]

show_table(
  head(q2_category_counts, 1),
  caption = "Most common category selected for exclusion."
)
```

### 4.2 Recalculate Shares and Rankings and Visualize

$$\Delta Share_i=Share_{i,after}-Share_{i,before}$$

```{code-cell} r
:tags: [hide-input]

## Question 2: Whether the most highest category remained highest when common call category is excluded.
### Do the areas with the highest shares of calls remain prominent after the most common call category is excluded?

# Load libraries for data preparation and visualization.
suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(ggplot2))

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
invisible(most_common_category)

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
  ) |>
    show_table(caption = "Original top-three ZIP areas")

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

# Website-only output (added).
show_table(q2_results, caption = "Before-and-after area shares and ranks")
IRdisplay::display_png(file = "outcome/Category/q2_area_shares_before_after.png")
```

## 5. C3 — Arrest Charge Patterns

### 5.1 Prepare Arrest Charges

```{code-cell} r
:tags: [hide-input]

#| label: q3-prepare-charges

arrest_charges <- split_arrest_charges(eligible_arrests)

stopifnot(
  nrow(arrest_charges) > 0,
  !anyNA(
    arrest_charges[c("arrest_id", "arrest_type", "charge")]
  ),
  !anyDuplicated(
    arrest_charges[c("arrest_id", "arrest_type", "charge")]
  ),
  all(nzchar(arrest_charges$charge))
)

charge_processing_summary <- data.frame(
  Measure = c(
    "Records with usable charge descriptions",
    "Records represented after charge splitting",
    "Distinct record-charge combinations"
  ),
  Count = c(
    nrow(eligible_arrests),
    nrow(distinct(arrest_charges, arrest_id, arrest_type)),
    nrow(arrest_charges)
  )
)

show_table(
  charge_processing_summary,
  caption = "Summary of arrest-charge processing."
)
```

### 5.2 Most Frequent Charges

```{code-cell} r
:tags: [hide-input]

# Question 3: Most frequent charge categories
## Main Research Question: Which charge categories appear most frequently in arrest records, and how does their composition differ across arrest types?
# This Question will be discussed by making 5 plots with corresponding tables. 

# Load libraries for data visualization and summary table generate.
suppressPackageStartupMessages(library(dplyr))
suppressPackageStartupMessages(library(tidyr))
suppressPackageStartupMessages(library(ggplot2))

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

invisible(arrest_charge_plot)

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

# Website-only output (added).
show_table(top10_charges, caption = "Top ten charges")
IRdisplay::display_png(file = "outcome/Category/q3_top_arrest_charges.png")
```

### 5.3 Charges by Arrest Type

$$p_{t,c}=100n_{t,c}/N_t$$

```{code-cell} r
:tags: [hide-input]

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

# Website-only output (added).
show_table(charge_comparison, caption = "Charge composition by arrest type")
IRdisplay::display_png(file = "outcome/Category/q3_charges_by_arrest_type.png")
```

### 5.4 Charge Count Distribution

```{code-cell} r
:tags: [hide-input]

# 3. Side-by-side Bar Chart showing the number of distinct charges per arrest record differs across arrest types.

# Count distinct charges in each arrest record.
charges_per_arrest <- arrest_charges |>
	count(arrest_id, arrest_type, name = "charge_count")

# Sort the arrest records by charge_count, group by arrest_type, and calculate the percentage of each charge_group in different arrest types.
charge_distribution <- charges_per_arrest |>
	mutate(
		charge_group = ifelse(
			charge_count >= 3, "3+", as.character(charge_count))) |>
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

# Website-only output (added).
show_table(charge_distribution, caption = "Charge-count group percentages")
IRdisplay::display_png(file = "outcome/Category/q3_charge_count_distribution.png")
```

### 5.5 Charge Count Summary

```{code-cell} r
:tags: [hide-input]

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

invisible(charge_boxplot) # Website: display saved PNG below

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

invisible(charge_summary)

write.csv(
    charge_summary,
    "outcome/Category/q3_charge_count_summary.csv",
    row.names = FALSE
)

# Website-only output (added).
show_table(charge_summary, caption = "Charge count summary")
IRdisplay::display_png(file = "outcome/Category/q3_charge_count_boxplot.png")
```

### 5.6 Sample Size Comparison

```{code-cell} r
:tags: [hide-input]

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
invisible(sample_size_plot) # Website: display saved PNG below

# Save the sample-size chart.
ggsave(
    "outcome/Category/q3_sample_size_by_arrest_type.png",
    plot = sample_size_plot,
    width = 10,
    height = 5,
    dpi = 300
)

# Website-only output (added).
show_table(type_totals, caption = "Arrest sample sizes")
IRdisplay::display_png(file = "outcome/Category/q3_sample_size_by_arrest_type.png")
```

## Conclusion

High-volume areas had different category mixtures, and their leading ranks persisted after excluding the most common category. The separate arrest analysis showed differences in charge descriptions and counts across arrest types.

For detailed findings, interpretation, and limitations, see the [Research Analysis](category.md).


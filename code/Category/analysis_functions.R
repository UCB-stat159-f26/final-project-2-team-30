# Calculate category shares within each ZIP area.
# Input: data frame with city, zip_code, and category columns.
# Output: data frame with ZIP, category, count, and percentage.
category_shares <- function(data) {
	data |>
    dplyr::filter(
      city == "BERKELEY",
      !is.na(zip_code),
      !is.na(category)
    ) |>
    dplyr::count(zip_code, category, name = "n") |>
    dplyr::group_by(zip_code) |>
    dplyr::mutate(percentage = 100 * n / sum(n)) |>
    dplyr::ungroup()
}


# Compare ZIP shares before and after excluding a category.
# Inputs: calls data frame; excluded_category as one character value.
# Output: data frame with counts, shares, ranks, and share changes.
compare_area_shares <- function(data, excluded_category) {
	sample <- data |>
    dplyr::filter(
      city == "BERKELEY",
      !is.na(zip_code),
      !is.na(category)
    )
	before <- sample |>
    dplyr::count(zip_code, name = "calls_before") |>
    dplyr::mutate(
      share_before = 100 * calls_before / sum(calls_before),
      rank_before = dplyr::min_rank(dplyr::desc(calls_before))
    )
after <- sample |>
    dplyr::filter(category != excluded_category) |>
    dplyr::count(zip_code, name = "calls_after")

  # Shares are undefined if no calls remain.
  if (nrow(after) == 0) {
    stop("No calls remain after exclusion.")
  } 
	before |>
    dplyr::left_join(after, by = "zip_code") |>
    dplyr::mutate(
      calls_after = dplyr::coalesce(calls_after, 0L),
      share_after = 100 * calls_after / sum(calls_after),
      rank_after = dplyr::min_rank(dplyr::desc(calls_after)),
      share_change = share_after - share_before,
      rank_change = rank_before - rank_after
    ) |>
    dplyr::arrange(rank_before)
}


# Split descriptions into distinct charges per arrest record.
# Input: data frame with arrest_id, arrest_type, charge_description.
# Output: data frame with arrest_id, arrest_type, and charge.
split_arrest_charges <- function(data) {
	data |>
	dplyr::filter(!is.na(charge_description)) |>
    tidyr::separate_rows(charge_description, sep = ";") |>
    dplyr::mutate(charge = trimws(charge_description)) |>
    dplyr::filter(charge != "") |>
    dplyr::distinct(arrest_id, arrest_type, charge)
}


# Calculate the distribution of distinct charge counts.
# Input: distinct charges returned by split_arrest_charges().
# Output: counts and percentages for groups 1, 2, and 3+ by type.
charge_count_distribution <- function(data) {
	data |>
	dplyr::distinct(arrest_id, arrest_type, charge) |>
    dplyr::count(arrest_id, arrest_type, name = "charge_count") |>
    dplyr::mutate(
      charge_group = ifelse(
        charge_count >= 3, "3+", as.character(charge_count)
      )
    ) |>
    dplyr::count(arrest_type, charge_group, name = "n") |>
    tidyr::complete(
      arrest_type,
      charge_group = c("1", "2", "3+"),
      fill = list(n = 0L)
    ) |>
    dplyr::group_by(arrest_type) |>
    dplyr::mutate(percentage =(100*n)/sum(n)) |>
    dplyr::ungroup()
}

# Test the reusable functions for the geographic sensitivity analysis.
# Run from the project root with:
# Rscript tests/Geographic/test_sensitivity_helpers.R

source("code/Geographic/sensitivity_helpers.R")

# Test 1: Check the top-three share and HHI.
areas <- c(rep("A", 4), rep("B", 3), rep("C", 2), "D")
result <- concentration(areas)

stopifnot(
  isTRUE(all.equal(unname(result["top3_pct"]), 90)),
  isTRUE(all.equal(unname(result["hhi"]), 0.30))
)

# Test 2: Input order should not affect concentration.
reversed <- concentration(rev(areas))
stopifnot(isTRUE(all.equal(result, reversed)))

# Test 3: Check concentration with only one or two areas.
single <- concentration(rep("A", 5))
two <- concentration(c("A", "A", "B", "B"))

stopifnot(
  isTRUE(all.equal(unname(single["top3_pct"]), 100)),
  isTRUE(all.equal(unname(single["hhi"]), 1)),
  isTRUE(all.equal(unname(two["top3_pct"]), 100)),
  isTRUE(all.equal(unname(two["hhi"]), 0.5))
)

# Test 4: Check geographic gaps with known counts.
calls <- c(
  rep("94704", 5),
  rep("94703", 3),
  rep("94702", 2)
)

stops <- c(
  "94704",
  rep("94703", 2),
  rep("94702", 4),
  rep("94720", 3)
)

gaps <- area_gaps(calls, stops)

# Expected gaps:
# 94704: 10% stops - 50% calls = -40 pp
# 94703: 20% stops - 30% calls = -10 pp
# 94702: 40% stops - 20% calls = +20 pp
# 94720: 30% stops -  0% calls = +30 pp

codes <- c("94704", "94703", "94702", "94720")
expected_gaps <- c(-40, -10, 20, 30)
index <- match(codes, gaps$area)

stopifnot(
  nrow(gaps) == 4,
  !anyNA(index),
  isTRUE(all.equal(gaps$gap_pp[index], expected_gaps)),
  sum(gaps$calls) == length(calls),
  sum(gaps$stops) == length(stops)
)

# Test 5: Keep areas that have stops but no calls.
stopifnot(
  gaps$calls[gaps$area == "94720"] == 0,
  gaps$stops[gaps$area == "94720"] == 3
)

# Test 6: Areas should be sorted by absolute gap.
stopifnot(
  identical(
    as.character(gaps$area),
    c("94704", "94720", "94702", "94703")
  )
)

# Test 7: Both sets of shares should sum to 100%.
stopifnot(
  isTRUE(all.equal(sum(gaps$call_pct), 100)),
  isTRUE(all.equal(sum(gaps$stop_pct), 100)),
  isTRUE(all.equal(sum(gaps$gap_pp), 0))
)

# Test 8: Input order should not change the geographic gaps.
reversed_gaps <- area_gaps(rev(calls), rev(stops))

stopifnot(
  isTRUE(all.equal(gaps$gap_pp, reversed_gaps$gap_pp)),
  identical(as.character(gaps$area),
            as.character(reversed_gaps$area))
)

cat("All geographic sensitivity helper tests passed.\n")


# Test 9: Invalid inputs should produce meaningful errors.

#' Check that an expression raises the expected error.
#'
#' @param expr Expression expected to fail.
#' @param message Text expected in the error message.
#' @return Stops the test if the expected error is not raised.
expect_error <- function(expr, message) {
  error <- tryCatch(
    {
      force(expr)
      NULL
    },
    error = function(e) conditionMessage(e)
  )

  stopifnot(
    is.character(error),
    length(error) == 1L,
    grepl(message, error, fixed = TRUE)
  )
}

# Check invalid concentration inputs.
expect_error(concentration(character(0)), "areas must contain")
expect_error(concentration(c("94704", NA_character_)), "areas must contain")
expect_error(concentration(c("94704", "")), "areas must contain")
expect_error(concentration(c("94704", "   ")), "areas must contain")
expect_error(concentration(c(1, 2, 3)), "areas must contain")

# Check invalid calls in area_gaps().
expect_error(area_gaps(character(0), "94704"), "selected must contain")
expect_error(area_gaps(c("94704", NA_character_), "94704"),
             "selected must contain")
expect_error(area_gaps(c("94704", ""), "94704"),
             "selected must contain")

# Check invalid stops in area_gaps().
expect_error(area_gaps("94704", character(0)), "stops must contain")
expect_error(area_gaps("94704", c("94704", NA_character_)),
             "stops must contain")
expect_error(area_gaps("94704", c("94704", "   ")),
             "stops must contain")
expect_error(area_gaps("94704", c(1, 2, 3)), "stops must contain")

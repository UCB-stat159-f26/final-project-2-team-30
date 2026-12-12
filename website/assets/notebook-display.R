# Website-only display utilities; no analytical data are modified.
show_table <- function(data, n = 5, digits = 5, caption = NULL) {
  data <- as.data.frame(data)

  total_rows <- nrow(data)
  total_cols <- ncol(data)

  if (is.null(n)) n <- 5
  data <- head(data, min(n, 5))

  html <- knitr::kable(
    data,
    format = "html",
    digits = digits,
    row.names = FALSE,
    caption = caption,
    escape = TRUE
  )

  IRdisplay::display_html(
    paste0(
      '<div class="notebook-table">',
      paste(as.character(html), collapse = "\n"),
      '<p style="font-size: 0.85em; color: #666;">',
      'Showing ', nrow(data), ' of ', total_rows,
      ' rows &times; ', total_cols, ' columns',
      '</p>',
      '</div>'
    )
  )

  invisible(NULL)
}
show_preview <- function(data, columns, caption) {
  show_table(data[, intersect(columns, names(data)), drop = FALSE],
             n = 5, caption = caption)
}
show_dims <- function(..., labels) {
  datasets <- list(...)
  show_table(data.frame(Dataset = labels,
    Rows = vapply(datasets, nrow, integer(1)),
    Columns = vapply(datasets, ncol, integer(1))))
}
show_counts <- function(x, caption = NULL, n = NULL) {
  if (is.table(x)) {
    result <- as.data.frame(x, stringsAsFactors = FALSE)
    if (ncol(result) == 2L) names(result) <- c("Value", "Records")
  } else {
    result <- data.frame(Value = names(x), Records = as.vector(x))
  }
  show_table(result, n = n, caption = caption)
}
show_missing <- function(x, caption = NULL) {
  show_table(data.frame(Variable = names(x), Missing = colSums(is.na(x))),
             caption = caption)
}

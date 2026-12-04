test_that("arrange_alphanum sorts alphanumerically, including inline data", {
  skip_if_not_installed("gtools")
  out <- arrange_alphanum(tibble::tibble(v = c("A10", "A2", "A1")), v)
  expect_identical(out$v, c("A1", "A2", "A10"))
  df <- data.frame(v = c("A2", "A10", "A1"), stringsAsFactors = FALSE)
  expect_identical(
    arrange_alphanum(df, v, desc = TRUE)$v, c("A10", "A2", "A1"))
  expect_error(arrange_alphanum(list(v = 1L), v), "valid dataframe")
})

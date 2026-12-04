test_that("add_missing_columns accepts bare names and strings", {
  df <- data.frame(a = 1L)
  out <- add_missing_columns(df, NA_character_, b, "c", a)
  expect_named(out, c("a", "b", "c"))
  expect_identical(out$b, NA_character_)
  expect_named(add_missing_columns(df, 0L, filter), c("a", "filter"))
})

test_that("add_missing_columns uses character variables from the caller", {
  df <- data.frame(a = 1L)
  new_cols <- c("x", "y")
  expect_named(add_missing_columns(df, NA_real_, new_cols), c("a", "x", "y"))
  expect_named(
    df %>% add_missing_columns(0L, new_cols), # nolint: one_call_pipe_linter.
    c("a", "x", "y"))

  f <- function(data) {
    local_cols <- "z"
    add_missing_columns(data, NA, local_cols)
  }
  expect_named(f(df), c("a", "z"))
  expect_error(add_missing_columns(df, NA, 1L + 1L), "character vectors")
})

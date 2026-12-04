test_that("info_chunk adds the requested lines before the message", {
  n_lines <- function(n) {
    length(
      utils::capture.output(
        info_chunk("m", cat_date = FALSE, info_lines_before = n)))
  }
  expect_identical(n_lines(1L) - n_lines(0L), 1L)
  expect_identical(n_lines(2L) - n_lines(0L), 2L)
  expect_silent(info_chunk("m", verbose = FALSE))
})

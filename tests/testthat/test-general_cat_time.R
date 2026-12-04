test_that("cat_time writes text and newline to the same destination", {
  tmp <- withr::local_tempfile()
  expect_silent(cat_time("to file", cat_timestamp = FALSE, file = tmp))
  expect_identical(readLines(tmp), "to file")
})

test_that("cat_time prints clean blank lines and honours verbose", {
  out <- utils::capture.output(
    cat_time("abc", cat_timestamp = FALSE, msg_n_lines = 2L))
  expect_identical(out, c("abc", ""))
  expect_silent(cat_time("abc", verbose = FALSE))
  expect_error(cat_time(NA_character_), "non-NA character")
})

test_that("cat_time time zone defaults to the ecokit.time_zone option", {
  expect_identical(eval(formals(cat_time)$time_zone), "CET")
  withr::local_options(ecokit.time_zone = "UTC")
  expect_identical(eval(formals(cat_time)$time_zone), "UTC")
})

test_that("format_number formats scalars as before and vectors unpadded", {
  old_format <- function(x) {
    withr::with_options(list(scipen = 999L), format(x, big.mark = ","))
  }
  values <- c(0.0, 5.0, -1234.5678, 1234567.0, 1e-10, 123456789.123, NA)
  for (x in values) {
    expect_identical(format_number(x, blue = FALSE), old_format(x))
  }
  expect_identical(
    format_number(c(1000.0, 2000000.0), blue = FALSE), "1,000, 2,000,000")
  expect_error(format_number(1.0, red = TRUE), "cannot both be TRUE")
})

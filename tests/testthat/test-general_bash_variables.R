test_that("bash_variables keeps `=` inside values", {
  out <- .parse_bash_variables(c("a=1", "filter=year=2020", "empty="))
  expect_identical(out$name, c("a", "filter", "empty"))
  expect_identical(out$value, c("1", "year=2020", ""))
  expect_error(.parse_bash_variables("1st=x"), "Invalid argument format")
})

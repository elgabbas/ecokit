test_that("n_decimals counts decimals, including scientific notation", {
  expect_identical(n_decimals(c(1.35965, 2.0, NA)), c(5L, 0L, 0L))
  expect_identical(n_decimals(c("65.54800", "1.0E-5", "-3")), c(5L, 6L, 0L))
  expect_identical(n_decimals(c(1e-5, 1.5e-7, 1.23e10)), c(5L, 8L, 0L))
  expect_identical(n_decimals(numeric(0L)), integer(0L))
})

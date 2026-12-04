test_that("integer_breaks returns unique integer breaks", {
  breaks <- integer_breaks()
  expect_identical(breaks(c(0.0, 1.0)), c(0.0, 1.0))
  expect_identical(breaks(c(0.0, 3.0)), c(0.0, 1.0, 2.0, 3.0))
  expect_identical(breaks(c(0.0, 100.0)), seq(0.0, 100.0, by = 20.0))
})

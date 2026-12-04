test_that("binned_heatmap restores the caller's terra options", {
  skip_if_not_installed("ggplot2")
  skip_if_not_installed("scales")
  skip_if_not_installed("tidyterra")
  before <- terra::terraOptions(print = FALSE)[c("memfrac", "todisk")]
  set.seed(1L)
  df <- data.frame(x = stats::rnorm(200L), y = stats::rnorm(200L))
  p <- binned_heatmap(df, x = "x", y = "y", nrow = 10L, ncol = 10L)
  expect_s3_class(p, "ggplot")
  expect_identical(
    terra::terraOptions(print = FALSE)[c("memfrac", "todisk")], before)
})

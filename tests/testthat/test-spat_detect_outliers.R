test_that("detect_outliers measures distances in km for any CRS", {
  skip_if_not_installed("RANN")
  occupy <- function(crs, xmax, ymax) {
    r <- terra::rast(
      nrows = 10L, ncols = 10L, xmin = 0.0, xmax = xmax, ymin = 0.0,
      ymax = ymax, crs = crs)
    r[c(1L, 2L, 100L)] <- 1L
    r
  }

  out <- detect_outliers(
    occupy("EPSG:3035", 1.0e5, 1.0e5), threshold = 50L, plot_outliers = FALSE)
  expect_identical(out$cell, 100L)
  expect_equal(out$dist_km, sqrt(80.0^2L + 90.0^2L))

  out <- detect_outliers(
    occupy("EPSG:4326", 10.0, 10.0), threshold = 500L, plot_outliers = FALSE)
  expect_identical(out$cell, 100L)
  expect_gt(out$dist_km, 1000.0)

  no_crs <- occupy("", 1.0e5, 1.0e5)
  expect_warning(
    detect_outliers(no_crs, threshold = 50L, plot_outliers = FALSE), "assumed")
  out <- suppressWarnings(
    detect_outliers(no_crs, threshold = 50L, plot_outliers = FALSE))
  expect_identical(out$cell, 100L)
})

test_that("raster_dims_km warns that only the first layer is checked for NA", {
  r <- terra::rast(nrows = 4L, ncols = 4L, nlyrs = 2L, vals = 1L)
  expect_warning(raster_dims_km(r, exclude_na = TRUE), "first layer")
  out <- suppressWarnings(raster_dims_km(r, exclude_na = TRUE))
  expect_equal(out$extent_width_occupied, out$extent_width)
})

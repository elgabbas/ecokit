test_that("scale_0_1 scales each layer of multi-layer rasters", {
  r <- terra::rast(
    nrows = 2L, ncols = 2L, nlyrs = 2L, vals = c(1L:4L, 10L * 1L:4L))
  names(r) <- c("a", "b")
  out <- scale_0_1(r)
  expect_named(out, c("a", "b"))
  expect_equal(terra::global(out, "min")$min, c(0.0, 0.0))
  expect_equal(terra::global(out, "max")$max, c(1.0, 1.0))
  expect_equal(terra::values(out[["b"]], mat = FALSE), (0L:3L) / 3L)

  expect_error(
    scale_0_1(c(r, terra::rast(r[[1L]], vals = 5L))), "constant values")
})

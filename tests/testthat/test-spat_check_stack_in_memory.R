test_that("check_stack_in_memory accepts SpatRaster and PackedSpatRaster", {
  f <- withr::local_tempfile(fileext = ".tif")
  r <- terra::rast(nrows = 2L, ncols = 2L, vals = 1L)
  terra::writeRaster(r, f)
  expect_message(
    check_stack_in_memory(c(terra::rast(f), r)), "Mixed storage: layers 1")
  expect_message(check_stack_in_memory(terra::wrap(r)), "memory")
  expect_error(check_stack_in_memory(1L), "should be a RasterStack")
})

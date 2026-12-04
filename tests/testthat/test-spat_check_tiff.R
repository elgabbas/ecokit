test_that("check_tiff accepts valid rasters, including single-row ones", {
  f <- withr::local_tempfile(fileext = ".tif")
  terra::writeRaster(terra::rast(nrows = 1L, ncols = 3L, vals = 1L:3L), f)
  expect_true(check_tiff(f))
  expect_warning(expect_false(check_tiff("missing.tif")), "does not exist")
})

test_that("check_tiff fails on corruption warnings only", {
  f <- withr::local_tempfile(fileext = ".tif")
  terra::writeRaster(terra::rast(nrows = 3L, ncols = 3L, vals = 1L:9L), f)

  local_mocked_bindings(
    values = function(...) {
      warning("TIFFFillStrip: Read error at scanline 1", call. = FALSE)
      1L
    },
    .package = "terra")
  expect_false(check_tiff(f))

  local_mocked_bindings(
    values = function(...) {
      warning("unknown field with tag 42112", call. = FALSE)
      1L
    },
    .package = "terra")
  expect_true(check_tiff(f))
})

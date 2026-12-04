test_that("split_raster restores the caller's plot layout", {
  withr::local_pdf(withr::local_tempfile(fileext = ".pdf"))
  r <- raster::raster(nrows = 4L, ncols = 4L, vals = 1L:16L)
  out <- split_raster(r, n_columns = 2L, n_rows = 2L, plot = TRUE)
  expect_length(out, 4L)
  expect_identical(graphics::par("mfrow"), c(1L, 1L)) # nolint
})

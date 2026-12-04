test_that("mask_cumulative_pct restores the caller's terra options", {
  before <- terra::terraOptions(print = FALSE)[c("memfrac", "todisk")]
  r <- terra::rast(nrows = 5L, ncols = 5L, vals = c(0L, 1L:24L))
  out <- mask_cumulative_pct(r, top_pct = 90L)
  expect_equal(terra::nlyr(out), 3L)
  expect_identical(
    terra::terraOptions(print = FALSE)[c("memfrac", "todisk")], before)
})

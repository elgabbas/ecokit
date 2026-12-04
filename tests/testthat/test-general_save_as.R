test_that("save_as and load_as round-trip terra objects", {
  tmp <- withr::local_tempdir()
  r <- terra::rast(nrows = 2L, ncols = 2L, vals = 1L:4L)
  v <- terra::vect(cbind(1L:3L, 1L:3L))
  save_as(r, out_path = fs::path(tmp, "r.qs2"))
  save_as(v, out_path = fs::path(tmp, "v.RData"), object_name = "v")
  expect_s4_class(load_as(fs::path(tmp, "r.qs2")), "PackedSpatRaster")
  expect_s4_class(
    load_as(fs::path(tmp, "r.qs2"), unwrap_r = TRUE), "SpatRaster")
  v2 <- load_as(fs::path(tmp, "v.RData"), unwrap_r = TRUE)
  expect_s4_class(v2, "SpatVector")
  expect_identical(nrow(v2), 3.0)
})

test_that("save_as saves character data and finds objects in the caller", {
  f <- withr::local_tempfile(fileext = ".rds")
  save_as(c("a", "b"), out_path = f)
  expect_identical(load_as(f), c("a", "b"))
  save_as(I("text"), out_path = f)
  expect_identical(load_as(f), "text")
  local_obj <- 1L:3L
  save_as("local_obj", out_path = f)
  expect_identical(load_as(f), 1L:3L)
  expect_error(save_as("no_such_object", out_path = f), "wrap it")
})

test_that("save_as does not let object_name overwrite its arguments", {
  f <- withr::local_tempfile(fileext = ".RData")
  save_as(1L:3L, object_name = "out_path", out_path = f)
  expect_identical(load_as(f), 1L:3L)
})

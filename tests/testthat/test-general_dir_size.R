test_that("dir_size counts file contents only", {
  dir <- withr::local_tempdir()
  fs::dir_create(file.path(dir, "sub"))
  writeBin(raw(100L), file.path(dir, "a.bin"))
  writeBin(raw(50L), file.path(dir, "sub", "b.bin"))
  expect_identical(dir_size(dir, human_readable = FALSE), 150.0)
  expect_identical(
    dir_size(dir, human_readable = FALSE, recursive = FALSE), 100.0)
  expect_error(dir_size(file.path(dir, "missing")), "does not exist")
})

test_that("used_packages requires an R file extension", {
  r_file <- withr::local_tempfile(
    fileext = ".R", lines = c("x <- dplyr::filter(df)", "# tidyr::fill"))
  expect_identical(used_packages(r_file), "dplyr")
  txt_file <- withr::local_tempfile(fileext = ".txt", lines = "dplyr::filter")
  expect_error(used_packages(txt_file), "extension")
})

test_that("check_data warns once for a corrupt file, only when asked", {
  bad <- withr::local_tempfile(fileext = ".rds")
  writeLines("not an rds file", bad)
  expect_warning(expect_false(check_data(bad)), "integrity check")
  expect_no_warning(expect_false(check_data(bad, warning = FALSE)))
})

test_that("check_data accepts valid files and rejects unsupported ones", {
  good <- withr::local_tempfile(fileext = ".rds")
  saveRDS(1L:3L, good)
  txt <- withr::local_tempfile(fileext = ".txt")
  writeLines("x", txt)
  expect_true(check_data(good))
  expect_warning(expect_false(check_data(txt)), "Unsupported")
  expect_identical(
    check_data(c(good, txt), warning = FALSE, all_okay = FALSE),
    c(TRUE, FALSE))
})

test_that("check_rdata and check_qs validate their formats", {
  tmp <- withr::local_tempdir()
  rdata <- fs::path(tmp, "x.RData")
  qs_file <- fs::path(tmp, "x.qs2")
  x <- 1L:3L
  save(x, file = rdata)
  qs2::qs_save(x, qs_file)
  expect_true(check_rdata(rdata))
  expect_true(check_qs(qs_file, n_threads = 1L))
  expect_false(check_qs(rdata, warning = FALSE))
})

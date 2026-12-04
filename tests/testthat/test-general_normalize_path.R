test_that("normalize_path returns absolute paths and expands the tilde", {
  out <- normalize_path(file.path("~", "abc"))
  expect_false(startsWith(out, "~"))
  expect_true(fs::is_absolute_path(out))
  expect_identical(
    as.character(normalize_path(c(".", "."))),
    rep(as.character(fs::path_wd()), 2L))
  expect_true(is.na(normalize_path(NA_character_)))
})

test_that("normalize_path checks existence and size on request", {
  expect_error(normalize_path(tempfile(), must_work = TRUE), "do not exist")
  empty <- withr::local_tempfile()
  fs::file_create(empty)
  expect_error(
    normalize_path(empty, must_work = TRUE, check_size = TRUE), "0 bytes")
  expect_error(normalize_path(""), "empty strings")
})

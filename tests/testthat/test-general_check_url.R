test_that("check_url returns FALSE for malformed URLs and keeps the timeout", {
  old_timeout <- getOption("timeout")
  expect_false(check_url("notaurl://example", timeout = 5L))
  expect_identical(
    check_url(c("notaurl://a", "foo://b"), all_okay = FALSE), c(FALSE, FALSE))
  expect_identical(getOption("timeout"), old_timeout)
  expect_error(check_url("https://example.com", timeout = 0L), "timeout")
})

test_that("check_url opens reachable URLs", {
  f <- withr::local_tempfile(lines = "x")
  expect_true(check_url(paste0("file://", normalize_path(f))))
})

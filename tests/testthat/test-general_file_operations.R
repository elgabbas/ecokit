test_that("file_type describes files whose paths contain spaces", {
  skip_if_not(nzchar(Sys.which("file")), "`file` command not available")
  f <- file.path(withr::local_tempdir(pattern = "with space"), "a b.txt")
  writeLines("hello", f)
  out <- file_type(f)
  expect_length(out, 1L)
  expect_match(out, "text", ignore.case = TRUE)
  expect_no_match(out, "a b.txt", fixed = TRUE)
})

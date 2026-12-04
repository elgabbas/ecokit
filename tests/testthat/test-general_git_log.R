test_that("git_log handles paths with spaces", {
  skip_if_not(nzchar(Sys.which("git")), "`git` not available")
  dir <- withr::local_tempdir(pattern = "with space")
  expect_message(
    expect_null(git_log(dir, return_log = TRUE)), "not a Git repository")
  system2("git", c("-C", shQuote(dir), "init", "-q"))
  writeLines("x", file.path(dir, "a.txt"))
  system2("git", c("-C", shQuote(dir), "add", "a.txt"))
  system2(
    "git",
    c("-C", shQuote(dir), "-c", "user.name=test", "-c", "user.email=t@t",
      "commit", "-q", "-m", shQuote("first commit")))
  expect_match(git_log(dir, return_log = TRUE), "first commit")
})

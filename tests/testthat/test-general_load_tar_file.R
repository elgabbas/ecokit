test_that("load_tar_file loads qs2 files from an archive", {
  skip_if_not(nzchar(Sys.which("tar")), "`tar` command not available")
  dir <- withr::local_tempdir()
  qs2::qs_save(1L:3L, file.path(dir, "x.qs2"))
  withr::with_dir(dir, utils::tar("a.tar", files = "x.qs2"))
  expect_identical(load_tar_file(file.path(dir, "a.tar"), "x.qs2"), 1L:3L)
})

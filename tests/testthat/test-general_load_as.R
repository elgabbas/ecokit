test_that("load_as keeps RData object order and does not attach packages", {
  f <- withr::local_tempfile(fileext = ".RData")
  b <- 1L
  a <- tibble::tibble(x = 1L)
  save(b, a, file = f)
  attached <- search()
  out <- load_as(f)
  expect_named(out, c("b", "a"))
  expect_identical(search(), attached)
})

test_that("load_as treats only real URLs as URLs", {
  withr::local_dir(withr::local_tempdir())
  saveRDS(1L:3L, "http_log.rds")
  expect_identical(load_as("http_log.rds"), 1L:3L)
  expect_error(load_as(c("a.rds", "b.rds")), "single non-empty")
})

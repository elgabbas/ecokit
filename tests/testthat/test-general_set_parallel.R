test_that("set_parallel treats NULL n_cores as sequential", {
  skip_if_not_installed("future")
  withr::defer(future::plan("sequential"))
  expect_null(set_parallel(n_cores = NULL, show_log = FALSE))
  expect_s3_class(future::plan(), "sequential")
  expect_error(set_parallel(n_cores = NA_real_), "NA")
})

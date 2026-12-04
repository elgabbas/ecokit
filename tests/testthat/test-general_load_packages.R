test_that(".cran_repos falls back to the HTTPS cloud mirror", {
  withr::local_options(repos = c(CRAN = "@CRAN@"))
  expect_identical(.cran_repos(), "https://cloud.r-project.org")
  withr::local_options(repos = c(CRAN = "https://example.org"))
  expect_identical(.cran_repos(), c(CRAN = "https://example.org"))
})

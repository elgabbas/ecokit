test_that("coda_match_param matches names and warns when none match", {
  obj <- list(Beta = 1L, alpha = 2L, Rho = 3L)
  expect_identical(coda_match_param(obj, "beta"), "Beta")
  expect_identical(coda_match_param(obj, "ALPHA"), "alpha")
  expect_warning(
    expect_identical(coda_match_param(obj, "omega"), NA_character_),
    "not found")
  expect_no_warning(coda_match_param(obj, "gamma", warning = FALSE))
  expect_error(coda_match_param(obj, "delta"), "Invalid parameter")
})

test_that("coda_to_tibble needs tidyr only for reshaped parameters", {
  skip_if_not_installed("coda")
  rho <- coda::mcmc.list(
    coda::mcmc(matrix(c(0.1, 0.2, 0.3), dimnames = list(NULL, "var1"))))
  local_mocked_bindings(
    check_packages = function(packages = NULL, ...) {
      if ("tidyr" %in% packages) stop("tidyr is not installed", call. = FALSE)
    })
  expect_named(
    coda_to_tibble(rho, posterior_type = "rho"), c("chain", "iter", "value"))
  expect_error(coda_to_tibble(rho, posterior_type = "beta"), "tidyr")
})

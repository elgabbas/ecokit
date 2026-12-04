test_that("get_inat_obs validates month and caps max_results", {
  bounds <- c(0.0, 0.0, 1.0, 1.0)
  expect_error(get_inat_obs(1L, bounds, month = 1L), "requires `year`")

  local_mocked_bindings(
    .inat_fetch_page = \(...) list(total_results = 0L, results = list()))
  get_obs <- function() {
    get_inat_obs(
      1L, bounds, year = 2020L, max_results = 20000L, verbose = FALSE)
  }
  expect_warning(get_obs(), "set to 10,000")
  expect_identical(nrow(suppressWarnings(get_obs())), 0L)
})

test_that(".inat_fetch_page reports API errors instead of dropping pages", {
  httr2::local_mocked_responses(function(req) {
    httr2::response_json(
      status_code = 403L, body = list(error = "Result window is too large"))
  })
  expect_error(
    .inat_fetch_page(1L, c(0.0, 0.0, 1.0, 1.0), 2020L), "API request failed")
})

test_that(".inat_distinct drops repeated observations", {
  expect_identical(
    .inat_distinct(tibble::tibble(id = c(1L, 1L, 2L)))$id, c(1L, 2L))
  expect_identical(.inat_distinct(tibble::tibble()), tibble::tibble())
})

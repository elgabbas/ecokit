test_that("zenodo_file_list parses records and reports HTTP errors", {
  skip_if_not_installed("httr2")
  record <- list(
    id = 1L, title = "t", doi = "d", conceptdoi = "c",
    created = "2024-01-01T00:00:00", modified = "2024-01-01T00:00:00",
    updated = "2024-01-01T00:00:00", links = list(self = "https://x/1"),
    files = list(
      list(
        key = "a.txt", size = 5L, checksum = "md5:x",
        links = list(self = "https://x/1/files/a.txt"))))
  httr2::local_mocked_responses(
    \(req) httr2::response_json(body = record))
  out <- zenodo_file_list(1L)
  expect_identical(out$key, "a.txt")
  expect_identical(out$link, "https://x/1/files/a.txt")

  httr2::local_mocked_responses(
    \(req) httr2::response(status_code = 404L))
  expect_error(zenodo_file_list(1L), "Failed to retrieve")
})

test_that("scrape_link drops javascript and mailto links", {
  skip_if_not_installed("rvest")
  f <- withr::local_tempfile(
    fileext = ".html",
    lines = c(
      "<html><body>",
      "<a href='https://example.org/a'>A</a>",
      "<a href='javascript:void(0)'>JS</a>",
      "<a href='MAILTO:x@example.org'>Mail</a>",
      "</body></html>"))
  local_mocked_bindings(check_url = \(...) TRUE)
  expect_identical(scrape_link(f)$link, "https://example.org/a")
})

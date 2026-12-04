test_that("add_line restores the caller's xpd setting", {
  withr::local_pdf(withr::local_tempfile(fileext = ".pdf"))
  graphics::plot.new()
  withr::local_par(xpd = NA)
  add_line(at = 0.5, outer = TRUE)
  expect_true(is.na(graphics::par("xpd"))) # nolint
})

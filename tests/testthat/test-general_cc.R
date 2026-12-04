test_that("cc evaluates expressions where it is called", {
  f <- function() {
    pre <- "x"
    cc(A, paste0(pre, 1L:2L))
  }
  expect_identical(f(), c("A", "x1", "x2"))
  expect_identical(cc(A, B, 10L, collapse = "|"), "A|B|10")
})

test_that("stop_ctx reports the function that called it", {
  f <- function() stop_ctx("boom")
  cnd <- rlang::catch_cnd(f(), classes = "error")
  expect_identical(deparse(cnd$call), "f()")
})

test_that("stop_ctx keeps a user-supplied call", {
  cnd <- rlang::catch_cnd(
    stop_ctx("boom", call = quote(g(1L))), classes = "error")
  expect_identical(cnd$call, quote(g(1L)))
})

test_that("stop_ctx keeps NULL metadata aligned with labels", {
  cnd <- rlang::catch_cnd(stop_ctx("boom", a = NULL, b = 1L), classes = "error")
  msg <- crayon::strip_style(conditionMessage(cnd))
  expect_match(msg, "a [NULL]: NULL", fixed = TRUE)
  expect_match(msg, "b [1L]: <integer>", fixed = TRUE)
  expect_identical(cnd$b, 1L)
})

test_that("stop_ctx tolerates unnamed, reserved and failing metadata", {
  expect_error(stop_ctx("boom", "extra", footer = "f"), "boom")
  cnd <- rlang::catch_cnd(
    stop_ctx("boom", x = stop("inner", call. = FALSE)), classes = "error")
  expect_match(conditionMessage(cnd), "error evaluating argument: inner")
})

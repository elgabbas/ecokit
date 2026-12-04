test_that("check_args validates types and lengths", {
  f <- function(x = "a", y = 1L, z = TRUE) {
    check_args("x", "character")
    check_args("y", "numeric")
    check_args("z", "logical")
    TRUE
  }
  expect_true(f())
  expect_error(f(x = 1L), "must be character")
  expect_error(f(y = "1"), "must be numeric")
  expect_error(f(z = "yes"), "must be logical")

  g <- function(x = c("a", "b")) check_args("x", "character", arg_length = 2L)
  expect_null(g())
  expect_error(g(x = "a"), "must match the length")
})

test_that("check_args reports NULL and missing arguments as missing", {
  f_null <- function(x = NULL) check_args("x", "character")
  f_missing <- function(x) check_args("x", "character")
  expect_error(f_null(), "missing or NULL")
  expect_error(f_missing(), "missing or NULL")
})

test_that("check_args rejects NA values only when asked", {
  f <- function(flag = NA, allow = TRUE) {
    check_args("flag", "logical", allow_na = allow)
  }
  expect_null(f())
  expect_error(f(allow = FALSE), "must not contain NA")
})

test_that("check_args errors name the function being checked", {
  f <- function(x = "a") check_args("x", "logical")
  cnd <- rlang::catch_cnd(f(), classes = "error")
  expect_identical(deparse(cnd$call), "f()")
})

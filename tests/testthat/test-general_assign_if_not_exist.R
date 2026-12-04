test_that("assign_if_not_exist accepts bare names, ignores parent envs", {
  env <- new.env()
  assign_if_not_exist(new_var, 1L, environment = env)
  assign_if_not_exist("df", 2L, environment = env)
  expect_identical(env$new_var, 1L)
  expect_identical(env$df, 2L)
  expect_output(
    assign_if_not_exist(new_var, 3L, environment = env), "already exists")
  expect_identical(env$new_var, 1L)
})

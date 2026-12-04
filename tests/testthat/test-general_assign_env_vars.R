test_that("assign_env_vars assigns variables in the calling function", {
  env_file <- withr::local_tempfile(lines = "ECOKIT_TEST_VAR=some_value")
  withr::defer(Sys.unsetenv("ECOKIT_TEST_VAR"))
  vars <- tibble::tibble(
    var_name = "my_var", value = "ECOKIT_TEST_VAR",
    check_dir = FALSE, check_file = FALSE)

  f <- function() {
    assign_env_vars(env_file = env_file, env_variables_data = vars)
    my_var
  }
  expect_identical(f(), "some_value")
  expect_false(exists("my_var", inherits = FALSE))
})

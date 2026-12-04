test_that("is_integer handles large, infinite and non-whole values", {
  expect_true(is_integer(5L))
  expect_true(is_integer(3e9))
  expect_false(is_integer(Inf))
  expect_false(is_integer(NA_real_))
  expect_false(is_integer(2.5))
  expect_false(is_integer(0L))
  expect_false(is_integer(c(1L, 2L)))
  expect_error(is_integer(NULL), "not NULL")
})

test_that("validate_slurm_runtime accepts all SLURM time formats", {
  valid <- c(
    "30", "90:00", "2:00:00", "72:00:00", "5-12", "5-12:30", "0-12:00:00")
  for (x in valid) {
    expect_identical(validate_slurm_runtime(x), x)
  }
  expect_error(validate_slurm_runtime("5-24"), "Invalid SLURM")
  expect_error(validate_slurm_runtime("1:60"), "Invalid SLURM")
  expect_warning(
    expect_false(validate_slurm_runtime("1:2:3:4", warning = FALSE)),
    "Invalid SLURM")
})

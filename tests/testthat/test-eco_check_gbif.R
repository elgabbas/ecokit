test_that("check_gbif errors when any credential is missing", {
  withr::local_envvar(GBIF_EMAIL = NA, GBIF_PWD = NA, GBIF_USER = NA)
  env_file <- withr::local_tempfile(
    lines = c("GBIF_EMAIL=a@b.c", "GBIF_USER=user"))
  expect_error(check_gbif(env_file), "GBIF_PWD")

  writeLines(c("GBIF_EMAIL=a@b.c", "GBIF_USER=user", "GBIF_PWD=pwd"), env_file)
  expect_null(check_gbif(env_file))
})

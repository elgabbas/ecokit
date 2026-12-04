# # |------------------------------------------------------------------------| #
# check_gbif ----
## |------------------------------------------------------------------------| #

#' Check and Load GBIF Credentials from .Renviron
#'
#' Checks if [GBIF](https://www.gbif.org/) access credentials (`GBIF_EMAIL`,
#' `GBIF_PWD`, `GBIF_USER`) are available in the environment. If not, attempts
#' to read them from the specified `.Renviron` file. If the credentials are
#' still missing after reading the file, an error is thrown with details about
#' which credentials are missing.
#'
#' @param r_environ Character string specifying the path to the `.Renviron` file
#'   where GBIF credentials are stored. Defaults to `".Renviron"` in the current
#'   working directory.
#' @return Returns `NULL` invisibly if the GBIF credentials are successfully
#'   loaded. Stops with an error if the credentials cannot be found or loaded.
#' @details This function ensures that the necessary GBIF credentials are loaded
#'   into the R environment for accessing GBIF services, typically for using
#'   [rgbif](https://docs.ropensci.org/rgbif) R package. It first checks if the
#'   credentials are already set as environment variables. If any are missing,
#'   it attempts to read them from the specified `.Renviron` file. If the file
#'   does not exist, is not readable, or does not contain all required
#'   credentials, the function stops with an informative error message. Note,
#'   however, that the function does not check if the credentials are valid or
#'   if they work with GBIF; only that they are present in the environment.
#' @author Ahmed El-Gabbas
#' @export
#' @examples
#' \dontrun{
#'
#'   # Check GBIF credentials using the default .Renviron file
#'   check_gbif()
#'
#'   # Specify a custom .Renviron file
#'   check_gbif(r_environ = "~/.Renviron")
#'
#' }
#' @name check_gbif

check_gbif <- function(r_environ = ".Renviron") {

  required_vars <- c("GBIF_EMAIL", "GBIF_PWD", "GBIF_USER")

  # Check if the accessing information already read
  missing_vars <- purrr::map_lgl(
    .x = required_vars, .f = \(x) !nzchar(Sys.getenv(x))) |>
    any()

  # If access information already read, return NULL invisible
  if (!missing_vars) {
    return(invisible(NULL))
  }

  # If access information not read, try to read it from r_environ file

  # Validate input
  if (!is.character(r_environ) || length(r_environ) != 1L ||
      !nzchar(r_environ)) {
    ecokit::stop_ctx(
      paste0(
        "`GBIF` credentials are not set in the environment.\n",
        "Additionally, the 'r_environ' parameter is invalid.\n",
        "It must be a non-empty character string"),
      include_backtrace = TRUE)
  }

  # Check if the .Renviron file exists and is readable
  if (!fs::file_exists(r_environ)) {
    ecokit::stop_ctx(
      paste0(
        "`GBIF` credentials are not set in the environment.\n",
        "Additionally, the 'r_environ' file could not be found."),
      r_environ = r_environ, include_backtrace = TRUE)
  }

  if (file.access(r_environ, mode = 4L) < 0L) {
    ecokit::stop_ctx(
      paste0(
        "`GBIF` credentials are not set in the environment.\n",
        "Additionally, the 'r_environ' file is not readable"),
      r_environ = r_environ, include_backtrace = TRUE)
  }

  # Read the `.Renviron` file
  r_environ_loaded <- readRenviron(r_environ)

  if (isFALSE(r_environ_loaded)) {
    ecokit::stop_ctx(
      paste0(
        "`GBIF` credentials are not set in the environment.\n",
        "Additionally, the 'r_environ' file could not be loaded."),
      r_environ = r_environ, include_backtrace = TRUE)
  }

  missing_vars <- purrr::map_lgl(
    .x = required_vars, .f = \(x) !nzchar(Sys.getenv(x))) |>
    which()

  if (length(missing_vars) > 0L) {
    missing_vars <- required_vars[missing_vars]
    ecokit::stop_ctx(
      paste0(
        "The following GBIF log in credentials are missing ",
        "from the environment after reading the `.Renviron` file\n",
        r_environ, "\n", toString(missing_vars)),
      include_backtrace = TRUE)
  }

  invisible(NULL)
}

## |------------------------------------------------------------------------| #
# check_url ----
## |------------------------------------------------------------------------| #

#' Check the validity of URLs
#'
#' This function opens a connection to the specified URLs to check their
#'  validity.
#' @param url Character. The URLs to be checked.
#' @param timeout Numeric. Timeout in seconds for each connection attempt.
#'   Default is the `timeout` option (60 seconds unless changed), which was the
#'   limit actually applied before this argument was honoured.
#' @param all_okay Logical. If `TRUE` (default), returns a single logical output
#'   indicating the validity of all URLs; if `FALSE`, returns a logical vector
#'   for each URL.
#' @name check_url
#' @source The source code of this function was taken from this
#'   [stackoverflow](https://stackoverflow.com/q/52911812) discussion.
#' @return Logical: `TRUE` if all checks pass; `FALSE` otherwise. Malformed
#'   URLs (e.g. with an unsupported scheme) return `FALSE`.
#' @examples
#' urls <- c(
#'      "http://www.amazon.com", "http://this.isafakelink.biz",
#'      "https://stackoverflow.com", "https://stackoverflow505.com")
#'
#' check_url(urls)
#'
#' check_url(urls, all_okay = FALSE)
#' @export

check_url <- function(
  url = NULL,
  timeout = getOption("timeout", 60L),
  all_okay = TRUE
) {
  if (is.null(url)) {
    ecokit::stop_ctx("url cannot be NULL", url = url)
  }

  if (
    !is.numeric(timeout) ||
      length(timeout) != 1L ||
      is.na(timeout) ||
      timeout < 1L
  ) {
    ecokit::stop_ctx("`timeout` must be a positive integer", timeout = timeout)
  }
  if (!is.logical(all_okay) || length(all_okay) != 1L) {
    ecokit::stop_ctx(
      "`all_okay` must be a single logical value",
      all_okay = all_okay
    )
  }

  purrr::walk(
    .x = url,
    .f = function(x) {
      if (!is.character(x) || length(x) != 1L || !nzchar(x)) {
        ecokit::stop_ctx("`url` must be a character string", url = x)
      }
    }
  )

  # url() connections take their timeout from the `timeout` option;
  # open.connection() has no timeout argument
  # nolint start: undesirable_function_linter.
  old_options <- options(timeout = timeout)
  on.exit(options(old_options), add = TRUE)
  # nolint end

  urls_check <- purrr::map_lgl(
    .x = url,
    .f = function(url_internal) {
      # replace spaces with %20
      url_internal <- stringr::str_replace_all(
        url_internal,
        " ",
        "%20"
      )

      # url() itself errors for malformed URLs, e.g. unsupported schemes
      con <- tryCatch(url(url_internal), error = \(e) NULL)
      if (is.null(con)) {
        return(FALSE)
      }
      on.exit(suppressWarnings(try(close(con), silent = TRUE)), add = TRUE)

      opened <- suppressWarnings(
        try(open(con, open = "rt"), silent = TRUE)
      )
      !inherits(opened, "try-error")
    }
  )

  if (all_okay) {
    urls_check <- all(urls_check)
  }

  return(urls_check)
}

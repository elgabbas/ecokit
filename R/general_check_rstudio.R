## |------------------------------------------------------------------------| #
# check_rstudio ----
## |------------------------------------------------------------------------| #

#' Check if the installed RStudio version is up to date
#'
#' This function checks the current installed version of RStudio against the
#' latest version available online. If the versions do not match, it suggests
#' updating RStudio.
#' @name check_rstudio
#' @author Ahmed El-Gabbas
#' @return Side effects include printing messages to the console regarding the
#'   status of RStudio version.
#' @note This function requires internet access to check the latest version of
#'   RStudio online. If called outside of RStudio, it will only fetch and
#'   display the latest version without comparing. If posit has changed the
#'   structure of their webpage and the online version can not be parsed, the
#'   function reports this clearly and, when possible, still shows the installed
#'   version.
#' @export
#' @examples
#' check_rstudio()
check_rstudio <- function() {
  posit_url <- "https://docs.posit.co/ide/user/download.html"

  ## --- Retrieve the latest online version -------------------------------

  ecokit::check_packages("xml2")

  online_version <- tryCatch(
    {
      page <- xml2::read_html(
        posit_url,
        options = "RECOVER"
      )

      page_text <- xml2::xml_text(page)

      version_match <- regmatches(
        page_text,
        regexpr(
          "Installers for RStudio [0-9]+\\.[0-9]+\\.[0-9]+", # nolint
          page_text
        )
      )

      if (length(version_match) == 0L || !nzchar(version_match)) {
        NULL
      } else {
        sub(
          "^Installers for RStudio ",
          "",
          version_match
        )
      }
    },
    error = function(e) NULL
  )

  online_ok <- !is.null(online_version) &&
    length(online_version) == 1L &&
    nzchar(online_version)

  ## --- Report online lookup failure -------------------------------------

  if (!online_ok) {
    cat(
      crayon::red(
        paste0(
          "Could not retrieve the latest RStudio version online.\n",
          "Please check manually:\n",
          posit_url,
          "\n"
        )
      )
    )
  }

  ## --- Check installed version ------------------------------------------

  if (Sys.getenv("RSTUDIO") == "1") {
    ecokit::check_packages("rstudioapi")

    installed_version <- tryCatch(
      {
        version_info <- rstudioapi::versionInfo()

        long_version <- version_info$long_version

        version_match <- regmatches(
          long_version,
          regexpr(
            "[0-9]+\\.[0-9]+\\.[0-9]+", # nolint
            long_version
          )
        )

        if (length(version_match) == 0L || !nzchar(version_match)) {
          NULL
        } else {
          version_match
        }
      },
      error = function(e) NULL
    )

    if (is.null(installed_version)) {
      cat(
        crayon::red(
          "Could not determine the installed RStudio version.\n"
        )
      )
    } else if (online_ok) {
      comparison <- utils::compareVersion(
        installed_version,
        online_version
      )

      if (comparison == 0L) {
        cat(
          crayon::blue(
            paste0(
              "You are using the latest RStudio version: v",
              crayon::red(crayon::bold(installed_version)),
              ".\n"
            )
          )
        )
      } else if (comparison < 0L) {
        cat(
          crayon::blue(
            paste0(
              "A newer RStudio version is available: v",
              crayon::red(crayon::bold(online_version)),
              ".\nInstalled version: ",
              crayon::red(crayon::bold(installed_version)),
              ".\nPlease consider updating RStudio.\n"
            )
          )
        )
      } else {
        cat(
          crayon::blue(
            paste0(
              "Your installed RStudio version (",
              crayon::red(crayon::bold(installed_version)),
              ") is newer than the version listed online (",
              crayon::red(crayon::bold(online_version)),
              ").\n"
            )
          )
        )
      }
    } else {
      cat(
        crayon::blue(
          paste0(
            "Installed RStudio version: ",
            crayon::red(crayon::bold(installed_version)),
            ".\n"
          )
        )
      )
    }
  } else if (online_ok) {
    cat(
      paste0(
        "Not called from RStudio. The latest available version is v",
        crayon::red(crayon::bold(online_version)),
        ".\n"
      )
    )
  } else {
    cat(
      paste0(
        "Not called from RStudio. The installed version cannot be ",
        "determined outside RStudio.\n"
      )
    )
  }

  invisible(NULL)
}

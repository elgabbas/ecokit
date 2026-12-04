## |------------------------------------------------------------------------| #
# assign_if_not_exist ----
## |------------------------------------------------------------------------| #

#' Assign a value to a variable if it does not already exist in the specified
#' environment
#'
#' This function checks if a given variable exists in the specified environment
#' (global environment by default). If the variable does not exist, it assigns a
#' given value to it. If the variable already exists, it prints the current
#' value of the variable. The function is designed to prevent overwriting
#' existing variables unintentionally.
#'
#' @param variable Character or bare name; the name of the variable to be
#'   checked and potentially assigned a value.
#' @param value any; the value to be assigned to the variable if it does not
#'   already exist.
#' @param environment environment; the environment in which to check for the
#'   existence of the variable and potentially assign the value. Defaults to the
#'   global environment. Objects in its enclosing environments (e.g. functions
#'   in attached packages) are ignored.
#' @author Ahmed El-Gabbas
#' @return `NULL`, invisibly. The function is used for its side effect of
#'   assigning a value to a variable in an environment or printing the current
#'   value of an existing variable.
#' @export
#' @name assign_if_not_exist
#' @examples
#' load_packages(terra)
#'
#' exists("x")
#'
#' assign_if_not_exist(variable = "x", value = TRUE)
#' exists("x")
#' print(x)
#'
#' # --------------------------------------------------
#'
#' y <- 10
#' # y exists and thus its value was not changed
#' assign_if_not_exist(variable = "y", value = TRUE)
#' print(y)
#'
#' # --------------------------------------------------
#'
#' assign_if_not_exist(
#'   variable = "R", value = terra::rast(nrows = 10, ncols = 10)
#' )
#' print(R)
assign_if_not_exist <- function(variable, value, environment = globalenv()) {
  # Capture the name before `variable` is evaluated: a bare name of an object
  # that does not exist yet would otherwise fail with "object not found"
  variable <- tryCatch(
    rlang::as_string(rlang::ensym(variable)),
    error = \(e) NULL
  )

  if (is.null(variable) || is.null(value)) {
    ecokit::stop_ctx(
      "`variable` must be a name or a string, and `value` cannot be NULL",
      variable = variable
    )
  }

  # Objects in enclosing environments (e.g. functions such as `stats::df`) do
  # not count as existing
  if (exists(variable, envir = environment, inherits = FALSE)) {
    "The input object already exists in the environment.\n" |>
      crayon::blue() |>
      cat()
    print(rlang::env_get(environment, variable))
  } else {
    assign(x = variable, value = value, envir = environment)
  }

  invisible(NULL)
}

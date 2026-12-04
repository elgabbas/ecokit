## |------------------------------------------------------------------------| #
# add_missing_columns ----
## |------------------------------------------------------------------------| #

#' Add missing columns to a data frame with specified fill values
#'
#' This function checks a data frame for missing columns specified by the user.
#' If any are missing, it adds these columns to the data frame, filling them
#' with a specified value.
#'
#' @name add_missing_columns
#' @author Ahmed El-Gabbas
#' @param data A data frame to which missing columns will be added. This
#'   parameter cannot be `NULL`.
#' @param fill_value The value to fill the missing columns with. This parameter
#'   defaults to `NA_character_`, but can be changed to any scalar value as
#'   required.
#' @param ... Column names, as character strings or bare names. A bare name is
#'   replaced by the values of a character vector of the same name if one
#'   exists in the calling environment (searched up to the global
#'   environment, never in packages); otherwise the name itself is used. Other
#'   expressions must evaluate to character vectors.
#' @return a data frame with the missing columns added, if any were missing.
#' @export
#' @examples
#' load_packages(dplyr, tibble)
#'
#' # example data
#' (mtcars2 <- dplyr::select(mtcars, seq_len(3)) |>
#'   head() |>
#'   tibble::as_tibble())
#'
#' mtcars2 |>
#'  add_missing_columns(fill_value = NA_character_, A, B, C) |>
#'  add_missing_columns(fill_value = as.integer(10), D)
#'
#' AddCols <- c("Add1", "Add2")
#' mtcars2 |>
#'  add_missing_columns(fill_value = NA_real_, AddCols)

add_missing_columns <- function(data, fill_value = NA_character_, ...) {
  if (is.null(data) || is.null(fill_value)) {
    ecokit::stop_ctx(
      "data can not be NULL",
      fill_value = fill_value,
      data = data
    )
  }

  if (isS4(fill_value)) {
    ecokit::stop_ctx(
      "fill_value must be a scalar value",
      class_fill_value = class(fill_value),
      fill_value = fill_value
    )
  }

  caller <- rlang::caller_env()
  columns <- lapply(
    rlang::enexprs(...),
    function(expr) {
      if (is.character(expr)) {
        return(expr)
      }
      if (is.symbol(expr)) {
        name <- rlang::as_string(expr)
        value <- find_user_variable(name, caller)
        return(if (is.character(value)) value else name)
      }
      value <- rlang::eval_tidy(expr, env = caller)
      if (!is.character(value)) {
        ecokit::stop_ctx(
          "Column names in `...` must be bare names or character vectors",
          column_expression = rlang::as_label(expr)
        )
      }
      value
    }
  )
  columns <- as.character(unlist(columns))

  columns_to_dd <- setdiff(columns, names(data))

  add_data <- rep(fill_value, length(columns_to_dd)) |>
    matrix(nrow = 1L) |>
    as.data.frame() |>
    stats::setNames(columns_to_dd) |>
    tibble::as_tibble()

  if (length(columns_to_dd) != 0L) {
    data <- tibble::add_column(data, !!!add_data) |>
      tibble::tibble()
  }
  data
}

## |------------------------------------------------------------------------| #
# find_user_variable ----
## |------------------------------------------------------------------------| #

#' Find a variable in user-level environments
#'
#' Looks for `name` in `env` and its enclosing environments, stopping after the
#' global environment or at a namespace or package environment, so that
#' objects exported by packages (e.g. `dplyr::filter`) are never matched.
#'
#' @param name Character. Variable name.
#' @param env Environment to start from.
#' @return The value of the variable, or `NULL` if it is not found.
#' @keywords internal
#' @noRd

find_user_variable <- function(name, env) {
  while (
    !isNamespace(env) &&
      !identical(env, emptyenv()) &&
      !identical(env, baseenv()) &&
      !startsWith(environmentName(env), "package:")
  ) {
    if (exists(name, envir = env, inherits = FALSE)) {
      return(get(name, envir = env, inherits = FALSE))
    }
    if (identical(env, globalenv())) {
      break
    }
    env <- parent.env(env)
  }
  NULL
}

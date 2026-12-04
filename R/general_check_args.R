## |------------------------------------------------------------------------| #
# check_args ----
## |------------------------------------------------------------------------| #

#' Check function arguments for specific types
#'
#' This function checks if the specified arguments of a function match the
#' expected type. It is useful for validating function inputs.
#'
#' @name check_args
#' @author Ahmed El-Gabbas
#' @param args_to_check Character vector. Names of the arguments to be checked.
#' @param args_type Character. The expected type of the arguments. Must be one
#'   of "character", "logical", or "numeric".
#' @param arg_length Numeric vector. Expected length of each argument in
#'   `args_to_check`. Default is 1L.
#' @param ... Additional arguments passed to [ecokit::stop_ctx].
#' @param allow_na Logical. If `FALSE`, arguments containing `NA` values are
#'   rejected. Default is `TRUE` for backward compatibility.
#' @param call The environment whose call is reported in error messages.
#'   Defaults to the caller of `check_args()`, i.e. the function whose
#'   arguments are being checked.
#' @return The function does not return a value but will stop execution and
#'   throw an error if any of the specified arguments are missing, `NULL`, of
#'   the wrong length, or do not match the expected type.
#' @export
#' @examples
#' f1 <- function(x = "AA", y = "BB", z = 1) {
#'  # Check if x and y are a character
#'  check_args(args_to_check = c("x", "y"), args_type = "character")
#'
#'  # Check if z is a numeric
#'  check_args(args_to_check = "z", args_type = "numeric")
#' }
#'
#' f1(x = "X", z = 20)
#' try(f1(x = 1))
#'
#' try(f1(x = c("X1", "x2", "x3"), y = c(20, 30)))
#'
#' f2 <- function(x = "AA", y = "BB", z = 1) {
#'  check_args(
#'   args_to_check = c("x", "y"), args_type = "character", arg_length = c(3, 2))
#' }
#' f2(x = c("X1", "x2", "x3"), y = c("20", "30"))
#'
#' # Reject NA values
#' f3 <- function(flag = NA) {
#'   check_args(args_to_check = "flag", args_type = "logical", allow_na = FALSE)
#' }
#' try(f3())

check_args <- function(
    args_to_check = NULL, args_type = NULL, arg_length = 1L, ...,
    allow_na = TRUE, call = rlang::caller_env()) {

  # Resolve the reported call before the frame stack changes
  force(call)

  if (is.null(sys.call(-1L))) {
    ecokit::stop_ctx(
      "`check_args` function must be called from within another function",
      ..., call = call)
  }

  if (is.null(args_to_check) || is.null(args_type)) {
    ecokit::stop_ctx(
      "`args_to_check` or `args_type` cannot be NULL",
      args_to_check = args_to_check, args_type = args_type, ..., call = call)
  }
  if (!is.character(args_to_check) || length(args_to_check) < 1L ||
      !all(nzchar(args_to_check))) {
    ecokit::stop_ctx(
      "`args_to_check` must be a character vector of length >= 1",
      args_to_check = args_to_check, ..., call = call)
  }
  if (!is.numeric(arg_length) || anyNA(arg_length) ||
      !all(arg_length == as.integer(arg_length))) {
    ecokit::stop_ctx(
      "`arg_length` must be a numeric value", arg_length = arg_length, ...,
      call = call)
  }
  if (length(arg_length) == 1L && length(args_to_check) > 1L) {
    arg_length <- rep(arg_length, length(args_to_check))
  }
  if (length(args_to_check) != length(arg_length)) {
    ecokit::stop_ctx(
      "`args_to_check` must have length equal to `arg_length`",
      args_to_check = args_to_check, arg_length = arg_length, ...,
      call = call)
  }

  if (!is.character(args_type) || length(args_type) != 1L ||
      !nzchar(args_type)) {
    ecokit::stop_ctx(
      "`args_type` must be a character vector of length 1",
      args_type = args_type, ..., call = call)
  }
  if (!args_type %in% c("character", "logical", "numeric")) {
    ecokit::stop_ctx(
      "`args_type` must be one of 'character', 'logical', or 'numeric'",
      args_type = args_type, ..., call = call)
  }
  if (!is.logical(allow_na) || length(allow_na) != 1L || is.na(allow_na)) {
    ecokit::stop_ctx(
      "`allow_na` must be a single logical value", allow_na = allow_na, ...,
      call = call)
  }

  arg_list <- mget(
    args_to_check, envir = parent.frame(), ifnotfound = list(NULL))

  # Missing or NULL arguments are checked first; otherwise they would be
  # reported as having the wrong length
  args_missing <- vapply(
    arg_list, \(x) rlang::is_missing(x) || is.null(x), logical(1L))
  if (any(args_missing)) {
    ecokit::stop_ctx(
      "Some arguments are missing or NULL",
      missing_arguments = args_to_check[args_missing], ..., call = call)
  }

  length_mismatches <- lengths(arg_list) != arg_length
  if (any(length_mismatches)) {
    ecokit::stop_ctx(
      "`arg_length` must match the length of the arguments",
      arguments = args_to_check[length_mismatches],
      lengths = lengths(arg_list[length_mismatches]),
      required_lengths = arg_length[length_mismatches], ..., call = call)
  }

  invalid_arguments <- switch(
    args_type,
    character = vapply(
      arg_list, \(x) !inherits(x, "character") || !all(nzchar(x)),
      logical(1L)),
    logical = vapply(arg_list, \(x) !inherits(x, "logical"), logical(1L)),
    numeric = vapply(
      arg_list, \(x) !(inherits(x, "numeric") || inherits(x, "integer")),
      logical(1L)))
  invalid_arguments <- sort(args_to_check[invalid_arguments])
  if (length(invalid_arguments) > 0L) {
    ecokit::stop_ctx(
      paste0("The following argument(s) must be ", args_type),
      invalid_arguments = invalid_arguments,
      n_invalid_arguments = length(invalid_arguments), ..., call = call)
  }

  if (!allow_na) {
    na_arguments <- args_to_check[vapply(arg_list, anyNA, logical(1L))]
    if (length(na_arguments) > 0L) {
      ecokit::stop_ctx(
        "The following argument(s) must not contain NA values",
        na_arguments = na_arguments, ..., call = call)
    }
  }

  invisible(NULL)
}

## |------------------------------------------------------------------------| #
# n_decimals ----
## |------------------------------------------------------------------------| #

#' Number of decimal places in a numeric or character value
#'
#' This function calculates the number of decimal places in a numeric or
#' character value by counting all digits after the decimal point in the string
#' representation, including trailing zeros for characters. It is vectorized and
#' designed to work with numeric inputs or character strings representing
#' numbers, making it suitable for use with `dplyr::mutate`. Values in
#' scientific notation (e.g. `1.5e-07`, or small numbers that R prints this way)
#' are counted as if written in full (`8` in this example).
#'
#' @param x Numeric or character vector representing numeric values.
#' @return An integer vector of the same length as `x`, where each element
#'   represents the number of decimal places in the corresponding input value.
#'   `NA` values give `0`.
#' @author Ahmed El-Gabbas
#' @examples
#' # Character input with trailing zeros
#' n_decimals(c("1.35965", "65.5484900000", "0.11840000"))
#'
#' # Numeric input with trailing zeros
#' n_decimals(c(1.35965, 65.5484900000, 0.11840000))
#'
#' # Use with dplyr
#' library(dplyr)
#' mtcars |>
#'   dplyr::select(wt) |>
#'   dplyr::mutate(n_decimals = n_decimals(wt))
#' @export

n_decimals <- function(x = NULL) {

  # Input validation
  if (is.null(x)) {
    ecokit::stop_ctx("x cannot be NULL")
  }

  x <- as.character(x)

  # Count characters after the first decimal point; 0 if there is none
  out <- nchar(stringr::str_split_fixed(x, pattern = "\\.", n = 2L)[, 2L])

  # Scientific notation, e.g. "1.5e-07": mantissa decimals minus the exponent
  sci <- stringr::str_match(
    x, "^[-+]?[0-9]*(?:\\.([0-9]*))?[eE]([-+]?[0-9]+)$")
  is_sci <- !is.na(sci[, 1L])
  if (any(is_sci)) {
    mantissa <- nchar(sci[is_sci, 2L])
    mantissa[is.na(mantissa)] <- 0L
    out[is_sci] <- pmax(mantissa - as.integer(sci[is_sci, 3L]), 0L)
  }

  out[is.na(out)] <- 0L
  as.integer(out)
}

## |------------------------------------------------------------------------| #
# nc_global_attributes ------
## |------------------------------------------------------------------------| #

#' Get global attributes for `NetCDF` files
#'
#' This function opens a `NetCDF` file, extracts all global attributes, and
#' returns them as a character vector where each element is an attribute
#' name-value pair.
#' @name nc_global_attributes
#' @param nc Character. Path to a `NetCDF` file in NetCDF-3 (classic) or
#'   NetCDF-4 format, whatever its extension. If `NULL`, the function will
#'   stop with an error message.
#' @return A character vector where each element is a global attribute, written
#'   as `name=value`. Attributes with several values are separated by `", "`.
#' @references [Click here](https://github.com/rspatial/terra/issues/1443)
#' @export
#' @examples
#' require(ecokit)
#' ecokit::load_packages(sf, fs)
#'
#' nc_example_3 <- system.file("nc/cropped.nc", package = "sf")
#' if (fs::file_exists(nc_example_3)) nc_global_attributes(nc = nc_example_3)

nc_global_attributes <- function(nc = NULL) {

  # Input Validation
  if (is.null(nc)) {
    ecokit::stop_ctx("Input file cannot be NULL", nc = nc)
  }

  if (!is.character(nc) || length(nc) != 1L) {
    ecokit::stop_ctx("`nc` must be a single character string", nc = nc)
  }

  if (!fs::file_exists(nc)) {
    ecokit::stop_ctx("NetCDF file does not exist", nc = nc)
  }

  ecokit::check_packages("RNetCDF")

  # Open the NetCDF file. RNetCDF reads NetCDF-3 and NetCDF-4 (HDF5-based)
  # files and fails for anything else.
  nc_handle <- tryCatch(RNetCDF::open.nc(nc), error = \(e) e)
  if (inherits(nc_handle, "error")) {
    ecokit::stop_ctx(
      "File is not a valid NetCDF file",
      nc = nc, reason = conditionMessage(nc_handle))
  }
  on.exit(RNetCDF::close.nc(nc_handle), add = TRUE)

  # Extracting Global Attributes
  ngatt <- RNetCDF::file.inq.nc(nc_handle)$ngatt
  if (ngatt == 0L) {
    return(character(0L))
  }

  purrr::map_chr(
    .x = (seq_len(ngatt) - 1L),
    .f = function(x) {
      attribute_name <- RNetCDF::att.inq.nc(nc_handle, "NC_GLOBAL", x)$name
      attribute_value <- RNetCDF::att.get.nc(nc_handle, "NC_GLOBAL", x)
      # attributes can hold several values
      paste0(attribute_name, "=", toString(attribute_value))
    })
}

## |------------------------------------------------------------------------| #
# check_tiff ----
## |------------------------------------------------------------------------| #

#' Check if a tiff file corrupted
#'
#' This function checks if the provided tiff file is corrupted by attempting to
#' describe it using the `terra` package and searching for the presence of a
#' "Driver" string in the description, which indicates a valid tiff file. If the
#' string is found, the function returns `TRUE` and `FALSE` otherwise. The
#' function works also for reading netCDF files with the `terra` package.
#' @param x Character; the file path of the tiff file to be checked. The
#'   function will stop with an error if `x` is `NULL` or if the file does not
#'   exist.
#' @param warning Logical. If `TRUE`, the function will issue a warning if the
#'   file does not exist.
#' @name check_tiff
#' @author Ahmed El-Gabbas
#' @return Logical; returns `TRUE` if the TIFF file is not corrupted (i.e., the
#'   file exists, can be described with a "Driver" in its metadata, has values,
#'   and its first, middle and last rows can be read without errors or warnings
#'   that indicate corrupted data, such as `TIFFFillStrip` or `IReadBlock`
#'   messages), and `FALSE` otherwise. Other warnings, e.g. about unknown TIFF
#'   tags, do not make a file invalid.
#' @export
#' @examples
#' (f <- system.file("ex/elev.tif", package="terra"))
#'
#' check_tiff(x = f)
#'
#' # a temp file ends with .tif (not a valid tiff file)
#' (temp_file <- tempfile(fileext = ".tif"))
#' fs::file_create(temp_file)
#' check_tiff(x = temp_file)
#'
#' # clean up
#' fs::file_delete(temp_file)

check_tiff <- function(x = NULL, warning = TRUE) {

  # Check input argument
  if (is.null(x)) {
    ecokit::stop_ctx("Input file cannot be NULL", x = x)
  }

  # # ..................................................................... ###

  # x should be a character string of length 1
  if (!is.character(x) || length(x) != 1L || is.na(x) || !nzchar(x)) {
    ecokit::stop_ctx(
      "Input 'x' must be a non-empty character string of length 1",
      x = x)
  }

  # Check if file exists
  if (!file.exists(x)) {
    if (warning) {
      warning("Input file does not exist", call. = FALSE)
    }
    return(FALSE)
  }

  # # ..................................................................... ###

  # Check file metadata using terra's describe

  # suppress known warnings that could happen in some cases
  # https://github.com/rspatial/terra/issues/1212
  # https://github.com/rspatial/terra/issues/1832
  # https://stackoverflow.com/questions/78098166
  #   Warning messages:
  #   1: In .gdalinfo(x, options, open_opt) :
  #   GDAL Message 1: dimension #1 (easting) is not a Longitude/X dimension.
  #   2: In .gdalinfo(x, options, open_opt) :
  #   GDAL Message 1: dimension #0 (northing) is not a Latitude/Y dimension.

  metadata_okay <- ecokit::quietly({
    terra::describe(x = x) |>
      as.character() |>
      stringr::str_detect("Driver") |>
      any()
  },
  "is not a Latitude/Y dimension.",
  "is not a Longitude/X dimension.")

  if (isFALSE(metadata_okay)) {
    return(FALSE)
  }

  out_value <- ecokit::quietly(
    terra::hasValues(terra::rast(x)),
    "is not a Latitude/Y dimension.",
    "is not a Longitude/X dimension.")

  # # ..................................................................... ###
  # # ..................................................................... ###

  # Test reading data from multiple rows

  # terra::hasValues() alone is insufficient, as some TIFF files may report
  # values but contain corrupted data, triggering warnings (e.g.,
  # "TIFFFillStrip" errors) or errors when reading. The following test reads the
  # first, middle, and last rows to detect such issues.

  if (out_value) {

    r <- ecokit::quietly(
      terra::rast(x),
      "is not a Latitude/Y dimension.",
      "is not a Longitude/X dimension.")

    # unique() and max() keep the row numbers valid for 1- and 2-row rasters
    n_rows <- terra::nrow(r)
    rows_to_check <- unique(c(1L, max(1L, floor(n_rows / 2L)), n_rows))

    # Warnings that signal corrupted data; other warnings (e.g. about unknown
    # TIFF tags or NetCDF dimensions) do not make a file invalid
    corrupt_pattern <- paste(
      "TIFFFillStrip", "TIFFFillTile", "TIFFReadEncoded", "TIFFReadRaw",
      "IReadBlock", "Read error", "Decod", "Corrupt", "truncat",
      "end of file", sep = "|")

    # Read one row; FALSE on an error or a corruption warning. The flag lives
    # in an environment so that the warning handler can update it.
    row_readable <- function(row) {
      state <- new.env(parent = emptyenv())
      state$corrupt <- FALSE
      success <- tryCatch(
        withCallingHandlers(
          {
            terra::values(r, row = row, nrows = 1L)
            TRUE
          },
          warning = function(w) {
            if (grepl(corrupt_pattern, conditionMessage(w),
                      ignore.case = TRUE)) {
              state$corrupt <- TRUE
            }
            invokeRestart("muffleWarning")
          }),
        error = \(e) FALSE)
      success && !state$corrupt
    }

    out_value <- all(vapply(rows_to_check, row_readable, logical(1L)))
  }

  out_value
}

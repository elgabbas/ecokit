## |------------------------------------------------------------------------| #
# load_as ----
## |------------------------------------------------------------------------| #

#' Load objects from `RData` / `qs2` / `rds` / `feather` file
#'
#' This function loads an `RData` file specified by the `file` parameter. If the
#' `RData` file contains a single object, that object is returned directly. If
#' the file contains multiple objects, they are returned as a list with each
#' object accessible by its name. This allows for flexible handling of loaded
#' data without needing to know the names of the objects stored within the RData
#' file ahead of time. The function also supports loading `feather`, `qs2` and
#' `rds` files.
#' @param file Character. the file path or URL of the file to be loaded. If
#'   `file` is a URL (starting with `http://`, `https://` or `ftp://`), the
#'   function will download the file from the URL to a temporary file and load
#'   it.
#' @param n_threads Number of threads to use when reading `qs2` files. See
#'   [qs2::qs_read].
#' @param timeout integer; time in seconds before the download times out.
#'   Default 300 seconds; see [download.file].
#' @param load_packages Logical. If TRUE (default), load the namespaces of the
#'   R packages that correspond to the main classes of the loaded object(s), so
#'   that their methods (e.g. `print()`) are available. The packages are not
#'   attached to the search path.
#' @param unwrap_r Logical. If TRUE, and the loaded object is a packed `terra`
#'   object (e.g. `PackedSpatRaster` or `PackedSpatVector`, as created by
#'   [save_as()]), it will be unwrapped using [terra::unwrap].
#' @param ... Additional arguments to be passed to the respective load
#'   functions. [base::load] for `RData` files; [qs2::qs_read] for `qs2` files;
#'   [arrow::read_ipc_file] for `feather` files; and [base::readRDS] for `rds`
#'   files.
#' @author Ahmed El-Gabbas
#' @return Depending on the contents of the `RData` file, this function returns
#'   either a single R object or a named list of R objects. The names of the
#'   list elements (if a list is returned) correspond to the names of the
#'   objects stored within the `RData` file.
#' @export
#' @name load_as
#' @examples
#'
#' file <- tempfile(pattern = "cars_", fileext = ".RData")
#' cars_data <- datasets::cars
#' save(cars_data, file = file)
#'
#' # ---------------------------------------------------------
#' # loading RData using base::load
#' # ---------------------------------------------------------
#'
#' rm(cars_data)
#' (load(file))
#'
#' ls()
#'
#' # ---------------------------------------------------------
#' # Loading as custom object name
#' # ---------------------------------------------------------
#'
#' NewObj <- load_as(file = file)
#'
#' ls()
#'
#' print(tibble::tibble(NewObj))
#'
#' # ---------------------------------------------------------
#' # Loading multiple objects stored in single RData file
#' # ---------------------------------------------------------
#'
#' # store three objects to single RData file
#' mtcars2 <- mtcars3 <- mtcars
#'
#' # save in the order of mtcars2, mtcars3, mtcars
#' TempFile_1 <- tempfile(pattern = "mtcars_", fileext = ".RData")
#' save(mtcars2, mtcars3, mtcars, file = TempFile_1)
#'
#' # save in another order: mtcars, mtcars2, mtcars3
#' TempFile_2 <- tempfile(pattern = "mtcars_", fileext = ".RData")
#' save(mtcars, mtcars2, mtcars3, file = TempFile_2)
#'
#' # loading as a single list  with 3 items, keeping original order
#' mtcars_all_1 <- load_as(TempFile_1)
#' str(mtcars_all_1, 1)
#'
#' mtcars_all_2 <- load_as(TempFile_2)
#' str(mtcars_all_2, 1)
load_as <- function(
  file = NULL, n_threads = 1L, timeout = 300L, load_packages = TRUE,
  unwrap_r = FALSE, ...
) {
  if (is.null(file)) ecokit::stop_ctx("file or URL cannot be NULL")

  if (rlang::is_empty(file)) {
    ecokit::stop_ctx(
      "`file` cannot be empty",
      class_file = class(file),
      include_backtrace = TRUE
    )
  }

  if (!is.character(file) || length(file) != 1L || is.na(file) ||
    !nzchar(file)) {
    ecokit::stop_ctx(
      "`file` must be a single non-empty character string",
      file = file,
      class_file = class(file)
    )
  }

  if (!is.numeric(n_threads) || n_threads < 1L) {
    ecokit::stop_ctx(
      "`n_threads` must be a positive integer",
      n_threads = n_threads
    )
  }

  if (!is.numeric(timeout) || timeout < 1L) {
    ecokit::stop_ctx("`timeout` must be a positive integer", timeout = timeout)
  }

  if (grepl("^(https?|ftp)://", file, ignore.case = TRUE)) {
    # replace spaces with %20
    if (stringr::str_detect(file, " ")) {
      file <- stringr::str_replace_all(file, " ", "%20")
    }

    if (isFALSE(ecokit::check_url(file))) {
      ecokit::stop_ctx("URL is not valid", file = file)
    }

    if (!requireNamespace("withr", quietly = TRUE)) {
      ecokit::stop_ctx(
        "The `withr` package is required to manage temporary options."
      )
    }

    withr::local_options(list(timeout = timeout))

    # Download file to temporary location
    temp_file <- tempfile(fileext = paste0(".", tools::file_ext(file)))
    utils::download.file(file, destfile = temp_file, mode = "wb", quiet = TRUE)
    file <- temp_file

    # remove the temporary file at the end of the function execution
    on.exit(file.remove(temp_file), add = TRUE)
  }

  if (!fs::file_exists(file)) {
    ecokit::stop_ctx("`file` does not exist", file = file)
  }

  # file extension
  extension <- stringr::str_to_lower(tools::file_ext(file))

  # check if arrow is installed
  if (extension == "feather" && !requireNamespace("arrow", quietly = TRUE)) {
    ecokit::stop_ctx("The `arrow` package is required to read feather files.")
  }

  output_file <- switch(extension,
    qs2 = qs2::qs_read(file = file, nthreads = n_threads, ...),
    rdata = {
      # Load into a separate environment so that loaded objects cannot
      # overwrite the function's own variables; keep the saved order
      load_env <- new.env()
      in_file_0 <- load(file, envir = load_env, ...)

      if (length(in_file_0) == 1L) {
        load_env[[in_file_0]]
      } else {
        mget(in_file_0, envir = load_env)
      }
    },
    rds = readRDS(file, ...),
    feather = arrow::read_ipc_file(file = file, ...),
    ecokit::stop_ctx(
      "Unknown file extension",
      file = file, extension = extension
    )
  )

  packed_classes <- c(
    "PackedSpatRaster", "PackedSpatVector", "PackedSpatRasterDC",
    "PackedSpatExtent"
  )
  if (inherits(output_file, packed_classes) && unwrap_r) {
    output_file <- terra::unwrap(output_file)
  }

  # ***********************************************************************

  # Optionally load required packages as determined by object class

  if (isFALSE(load_packages)) {
    return(output_file)
  }

  # Mapping of object classes to required packages
  class_to_package <- list(
    sdmModels = "sdm", sdmdata = "sdm", maxent = c("dismo", "rJava"),
    domain.dismo = "dismo", bioclim.dismo = "dismo", brt = "gbm", gam = "mgcv",
    ranger = "ranger", rbf = "RSNNS", mlp = "RSNNS", cart = "tree",
    mda = "mda", fda = "mda", glmnet = "glmnet", mars = "earth", rbf = "RSNNS",
    maxNet = "maxnet", rf = "randomForest", svm = "kernlab", rpart = "rpart",
    fs_path = "fs", sf = "sf", sfc = "sf", SpatVector = "terra",
    SpatRaster = "terra", SpatExtent = "terra", PackedSpatRaster = "terra",
    PackedSpatVector = "terra",
    Extent = "raster", Raster = "raster", RasterLayer = "raster",
    RasterStack = "raster", RasterBrick = "raster", data.table = "data.table",
    tbl_df = "tibble", SpatialPoints = "sp", SpatialPolygons = "sp",
    SpatialLines = "sp"
  )

  classes <- class(output_file)

  if (inherits(output_file, "sdmModels")) {
    classes <- c(as.character(output_file@run.info$method), classes)
  } else if (inherits(output_file, "tbl_df") && nrow(output_file) > 0L) {
    is_sdm_models <- purrr::map_chr(
      .x = seq_len(ncol(output_file)),
      .f = function(x) {
        col_data <- dplyr::pull(output_file, x)[[1L]]
        if (isS4(col_data) && inherits(col_data, "sdmModels")) {
          as.character(col_data@run.info$method)
        } else {
          NA_character_
        }
      }
    ) |>
      stats::na.omit() |>
      as.character()

    if (length(is_sdm_models) > 0L) {
      classes <- c(is_sdm_models, classes)
    }
  } else if (inherits(output_file, "list") && length(output_file) > 0L) {
    classes <- purrr::map(
      .x = output_file,
      .f = function(x) {
        if (inherits(x, "PackedSpatRaster")) {
          return("PackedSpatRaster")
        }
        if (isS4(x) || length(x) == 0L || is.null(x[[1L]])) {
          return(character(0L))
        }
        class(x[[1L]])
      }
    ) |>
      unlist() |>
      c(classes) |>
      unname() |>
      unique()
  }

  # Load (not attach) the namespaces, which registers their methods without
  # changing the search path
  packages <- unique(unlist(class_to_package[unname(unique(classes))]))
  for (pkg in packages) {
    suppressWarnings(suppressMessages(requireNamespace(pkg, quietly = TRUE)))
  }

  # ***********************************************************************

  return(output_file)
}

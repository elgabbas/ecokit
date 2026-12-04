## |------------------------------------------------------------------------| #
# scale_0_1 ----
## |------------------------------------------------------------------------| #

#' Scale a raster object’s values to a range between 0 and 1
#'
#' Scales the values of a `SpatRaster` (from the `terra` package), `Raster*`
#' (from the `raster` package), or a raster file loaded via [terra::rast()] to a
#' range between 0 and 1.
#'
#' @param raster A `SpatRaster`, `PackedSpatRaster`, `RasterLayer`,
#'   `RasterStack`, `RasterBrick` object, or a character string specifying the
#'   path to a raster file that can be loaded with [terra::rast()] (e.g.,
#'   GeoTIFF, NetCDF).
#' @return A `SpatRaster` object with all values scaled between 0 and 1, with
#'   the layer names of the input.
#' @note This function accepts a `SpatRaster`, `Raster*` object, or a file path.
#'   `Raster*` objects are coerced to `SpatRaster` using [terra::rast()], and
#'   file paths are loaded as `SpatRaster`. Each layer is scaled separately,
#'   using its own minimum and maximum values. Layers with constant values or
#'   no values cannot be scaled and give an error.
#' @author Ahmed El-Gabbas
#' @export
#' @examples
#' ecokit::load_packages(terra, raster, fs, ggplot2, tidyterra)
#'
#' # Setup temporary directory
#' temp_dir <- fs::path_temp("scale_0_1")
#' fs::dir_create(temp_dir)
#'
#' # Example with SpatRaster
#' r <- terra::rast(ncols = 10, nrows = 10)
#' terra::values(r) <- rnorm(terra::ncell(r))
#' r_scaled <- scale_0_1(r)
#' c(r, r_scaled)
#'
#' # Example with RasterLayer
#' r_raster <- raster::raster(ncol = 10, nrow = 10)
#' raster::values(r_raster) <- rnorm(raster::ncell(r_raster))
#' r_raster_scaled <- scale_0_1(r_raster)
#' c(r_raster, r_raster_scaled)
#'
#' # Example with file path
#' r_file <- fs::path(temp_dir, "raster.tif")
#' terra::writeRaster(r, r_file, overwrite = TRUE)
#' r_file_scaled <- scale_0_1(r_file)
#' c(terra::rast(r_file), r_file_scaled)
#'
#' # Visualize results
#' ggplot2::ggplot() +
#'   tidyterra::geom_spatraster(data = r, maxcell = Inf) +
#'   ggplot2::theme_minimal()
#'
#' ggplot2::ggplot() +
#'   tidyterra::geom_spatraster(data = r_scaled, maxcell = Inf) +
#'   ggplot2::theme_minimal()
#'
#' # clean up
#' fs::dir_delete(temp_dir)

scale_0_1 <- function(raster) {

  # Handle file path input
  if (is.character(raster)) {
    if (!fs::file_exists(raster)) {
      ecokit::stop_ctx(
        "File does not exist", file = ecokit::normalize_path(raster))
    }

    tryCatch({
      raster <- terra::rast(raster)
    }, error = function(e) {
      ecokit::stop_ctx(
        "Failed to load raster file with terra::rast()",
        file = ecokit::normalize_path(raster))
    })
  }

  # Input validation
  accepted_classes <- c(
    "SpatRaster", "RasterLayer", "RasterStack",
    "RasterBrick", "PackedSpatRaster")

  if (!is.character(raster) && !inherits(raster, accepted_classes)) {
    ecokit::stop_ctx(
      paste0(
        "`raster` must be a SpatRaster, RasterLayer, RasterStack, ",
        "RasterBrick, PackedSpatRaster or a file path loadable by ",
        "terra::rast()"))
  }

  if (inherits(raster, "PackedSpatRaster")) {
    raster <- terra::unwrap(raster)
  }

  # Coerce Raster* to SpatRaster if necessary
  if (inherits(raster, c("RasterLayer", "RasterStack", "RasterBrick"))) {
    raster <- terra::rast(raster)
  }

  # Minimum and maximum values of each layer
  min_value <- terra::global(raster, "min", na.rm = TRUE)$min
  max_value <- terra::global(raster, "max", na.rm = TRUE)$max
  range_value <- max_value - min_value

  # Layers with constant values or without values cannot be scaled
  invalid <- !is.finite(range_value) | range_value == 0L
  if (any(invalid)) {
    ecokit::stop_ctx(
      "Raster has constant values or no values; cannot scale to [0, 1]",
      layers = names(raster)[invalid])
  }

  # Scale each layer to [0, 1]; terra recycles the vectors over layers
  (raster - min_value) / range_value
}

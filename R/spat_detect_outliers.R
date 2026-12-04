#' Detect spatially isolated occupied raster cells
#'
#' Identify raster cells with value `1` whose nearest neighbouring occupied cell
#' is farther than a specified distance threshold.
#'
#' This function is designed for large spatial rasters and uses an efficient
#' nearest-neighbour search based on a kd-tree implementation ([RANN::nn2()]),
#' making it suitable for datasets containing thousands of occupied cells.
#'
#' Spatial outlier detection is particularly useful in species distribution
#' modelling (SDMs), biodiversity analyses, and ecological cleaning workflows,
#' where isolated records may represent:
#'
#' - georeferencing errors,
#' - accidental introductions,
#' - strong sampling artefacts,
#' - implausible dispersal events,
#' - or genuinely isolated populations requiring further inspection.
#'
#' Removing or reviewing extreme spatial outliers before model fitting can
#' substantially improve SDM realism, reduce extrapolation artefacts, and
#' prevent inflated environmental niche estimates.
#'
#' @param r A single-layer `terra::SpatRaster` (or `PackedSpatRaster`). Cells
#'   with value `1` are treated as occupied/presence cells.
#' @param threshold Numeric. Minimum nearest-neighbour distance (in kilometers)
#'   required for a cell to be classified as a spatial outlier. For example:
#'   `threshold = 100` identifies occupied cells located more than 100 km from
#'   any other occupied cell.
#' @param plot_outliers Logical. If `TRUE` (default), plots the raster and
#'   highlights detected spatial outliers in red.
#'
#' @author Ahmed El-Gabbas
#'
#' @return A tibble with one row per detected outlier containing:
#'
#' - `cell`: Raster cell index.
#' - `x`: x coordinate of the cell center.
#' - `y`: y coordinate of the cell center.
#' - `dist_km`: Distance (km) to the nearest occupied neighbouring cell.
#'
#'   Returned rows are ordered from most isolated to least isolated.
#'
#' @details The function performs the following steps: 1) extracts raster cells
#'   with value `1`; 2) converts cells to coordinates; 3) computes
#'   nearest-neighbour distances using a kd-tree search; and 4) identifies cells
#'   whose nearest occupied neighbour exceeds the specified distance threshold.
#'
#'   Computational complexity is approximately: \deqn{O(n \log n)}, making the
#'   approach feasible for very large rasters.
#'
#'   Unlike full pairwise distance matrices, this implementation avoids
#'   quadratic memory growth and remains memory efficient even for large
#'   occupancy datasets.
#'
#'   For geographic (longitude/latitude) rasters, distances are great-circle
#'   distances on a sphere with the mean Earth radius. For projected rasters,
#'   distances are computed in the units of the CRS and converted to kilometres
#'   with [terra::linearUnits()]. Rasters without a CRS are assumed to use
#'   metres, with a warning.
#'
#' @examples
#' library(terra)
#'
#' r <- terra::rast(
#'   nrows = 200, ncols = 200, xmin = 4000000, xmax = 5000000,
#'   ymin = 2500000, ymax = 3500000, crs = "EPSG:3035", vals = NA_real_)
#'
#' # Simulated occupied cells
#' set.seed(100)
#' occ <- sample(terra::ncell(r), size = 2000)
#' r[occ] <- 1
#'
#' # Detect cells isolated by >30 km
#' detect_outliers(r, threshold = 30)
#' @export

detect_outliers <- function(r, threshold = 100L, plot_outliers = TRUE) {

  dist_km <- NULL

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Check required packages
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  ecokit::check_packages("RANN")

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Unwrap PackedSpatRaster if needed
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  if (inherits(r, "PackedSpatRaster")) {
    r <- terra::unwrap(r)
  }

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Validate input
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  if (!inherits(r, "SpatRaster")) {
    ecokit::stop_ctx("`r` must be a SpatRaster", class_r = class(r))
  }
  if (terra::nlyr(r) != 1L) {
    ecokit::stop_ctx(
      "`r` must have a single layer", n_layers = terra::nlyr(r))
  }
  ecokit::check_args(
    args_to_check = "threshold", args_type = "numeric", allow_na = FALSE)
  ecokit::check_args(
    args_to_check = "plot_outliers", args_type = "logical", allow_na = FALSE)
  if (threshold < 0L) {
    ecokit::stop_ctx("`threshold` must not be negative", threshold = threshold)
  }

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Extract occupied cells
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  vals <- terra::values(x = r, mat = FALSE)
  idx <- which(vals == 1L)

  if (length(idx) < 2L) {
    ecokit::stop_ctx(
      "Need at least two occupied cells", n_occupied = length(idx))
  }

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Convert occupied cells to coordinates
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  xy <- terra::xyFromCell(r, idx)

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Compute nearest-neighbour distances (km)
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  #
  # k = 2 because:
  #   neighbour 1 = the point itself
  #   neighbour 2 = nearest OTHER occupied cell
  #
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  if (nzchar(terra::crs(r))) {
    lonlat <- terra::is.lonlat(r)
    unit_m <- terra::linearUnits(r)
  } else {
    warning(
      "`r` has no coordinate reference system; its coordinates are assumed ",
      "to be in metres", call. = FALSE)
    lonlat <- FALSE
    unit_m <- 1.0
  }

  if (lonlat) {
    # Nearest neighbours of points on the unit sphere: the shortest chord is
    # also the shortest great-circle distance, which is then converted to km
    rad <- xy * pi / 180.0
    xyz <- cbind(
      cos(rad[, 2L]) * cos(rad[, 1L]), cos(rad[, 2L]) * sin(rad[, 1L]),
      sin(rad[, 2L]))
    chord <- RANN::nn2(data = xyz, query = xyz, k = 2L)$nn.dists[, 2L]
    nn_km <- 2.0 * 6371.0088 * asin(pmin(chord / 2.0, 1.0))
  } else {
    nn <- RANN::nn2(data = xy, query = xy, k = 2L)$nn.dists[, 2L]
    nn_km <- nn * unit_m / 1000.0
  }

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Identify spatial outliers
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  keep <- nn_km > threshold

  out <- tibble::tibble(
    cell = idx[keep], x = xy[keep, 1L], y = xy[keep, 2L],
    dist_km = nn_km[keep]) |>
    dplyr::arrange(dplyr::desc(dist_km))

  # ||||||||||||||||||||||||||||||||||||||||||||||||||||
  # Optional plotting
  # ||||||||||||||||||||||||||||||||||||||||||||||||||||

  if (plot_outliers && nrow(out) > 0L) {
    terra::plot(r)
    graphics::points(out$x, out$y, pch = 16L, cex = 1.5, col = "red")
  }

  out
}

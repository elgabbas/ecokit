# List and Download Files from a Zenodo Record

These functions provide an R interface to list all files in a Zenodo
record and to download one of those files (optionally reading it into
R).

## Usage

``` r
zenodo_file_list(record_id)

zenodo_download_file(
  record_id = NULL,
  file_name = NULL,
  dest_file = NULL,
  read_func = NULL,
  delete_temp = TRUE,
  unwrap_r = TRUE,
  verbose = FALSE,
  check_md5sum = TRUE,
  timeout = 600L,
  ...
)
```

## Arguments

- record_id:

  Character or numeric. The Zenodo record ID (e.g., `"1234567"`).

- file_name:

  Character. The file key (or filename) as listed in the Zenodo record.

- dest_file:

  Character (optional). Local destination path to save the downloaded
  file. If `NULL` (default), a temporary file is created and deleted if
  `read_func` is used.

- read_func:

  Function (optional). A function to read or process the downloaded file
  (e.g., [`read.csv()`](https://rdrr.io/r/utils/read.table.html),
  `readr::read_csv()`,
  [`readLines()`](https://rdrr.io/r/base/readLines.html),
  `readxl::read_excel()`, etc.). If `NULL`, only the file path is
  returned.

- delete_temp:

  Logical. Whether to delete temporary files after reading them with
  `read_func`. Default is `TRUE`. Set to `FALSE` if you need the file to
  persist or if you're experiencing "resource busy" errors with complex
  read functions.

- unwrap_r:

  Logical. If `read_func` returns an `PackedSpatRaster` or
  `PackedSpatVector` object, this argument controls whether to unwrap
  packed objects using
  [`terra::unwrap()`](https://rspatial.github.io/terra/reference/wrap.html).
  Default is `TRUE`.

- verbose:

  Logical. Whether to print progress messages during download. Default
  is `FALSE`.

- check_md5sum:

  Logical. Whether to verify the MD5 checksum of the downloaded file
  against the checksum provided by Zenodo. Default is `TRUE`. If the
  checksums do not match, an error is raised and the file is deleted.
  Set to `FALSE` to skip this verification step.

- timeout:

  Numeric. Maximum time (in seconds) to wait for the download to
  complete. Default is `600L` seconds (10 minutes). Increase this value
  for larger files or slower connections.

- ...:

  Additional arguments passed to `read_func`.

## Value

- `zenodo_file_list` returns a `tibble` with metadata for each file in
  the Zenodo record, including file key, filename, download link, and
  record-level metadata such as title, DOI, and creation dates.

- `zenodo_download_file`: If `read_func` is `NULL`, returns the path to
  the downloaded file. If `read_func` is provided, returns the output of
  that function.

## Details

- `zenodo_file_list()` lists all files and their metadata for a given
  Zenodo record.

- `zenodo_download_file()` downloads a specified file from a Zenodo
  record and can optionally read its contents into R using a
  user-supplied function.

## Author

Ahmed El-Gabbas

## Examples

``` r
if (FALSE) { # \dontrun{
# These examples download files from Zenodo.
require(ecokit)
ecokit::load_packages(terra, dplyr, fs)

files <- zenodo_file_list("6620748")
dplyr::glimpse(files)

# --------------------------------------------

# Download as file only
pdf_file <- zenodo_download_file(
  record_id = "1234567", file_name = "article.pdf")
print(pdf_file)

ecokit::file_type(pdf_file)
try(fs::file_delete(pdf_file), silent = TRUE)

# --------------------------------------------

# Download and read NetCDF as SpatRaster
nc_file <- zenodo_download_file(
  record_id = "6620748",
  file_name = "100Ma_Pohletal2022_DIB_PhaneroContinentalClimate.nc",
  read_func = terra::rast)

print(class(nc_file))

print(nc_file)

terra::inMemory(nc_file)

# --------------------------------------------

# Download and read NetCDF as SpatRaster; using custom function
nc_file2 <- zenodo_download_file(
  record_id = "6620748",
  file_name = "100Ma_Pohletal2022_DIB_PhaneroContinentalClimate.nc",
  read_func = \(x) terra::rast(x) * 10)

print(class(nc_file2))

print(nc_file2)

terra::inMemory(nc_file2)

# --------------------------------------------

terra::app(nc_file, "range")
terra::app(nc_file2, "range")
} # }
```

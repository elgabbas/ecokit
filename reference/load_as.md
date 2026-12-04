# Load objects from `RData` / `qs2` / `rds` / `feather` file

This function loads an `RData` file specified by the `file` parameter.
If the `RData` file contains a single object, that object is returned
directly. If the file contains multiple objects, they are returned as a
list with each object accessible by its name. This allows for flexible
handling of loaded data without needing to know the names of the objects
stored within the RData file ahead of time. The function also supports
loading `feather`, `qs2` and `rds` files.

## Usage

``` r
load_as(
  file = NULL,
  n_threads = 1L,
  timeout = 300L,
  load_packages = TRUE,
  unwrap_r = FALSE,
  ...
)
```

## Arguments

- file:

  Character. the file path or URL of the file to be loaded. If `file` is
  a URL (starting with `http://`, `https://` or `ftp://`), the function
  will download the file from the URL to a temporary file and load it.

- n_threads:

  Number of threads to use when reading `qs2` files. See
  [qs2::qs_read](https://rdrr.io/pkg/qs2/man/qs_read.html).

- timeout:

  integer; time in seconds before the download times out. Default 300
  seconds; see
  [download.file](https://rdrr.io/r/utils/download.file.html).

- load_packages:

  Logical. If TRUE (default), load the namespaces of the R packages that
  correspond to the main classes of the loaded object(s), so that their
  methods (e.g. [`print()`](https://rdrr.io/r/base/print.html)) are
  available. The packages are not attached to the search path.

- unwrap_r:

  Logical. If TRUE, and the loaded object is a packed `terra` object
  (e.g. `PackedSpatRaster` or `PackedSpatVector`, as created by
  [`save_as()`](https://elgabbas.github.io/ecokit/reference/save_as.md)),
  it will be unwrapped using
  [terra::unwrap](https://rspatial.github.io/terra/reference/wrap.html).

- ...:

  Additional arguments to be passed to the respective load functions.
  [base::load](https://rdrr.io/r/base/load.html) for `RData` files;
  [qs2::qs_read](https://rdrr.io/pkg/qs2/man/qs_read.html) for `qs2`
  files;
  [arrow::read_ipc_file](https://arrow.apache.org/docs/r/reference/read_ipc_file.html)
  for `feather` files; and
  [base::readRDS](https://rdrr.io/r/base/readRDS.html) for `rds` files.

## Value

Depending on the contents of the `RData` file, this function returns
either a single R object or a named list of R objects. The names of the
list elements (if a list is returned) correspond to the names of the
objects stored within the `RData` file.

## Author

Ahmed El-Gabbas

## Examples

``` r

file <- tempfile(pattern = "cars_", fileext = ".RData")
cars_data <- datasets::cars
save(cars_data, file = file)

# ---------------------------------------------------------
# loading RData using base::load
# ---------------------------------------------------------

rm(cars_data)
(load(file))
#> [1] "cars_data"

ls()
#> [1] "cars_data" "file"     

# ---------------------------------------------------------
# Loading as custom object name
# ---------------------------------------------------------

NewObj <- load_as(file = file)

ls()
#> [1] "NewObj"    "cars_data" "file"     

print(tibble::tibble(NewObj))
#> # A tibble: 50 × 2
#>    speed  dist
#>    <dbl> <dbl>
#>  1     4     2
#>  2     4    10
#>  3     7     4
#>  4     7    22
#>  5     8    16
#>  6     9    10
#>  7    10    18
#>  8    10    26
#>  9    10    34
#> 10    11    17
#> 11    11    28
#> 12    12    14
#> 13    12    20
#> 14    12    24
#> 15    12    28
#> 16    13    26
#> 17    13    34
#> 18    13    34
#> 19    13    46
#> 20    14    26
#> 21    14    36
#> 22    14    60
#> 23    14    80
#> 24    15    20
#> 25    15    26
#> 26    15    54
#> 27    16    32
#> 28    16    40
#> 29    17    32
#> 30    17    40
#> 31    17    50
#> 32    18    42
#> 33    18    56
#> 34    18    76
#> 35    18    84
#> 36    19    36
#> 37    19    46
#> 38    19    68
#> 39    20    32
#> 40    20    48
#> 41    20    52
#> 42    20    56
#> 43    20    64
#> 44    22    66
#> 45    23    54
#> 46    24    70
#> 47    24    92
#> 48    24    93
#> 49    24   120
#> 50    25    85

# ---------------------------------------------------------
# Loading multiple objects stored in single RData file
# ---------------------------------------------------------

# store three objects to single RData file
mtcars2 <- mtcars3 <- mtcars

# save in the order of mtcars2, mtcars3, mtcars
TempFile_1 <- tempfile(pattern = "mtcars_", fileext = ".RData")
save(mtcars2, mtcars3, mtcars, file = TempFile_1)

# save in another order: mtcars, mtcars2, mtcars3
TempFile_2 <- tempfile(pattern = "mtcars_", fileext = ".RData")
save(mtcars, mtcars2, mtcars3, file = TempFile_2)

# loading as a single list  with 3 items, keeping original order
mtcars_all_1 <- load_as(TempFile_1)
str(mtcars_all_1, 1)
#> List of 3
#>  $ mtcars2:'data.frame': 32 obs. of  11 variables:
#>  $ mtcars3:'data.frame': 32 obs. of  11 variables:
#>  $ mtcars :'data.frame': 32 obs. of  11 variables:

mtcars_all_2 <- load_as(TempFile_2)
str(mtcars_all_2, 1)
#> List of 3
#>  $ mtcars :'data.frame': 32 obs. of  11 variables:
#>  $ mtcars2:'data.frame': 32 obs. of  11 variables:
#>  $ mtcars3:'data.frame': 32 obs. of  11 variables:
```

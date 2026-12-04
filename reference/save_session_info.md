# Save session information to a text file

Saves R session information, including platform details, package
versions, and optionally, a summary of objects in the session, to a text
file.

## Usage

``` r
save_session_info(out_directory = getwd(), session_info = NULL, prefix = "S")
```

## Arguments

- out_directory:

  Character. Directory path where the output file is saved. Defaults to
  the current working directory
  ([`base::getwd()`](https://rdrr.io/r/base/getwd.html)).

- session_info:

  An optional tibble or data frame with object details (e.g., from
  [`save_session()`](https://elgabbas.github.io/ecokit/reference/save_session.md)).
  If provided, details of objects (e.g., names and sizes in MB) are
  appended to the output file. Defaults to `NULL`.

- prefix:

  Character. Prefix for the output file name. Defaults to `"S"`.

## Value

Invisible `NULL`. Used for its side effect of writing session
information to a file.

## Examples

``` r
load_packages(fs)

# Save session info without object details
temp_dir <- fs::path_temp("save_session_info")
fs::dir_create(temp_dir)

save_session_info(out_directory = temp_dir)
#> Saving session info to:
#> /tmp/RtmpXaa7wB/save_session_info/S_20261204_0338.txt

saved_file <- list.files(
  temp_dir, pattern = "S_.+txt$", full.names = TRUE) |>
  ecokit::normalize_path()
(saved_file <- saved_file[length(saved_file)])
#> /tmp/RtmpXaa7wB/save_session_info/S_20261204_0338.txt

cat(readLines(saved_file), sep = "\n")
#> 
#> --------------------------------------------------
#> Session Info
#> --------------------------------------------------
#> 
#> ─ Session info ───────────────────────────────────────────────────────────────
#>  setting  value
#>  version  R version 4.6.2 (2026-10-29)
#>  os       Ubuntu 26.04.1 LTS
#>  system   x86_64, linux-gnu
#>  ui       X11
#>  language en-GB
#>  collate  C
#>  ctype    C.UTF-8
#>  tz       UTC
#>  date     2026-12-04
#>  pandoc   3.8.3 @ /opt/hostedtoolcache/pandoc/3.8.3/x64/ (via rmarkdown)
#>  quarto   NA
#> 
#> ─ Packages ───────────────────────────────────────────────────────────────────
#>  package      * version  date (UTC) lib source
#>  abind          1.4-8    2024-09-12 [1] RSPM
#>  ape            5.8-1    2024-12-16 [1] RSPM
#>  archive      * 1.1.14   2026-07-30 [1] RSPM
#>  arrow        * 26.0.1.1 2026-11-21 [1] RSPM
#>  askpass        1.2.1    2024-10-04 [1] RSPM
#>  assertthat     0.2.1    2019-03-21 [1] RSPM
#>  BayesLogit     2.4      2026-06-06 [1] RSPM
#>  bit            4.6.0    2025-03-06 [1] RSPM
#>  bit64          4.8.6    2026-09-01 [1] RSPM
#>  bslib          0.12.0   2026-08-04 [1] RSPM
#>  cachem         1.1.0    2024-05-16 [1] RSPM
#>  car          * 3.1-5    2026-02-03 [1] RSPM
#>  carData      * 3.0-6    2026-01-30 [1] RSPM
#>  charport       0.3.0    2026-11-27 [1] RSPM
#>  class          7.3-24   2026-08-03 [3] CRAN (R 4.6.2)
#>  classInt       0.4-11   2025-01-08 [1] RSPM
#>  cli            3.6.6    2026-04-09 [1] RSPM
#>  coda         * 0.19-4.1 2024-01-31 [1] RSPM
#>  codetools      0.2-20   2024-03-31 [3] CRAN (R 4.6.2)
#>  cowplot        1.2.0    2025-07-07 [1] RSPM
#>  crayon         1.5.3    2024-06-20 [1] RSPM
#>  curl           8.2.0    2026-11-23 [1] RSPM
#>  data.table     1.18.6.1 2026-08-24 [1] RSPM
#>  DBI            1.4.0    2026-11-30 [1] RSPM
#>  desc           1.4.3    2023-12-10 [1] RSPM
#>  digest         0.6.39   2025-11-19 [1] RSPM
#>  dismo        * 1.3-16   2024-11-25 [1] RSPM
#>  dotCall64      1.2      2024-10-04 [1] RSPM
#>  downlit        0.4.5    2025-11-14 [1] RSPM
#>  dplyr        * 1.2.1    2026-04-03 [1] RSPM
#>  e1071          1.7-17   2025-12-18 [1] RSPM
#>  ecokit       * 0.2.0    2026-12-04 [1] local
#>  evaluate       1.0.5    2025-08-27 [1] RSPM
#>  fansi          1.0.7    2025-11-19 [1] RSPM
#>  farver         2.1.2    2024-05-13 [1] RSPM
#>  fastmap        1.2.0    2024-05-15 [1] RSPM
#>  fields         18.0     2026-10-13 [1] RSPM
#>  FNN            1.1.4.1  2024-09-22 [1] RSPM
#>  fontawesome    0.5.3    2024-11-16 [1] RSPM
#>  Formula        1.2-6    2026-08-03 [1] RSPM
#>  fs           * 2.1.0    2026-04-18 [1] RSPM
#>  future       * 1.82.0   2026-11-02 [1] RSPM
#>  future.apply   1.21.0   2026-10-16 [1] RSPM
#>  gdata          3.0.1    2024-10-22 [1] RSPM
#>  generics       0.1.4    2025-05-09 [1] RSPM
#>  ggplot2      * 4.0.4    2026-11-14 [1] RSPM
#>  globals        0.20.0   2026-10-11 [1] RSPM
#>  glue           1.8.1    2026-04-17 [1] RSPM
#>  gtable         0.3.6    2024-10-25 [1] RSPM
#>  gtools         3.9.5    2023-11-20 [1] RSPM
#>  Hmsc         * 3.3-7    2025-08-28 [1] RSPM
#>  htmltools      0.5.9    2025-12-04 [1] RSPM
#>  httr           1.4.9    2026-09-01 [1] RSPM
#>  httr2          1.3.0    2026-07-13 [1] RSPM
#>  jquerylib      0.1.4    2021-04-26 [1] RSPM
#>  jsonlite       2.0.0    2025-03-27 [1] RSPM
#>  KernSmooth     2.23-27  2026-08-12 [3] CRAN (R 4.6.2)
#>  knitr          1.52     2026-09-06 [1] RSPM
#>  labeling       0.4.3    2023-08-29 [1] RSPM
#>  lattice        0.23-1   2026-08-12 [3] CRAN (R 4.6.2)
#>  lifecycle      1.0.5    2026-01-08 [1] RSPM
#>  listenv        1.1.0    2026-10-04 [1] RSPM
#>  lobstr         1.2.2    2026-09-01 [1] RSPM
#>  lubridate    * 1.9.5    2026-02-04 [1] RSPM
#>  magrittr     * 2.0.5    2026-04-04 [1] RSPM
#>  maps           3.4.4    2026-10-23 [1] RSPM
#>  MASS           7.3-66   2026-07-15 [3] CRAN (R 4.6.2)
#>  Matrix         1.7-6    2026-07-25 [3] CRAN (R 4.6.2)
#>  MatrixModels   0.5-4    2025-03-26 [1] RSPM
#>  matrixStats    1.5.0    2025-01-07 [1] RSPM
#>  mcmc           0.9-8    2023-11-16 [1] RSPM
#>  MCMCpack       1.7-2    2026-11-18 [1] RSPM
#>  memoise        2.0.1    2021-11-26 [1] RSPM
#>  nlme           3.1-171  2026-09-01 [3] CRAN (R 4.6.2)
#>  nnet         * 7.3-21   2026-08-03 [3] CRAN (R 4.6.2)
#>  nngeo        * 0.4.8    2024-04-17 [1] RSPM
#>  openssl        2.6.0    2026-11-17 [1] RSPM
#>  otel           0.3.0    2026-11-07 [1] RSPM
#>  pak            0.11.2   2026-11-07 [1] RSPM
#>  parallelly     1.50.0   2026-10-31 [1] RSPM
#>  pdftools       3.9.1    2026-09-01 [1] RSPM
#>  pillar         1.11.1   2025-09-17 [1] RSPM
#>  pkgconfig      2.0.3    2019-09-22 [1] RSPM
#>  pkgdown        2.2.1    2026-07-07 [1] any (@2.2.1)
#>  png          * 0.1-9    2026-03-15 [1] RSPM
#>  pracma         2.4.6    2025-10-22 [1] RSPM
#>  pROC           1.19.1   2026-08-27 [1] RSPM
#>  proxy          0.4-29   2025-12-29 [1] RSPM
#>  purrr        * 1.2.2    2026-04-10 [1] RSPM
#>  qpdf           1.4.1    2025-07-02 [1] RSPM
#>  qs2          * 0.5.0    2026-11-28 [1] RSPM
#>  quantreg       6.1      2025-03-10 [1] RSPM
#>  R6             2.6.1    2025-02-15 [1] RSPM
#>  ragg           1.5.2    2026-03-23 [1] RSPM
#>  RANN           2.6.3    2026-08-24 [1] RSPM
#>  raster       * 3.6-32   2025-03-28 [1] RSPM
#>  RColorBrewer   1.1-3    2022-04-03 [1] RSPM
#>  Rcpp           1.1.2    2026-07-05 [1] RSPM
#>  RcppParallel   6.2.1    2026-08-27 [1] RSPM
#>  remotes        2.5.0    2024-03-17 [1] RSPM
#>  rJava        * 1.0-18   2026-04-08 [1] RSPM
#>  rlang          1.3.0    2026-07-05 [1] RSPM
#>  rmarkdown      2.32     2026-09-01 [1] RSPM
#>  RNetCDF        2.11-2   2026-08-04 [1] RSPM
#>  rstudioapi     0.19.0   2026-06-11 [1] RSPM
#>  rvest          1.0.5    2025-08-29 [1] RSPM
#>  rworldmap    * 1.3-8    2023-10-16 [1] RSPM
#>  s2             1.1.13   2026-09-28 [1] RSPM
#>  S7             1.0.0    2026-11-19 [1] RSPM
#>  sass           0.5.0    2026-11-20 [1] RSPM
#>  scales       * 1.4.0    2025-04-24 [1] RSPM
#>  selectr        0.8-1    2026-11-26 [1] RSPM
#>  sessioninfo    1.2.4    2026-06-04 [1] RSPM
#>  sf           * 1.1-4    2026-12-03 [1] CRAN (R 4.6.2)
#>  sp           * 2.2-4    2026-10-11 [1] RSPM
#>  spam           2.11-4   2026-05-29 [1] RSPM
#>  SparseM        1.84-2   2024-07-17 [1] RSPM
#>  statmod        1.5.2    2026-05-17 [1] RSPM
#>  stringi        1.8.9    2026-08-04 [1] RSPM
#>  stringr      * 1.6.0    2025-11-04 [1] RSPM
#>  survival       3.8-12   2026-09-09 [3] CRAN (R 4.6.2)
#>  systemfonts    1.3.4    2026-11-21 [1] RSPM
#>  terra        * 1.9-60   2026-11-20 [1] RSPM
#>  textshaping    1.1.0    2026-11-20 [1] RSPM
#>  tibble       * 3.3.1    2026-01-11 [1] RSPM
#>  tidyr        * 1.3.2    2025-12-19 [1] RSPM
#>  tidyselect     1.2.1    2024-03-11 [1] RSPM
#>  tidyterra    * 1.3.1    2026-11-06 [1] RSPM
#>  timechange     0.4.0    2026-01-29 [1] RSPM
#>  truncnorm      1.0-9    2023-03-20 [1] RSPM
#>  units          1.0-1    2026-03-11 [1] RSPM
#>  utf8           1.2.6    2025-06-08 [1] RSPM
#>  vctrs          0.7.3    2026-04-11 [1] RSPM
#>  viridisLite    0.4.3    2026-02-04 [1] RSPM
#>  whisker        0.4.1    2022-12-05 [1] RSPM
#>  withr          3.0.3    2026-06-19 [1] RSPM
#>  wk             0.9.5    2025-12-18 [1] RSPM
#>  xfun           0.63     2026-11-30 [1] RSPM
#>  xml2           1.6.0    2026-06-22 [1] RSPM
#>  yaml           2.3.12   2025-12-10 [1] RSPM
#> 
#>  [1] /home/runner/work/_temp/Library
#>  [2] /opt/R/4.6.2/lib/R/site-library
#>  [3] /opt/R/4.6.2/lib/R/library
#>  * ── Packages attached to the search path.
#> 
#> ──────────────────────────────────────────────────────────────────────────────

# |||||||||||||||||||||||||||||||||||||||||||||||||

# Save session info with object details
# Create sample objects
df <- data.frame(a = 1:1000)
vec <- rnorm(1000)

# Simulate output from save_session()
session_data <- tibble::tibble(object = c("df", "vec"), size = c(0.1, 0.1))
save_session_info(out_directory = temp_dir, session_info = session_data)
#> Saving session info to:
#> /tmp/RtmpXaa7wB/save_session_info/S_20261204_0338.txt

saved_file <- list.files(
  temp_dir, pattern = "S_.+txt$", full.names = TRUE) |>
  ecokit::normalize_path()
(saved_file <- saved_file[length(saved_file)])
#> /tmp/RtmpXaa7wB/save_session_info/S_20261204_0338.txt

cat(readLines(saved_file), sep = "\n")
#> 
#> --------------------------------------------------
#> Session Info
#> --------------------------------------------------
#> 
#> ─ Session info ───────────────────────────────────────────────────────────────
#>  setting  value
#>  version  R version 4.6.2 (2026-10-29)
#>  os       Ubuntu 26.04.1 LTS
#>  system   x86_64, linux-gnu
#>  ui       X11
#>  language en-GB
#>  collate  C
#>  ctype    C.UTF-8
#>  tz       UTC
#>  date     2026-12-04
#>  pandoc   3.8.3 @ /opt/hostedtoolcache/pandoc/3.8.3/x64/ (via rmarkdown)
#>  quarto   NA
#> 
#> ─ Packages ───────────────────────────────────────────────────────────────────
#>  package      * version  date (UTC) lib source
#>  abind          1.4-8    2024-09-12 [1] RSPM
#>  ape            5.8-1    2024-12-16 [1] RSPM
#>  archive      * 1.1.14   2026-07-30 [1] RSPM
#>  arrow        * 26.0.1.1 2026-11-21 [1] RSPM
#>  askpass        1.2.1    2024-10-04 [1] RSPM
#>  assertthat     0.2.1    2019-03-21 [1] RSPM
#>  BayesLogit     2.4      2026-06-06 [1] RSPM
#>  bit            4.6.0    2025-03-06 [1] RSPM
#>  bit64          4.8.6    2026-09-01 [1] RSPM
#>  bslib          0.12.0   2026-08-04 [1] RSPM
#>  cachem         1.1.0    2024-05-16 [1] RSPM
#>  car          * 3.1-5    2026-02-03 [1] RSPM
#>  carData      * 3.0-6    2026-01-30 [1] RSPM
#>  charport       0.3.0    2026-11-27 [1] RSPM
#>  class          7.3-24   2026-08-03 [3] CRAN (R 4.6.2)
#>  classInt       0.4-11   2025-01-08 [1] RSPM
#>  cli            3.6.6    2026-04-09 [1] RSPM
#>  coda         * 0.19-4.1 2024-01-31 [1] RSPM
#>  codetools      0.2-20   2024-03-31 [3] CRAN (R 4.6.2)
#>  cowplot        1.2.0    2025-07-07 [1] RSPM
#>  crayon         1.5.3    2024-06-20 [1] RSPM
#>  curl           8.2.0    2026-11-23 [1] RSPM
#>  data.table     1.18.6.1 2026-08-24 [1] RSPM
#>  DBI            1.4.0    2026-11-30 [1] RSPM
#>  desc           1.4.3    2023-12-10 [1] RSPM
#>  digest         0.6.39   2025-11-19 [1] RSPM
#>  dismo        * 1.3-16   2024-11-25 [1] RSPM
#>  dotCall64      1.2      2024-10-04 [1] RSPM
#>  downlit        0.4.5    2025-11-14 [1] RSPM
#>  dplyr        * 1.2.1    2026-04-03 [1] RSPM
#>  e1071          1.7-17   2025-12-18 [1] RSPM
#>  ecokit       * 0.2.0    2026-12-04 [1] local
#>  evaluate       1.0.5    2025-08-27 [1] RSPM
#>  fansi          1.0.7    2025-11-19 [1] RSPM
#>  farver         2.1.2    2024-05-13 [1] RSPM
#>  fastmap        1.2.0    2024-05-15 [1] RSPM
#>  fields         18.0     2026-10-13 [1] RSPM
#>  FNN            1.1.4.1  2024-09-22 [1] RSPM
#>  fontawesome    0.5.3    2024-11-16 [1] RSPM
#>  Formula        1.2-6    2026-08-03 [1] RSPM
#>  fs           * 2.1.0    2026-04-18 [1] RSPM
#>  future       * 1.82.0   2026-11-02 [1] RSPM
#>  future.apply   1.21.0   2026-10-16 [1] RSPM
#>  gdata          3.0.1    2024-10-22 [1] RSPM
#>  generics       0.1.4    2025-05-09 [1] RSPM
#>  ggplot2      * 4.0.4    2026-11-14 [1] RSPM
#>  globals        0.20.0   2026-10-11 [1] RSPM
#>  glue           1.8.1    2026-04-17 [1] RSPM
#>  gtable         0.3.6    2024-10-25 [1] RSPM
#>  gtools         3.9.5    2023-11-20 [1] RSPM
#>  Hmsc         * 3.3-7    2025-08-28 [1] RSPM
#>  htmltools      0.5.9    2025-12-04 [1] RSPM
#>  httr           1.4.9    2026-09-01 [1] RSPM
#>  httr2          1.3.0    2026-07-13 [1] RSPM
#>  jquerylib      0.1.4    2021-04-26 [1] RSPM
#>  jsonlite       2.0.0    2025-03-27 [1] RSPM
#>  KernSmooth     2.23-27  2026-08-12 [3] CRAN (R 4.6.2)
#>  knitr          1.52     2026-09-06 [1] RSPM
#>  labeling       0.4.3    2023-08-29 [1] RSPM
#>  lattice        0.23-1   2026-08-12 [3] CRAN (R 4.6.2)
#>  lifecycle      1.0.5    2026-01-08 [1] RSPM
#>  listenv        1.1.0    2026-10-04 [1] RSPM
#>  lobstr         1.2.2    2026-09-01 [1] RSPM
#>  lubridate    * 1.9.5    2026-02-04 [1] RSPM
#>  magrittr     * 2.0.5    2026-04-04 [1] RSPM
#>  maps           3.4.4    2026-10-23 [1] RSPM
#>  MASS           7.3-66   2026-07-15 [3] CRAN (R 4.6.2)
#>  Matrix         1.7-6    2026-07-25 [3] CRAN (R 4.6.2)
#>  MatrixModels   0.5-4    2025-03-26 [1] RSPM
#>  matrixStats    1.5.0    2025-01-07 [1] RSPM
#>  mcmc           0.9-8    2023-11-16 [1] RSPM
#>  MCMCpack       1.7-2    2026-11-18 [1] RSPM
#>  memoise        2.0.1    2021-11-26 [1] RSPM
#>  nlme           3.1-171  2026-09-01 [3] CRAN (R 4.6.2)
#>  nnet         * 7.3-21   2026-08-03 [3] CRAN (R 4.6.2)
#>  nngeo        * 0.4.8    2024-04-17 [1] RSPM
#>  openssl        2.6.0    2026-11-17 [1] RSPM
#>  otel           0.3.0    2026-11-07 [1] RSPM
#>  pak            0.11.2   2026-11-07 [1] RSPM
#>  parallelly     1.50.0   2026-10-31 [1] RSPM
#>  pdftools       3.9.1    2026-09-01 [1] RSPM
#>  pillar         1.11.1   2025-09-17 [1] RSPM
#>  pkgconfig      2.0.3    2019-09-22 [1] RSPM
#>  pkgdown        2.2.1    2026-07-07 [1] any (@2.2.1)
#>  png          * 0.1-9    2026-03-15 [1] RSPM
#>  pracma         2.4.6    2025-10-22 [1] RSPM
#>  pROC           1.19.1   2026-08-27 [1] RSPM
#>  proxy          0.4-29   2025-12-29 [1] RSPM
#>  purrr        * 1.2.2    2026-04-10 [1] RSPM
#>  qpdf           1.4.1    2025-07-02 [1] RSPM
#>  qs2          * 0.5.0    2026-11-28 [1] RSPM
#>  quantreg       6.1      2025-03-10 [1] RSPM
#>  R6             2.6.1    2025-02-15 [1] RSPM
#>  ragg           1.5.2    2026-03-23 [1] RSPM
#>  RANN           2.6.3    2026-08-24 [1] RSPM
#>  raster       * 3.6-32   2025-03-28 [1] RSPM
#>  RColorBrewer   1.1-3    2022-04-03 [1] RSPM
#>  Rcpp           1.1.2    2026-07-05 [1] RSPM
#>  RcppParallel   6.2.1    2026-08-27 [1] RSPM
#>  remotes        2.5.0    2024-03-17 [1] RSPM
#>  rJava        * 1.0-18   2026-04-08 [1] RSPM
#>  rlang          1.3.0    2026-07-05 [1] RSPM
#>  rmarkdown      2.32     2026-09-01 [1] RSPM
#>  RNetCDF        2.11-2   2026-08-04 [1] RSPM
#>  rstudioapi     0.19.0   2026-06-11 [1] RSPM
#>  rvest          1.0.5    2025-08-29 [1] RSPM
#>  rworldmap    * 1.3-8    2023-10-16 [1] RSPM
#>  s2             1.1.13   2026-09-28 [1] RSPM
#>  S7             1.0.0    2026-11-19 [1] RSPM
#>  sass           0.5.0    2026-11-20 [1] RSPM
#>  scales       * 1.4.0    2025-04-24 [1] RSPM
#>  selectr        0.8-1    2026-11-26 [1] RSPM
#>  sessioninfo    1.2.4    2026-06-04 [1] RSPM
#>  sf           * 1.1-4    2026-12-03 [1] CRAN (R 4.6.2)
#>  sp           * 2.2-4    2026-10-11 [1] RSPM
#>  spam           2.11-4   2026-05-29 [1] RSPM
#>  SparseM        1.84-2   2024-07-17 [1] RSPM
#>  statmod        1.5.2    2026-05-17 [1] RSPM
#>  stringi        1.8.9    2026-08-04 [1] RSPM
#>  stringr      * 1.6.0    2025-11-04 [1] RSPM
#>  survival       3.8-12   2026-09-09 [3] CRAN (R 4.6.2)
#>  systemfonts    1.3.4    2026-11-21 [1] RSPM
#>  terra        * 1.9-60   2026-11-20 [1] RSPM
#>  textshaping    1.1.0    2026-11-20 [1] RSPM
#>  tibble       * 3.3.1    2026-01-11 [1] RSPM
#>  tidyr        * 1.3.2    2025-12-19 [1] RSPM
#>  tidyselect     1.2.1    2024-03-11 [1] RSPM
#>  tidyterra    * 1.3.1    2026-11-06 [1] RSPM
#>  timechange     0.4.0    2026-01-29 [1] RSPM
#>  truncnorm      1.0-9    2023-03-20 [1] RSPM
#>  units          1.0-1    2026-03-11 [1] RSPM
#>  utf8           1.2.6    2025-06-08 [1] RSPM
#>  vctrs          0.7.3    2026-04-11 [1] RSPM
#>  viridisLite    0.4.3    2026-02-04 [1] RSPM
#>  whisker        0.4.1    2022-12-05 [1] RSPM
#>  withr          3.0.3    2026-06-19 [1] RSPM
#>  wk             0.9.5    2025-12-18 [1] RSPM
#>  xfun           0.63     2026-11-30 [1] RSPM
#>  xml2           1.6.0    2026-06-22 [1] RSPM
#>  yaml           2.3.12   2025-12-10 [1] RSPM
#> 
#>  [1] /home/runner/work/_temp/Library
#>  [2] /opt/R/4.6.2/lib/R/site-library
#>  [3] /opt/R/4.6.2/lib/R/library
#>  * ── Packages attached to the search path.
#> 
#> ──────────────────────────────────────────────────────────────────────────────
#> 
#> --------------------------------------------------
#> Objects in the current session
#> (except functions and pre-selected objects; Size in megabytes)
#> --------------------------------------------------
#> 
#>  object size
#>      df  0.1
#>     vec  0.1

# clean up
fs::dir_delete(temp_dir)
```

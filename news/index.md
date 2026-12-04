# Changelog

## ecokit 0.2

### Improvements

- ecokit now requires R \>= 4.1.0, as its code uses the native pipe `|>`
  and `\(x)` lambdas.
- Package dependencies
  - `parallelly` and `tools` are now imported instead of suggested,
    because
    [`check_data()`](https://elgabbas.github.io/ecokit/reference/check_data.md),
    [`check_qs()`](https://elgabbas.github.io/ecokit/reference/check_data.md)
    and
    [`validate_n_cores()`](https://elgabbas.github.io/ecokit/reference/validators.md)
    need them on every call.
  - `devtools` and `patchwork` were removed from Suggests as they were
    unused.
  - `httr` is no longer suggested; all web requests now use `httr2`.
  - Functions that need a suggested package now check that it is
    installed before starting, and report the missing package instead of
    failing part-way through.
- [`add_line()`](https://elgabbas.github.io/ecokit/reference/add_line.md)
  restores the previous `xpd` graphics setting instead of always setting
  it to `FALSE`.
- [`add_missing_columns()`](https://elgabbas.github.io/ecokit/reference/add_missing_columns.md)
  replaces a bare name with the values of a character vector of that
  name in the calling function or the global environment (never in
  packages), and otherwise uses the name itself. Previously only the
  parent of the calling environment was searched, so the result depended
  on whether the magrittr pipe was used. Other expressions,
  e.g. `c("a", "b")`, are now evaluated instead of causing an error.
- [`arrange_alphanum()`](https://elgabbas.github.io/ecokit/reference/arrange_alphanum.md)
  accepts any expression that returns a data frame,
  e.g. `arrange_alphanum(tibble::tibble(x = ...), x)`; previously `data`
  had to be the name of an existing object.
- [`assign_env_vars()`](https://elgabbas.github.io/ecokit/reference/assign_env_vars.md)
  assigns the variables in the environment it is called from without
  relying on the internal call depth of `purrr`.
- [`assign_if_not_exist()`](https://elgabbas.github.io/ecokit/reference/assign_if_not_exist.md)
  accepts a bare name for a variable that does not exist yet (previously
  an “object not found” error) and checks only `environment` itself, so
  that functions such as
  [`stats::df`](https://rdrr.io/r/stats/Fdist.html) no longer count as
  existing variables. It returns `NULL` invisibly.
- [`bash_variables()`](https://elgabbas.github.io/ecokit/reference/bash_variables.md)
  keeps `=` characters inside values (e.g. `filter=year=2020`), which
  were previously cut off.
- [`binned_heatmap()`](https://elgabbas.github.io/ecokit/reference/binned_heatmap.md)
  restores the `terra` options `memfrac`, `todisk` and `memmax` when it
  finishes; they previously stayed changed for the rest of the session.
- [`cat_time()`](https://elgabbas.github.io/ecokit/reference/cat_time.md)
  writes the trailing newline(s) to the same destination as the text
  (e.g. `file = ...`), no longer prints a space between blank lines when
  `msg_n_lines > 1`, and takes its default time zone from the new
  `ecokit.time_zone` option (still `"CET"` when unset).
- [`cc()`](https://elgabbas.github.io/ecokit/reference/cc.md) evaluates
  expressions in the environment it is called from, so that
  e.g. `cc(paste0(prefix, 1:2))` works inside functions, and returns an
  unnamed vector.
- [`check_args()`](https://elgabbas.github.io/ecokit/reference/check_args.md)
  reports `NULL` and missing arguments as missing instead of as a length
  mismatch, names the function being checked in its errors, and gains
  `allow_na` to reject `NA` values (the default `TRUE` keeps the old
  behaviour).
- [`check_data()`](https://elgabbas.github.io/ecokit/reference/check_data.md)
  issues one warning for each file that fails when `warning = TRUE`
  (warnings were previously swallowed) and no longer retries files with
  an unsupported extension.
  [`check_qs()`](https://elgabbas.github.io/ecokit/reference/check_data.md)
  now uses `n_threads`, and
  [`check_rdata()`](https://elgabbas.github.io/ecokit/reference/check_data.md)
  and
  [`check_rds()`](https://elgabbas.github.io/ecokit/reference/check_data.md)
  no longer load package namespaces. `timeout` is documented as not
  enforced.
- [`check_gbif()`](https://elgabbas.github.io/ecokit/reference/check_gbif.md)
  reports an error when a single GBIF credential is still missing after
  reading `r_environ`; previously only two or more missing credentials
  were reported.
- [`check_stack_in_memory()`](https://elgabbas.github.io/ecokit/reference/check_stack_in_memory.md)
  accepts `SpatRaster` objects, and `PackedSpatRaster` objects no longer
  cause an error. For an empty stack, it stops after the message.
- [`check_tiff()`](https://elgabbas.github.io/ecokit/reference/check_tiff.md)
  returns `FALSE` when reading a raster gives a corruption warning
  (e.g. `TIFFFillStrip`); such warnings were previously missed. Other
  warnings, e.g. about unknown TIFF tags, are ignored, and single-row
  rasters are no longer reported as invalid.
- [`check_url()`](https://elgabbas.github.io/ecokit/reference/check_URL.md)
  now enforces `timeout`, which was previously ignored, and its default
  is the `timeout` option (60 seconds unless changed). Malformed URLs
  return `FALSE` instead of causing an error.
- [`coda_match_param()`](https://elgabbas.github.io/ecokit/reference/coda_match_param.md)
  now warns when no parameter matches and `warning = TRUE`; the warning
  was never issued before.
- [`detect_outliers()`](https://elgabbas.github.io/ecokit/reference/detect_outliers.md)
  computes great-circle distances for longitude/latitude rasters, which
  previously never had outliers because degrees were treated as metres,
  and converts projected units to kilometres with
  [`terra::linearUnits()`](https://rspatial.github.io/terra/reference/linearUnits.html).
  It requires a single-layer raster and validates `threshold`.
- [`dir_size()`](https://elgabbas.github.io/ecokit/reference/dir_size.md)
  counts only regular files, so that directory entries (e.g. 4 KB each
  on Linux) no longer inflate the total, and reports a missing directory
  as missing instead of unreadable.
- [`file_type()`](https://elgabbas.github.io/ecokit/reference/file_operations.md)
  passes the path to the `file` command as a quoted argument, so paths
  with quotes or `": "` are handled correctly.
- [`find_duplicates()`](https://elgabbas.github.io/ecokit/reference/find_duplicates.md)
  restores the caller’s `future` plan on exit instead of resetting it to
  sequential, and no longer fails when it finds duplicated files in a
  directory without sub-directories or when `extensions` is used.
- [`format_number()`](https://elgabbas.github.io/ecokit/reference/format_number.md)
  no longer pads the elements of a vector input to a common width, and
  no longer needs the `withr` package.
- [`get_inat_obs()`](https://elgabbas.github.io/ecokit/reference/get_inat_obs.md)
  raises an error with the API’s message when a request fails, instead
  of silently dropping the page. `max_results` above 10,000 is reduced
  to 10,000 with a warning, as such windows were truncated by the API.
  `month` without `year` gives a clear error, and results are
  deduplicated on every path.
- [`get_sampling_effort()`](https://elgabbas.github.io/ecokit/reference/sampling_effort.md)
  tries the fallback download whenever `osfr` fails; previously the
  fallback was only used when `verbose = TRUE`.
- [`git_log()`](https://elgabbas.github.io/ecokit/reference/git_log.md)
  quotes the repository path, so paths with spaces work, and no longer
  depends on the operating system’s shell.
- [`info_chunk()`](https://elgabbas.github.io/ecokit/reference/info_chunk.md)
  now honours `info_lines_before = 1`.
- [`integer_breaks()`](https://elgabbas.github.io/ecokit/reference/integer_breaks.md)
  no longer returns repeated breaks for narrow ranges.
- [`is_integer()`](https://elgabbas.github.io/ecokit/reference/validators.md)
  returns `TRUE` for whole numbers beyond the integer range (e.g. `3e9`)
  and `FALSE` for infinite values; both previously caused an error.
- [`load_as()`](https://elgabbas.github.io/ecokit/reference/load_as.md)
  loads the namespaces of the packages matching the loaded object’s
  classes instead of attaching them, loads RData files into a separate
  environment, treats only `http://`, `https://` and `ftp://` paths as
  URLs, and with `unwrap_r = TRUE` also unwraps `PackedSpatExtent` and
  `PackedSpatRasterDC` objects.
- [`load_packages()`](https://elgabbas.github.io/ecokit/reference/load_packages.md)
  installs missing packages from the CRAN mirror set in
  `getOption("repos")`, or from `https://cloud.r-project.org` if none is
  set, instead of always using `http://cran.us.r-project.org`.
- [`load_tar_file()`](https://elgabbas.github.io/ecokit/reference/load_tar_file.md)
  no longer requires the archived `qs` package to load `.qs2` files.
- [`mask_cumulative_pct()`](https://elgabbas.github.io/ecokit/reference/mask_cumulative_pct.md)
  restores the `terra` options `memfrac`, `todisk` and `memmax` when it
  finishes; they previously stayed changed for the rest of the session.
- [`n_decimals()`](https://elgabbas.github.io/ecokit/reference/n_decimals.md)
  counts the decimals of values in scientific notation (e.g. `1e-5` has
  5 decimals, previously 0) and returns `integer(0)` for empty input.
- [`nc_global_attributes()`](https://elgabbas.github.io/ecokit/reference/nc_global_attributes.md)
  reads NetCDF-4 files, including those written by
  [`write_nc()`](https://elgabbas.github.io/ecokit/reference/write_nc.md),
  and files without a `.nc` extension; it no longer needs the `file`
  system command. Attributes with several values are joined with `", "`
  instead of causing an error.
- [`normalize_path()`](https://elgabbas.github.io/ecokit/reference/normalize_path.md)
  expands a leading `~`, so the result is always an absolute path.
- [`raster_dims_km()`](https://elgabbas.github.io/ecokit/reference/raster_dims_km.md)
  now warns, for multi-layer rasters with `exclude_na = TRUE`, that only
  the first layer is used, as documented and implemented; the warning
  previously said that all layers were combined.
- [`save_as()`](https://elgabbas.github.io/ecokit/reference/save_as.md)
  packs `SpatVector`, `SpatRasterDataset`, `SpatRasterCollection` and
  `SpatExtent` objects (not only `SpatRaster`); such objects could not
  be restored before. Character vectors longer than one are saved as
  data, [`I()`](https://rdrr.io/r/base/AsIs.html) marks a single string
  as data, a single string naming an object is looked up in the calling
  environment, and `object_name` can no longer clash with the function’s
  own arguments.
- [`save_session()`](https://elgabbas.github.io/ecokit/reference/save_session.md)
  packs `SpatVector`, `SpatRasterDataset`, `SpatRasterCollection` and
  `SpatExtent` objects with
  [`terra::wrap()`](https://rspatial.github.io/terra/reference/wrap.html)
  (not only `SpatRaster`); such objects could not be restored before.
  Its built-in exclusions are now documented.
- [`scale_0_1()`](https://elgabbas.github.io/ecokit/reference/scale_0_1.md)
  scales each layer of a multi-layer raster separately (previously an
  error) and keeps the layer names.
- [`scrape_link()`](https://elgabbas.github.io/ecokit/reference/scrape_link.md)
  drops `javascript:` and `mailto:` links, as intended.
- [`set_parallel()`](https://elgabbas.github.io/ecokit/reference/set_parallel.md)
  treats `n_cores = NULL` as sequential processing, as documented
  (previously an error), and rejects `NA` values of `n_cores`,
  `future_max_size`, `stop_cluster`, `show_log` and `cat_timestamp`.
- [`split_raster()`](https://elgabbas.github.io/ecokit/reference/split_raster.md)
  restores the previous plot layout after plotting.
- [`stop_ctx()`](https://elgabbas.github.io/ecokit/reference/stop_ctx.md)
  reports the function that called it in the error header (new default
  `call = rlang::caller_env()`); a user-supplied `call` was previously
  ignored. `NULL` metadata values no longer corrupt the metadata
  section, unnamed or reserved metadata names (e.g. `footer`) no longer
  cause errors, and metadata are evaluated only once.
- [`used_packages()`](https://elgabbas.github.io/ecokit/reference/used_packages.md)
  accepts only files ending in `.R` or `.r`; the previous check matched
  almost any path.
- [`validate_slurm_runtime()`](https://elgabbas.github.io/ecokit/reference/validators.md)
  accepts the `"days-hours"` format (e.g. `"5-12"`), and minutes or
  hours above 23 when no days are given (e.g. `"90:00"` and
  `"72:00:00"`), as SLURM does.
- [`zenodo_download_file()`](https://elgabbas.github.io/ecokit/reference/zenodo_tools.md)
  deletes the downloaded file when the server returns an error, as the
  file then holds an error page, and includes the HTTP status in its
  errors. With `verbose = TRUE`, the file size is printed in KB/MB/GB
  rather than KiB/MiB/GiB.
- [`zenodo_file_list()`](https://elgabbas.github.io/ecokit/reference/zenodo_tools.md)
  retries a request up to two more times when Zenodo is busy (HTTP 429
  or 503), and includes the HTTP status in its errors.

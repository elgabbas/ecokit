# ecokit 0.2

## Improvements

* ecokit now requires R >= 4.1.0, as its code uses the native pipe `|>` and `\(x)` lambdas.
* Package dependencies
  - `parallelly` and `tools` are now imported instead of suggested, because `check_data()`, `check_qs()` and `validate_n_cores()` need them on every call.
  - `devtools` and `patchwork` were removed from Suggests as they were unused.
  - `httr` is no longer suggested; all web requests now use `httr2`.
  - Functions that need a suggested package now check that it is installed before starting, and report the missing package instead of failing part-way through.
* `add_line()` restores the previous `xpd` graphics setting instead of always setting it to `FALSE`.
* `add_missing_columns()` replaces a bare name with the values of a character vector of that name in the calling function or the global environment (never in packages), and otherwise uses the name itself. Previously only the parent of the calling environment was searched, so the result depended on whether the magrittr pipe was used. Other expressions, e.g. `c("a", "b")`, are now evaluated instead of causing an error.
* `arrange_alphanum()` accepts any expression that returns a data frame, e.g. `arrange_alphanum(tibble::tibble(x = ...), x)`; previously `data` had to be the name of an existing object.
* `assign_env_vars()` assigns the variables in the environment it is called from without relying on the internal call depth of `purrr`.
* `assign_if_not_exist()` accepts a bare name for a variable that does not exist yet (previously an "object not found" error) and checks only `environment` itself, so that functions such as `stats::df` no longer count as existing variables. It returns `NULL` invisibly.
* `bash_variables()` keeps `=` characters inside values (e.g. `filter=year=2020`), which were previously cut off.
* `binned_heatmap()` restores the `terra` options `memfrac`, `todisk` and `memmax` when it finishes; they previously stayed changed for the rest of the session.
* `cat_time()` writes the trailing newline(s) to the same destination as the text (e.g. `file = ...`), no longer prints a space between blank lines when `msg_n_lines > 1`, and takes its default time zone from the new `ecokit.time_zone` option (still `"CET"` when unset).
* `cc()` evaluates expressions in the environment it is called from, so that e.g. `cc(paste0(prefix, 1:2))` works inside functions, and returns an unnamed vector.
* `check_args()` reports `NULL` and missing arguments as missing instead of as a length mismatch, names the function being checked in its errors, and gains `allow_na` to reject `NA` values (the default `TRUE` keeps the old behaviour).
* `check_data()` issues one warning for each file that fails when `warning = TRUE` (warnings were previously swallowed) and no longer retries files with an unsupported extension. `check_qs()` now uses `n_threads`, and `check_rdata()` and `check_rds()` no longer load package namespaces. `timeout` is documented as not enforced.
* `check_gbif()` reports an error when a single GBIF credential is still missing after reading `r_environ`; previously only two or more missing credentials were reported.
* `check_stack_in_memory()` accepts `SpatRaster` objects, and `PackedSpatRaster` objects no longer cause an error. For an empty stack, it stops after the message.
* `check_tiff()` returns `FALSE` when reading a raster gives a corruption warning (e.g. `TIFFFillStrip`); such warnings were previously missed. Other warnings, e.g. about unknown TIFF tags, are ignored, and single-row rasters are no longer reported as invalid.
* `check_url()` now enforces `timeout`, which was previously ignored, and its default is the `timeout` option (60 seconds unless changed). Malformed URLs return `FALSE` instead of causing an error.
* `coda_match_param()` now warns when no parameter matches and `warning = TRUE`; the warning was never issued before.
* `detect_outliers()` computes great-circle distances for longitude/latitude rasters, which previously never had outliers because degrees were treated as metres, and converts projected units to kilometres with `terra::linearUnits()`. It requires a single-layer raster and validates `threshold`.
* `dir_size()` counts only regular files, so that directory entries (e.g. 4 KB each on Linux) no longer inflate the total, and reports a missing directory as missing instead of unreadable.
* `file_type()` passes the path to the `file` command as a quoted argument, so paths with quotes or `": "` are handled correctly.
* `find_duplicates()` restores the caller's `future` plan on exit instead of resetting it to sequential, and no longer fails when it finds duplicated files in a directory without sub-directories or when `extensions` is used.
* `format_number()` no longer pads the elements of a vector input to a common width, and no longer needs the `withr` package.
* `get_inat_obs()` raises an error with the API's message when a request fails, instead of silently dropping the page. `max_results` above 10,000 is reduced to 10,000 with a warning, as such windows were truncated by the API. `month` without `year` gives a clear error, and results are deduplicated on every path.
* `get_sampling_effort()` tries the fallback download whenever `osfr` fails; previously the fallback was only used when `verbose = TRUE`.
* `git_log()` quotes the repository path, so paths with spaces work, and no longer depends on the operating system's shell.
* `info_chunk()` now honours `info_lines_before = 1`.
* `integer_breaks()` no longer returns repeated breaks for narrow ranges.
* `is_integer()` returns `TRUE` for whole numbers beyond the integer range (e.g. `3e9`) and `FALSE` for infinite values; both previously caused an error.
* `load_as()` loads the namespaces of the packages matching the loaded object's classes instead of attaching them, loads RData files into a separate environment, treats only `http://`, `https://` and `ftp://` paths as URLs, and with `unwrap_r = TRUE` also unwraps `PackedSpatExtent` and `PackedSpatRasterDC` objects.
* `load_packages()` installs missing packages from the CRAN mirror set in `getOption("repos")`, or from `https://cloud.r-project.org` if none is set, instead of always using `http://cran.us.r-project.org`.
* `load_tar_file()` no longer requires the archived `qs` package to load `.qs2` files.
* `mask_cumulative_pct()` restores the `terra` options `memfrac`, `todisk` and `memmax` when it finishes; they previously stayed changed for the rest of the session.
* `n_decimals()` counts the decimals of values in scientific notation (e.g. `1e-5` has 5 decimals, previously 0) and returns `integer(0)` for empty input.
* `nc_global_attributes()` reads NetCDF-4 files, including those written by `write_nc()`, and files without a `.nc` extension; it no longer needs the `file` system command. Attributes with several values are joined with `", "` instead of causing an error.
* `normalize_path()` expands a leading `~`, so the result is always an absolute path.
* `raster_dims_km()` now warns, for multi-layer rasters with `exclude_na = TRUE`, that only the first layer is used, as documented and implemented; the warning previously said that all layers were combined.
* `save_as()` packs `SpatVector`, `SpatRasterDataset`, `SpatRasterCollection` and `SpatExtent` objects (not only `SpatRaster`); such objects could not be restored before. Character vectors longer than one are saved as data, `I()` marks a single string as data, a single string naming an object is looked up in the calling environment, and `object_name` can no longer clash with the function's own arguments.
* `save_session()` packs `SpatVector`, `SpatRasterDataset`, `SpatRasterCollection` and `SpatExtent` objects with `terra::wrap()` (not only `SpatRaster`); such objects could not be restored before. Its built-in exclusions are now documented.
* `scale_0_1()` scales each layer of a multi-layer raster separately (previously an error) and keeps the layer names.
* `scrape_link()` drops `javascript:` and `mailto:` links, as intended.
* `set_parallel()` treats `n_cores = NULL` as sequential processing, as documented (previously an error), and rejects `NA` values of `n_cores`, `future_max_size`, `stop_cluster`, `show_log` and `cat_timestamp`.
* `split_raster()` restores the previous plot layout after plotting.
* `stop_ctx()` reports the function that called it in the error header (new default `call = rlang::caller_env()`); a user-supplied `call` was previously ignored. `NULL` metadata values no longer corrupt the metadata section, unnamed or reserved metadata names (e.g. `footer`) no longer cause errors, and metadata are evaluated only once.
* `used_packages()` accepts only files ending in `.R` or `.r`; the previous check matched almost any path.
* `validate_slurm_runtime()` accepts the `"days-hours"` format (e.g. `"5-12"`), and minutes or hours above 23 when no days are given (e.g. `"90:00"` and `"72:00:00"`), as SLURM does.
* `zenodo_download_file()` deletes the downloaded file when the server returns an error, as the file then holds an error page, and includes the HTTP status in its errors. With `verbose = TRUE`, the file size is printed in KB/MB/GB rather than KiB/MiB/GiB.
* `zenodo_file_list()` retries a request up to two more times when Zenodo is busy (HTTP 429 or 503), and includes the HTTP status in its errors.

# Retrieve iNaturalist research-grade observations

Downloads all research-grade observations from the [iNaturalist
API](https://api.inaturalist.org/v1/docs/) for a given taxon, spatial
bounding box, and optional year and/or month filter.

## Usage

``` r
get_inat_obs(
  taxon_id,
  bounds,
  year = NULL,
  month = NULL,
  max_results = 10000L,
  verbose = TRUE
)
```

## Arguments

- taxon_id:

  `Integer`. iNaturalist taxon ID. Must be a positive integer (e.g.
  `47158` for *Animalia*). Find IDs at
  <https://www.inaturalist.org/taxa>.

- bounds:

  `Numeric`. Geographic bounding box in WGS 84 decimal degrees,
  specified as `c(sw_lat, sw_lng, ne_lat, ne_lng)`.

- year:

  `Integer` (optional). Four-digit calendar year to restrict the query.
  `NULL` retrieves records for all years in a single window, without
  chunking, so it fails with an error when more than `max_results`
  records match; use it only for rare taxa or small areas. Default:
  `NULL`.

- month:

  `Integer` (optional). Calendar month to restrict the query. `NULL`
  iterates over all 12 months automatically. Requires `year`. Default:
  `NULL`.

- max_results:

  `Integer`. Maximum records per API window before the next chunking
  level is triggered. The iNaturalist API returns at most 10,000 records
  per query, so larger values are reduced to 10,000 with a warning.
  Default: `10000L`.

- verbose:

  `Logical`. Whether to print progress messages to the console. Default:
  `TRUE`.

## Value

A deduplicated `tibble` with one row per research-grade observation and
the following columns:

- `id`: `integer` — unique iNaturalist observation ID

- `observed_on`: `character` — ISO 8601 observation date

- `quality_grade`: `character` — always `"research"` for these queries

- `taxon_id`: `integer` — taxon ID of the observed organism

- `taxon_name`: `character` — scientific name

- `latitude`: `numeric` — decimal latitude (WGS 84)

- `longitude`: `numeric` — decimal longitude (WGS 84)

- `place_guess`: `character` — observer-provided locality

- `user_login`: `character` — iNaturalist username

- `uri`: `character` — permanent observation URL

  An empty tibble (0 rows) is returned when no research-grade
  observations exist for the query.

## Details

### Chunking cascade

The iNaturalist API silently caps every query at *10,000 records*. This
function avoids silent truncation through an automatic, multi-level
chunking strategy:

- Level 1: Annual window (year filter) — if the annual count exceeds
  `max_results`, split by month.

- Level 2: Monthly window (month filter) — if the monthly count exceeds
  `max_results`, split by week.

- Level 3: Weekly window (day range filter) — if the weekly count
  exceeds `max_results`, split by day.

- Level 4: Daily window (day range filter) — if the daily count exceeds
  `max_results`, raise an error (spatial bounds too broad).

When `month` is supplied the cascade starts at level 2.

### Differences from `rinat::get_inat_obs()`

- Uses `httr2` (retry, backoff, structured error handling) instead of
  `httr`.

- Automatically handles result sets larger than 10,000 records at any
  temporal granularity, rather than requiring the user to supply chunked
  queries manually.

- Returns deduplicated results; iNaturalist's date-boundary indexing can
  occasionally assign the same observation to two adjacent windows.

- Raises a structured, informative error (with metadata) instead of
  silently truncating when the record ceiling cannot be resolved.

- Validates all inputs before making any network call.

## Author

Ahmed El-Gabbas

## Examples

``` r
if (FALSE) { # \dontrun{
# These examples query the iNaturalist API and take a few minutes.
ecokit::load_packages(purrr)

# European bounding box
europe <- c(25, -30, 75, 50)

# All research-grade observations for a taxon in one month
obs_jan <- get_inat_obs(
  taxon_id = 67835, bounds = europe, year = 2024L, month = 1L)
obs_jan

# All months for one year (monthly / weekly / daily fallback automatic)
obs_2023 <- get_inat_obs(taxon_id = 67835, bounds = europe, year = 2023L)
obs_2023

# Multi-year loop with deduplication
obs_multi <- purrr::map_dfr(
  .x = 2020:2023,
  .f = \(x) get_inat_obs(taxon_id = 67835, bounds = europe, year = x)) |>
  dplyr::distinct(id, .keep_all = TRUE)
obs_multi
} # }
```

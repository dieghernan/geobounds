# Clear the [geobounds](https://CRAN.R-project.org/package=geobounds) cache directory

**Use this function with caution**. By default, it deletes the active
cache directory and all its contents. Use `config = TRUE` to also delete
the [geobounds](https://CRAN.R-project.org/package=geobounds)
configuration directory returned by
[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html). The
`GEOBOUNDS_CACHE_DIR` environment variable is always cleared. See
[`base::Sys.getenv()`](https://rdrr.io/r/base/Sys.getenv.html).

## Usage

``` r
gb_clear_cache(config = FALSE, cached_data = TRUE, quiet = TRUE)
```

## Arguments

- config:

  A logical value. If `TRUE`, delete the
  [geobounds](https://CRAN.R-project.org/package=geobounds)
  configuration directory.

- cached_data:

  A logical value. If `TRUE`, delete the active cache directory and all
  its contents.

- quiet:

  A logical value. If `TRUE`, suppress informational messages.

## Value

[`NULL`](https://rdrr.io/r/base/NULL.html), returned invisibly. This
function is called for its side effects.

## Details

With `config = FALSE`, a directory saved with
`gb_set_cache_dir(install = TRUE)` remains configured and is used again.
To restore the cache state of a fresh
[geobounds](https://CRAN.R-project.org/package=geobounds) installation,
set both `config = TRUE` and `cached_data = TRUE`.

For safety, the function refuses to recursively delete a cache path that
contains the home, working, temporary or package configuration
directory. Use a dedicated cache subdirectory. Inspect the active
directory with
[`gb_detect_cache_dir()`](https://dieghernan.github.io/geobounds/reference/gb_detect_cache_dir.md)
before clearing it. Use
[`gb_set_cache_dir()`](https://dieghernan.github.io/geobounds/reference/gb_set_cache_dir.md)
to configure a cache directory again.

## See also

Cache management functions:
[`gb_detect_cache_dir()`](https://dieghernan.github.io/geobounds/reference/gb_detect_cache_dir.md),
[`gb_set_cache_dir()`](https://dieghernan.github.io/geobounds/reference/gb_set_cache_dir.md)

## Examples

``` r

# Caution: this may modify your current state.

# \dontrun{
my_cache <- gb_detect_cache_dir()
#> ℹ /tmp/RtmpAvv8ek/geobounds
# Set an example cache directory.
ex <- file.path(tempdir(), "example", "cache")
gb_set_cache_dir(ex, quiet = TRUE)

gb_clear_cache(quiet = FALSE)
#> ✔ Deleted the geobounds cache directory /tmp/RtmpAvv8ek/example/cache.

# Restore the initial cache.
gb_set_cache_dir(my_cache)
#> ✔ geobounds cache directory is /tmp/RtmpAvv8ek/geobounds.
#> ℹ To use this cache directory in future sessions, call `gb_set_cache_dir()` with `install = TRUE`.
identical(my_cache, gb_detect_cache_dir())
#> ℹ /tmp/RtmpAvv8ek/geobounds
#> [1] TRUE
# }
```

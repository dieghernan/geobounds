# Set the [geobounds](https://CRAN.R-project.org/package=geobounds) cache directory

Sets the active cache directory and optionally saves it for future
sessions. Use
[`gb_detect_cache_dir()`](https://dieghernan.github.io/geobounds/reference/gb_detect_cache_dir.md)
to find the active cache directory.

## Usage

``` r
gb_set_cache_dir(
  cache_dir = NULL,
  overwrite = FALSE,
  install = FALSE,
  quiet = FALSE
)
```

## Arguments

- cache_dir:

  A path to a cache directory. If `NULL`, the function stores cached
  files in a temporary directory. See
  [`base::tempdir()`](https://rdrr.io/r/base/tempfile.html).

- overwrite:

  A logical value. If `TRUE`, replace a cache directory already saved in
  the configuration file. Used only when `install = TRUE`. In that case,
  the function returns an error if a directory is already saved and
  `overwrite = FALSE`.

- install:

  A logical value. If `TRUE`, save the cache directory for use in future
  sessions. Relative paths are saved as absolute paths. Defaults to
  `FALSE`. If `cache_dir` is `NULL`, this parameter is set to `FALSE`
  automatically.

- quiet:

  A logical value. If `TRUE`, suppress informational messages.

## Value

A [character](https://rdrr.io/r/base/character.html) scalar containing
the path to the cache directory, returned invisibly.

## Details

By default, when no `cache_dir` is set,
[geobounds](https://CRAN.R-project.org/package=geobounds) uses a
directory inside
[`base::tempdir()`](https://rdrr.io/r/base/tempfile.html). Cached files
in this directory are removed when the R session ends. To reuse a cache
directory across R sessions, use
`gb_set_cache_dir(cache_dir = "a/path/here", install = TRUE)`. This
saves the directory in the user configuration path returned by
[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html).

Cached files are reused without checking for upstream changes. See
[`vignette("metadata", package = "geobounds")`](https://dieghernan.github.io/geobounds/articles/metadata.md)
for cache limitations and provenance.

## Cache strategies

- For occasional use, use the default temporary cache directory.

- Set the cache directory for the current session with
  `gb_set_cache_dir(cache_dir = "a/path/here")`.

- Save a persistent cache directory for future R sessions with
  `gb_set_cache_dir(cache_dir = "a/path/here", install = TRUE)`.

- Set the cache directory for an individual download with the
  `cache_dir` argument. See
  [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md).

## See also

[`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
and
[`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md)
use the configured cache directory for downloaded boundary files.
[`tools::R_user_dir()`](https://rdrr.io/r/tools/userdir.html) identifies
standard locations for user-specific files.

Cache management functions:
[`gb_clear_cache()`](https://dieghernan.github.io/geobounds/reference/gb_clear_cache.md),
[`gb_detect_cache_dir()`](https://dieghernan.github.io/geobounds/reference/gb_detect_cache_dir.md)

## Examples

``` r

# Caution: this may modify your current state.

# \dontrun{
my_cache <- gb_detect_cache_dir()
#> ℹ /tmp/RtmpA3NGZF/geobounds

# Set an example cache directory.
ex <- file.path(tempdir(), "example", "cachenew")
gb_set_cache_dir(ex)
#> ✔ geobounds cache directory is /tmp/RtmpA3NGZF/example/cachenew.
#> ℹ To use this cache directory in future sessions, call `gb_set_cache_dir()` with `install = TRUE`.

gb_detect_cache_dir()
#> ℹ /tmp/RtmpA3NGZF/example/cachenew
#> [1] "/tmp/RtmpA3NGZF/example/cachenew"

# Restore the initial cache.
gb_set_cache_dir(my_cache)
#> ✔ geobounds cache directory is /tmp/RtmpA3NGZF/geobounds.
#> ℹ To use this cache directory in future sessions, call `gb_set_cache_dir()` with `install = TRUE`.
identical(my_cache, gb_detect_cache_dir())
#> ℹ /tmp/RtmpA3NGZF/geobounds
#> [1] TRUE
# }

gb_detect_cache_dir()
#> ℹ /tmp/RtmpA3NGZF/geobounds
#> [1] "/tmp/RtmpA3NGZF/geobounds"
```

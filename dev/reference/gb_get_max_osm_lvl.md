# Find the highest available OpenStreetMap administrative level

Summarizes the native OpenStreetMap administrative levels published in
the `"gbOSM"` product. Use
[`gb_get_metadata()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get_metadata.md)
with `release_type = "gbOSM"` to look up the download selectors for a
country.

## Usage

``` r
gb_get_max_osm_lvl(country = "all")
```

## Source

[geoBoundaries OSM
documentation](https://www.geoboundaries.org/api#osm).

## Arguments

- country:

  A character vector of country names or ISO 3166-1 alpha-3 country
  codes. Use `"all"` to include all countries. See also
  [`countrycode::countrycode()`](https://rdrr.io/pkg/countrycode/man/countrycode.html)
  from [countrycode](https://CRAN.R-project.org/package=countrycode).

## Value

A [tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html)
with one row per country found in the metadata. `boundaryISO` is the
country code. `maxOsmAdminLevel` is the highest recorded numeric level
as an integer, or `NA` when no numeric level is recorded, including
countries with only an `OSMUNK` layer. If the query returns no metadata,
the tibble has zero rows.

## Details

The maximum uses `osmAdminLevel` from the metadata, including levels
recorded on standardized ADM layers. The meaning of a numeric level
depends on the country. See
[`vignette("osm", package = "geobounds")`](https://dieghernan.github.io/geobounds/dev/articles/osm.md)
for an example.

## See also

[`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get_max_adm_lvl.md)
summarizes the standardized ADM levels.

Metadata and licensing functions:
[`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get_max_adm_lvl.md),
[`gb_get_metadata()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get_metadata.md)

## Examples

``` r
gb_get_max_osm_lvl("Andorra")
#> # A tibble: 1 × 2
#>   boundaryISO maxOsmAdminLevel
#>   <chr>                  <int>
#> 1 AND                        7
```

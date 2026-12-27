# Retrieve boundary metadata from **geoBoundaries**

Returns boundary metadata from the [**geoBoundaries**
API](https://www.geoboundaries.org/api).

## Usage

``` r
gb_get_metadata(
  country = "all",
  adm_lvl = "all",
  release_type = c("gbOpen", "gbOCHA", "gbSALB", "gbOSM", "gbNaturalEarth")
)
```

## Source

[**geoBoundaries** API](https://www.geoboundaries.org/api).

## Arguments

- country:

  A character vector of country names or ISO 3166-1 alpha-3 country
  codes. Use `"all"` to include all countries. See also
  [`countrycode::countrycode()`](https://rdrr.io/pkg/countrycode/man/countrycode.html)
  from [countrycode](https://CRAN.R-project.org/package=countrycode).

- adm_lvl:

  ADM level. Accepted values are `"all"` (all available levels) or the
  ADM level (`"adm0"` is the country boundary, `"adm1"` is the first
  level of subnational boundaries, `"adm2"` is the second level and so
  on). Uppercase versions (`"ADM1"`) and level numbers (`0`, `1`, `2`,
  `3`, `4`, `5`) are also accepted, including numbers supplied as text
  (for example, `"1"`). For `"gbOSM"`, native selectors such as `"OSM8"`
  and `"OSMUNK"` are also accepted, and `"all"` includes the native OSM
  layers.

- release_type:

  A character string, one of `"gbOpen"` (the default), `"gbOCHA"`,
  `"gbSALB"`, `"gbOSM"` or `"gbNaturalEarth"`. Use `"gbOCHA"` or
  `"gbSALB"` for current data from the providers of the retired
  `"gbHumanitarian"` and `"gbAuthoritative"` products, respectively.
  `"gbSALB"` provides only ADM1 and ADM2. For earlier datasets, see the
  provider's [release
  archive](https://www.geoboundaries.org/api#archive).

## Value

A [tibble](https://tibble.tidyverse.org/reference/tbl_df-class.html)
from [tibble](https://CRAN.R-project.org/package=tibble) with one row
per matching boundary. Numeric statistics are converted to numeric
values, `sourceDataUpdateDate` to
[POSIXlt](https://rdrr.io/r/base/DateTimeClasses.html) in GMT and
`buildDate` to [Date](https://rdrr.io/r/base/Dates.html) when present.
Scalar `"nan"` values become `NA`. Nested metadata such as `artifacts`
is kept in list columns. If some requests fail, the result includes
records from successful requests. If no records are returned, the result
is an empty tibble with no columns.

## Details

This function queries `/api/current` and does not select historical
versions. See
[`vignette("metadata", package = "geobounds")`](https://dieghernan.github.io/geobounds/articles/metadata.md)
for column definitions, type conversions, availability, licensing and
reproducible workflows.

Each successful response is saved in the active cache directory. It is
used only when the connection fails and the same query is repeated. A
message shows the date when the metadata were saved.

## References

Runfola et al. (2020) "geoBoundaries: A global database of political
administrative boundaries." *PLOS ONE*, **15**(4), e0231866.
[doi:10.1371/journal.pone.0231866](https://doi.org/10.1371/journal.pone.0231866)
.

## See also

[`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
downloads the boundaries described by the metadata. The [ADM
wrappers](https://dieghernan.github.io/geobounds/reference/gb_get_adm.md)
request a single administrative level. This metadata describes
individual country boundaries, not the CGAZ layers returned by
[`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md).

Metadata and licensing functions:
[`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_adm_lvl.md),
[`gb_get_max_osm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_osm_lvl.md)

## Examples

``` r
# Get boundary metadata for ADM4.

library(dplyr)

gb_get_metadata(adm_lvl = "ADM4") |>
  glimpse()
#> Rows: 22
#> Columns: 33
#> $ Continent                 <chr> "Europe", "Europe", "Asia", "Europe", "Ocean…
#> $ `UNSDG-region`            <chr> "Europe and Northern America", "Europe and N…
#> $ `UNSDG-subregion`         <chr> "Western Europe", "Western Europe", "Souther…
#> $ admUnitCount              <dbl> 7850, 589, 5160, 13090, 1602, 2054, 32, 7152…
#> $ boundaryCanonical         <chr> "", "", "Union Councils / Municipal Corporat…
#> $ boundaryID                <chr> "AUT-ADM4-71187352", "BEL-ADM4-45533444", "B…
#> $ boundaryISO               <chr> "AUT", "BEL", "BGD", "CZE", "FJI", "FRA", "G…
#> $ boundaryLicense           <chr> "Creative Commons Attribution-ShareAlike 2.0…
#> $ boundaryName              <chr> "Austria", "Belgium", "Bangladesh", "Czechia…
#> $ boundarySource            <chr> "Federal Office for Metrology and Survey, Au…
#> $ boundarySourceURL         <chr> "https://www.bev.gv.at/portal/page?_pageid=7…
#> $ boundaryType              <chr> "ADM4", "ADM4", "ADM4", "ADM4", "ADM4", "ADM…
#> $ boundaryYear              <chr> "2017", "2018", "2020", "2017", "2007", "201…
#> $ boundaryYearRepresented   <chr> "2017", "2018", "2020", "2017", "2007", "201…
#> $ buildDate                 <date> 2026-11-02, 2026-11-02, 2026-11-02, 2026-11…
#> $ gjDownloadURL             <chr> "https://www.geoboundaries.org/data/snapshot…
#> $ imagePreview              <chr> "https://www.geoboundaries.org/data/snapshot…
#> $ licenseDetail             <chr> NA, "Creative Commons Attribution 4.0 Intern…
#> $ licenseSource             <chr> "https://twitter.com/WMgeoLab/status/1253487…
#> $ maxAreaSqKM               <dbl> 467.16996, 215.52080, 1230.96466, 87.32215, …
#> $ maxPerimeterLengthKM      <dbl> 152.20420, 115.80431, 1004.40607, 80.51895, …
#> $ maxVertices               <dbl> 52740, 1084, 9182, 4028, 847, 15387, 10383, …
#> $ meanAreaSqKM              <dbl> 10.693872, 52.056224, 27.103105, 6.025353, 1…
#> $ meanPerimeterLengthKM     <dbl> 20.856955, 45.147426, 33.020823, 17.697541, …
#> $ meanVertices              <dbl> 824, 440, 1505, 413, 86, 2710, 4352, 348, 14…
#> $ minAreaSqKM               <dbl> 0.004377737, 1.156515012, 0.026838648, 0.002…
#> $ minPerimeterLengthKM      <dbl> 0.5618598, 6.5279918, 1.3478627, 0.3701208, …
#> $ minVertices               <dbl> 29, 67, 21, 9, 5, 53, 632, 11, 605, 4, 38, 3…
#> $ simplifiedGeometryGeoJSON <chr> "https://www.geoboundaries.org/data/snapshot…
#> $ sourceDataUpdateDate      <dttm> 2023-01-19 07:31:04, 2023-07-10 13:37:13, 2…
#> $ staticDownloadLink        <chr> "https://www.geoboundaries.org/data/snapshot…
#> $ tjDownloadURL             <chr> "https://www.geoboundaries.org/data/snapshot…
#> $ worldBankIncomeGroup      <chr> "High-income Countries", "High-income Countr…
```

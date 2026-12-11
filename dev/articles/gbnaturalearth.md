# gbNaturalEarth coverage and boundary metadata

**gbNaturalEarth** uses Natural Earth’s 1:10 million-scale cultural
vector data and its default de facto boundary view. Use it for overview
and reference maps. The catalog covers countries and areas at ADM0,
available first-level subdivisions at ADM1 and U.S. counties at ADM2.

## Available layers

The table lists published layers by country. Search by country or filter
by ADM level. The source version and scale describe the Natural Earth
input.


    Attaching package: 'dplyr'

    The following objects are masked from 'package:stats':

        filter, lag

    The following objects are masked from 'package:base':

        intersect, setdiff, setequal, union

## Download a layer

Andorra has a published ADM1 layer.
[`gb_get()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get.md)
reads its standardized GeoPackage. The metadata also link to the
original Natural Earth files.

``` r

gb_get("Andorra", adm_lvl = "ADM1", release_type = "gbNaturalEarth")
```

Natural Earth data are in the [public
domain](https://www.naturalearthdata.com/about/terms-of-use/). The
suggested credit is “Made with Natural Earth.” Record the country, ADM
level and source version and acknowledge geoBoundaries. See the [product
documentation](https://www.geoboundaries.org/api#natural-earth) for
details and available formats.

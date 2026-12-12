# gbNaturalEarth coverage and boundary metadata

## gbNaturalEarth coverage

The map shows the highest available ADM level for each country in the
**gbNaturalEarth** release type. Coverage includes countries and areas
at ADM0, available first-level subdivisions at ADM1 and U.S. counties at
ADM2.

This release uses Natural Earth’s 1:10 million-scale cultural vector
data and default de facto boundary view. Natural Earth data are in the
[public domain](https://www.naturalearthdata.com/about/terms-of-use/).
The suggested credit is “Made with Natural Earth.” Record the country,
ADM level and source version and acknowledge geoBoundaries. See the
[product documentation](https://www.geoboundaries.org/api#natural-earth)
for details.

![World map colored by the highest available Natural Earth level, ADM0,
ADM1 or ADM2. Gray countries have no matching level in the
metadata.](gbnaturalearth_files/figure-html/map-coverage-1.png)

Highest available ADM level by country in gbNaturalEarth.

## gbNaturalEarth metadata

For field definitions, sources and licensing, see [the metadata
vignette](https://dieghernan.github.io/geobounds/dev/articles/metadata.md).

The table lists boundary metadata and available downloads for
**gbNaturalEarth**. Use the filters or search box to find a country or
ADM level.

## Download a layer

Andorra has a published ADM1 layer.
[`gb_get()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get.md)
reads its standardized GeoPackage. The metadata also link to the
original Natural Earth files.

``` r

gb_get("Andorra", adm_lvl = "ADM1", release_type = "gbNaturalEarth")
```

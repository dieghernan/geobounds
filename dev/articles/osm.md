# Choose OpenStreetMap administrative levels

## Find the selectors for a country

The [`gbOSM` product](https://www.geoboundaries.org/api#osm)
standardizes administrative boundaries from the OpenStreetMap US
Layercake extract. OpenStreetMap uses `admin_level` to describe a
boundary’s place in an administrative hierarchy. The meaning of each
number depends on the country. See the [OpenStreetMap conventions by
country](https://wiki.openstreetmap.org/wiki/Tag:boundary%3Dadministrative#Country_specific_values_of_the_key_admin_level=*).

Use the metadata to find the selectors that **geoBoundaries** publishes
for Andorra. The output below is precomputed. The live catalog can
change.

``` r

andorra <- gb_get_metadata("Andorra", release_type = "gbOSM")
andorra |>
  select(boundaryType, osmAdminLevel, admUnitCount)
#> # A tibble: 2 × 3
#>   boundaryType osmAdminLevel admUnitCount
#>   <chr>        <chr>                <dbl>
#> 1 ADM0         2                        1
#> 2 OSM7         7                        7
```

Pass `boundaryType` to
[`gb_get()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get.md)
as `adm_lvl`. In this example, `ADM0` selects the country boundary and
has native level 2. `OSM7` selects the seven parishes. `OSMUNK`, where
available, groups records without a classified level.

## Summarize native levels

[`gb_get_max_osm_lvl()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get_max_osm_lvl.md)
returns the highest recorded native level for each country. It includes
native levels recorded on standardized ADM layers. Countries with
metadata and no numeric level have an `NA` maximum.

``` r

gb_get_max_osm_lvl("Andorra")
#> # A tibble: 1 × 2
#>   boundaryISO maxOsmAdminLevel
#>   <chr>                  <int>
#> 1 AND                        7
```

Use the selectors in the metadata table when choosing which layer to
download.

## Map the parishes

``` r

parishes <- gb_get(
  "Andorra",
  adm_lvl = "OSM7",
  release_type = "gbOSM",
  cache_dir = file.path(tempdir(), "geobounds-osm")
)

ggplot(parishes) +
  geom_sf(fill = "#b3d2c2", color = "#28483a", linewidth = 0.35) +
  coord_sf(datum = NA) +
  labs(caption = "© OpenStreetMap contributors (ODbL 1.0) via geoBoundaries") +
  theme_void()
```

![Seven adjoining parish polygons within the outline of
Andorra.](./osm-andorra-1.png)

The seven parishes of Andorra in the gbOSM OSM7 layer.

## Record provenance

Keep the country, selector and source snapshot date with the downloaded
file. For the OSM snapshot, `validity.start.value` dates the source
extract. `productReleaseId` identifies the geoBoundaries release.

``` r

parish_metadata <- andorra |> filter(boundaryType == "OSM7")
parish_metadata |> select(productReleaseId, boundaryLicense)
#> # A tibble: 1 × 2
#>   productReleaseId boundaryLicense
#>   <chr>            <chr>          
#> 1 gbosm-20261209   ODbL 1.0
parish_metadata$validity[[1]]$start$value
#> [1] "2026-11-28"
```

Credit [OpenStreetMap
contributors](https://www.openstreetmap.org/copyright) and acknowledge
[geoBoundaries](https://www.geoboundaries.org/#usage). See the [metadata
vignette](https://dieghernan.github.io/geobounds/dev/articles/metadata.html#preserve-data-provenance)
for reproducible downloads.

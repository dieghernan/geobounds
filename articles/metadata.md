# Explore and interpret boundary metadata

## Choose a release type

**gbOpen** is the default product and contains openly licensed
boundaries. **gbOCHA** provides humanitarian boundaries from UN OCHA.
**gbSALB** provides nationally validated UN SALB boundaries for
non-commercial use and covers only ADM1 and ADM2. **gbOSM** draws on
OpenStreetMap US Layercake, and **gbNaturalEarth** provides Natural
Earth boundaries at 1:10 million scale. The four standardized products
are downloaded as GeoPackages. Use `release_type` to select the product
and check the layer metadata for source terms and attribution.

## Query boundary metadata

[`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
retrieves information about boundary layers without downloading their
geometries. Each row describes a country and ADM level in one release
type, not an individual administrative unit within that layer. The
examples below use **gbOpen** metadata for Sri Lanka.

``` r

library(geobounds)
library(dplyr)

meta <- gb_get_metadata("Sri Lanka", adm_lvl = "ADM1", release_type = "gbOpen")
meta |>
  select(
    boundaryName, boundaryISO, boundaryType,
    boundaryCanonical, admUnitCount
  ) |>
  glimpse()
#> Rows: 1
#> Columns: 5
#> $ boundaryName      <chr> "Sri Lanka"
#> $ boundaryISO       <chr> "LKA"
#> $ boundaryType      <chr> "ADM1"
#> $ boundaryCanonical <chr> ""
#> $ admUnitCount      <dbl> 9
```

Use `country = "all"` or `adm_lvl = "all"` to query all available
countries or levels. Use `release_type` to query another product.

These results are precomputed. Availability and metadata may change when
you run the examples against the current API.

## Check available ADM levels

``` r

levels <- gb_get_metadata("Sri Lanka", adm_lvl = "all")
levels |>
  select(boundaryISO, boundaryType, boundaryCanonical, admUnitCount) |>
  glimpse()
#> Rows: 5
#> Columns: 4
#> $ boundaryISO       <chr> "LKA", "LKA", "LKA", "LKA", "LKA"
#> $ boundaryType      <chr> "ADM0", "ADM1", "ADM2", "ADM3", "ADM4"
#> $ boundaryCanonical <chr> "gbOpen", "", "", "Divisional Secretariat", "Grama N…
#> $ admUnitCount      <dbl> 1, 9, 25, 330, 14044

gb_get_max_adm_lvl("Sri Lanka")
#> # A tibble: 1 × 2
#>   boundaryISO maxBoundaryType
#>   <chr>                 <int>
#> 1 LKA                       4
```

The administrative hierarchy starts at ADM0, which represents the
country boundary.
[`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_adm_lvl.md)
reports the highest available ADM level for each country. Use
[`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
to list the available layers in the selected release type and inspect
`boundaryType` for the level of each layer.

The presence of a layer does not guarantee complete territorial
coverage. Some administrative units do not have subdivisions at every
level. The [official contribution
guidelines](https://github.com/wmgeolab/geoBoundaries/blob/main/CONTRIBUTING.md)
allow documented noncontiguous layers.

## Identify a boundary layer

``` r

meta |>
  select(boundaryID, boundaryISO, boundaryType, boundaryCanonical) |>
  glimpse()
#> Rows: 1
#> Columns: 4
#> $ boundaryID        <chr> "LKA-ADM1-99731895"
#> $ boundaryISO       <chr> "LKA"
#> $ boundaryType      <chr> "ADM1"
#> $ boundaryCanonical <chr> ""
```

`boundaryISO` identifies the country with an ISO 3166-1 alpha-3 code.
`boundaryType` identifies the layer level. For **gbOSM**, a native
selector such as `OSM8` retains the source’s administrative level, whose
meaning varies by country. See [Choose OpenStreetMap administrative
levels](https://dieghernan.github.io/geobounds/articles/osm.md) for a
worked example. `boundaryCanonical` gives the local designation when
available. `boundaryID` identifies the layer within the product. Its
format varies by product and the ID can change with the underlying data.

A layer identifier is different from a unit identifier. Downloaded
geometries commonly include `shapeID` for individual features,
`shapeName` for their names, `shapeGroup` for the country code and
`shapeType` for the ADM level. Inspect the returned columns before using
them as join keys.

## Interpret dates and missing values

``` r

meta |>
  select(boundaryYearRepresented, sourceDataUpdateDate, buildDate) |>
  glimpse()
#> Rows: 1
#> Columns: 3
#> $ boundaryYearRepresented <chr> "2017"
#> $ sourceDataUpdateDate    <dttm> 2023-01-19 07:31:04
#> $ buildDate               <date> 2026-11-02
```

`boundaryYearRepresented` is the year or range of years represented by
the boundaries. It remains text because a layer can represent a range.
When available, `sourceDataUpdateDate` is parsed as `POSIXlt` in GMT and
`buildDate` as `Date`. Their meaning depends on the product. For
**gbSALB**, `sourceDataUpdateDate` is the upstream portal item’s
modification date and `validity` describes the boundary’s reference
period. For **gbOSM**, `validity.start.value` records the source
snapshot date when `validity.kind` is `OpenStreetMap source snapshot`.

Choose data by the boundary’s documented reference period. The current
API serves the latest published release, which can include older
boundaries.

For scalar fields, the package replaces the literal string `"nan"` with
`NA`. Empty text may remain in character fields. Missing values or
values that cannot be parsed in converted numeric or date fields may
become `NA`. Unknown metadata do not establish that a boundary has no
source or no licensing requirements.

## Inspect sources and licenses

``` r

meta |>
  select(
    boundarySource, boundarySourceURL, boundaryLicense, licenseDetail,
    licenseSource
  ) |>
  glimpse()
#> Rows: 1
#> Columns: 5
#> $ boundarySource    <chr> "OpenStreetMap, Wambacher"
#> $ boundarySourceURL <chr> "https://wambachers-osm.website/boundaries/"
#> $ boundaryLicense   <chr> "Open Data Commons Open Database License 1.0"
#> $ licenseDetail     <chr> "Open Data Commons Open Database License 1.0"
#> $ licenseSource     <chr> "https://www.openstreetmap.org/copyright"
```

`boundarySource` names the source providers and `boundarySourceURL`
links to the source data. `boundaryLicense` names the original license,
`licenseDetail` supplies additional notes and `licenseSource` links to
the source’s license information.

The package’s MIT license covers its code, not downloaded data. Consult
the metadata and acknowledge **geoBoundaries** when sharing boundaries
or derived products. Individual layers can have additional attribution
or other terms. The package’s `COPYRIGHTS` file explains the distinction
between software, data and figures. Read the installed copy with:

``` r

file.show(system.file("COPYRIGHTS", package = "geobounds"))
```

See the [official attribution
guidance](https://www.geoboundaries.org/#usage) and the
[product-specific
terms](https://www.geoboundaries.org/api#product-details) for citation
and use requirements. For **gbOCHA**, check the original HDX record and
`sourceTerms`. For **gbSALB**, credit the United Nations and the
national contributor. The [UN SALB
terms](https://www.un.org/geospatial/sites/default/files/wysiwyg_uploads/docs_uploads/SALB_DataSpecifications.pdf#page=33)
restrict use to non-commercial purposes and require contributor consent
for changes to geometry or source content.

## Choose a download format

The metadata provide several links for the same layer. The TopoJSON,
simplified GeoJSON and preview links are currently published only for
**gbOpen**:

| Field | Content |
|----|----|
| `staticDownloadLink` | ZIP with boundary files and supporting information, including the standardized bundle for standardized products. |
| `gpkgDownloadURL` | GeoPackage geometry for the four standardized products. |
| `sourceDownloadURL` | Original or upstream source artifact, where available. Its format varies by product. |
| `gjDownloadURL` | GeoJSON geometry. |
| `tjDownloadURL` | TopoJSON geometry (**gbOpen** only). |
| `simplifiedGeometryGeoJSON` | Simplified GeoJSON geometry (**gbOpen** only). |
| `imagePreview` | Rendered PNG preview of the layer (**gbOpen** only). |

For **gbOpen**,
[`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
reads a shapefile from the ZIP archive. `simplified = TRUE` selects the
simplified shapefile in that archive and downloads the same ZIP. The
four standardized products are read from `gpkgDownloadURL` and provide
full-resolution boundaries.

For standardized products, `schemaURL` and `fieldDictionaryURL` describe
the exported fields and how attributes from the source were retained or
renamed.

## Interpret layer statistics

``` r

meta |>
  select(
    admUnitCount, meanVertices, minVertices, maxVertices,
    meanAreaSqKM, meanPerimeterLengthKM
  ) |>
  glimpse()
#> Rows: 1
#> Columns: 6
#> $ admUnitCount          <dbl> 9
#> $ meanVertices          <dbl> 4081
#> $ minVertices           <dbl> 2695
#> $ maxVertices           <dbl> 6244
#> $ meanAreaSqKM          <dbl> 7340.989
#> $ meanPerimeterLengthKM <dbl> 708.4978
```

`admUnitCount` counts the administrative units in the layer. Vertex
counts summarize boundary complexity, area fields use square kilometers
and perimeter fields use kilometers. These columns are converted from
API strings to numeric values by the package. `admUnitCount` is
available for every product, while the vertex, area and perimeter
statistics are currently published only for **gbOpen**.

The [API documentation](https://www.geoboundaries.org/api) describes
area statistics as based on an EASE-GRID 2 projection and perimeter
statistics as based on a World Equidistant Cylindrical projection. These
are provider summaries, not measurements recalculated by **geobounds**.

More vertices do not necessarily mean better accuracy and more units do
not necessarily mean more complete coverage. These statistics describe
the layer, not its fitness for a particular analysis.

## Join metadata to geometries

Keep the country, ADM level and release type consistent when joining
metadata to individual country boundaries:

``` r

boundaries <- gb_get_adm1("Sri Lanka", simplified = TRUE, release_type = "gbOpen")
layer_meta <- meta |>
  select(boundaryISO, boundaryType, boundaryID, boundaryYearRepresented)

boundaries_with_meta <- boundaries |>
  left_join(layer_meta, by = c(
    "shapeGroup" = "boundaryISO",
    "shapeType" = "boundaryType"
  ))

boundaries_with_meta |>
  sf::st_drop_geometry() |>
  select(shapeName, shapeGroup, shapeType, boundaryID, boundaryYearRepresented) |>
  head(3)
#> # A tibble: 3 × 5
#>   shapeName         shapeGroup shapeType boundaryID       boundaryYearRepresen…¹
#>   <chr>             <chr>      <chr>     <chr>            <chr>                 
#> 1 Northern Province LKA        ADM1      LKA-ADM1-997318… 2017                  
#> 2 Eastern Province  LKA        ADM1      LKA-ADM1-997318… 2017                  
#> 3 Central Province  LKA        ADM1      LKA-ADM1-997318… 2017                  
#> # ℹ abbreviated name: ¹​boundaryYearRepresented
```

The layer metadata repeat for each unit in that layer. Joining several
ADM levels by country alone can multiply rows, so include the level in
the join key. Check key uniqueness and unmatched rows in your own
workflow.

Some builds include parent identifiers such as `ADM0_ID` and `ADM1_ID`.
Where present, join those identifiers to `shapeID` in the corresponding
parent layer for the same product and release. See the [API hierarchy
documentation](https://www.geoboundaries.org/api#hierarchy) for
availability and how parents are assigned.

CGAZ is a separate global composite product. Check its attributes for
the release you are using. Where present, `shapeGroup` and `shapeType`
can support joins with country-level metadata for context. Use the CGAZ
manifest to document the provenance of the composite. The package
removes the `id` column from CGAZ output when present.

## Preserve data provenance

[`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
queries `/api/current`.
[`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
uses the file URLs in those metadata. Both functions save each API
response in the cache directory. If the connection fails, they use the
response saved for the same query and show the date when it was saved. A
[`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
request can therefore be repeated offline while its metadata and
boundary files remain in the cache.

[`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md)
consults the current file manifest only when it needs to download a CGAZ
GeoPackage. A valid cached copy can be read offline with
`overwrite = FALSE`.

The cache reuses files by name. Current metadata can therefore describe
a different version from cached geometry. `overwrite = TRUE` requests a
fresh download. For historical data, select a numbered release directly
in the [provider’s release
catalog](https://www.geoboundaries.org/api#archive). Standardized
product snapshots may expire.

For reproducible work, save the exact download with its matching
metadata, URL and retrieval date. Record the release or snapshot
identifier when available. Use the checksum for the exact downloaded
file when the provider publishes one, as in the [CGAZ
manifest](https://www.geoboundaries.org/data/current/files.json). For
this example, keep the ZIP alongside the saved metadata and URL.

``` r

saveRDS(meta, "sri-lanka-adm1-metadata.rds")
writeLines(meta$staticDownloadLink, "sri-lanka-adm1-source-url.txt")
```

Historical datasets are available through the provider’s [archival
access resources](https://www.geoboundaries.org/api).

## Metadata field reference

The available fields vary by product, so some of these columns may be
absent from the result.

- `boundaryID`: The provider’s identifier for the layer. The format
  depends on the product.
- `boundaryName`: The name of the country represented by the layer.
- `boundaryISO`: The ISO 3166-1 alpha-3 code for the country.
- `boundaryYearRepresented`: The year or range of years in
  `"START to END"` format that the boundary layers represent.
- `boundaryType`: The type of boundary.
- `boundaryCanonical`: The canonical name of the boundary.
- `boundarySource`: A comma-separated list of the primary sources for
  the boundary.
- `boundarySourceURL`: The URL of the original boundary source.
- `boundaryLicense`: The original license under which the primary source
  released the boundary.
- `licenseDetail`: Notes about the license.
- `licenseSource`: The URL of the original source’s license information,
  distinct from the source data URL in `boundarySourceURL`.
- `sourceDataUpdateDate`: Source update date when published. Its meaning
  depends on the product.
- `validity`: Product-specific reference period or source snapshot
  information.
- `releasedAt`: The publication timestamp where the product provides it.
- `productReleaseId` and `snapshotId`: Identifiers for the product
  release and snapshot, where available.
- `sourceSHA256`: The checksum for the upstream source artifact, where
  available.
- `buildDate`: The date the source boundary was most recently
  standardized and built into a **geoBoundaries** release.
- `Continent`: The continent the country is associated with.
- `UNSDG-region`: The United Nations Sustainable Development Goals (SDG)
  region the country is associated with.
- `UNSDG-subregion`: The United Nations Sustainable Development Goals
  (SDG) subregion the country is associated with.
- `worldBankIncomeGroup`: The World Bank income group the country is
  associated with.
- `admUnitCount`: The number of administrative units in the boundary.
- `meanVertices`: The mean number of vertices defining the boundaries of
  each administrative unit in the layer.
- `minVertices`: The minimum number of vertices defining a boundary.
- `maxVertices`: The maximum number of vertices defining a boundary.
- `minPerimeterLengthKM`: The minimum perimeter length of an
  administrative unit in the layer, measured in kilometers and based on
  a World Equidistant Cylindrical projection.
- `meanPerimeterLengthKM`: The mean perimeter length of an
  administrative unit in the layer, measured in kilometers and based on
  a World Equidistant Cylindrical projection.
- `maxPerimeterLengthKM`: The maximum perimeter length of an
  administrative unit in the layer, measured in kilometers and based on
  a World Equidistant Cylindrical projection.
- `meanAreaSqKM`: The mean area of all administrative units in the
  layer, measured in square kilometers and based on an EASE-GRID 2
  projection.
- `minAreaSqKM`: The minimum area of an administrative unit in the
  layer, measured in square kilometers and based on an EASE-GRID 2
  projection.
- `maxAreaSqKM`: The maximum area of an administrative unit in the
  layer, measured in square kilometers and based on an EASE-GRID 2
  projection.
- `staticDownloadLink`: The ZIP with boundary files and supporting
  information. For standardized products, this is the standardized
  bundle.
- `sourceDownloadURL`: The original or upstream source artifact, where
  available. For example, a **gbOSM** record can link to Parquet.
- `gpkgDownloadURL`: The direct link to the standardized GeoPackage.
- `gjDownloadURL`: The direct link to the GeoJSON.
- `artifacts`: A list of published files, with roles, URLs and checksums
  where available.
- `standardizedFields`: The shared field names in standardized exports.
  Source attributes follow these fields, and the field dictionary
  records any renames.
- `schemaURL` and `fieldDictionaryURL`: Links describing the exported
  schema and its fields, where available.
- `tjDownloadURL`: The static download link for the TopoJSON.
- `imagePreview`: The static download link for an automatically rendered
  PNG image of the layer.
- `simplifiedGeometryGeoJSON`: The static download link for the
  simplified GeoJSON.

## Report a problem

Report boundary geometry, administrative names, coverage or source
metadata problems to the [**geoBoundaries** issue
tracker](https://github.com/wmgeolab/geoBoundaries/issues). Include the
country, ADM level, release type and `boundaryID` where available,
together with the source URL and a description of the problem.

Report **geobounds** download, argument handling or returned object
problems to the [**geobounds** issue
tracker](https://github.com/dieghernan/geobounds/issues). Include a
reproducible example, the package version and the error or warning
message.

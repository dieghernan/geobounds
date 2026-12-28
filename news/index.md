# Changelog

## geobounds 1.1.0

- The minimum required **R** version is now 4.2.0.
- Empty ADM and zero-length product selectors now report which argument
  needs a value.
- Download and metadata functions now show a warning message and return
  `NULL` or an empty result when a connection fails, instead of an
  **httr2** error.
- [`gb_clear_cache()`](https://dieghernan.github.io/geobounds/reference/gb_clear_cache.md)
  now checks that the cache directory is safe to delete before removing
  the saved configuration.
- [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
  and the `gb_get_adm*()` wrappers now read the boundary archives that
  **geoBoundaries** has built since November 2026, which hold each
  shapefile in a nested ZIP archive instead of at the top level
  ([@claudiofronterre](https://github.com/claudiofronterre),
  [\#20](https://github.com/dieghernan/geobounds/issues/20),
  [\#21](https://github.com/dieghernan/geobounds/issues/21)).
- [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
  and its ADM wrappers now download GeoPackages for `gbOCHA`, `gbSALB`,
  `gbOSM` and `gbNaturalEarth`. These release types are also available
  in
  [`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
  and
  [`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_adm_lvl.md).
  The retired `gbHumanitarian` and `gbAuthoritative` values now return
  an error that names their replacements, `gbOCHA` and `gbSALB`
  ([\#22](https://github.com/dieghernan/geobounds/issues/22)).
- [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
  and
  [`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
  now save the metadata of each request in the cache directory and use
  them when the connection fails, so a previous request can be repeated
  offline.
- [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
  and its ADM wrappers now return an error when `simplified = TRUE` is
  used with a release type other than `gbOpen`.
- [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
  and
  [`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
  now accept native OSM levels such as `"OSM8"` and `"OSMUNK"` with
  `gbOSM`.
- [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
  and its ADM wrappers now preserve cached files when a refresh fails
  and retain UTF-8 field names across locales.
- [`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_adm_lvl.md)
  now excludes native OSM levels from the ADM summary.
- New
  [`gb_get_max_osm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_osm_lvl.md)
  summarizes the highest native OpenStreetMap administrative level
  published for each country in `gbOSM`.
- [`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
  now preserves nested product metadata in list columns and parses ISO
  8601 dates.
- [`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md)
  now reads CGAZ GeoPackages from the **geoBoundaries** file manifest
  and filters the selected countries when reading the layer
  ([\#23](https://github.com/dieghernan/geobounds/issues/23)).
- [`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md)
  can now read cached GeoPackages offline and preserves them if a
  refresh or a country query fails.
- [`gb_set_cache_dir()`](https://dieghernan.github.io/geobounds/reference/gb_set_cache_dir.md)
  no longer creates the new directory when another one is already saved
  and `overwrite = FALSE`. With `install = TRUE`, relative paths are now
  saved as absolute paths.

## geobounds 1.0.1

CRAN release: 2026-09-05

- Argument errors now display braces in supplied values literally
  instead of interpreting them as message formatting.
- Numeric text ADM levels such as `"1"` now resolve to the corresponding
  code, such as `"ADM1"`.
- Country inputs now reject empty or wholly unmatched values, and Kosovo
  aliases must match `"Kosovo"` or `"XKX"` exactly.
- [`gb_clear_cache()`](https://dieghernan.github.io/geobounds/reference/gb_clear_cache.md)
  now rejects unsafe cache locations before recursively deleting cached
  data. Cache functions also validate scalar arguments, report directory
  creation failures clearly and confirm that requested deletions
  succeeded.
- [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md)
  now returns `NULL` when no downloaded boundaries are available. It
  also rejects missing or non-scalar download options and invalid cache
  directory values before requesting data. Invalid cached archives are
  removed with an actionable error so a subsequent request can download
  them again.
- [`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_adm_lvl.md)
  now derives the maximum level from each ADM label instead of assuming
  that available metadata levels are consecutive.
- [`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md)
  now returns `NULL` when a download fails or no requested country is
  available. It also validates download options before requesting data.

## geobounds 1.0.0

CRAN release: 2026-07-08

- Changed the software license from CC BY 4.0 to MIT and clarified that
  downloaded boundaries and included figures retain the licenses and
  attribution requirements of **geoBoundaries** and their original
  sources. Documentation now distinguishes the varying `gbOpen`
  licenses, UN OCHA terms and the non-commercial restriction on UN SALB
  boundaries. Downloads from `gbAuthoritative` now display a licensing
  notice.

## geobounds 0.1.2

CRAN release: 2026-05-29

- Improved documentation and user-facing messages to align terminology
  across **roxygen2** and narrative documentation and clarify package
  output.

## geobounds 0.1.1

CRAN release: 2026-03-24

- Migrated package documentation to **Quarto**.
- Updated package documentation.

## geobounds 0.1.0

CRAN release: 2026-02-11

First **CRAN** release.

### Breaking changes

Functions for downloading boundaries have been renamed to follow the
convention `object_verb()` (see
<https://devguide.ropensci.org/pkg_building.html>):

- `get_gb()` -\>
  [`gb_get()`](https://dieghernan.github.io/geobounds/reference/gb_get.md).
- `?get_gb_adm` family -\>
  [`?gb_get_adm`](https://dieghernan.github.io/geobounds/reference/gb_get_adm.md)
  family.
- `get_gb_cgaz()` -\>
  [`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md).
  [`gb_get_cgaz()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md)
  is also available for backward compatibility as an alias of
  [`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md).
- `get_gb_meta()` -\>
  [`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md).

Additionally, the `metadata` argument has been removed. Use
[`gb_get_metadata()`](https://dieghernan.github.io/geobounds/reference/gb_get_metadata.md)
instead.

#### Other changes

- Added a DOI.
- All download functions now use `.zip` archives containing `.shp` files
  instead of `.geojson` or `.gpkg` files, removing the **geojsonsf**
  dependency from `Imports`.
- All download functions now return `MULTIPOLYGON` geometries.
- All download functions now return `NULL` without an error or warning
  when a country file is unavailable.
- All download functions now retry transient request failures with
  [`httr2::req_retry()`](https://httr2.r-lib.org/reference/req_retry.html).
- Cached files from previous package versions are no longer reused
  because the source archive format changed.
- Country matching now improves detection for Antarctica and Kosovo.
- `gb_get*()` functions now allow mixed `country` argument types, such
  as `gb_get(country = c("Germany", "USA"))`.
- [`gb_get_adm5()`](https://dieghernan.github.io/geobounds/reference/gb_get_adm.md)
  was added.
- [`gb_get_max_adm_lvl()`](https://dieghernan.github.io/geobounds/reference/gb_get_max_adm_lvl.md)
  was added.
- [`gb_get_world()`](https://dieghernan.github.io/geobounds/reference/gb_get_world.md)
  now retrieves the latest boundaries available from the repository at
  <https://github.com/wmgeolab/geoBoundaries/tree/main/releaseData>.

## geobounds 0.0.1

- Initial release.

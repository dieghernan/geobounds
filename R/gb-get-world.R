#' Download global composite boundaries from **geoBoundaries**
#'
#' @description
#' Returns global composite boundaries for the requested ADM level. Boundaries
#' are clipped to international borders, with gaps between borders filled.
#'
#' Acknowledge **geoBoundaries** and follow the attribution guidance on the
#' [CGAZ download page](https://www.geoboundaries.org/globalDownloads).
#'
#' @details
#' CGAZ uses extensive simplification and follows U.S. Department of State
#' definitions for disputed areas. It is published with formal releases of
#' **geoBoundaries**. Downloads use the current file manifest. Cached
#' GeoPackages can be read offline unless `overwrite = TRUE`. See
#' `vignette("geobounds", package = "geobounds")` for product differences.
#' See `vignette("metadata", package = "geobounds")` for provenance.
#'
#' @inheritParams gb_get quiet cache_dir
#' @param overwrite A logical value. If `TRUE`, force a fresh download of the
#'   GeoPackage.
#' @param country A character vector of country names or ISO 3166-1 alpha-3
#'   codes. Use `"all"` to return all countries. Any download transfers the
#'   complete GeoPackage. Country selection is applied when reading the layer.
#' @param adm_lvl ADM level. Accepted values are levels 0, 1 and 2 (`"adm0"` is
#'   the country boundary, `"adm1"` is the first level of subnational
#'   boundaries and `"adm2"` is the second level). Uppercase versions
#'   (`"ADM1"`) and level numbers (`0`, `1`, `2`) are also accepted, including
#'   numbers supplied as text (for example, `"1"`).
#'
#' @returns
#' An [sf][sf::st_sf] object from \CRANpkg{sf} containing the requested
#' boundaries. Returns [`NULL`][base::NULL] if no matching features are
#' returned, or if the request for the file manifest or the GeoPackage fails.
#'
#' @source
#' - **geoBoundaries** global downloads:
#'   <https://www.geoboundaries.org/globalDownloads>.
#' - CGAZ release files:
#'   <https://www.geoboundaries.org/data/current/files.json>.
#'
#' @inherit geobounds-package references
#'
#' @seealso
#' [gb_get()] downloads individual country boundaries instead of CGAZ layers.
#' [gb_set_cache_dir()] configures where downloaded files are cached.
#' See `vignette("geobounds", package = "geobounds")` for a comparison
#' of individual country boundaries and global composites.
#'
#' @family api
#'
#' @export
#' @encoding UTF-8
#'
#' @examplesIf identical(Sys.getenv("NOT_CRAN"), "true") || interactive()
#' # This download may take some time.
#' \dontrun{
#' world <- gb_get_world()
#'
#' library(ggplot2)
#'
#' ggplot(world) +
#'   geom_sf() +
#'   coord_sf(expand = FALSE) +
#'   labs(caption = "Source: geoBoundaries (CGAZ)")
#' }
gb_get_world <- function(
  country = "all",
  adm_lvl = "adm0",
  quiet = TRUE,
  overwrite = FALSE,
  cache_dir = NULL
) {
  adm_lvl <- assert_adm_lvl(adm_lvl, dict = c(paste0("adm", 0:2), 0:2))
  valid_cache_dir <- is.null(cache_dir)
  if (!valid_cache_dir) {
    valid_cache_dir <- is.character(cache_dir) &&
      length(cache_dir) == 1L &&
      !is.na(cache_dir) &&
      nzchar(cache_dir)
  }
  valid_overwrite <- isTRUE(overwrite) || isFALSE(overwrite)
  valid_quiet <- isTRUE(quiet) || isFALSE(quiet)

  gb_abort_if_not(
    "{.arg overwrite} must be TRUE or FALSE." = valid_overwrite,
    "{.arg quiet} must be TRUE or FALSE." = valid_quiet,
    "{.arg cache_dir} must be NULL or nonempty text, not NA." = valid_cache_dir
  )

  country <- gbnds_dev_country2iso(country)

  path <- gb_hlp_boundary_path(gb_hlp_cgaz_filename(adm_lvl), "CGAZ", cache_dir)
  world <- gb_hlp_read_boundary(
    path,
    gb_hlp_cgaz_url(adm_lvl, quiet),
    quiet,
    overwrite,
    \(file) gb_hlp_read_gpkg(file, country)
  )

  if (is.null(world) || nrow(world) == 0L) {
    return(NULL)
  }

  tokeep <- setdiff(names(world), "id")

  world <- world[, tokeep]

  world
}

#' @rdname gb_get_world
#' @usage NULL
#' @export
gb_get_cgaz <- gb_get_world

#' Build the name of a CGAZ GeoPackage
#'
#' @param adm_lvl A validated ADM level, such as `"ADM0"`.
#'
#' @returns
#' A [character][base::character] scalar containing the file name.
#'
#' @noRd
gb_hlp_cgaz_filename <- function(adm_lvl) {
  paste0("geoBoundariesCGAZ_", adm_lvl, ".gpkg")
}

#' Find the download URL of a CGAZ GeoPackage
#'
#' @param adm_lvl A validated ADM level, such as `"ADM0"`.
#' @param quiet A logical value. If `TRUE`, do not show request progress.
#'
#' @returns
#' A [character][base::character] scalar containing the URL or
#' [`NULL`][base::NULL] when the request for the file manifest fails or the
#' manifest does not list exactly one URL.
#'
#' @noRd
gb_hlp_cgaz_url <- function(adm_lvl, quiet) {
  manifest_url <- "https://www.geoboundaries.org/data/current/files.json"
  response <- gb_hlp_req_perform(gb_hlp_request(manifest_url, quiet = quiet))

  if (is.null(response)) {
    return(NULL)
  }
  if (httr2::resp_is_error(response)) {
    gb_hlp_alert_http_error(manifest_url, response)
    return(NULL)
  }

  filename <- gb_hlp_cgaz_filename(adm_lvl)
  records <- httr2::resp_body_json(response)
  urls <- vapply(
    records,
    function(record) {
      if (
        is.list(record) &&
          is.character(record$url) &&
          length(record$url) == 1L &&
          !is.na(record$url) &&
          identical(basename(record$url), filename)
      ) {
        return(record$url)
      }
      NA_character_
    },
    character(1)
  )
  urls <- gb_hlp_unique_values(urls)

  if (length(urls) != 1L) {
    cli::cli_alert_warning(
      "Expected one download URL for {.file {filename}}, found {length(urls)}."
    )
    return(NULL)
  }

  urls[[1L]]
}

#' Read selected countries from a CGAZ GeoPackage
#'
#' @param path A path to a GeoPackage.
#' @param country A character vector of ISO 3166-1 alpha-3 codes. Use `"ALL"` to
#'   read every country.
#'
#' @returns
#' An [sf][sf::st_sf] object from \CRANpkg{sf}.
#'
#' @noRd
gb_hlp_read_cgaz <- function(path, country) {
  layers <- sf::st_layers(path)
  layer <- layers$name[[which.max(layers$features)]]
  if ("ALL" %in% country) {
    return(sf::read_sf(path, layer = layer))
  }

  # Query the same layer and filter before loading geometries into R.
  query <- paste0(
    'SELECT * FROM "',
    gsub('"', '""', layer, fixed = TRUE),
    '" WHERE shapeGroup IN (',
    paste0("'", country, "'", collapse = ", "),
    ")"
  )
  sf::read_sf(path, query = query)
}

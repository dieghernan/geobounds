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
#' CGAZ uses extensive simplification and standardizes disputed areas. See
#' `vignette("geobounds", package = "geobounds")` for product differences.
#' GeoPackages come from the current **geoBoundaries** file manifest.
#' See `vignette("metadata", package = "geobounds")` for provenance.
#'
#' @inheritParams gb_get quiet cache_dir
#' @param overwrite A logical value. If `TRUE`, force a fresh download of the
#'   GeoPackage.
#' @param country A character vector of country names or ISO 3166-1 alpha-3
#'   codes. Use `"all"` to return all countries. The complete GeoPackage is
#'   downloaded, and country selection is applied when reading the layer.
#' @param adm_lvl ADM level. Accepted values are levels 0, 1 and 2 (`"adm0"` is
#'   the country boundary, `"adm1"` is the first level of subnational
#'   boundaries and `"adm2"` is the second level). Uppercase versions
#'   (`"ADM1"`) and level numbers (`0`, `1`, `2`) are also accepted, including
#'   numbers supplied as text (for example, `"1"`).
#'
#' @inherit gb_get return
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

  url <- gb_hlp_cgaz_url(adm_lvl, quiet)
  if (is.null(url)) {
    return(NULL)
  }

  world <- gbnds_dev_gpkg_query(url, quiet, overwrite, cache_dir, country)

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

gb_hlp_cgaz_url <- function(adm_lvl, quiet) {
  manifest_url <- "https://www.geoboundaries.org/data/current/files.json"
  response <- httr2::req_perform(gb_hlp_request(manifest_url, quiet = quiet))

  if (httr2::resp_is_error(response)) {
    gb_hlp_alert_http_error(manifest_url, response)
    return(NULL)
  }

  filename <- paste0("geoBoundariesCGAZ_", adm_lvl, ".gpkg")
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

gbnds_dev_gpkg_query <- function(url, quiet, overwrite, cache_dir, country) {
  file_local <- gb_hlp_download_file(url, "CGAZ", quiet, overwrite, cache_dir)
  if (is.null(file_local)) {
    return(NULL)
  }

  layers <- sf::st_layers(file_local)
  layer <- layers$name[[which.max(layers$features)]]
  if ("ALL" %in% country) {
    world <- sf::read_sf(file_local, layer = layer)
  } else {
    # Query the same layer and filter before loading geometries into R.
    query <- paste0(
      'SELECT * FROM "',
      gsub('"', '""', layer, fixed = TRUE),
      '"',
      " WHERE shapeGroup IN (",
      paste0("'", country, "'", collapse = ", "),
      ")"
    )
    world <- sf::read_sf(file_local, query = query)
  }

  if (nrow(world) == 0L) {
    return(NULL)
  }
  gbnds_dev_sf_helper(world)
}

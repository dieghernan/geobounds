#' Find the highest available OpenStreetMap administrative level
#'
#' @description
#' Summarizes the native OpenStreetMap administrative levels published in the
#' `"gbOSM"` product. Use [gb_get_metadata()] with `release_type = "gbOSM"`
#' to look up the download selectors for a country.
#'
#' @details
#' The maximum uses `osmAdminLevel` from the metadata, including levels
#' recorded on standardized ADM layers. The meaning of a numeric level
#' depends on the country. See `vignette("osm", package = "geobounds")` for
#' an example.
#'
#' @inheritParams gb_get country
#'
#' @returns
#' A [tibble][tibble::tbl_df] with one row per country found in the metadata.
#' `boundaryISO` is the country code. `maxOsmAdminLevel` is the highest
#' recorded numeric level as an integer, or `NA` when no numeric level is
#' recorded, including countries with only an `OSMUNK` layer. If the query
#' returns no metadata, the tibble has zero rows.
#'
#' @source
#' [geoBoundaries OSM documentation](https://www.geoboundaries.org/api#osm).
#'
#' @seealso
#' [gb_get_max_adm_lvl()] summarizes the standardized ADM levels.
#'
#' @family metadata
#' @export
#' @encoding UTF-8
#'
#' @examplesIf identical(Sys.getenv("NOT_CRAN"), "true") || interactive()
#' gb_get_max_osm_lvl("Andorra")
gb_get_max_osm_lvl <- function(country = "all") {
  metadata <- gb_get_metadata(
    country = country,
    adm_lvl = "all",
    release_type = "gbOSM"
  )

  if (nrow(metadata) == 0L) {
    return(dplyr::tibble(
      boundaryISO = character(),
      maxOsmAdminLevel = integer()
    ))
  }

  native_level <- metadata[["osmAdminLevel"]]
  level <- rep(NA_integer_, nrow(metadata))
  numeric_level <- grepl("^[0-9]+$", native_level)
  level[numeric_level] <- as.integer(native_level[numeric_level])
  highest <- tapply(level, metadata$boundaryISO, function(levels) {
    if (all(is.na(levels))) {
      return(NA_integer_)
    }
    max(levels, na.rm = TRUE)
  })

  dplyr::tibble(
    boundaryISO = names(highest),
    maxOsmAdminLevel = as.integer(highest)
  )
}

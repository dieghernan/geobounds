#' Find the highest available ADM level
#'
#' @description
#' Returns a summary of selected country codes and their highest available ADM
#' level in **geoBoundaries**. ADM0 represents the country boundary. Use
#' [gb_get_metadata()] to list available layers in the selected release type.
#' Native OSM levels are excluded from the ADM summary.
#'
#' @inheritParams gb_get country release_type
#'
#' @returns
#' A [tibble][tibble::tbl_df] from \CRANpkg{tibble} with one row per matching
#' country. The `boundaryISO` column contains ISO 3166-1 alpha-3 country codes
#' and `maxBoundaryType` contains the highest available ADM level as an integer.
#'
#' @inherit gb_get source
#' @inherit geobounds-package references
#'
#' @seealso
#' [gb_get()] downloads boundaries for the available ADM levels.
#' The [ADM wrappers][gb_get_adm] request a single administrative level.
#' See `vignette("metadata", package = "geobounds")` for availability
#' and metadata fields.
#'
#' @family metadata
#'
#' @export
#' @encoding UTF-8
#'
#' @examplesIf identical(Sys.getenv("NOT_CRAN"), "true") || interactive()
#' all <- gb_get_max_adm_lvl()
#' library(dplyr)
#'
#' # Countries whose highest available level is ADM1.
#' all |>
#'   filter(maxBoundaryType == 1)
#'
#' # Countries whose highest available level is ADM4.
#' all |>
#'   filter(maxBoundaryType == 4)
gb_get_max_adm_lvl <- function(
  country = "all",
  release_type = c("gbOpen", "gbOCHA", "gbSALB", "gbOSM", "gbNaturalEarth")
) {
  release_type <- gb_hlp_release_type(release_type)
  country <- gbnds_dev_country2iso(country)
  df <- gb_get_metadata(
    country = country,
    adm_lvl = "all",
    release_type = release_type
  )

  if (release_type == "gbOSM" && is.character(df[["boundaryType"]])) {
    native_osm <- grepl("^OSM([0-9]+|UNK)$", df$boundaryType)
    df <- df[!native_osm, ]
  }

  if (nrow(df) == 0L) {
    return(dplyr::tibble(
      boundaryISO = character(),
      maxBoundaryType = integer()
    ))
  }

  required_cols <- c("boundaryISO", "boundaryType")
  valid_cols <- all(required_cols %in% names(df))
  valid_levels <- valid_cols &&
    is.character(df$boundaryType) &&
    !anyNA(df$boundaryType) &&
    all(grepl("^ADM[0-9]+$", df$boundaryType))
  valid_iso <- valid_cols &&
    is.character(df$boundaryISO) &&
    !anyNA(df$boundaryISO) &&
    all(nzchar(df$boundaryISO))
  gb_abort_if_not(
    "Boundary metadata contains invalid country codes." = valid_iso,
    "Boundary metadata contains invalid ADM levels." = valid_levels
  )

  adm_number <- as.integer(sub("^ADM", "", df$boundaryType))
  max_level <- tapply(adm_number, df$boundaryISO, max)
  dplyr::tibble(
    boundaryISO = names(max_level),
    maxBoundaryType = as.integer(max_level)
  )
}

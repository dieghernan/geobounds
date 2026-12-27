#' Retrieve boundary metadata from **geoBoundaries**
#'
#' @description
#' Returns boundary metadata from the
#' [**geoBoundaries** API](https://www.geoboundaries.org/api).
#'
#' @details
#' This function queries `/api/current` and does not select historical versions.
#' See `vignette("metadata", package = "geobounds")` for column definitions,
#' type conversions, availability, licensing and reproducible workflows.
#'
#' @inheritParams gb_get country adm_lvl release_type
#'
#' @returns
#' A [tibble][tibble::tbl_df] from \CRANpkg{tibble} with one row per matching
#' boundary. Numeric statistics are converted to numeric values,
#' `sourceDataUpdateDate` to [POSIXlt][base::DateTimeClasses] in GMT and
#' `buildDate` to [Date][base::Dates] when present. Scalar `"nan"` values
#' become `NA`. Nested metadata such as `artifacts` is kept in list columns.
#' If some requests fail, the result includes records from successful requests.
#' If no records are returned, the result is an empty tibble with no columns.
#'
#' @inherit gb_get source
#' @inherit geobounds-package references
#'
#' @seealso
#' [gb_get()] downloads the boundaries described by the metadata. The
#' [ADM wrappers][gb_get_adm] request a single administrative level.
#' This metadata describes individual country boundaries, not the CGAZ layers
#' returned by [gb_get_world()].
#'
#' @family metadata
#'
#' @export
#' @encoding UTF-8
#'
#' @examplesIf identical(Sys.getenv("NOT_CRAN"), "true") || interactive()
#' # Get boundary metadata for ADM4.
#'
#' library(dplyr)
#'
#' gb_get_metadata(adm_lvl = "ADM4") |>
#'   glimpse()
gb_get_metadata <- function(
  country = "all",
  adm_lvl = "all",
  release_type = c("gbOpen", "gbOCHA", "gbSALB", "gbOSM", "gbNaturalEarth")
) {
  # Prepare inputs.
  release_type <- gb_hlp_release_type(release_type)
  adm_lvl <- assert_adm_lvl(adm_lvl, allow_osm = release_type == "gbOSM")

  country <- gbnds_dev_country2iso(country)

  # Prepare query URLs.
  urls <- paste(
    "https://www.geoboundaries.org/api/current",
    release_type,
    country,
    adm_lvl,
    sep = "/"
  )

  records <- unlist(lapply(urls, gbnds_dev_meta_query), recursive = FALSE)
  gb_hlp_metadata_table(records)
}

gbnds_dev_meta_query <- function(url) {
  q <- gb_hlp_request(url)
  resp <- gb_hlp_req_perform(q)

  # Report request errors and return `NULL`.
  if (is.null(resp)) {
    return(NULL)
  }
  if (httr2::resp_is_error(resp)) {
    gb_hlp_alert_http_error(url, resp)

    return(NULL)
  }

  records <- httr2::resp_body_json(resp)
  if ("boundaryID" %in% names(records)) {
    return(list(records))
  }
  records
}

gb_hlp_metadata_table <- function(records) {
  if (length(records) == 0L) {
    return(dplyr::tibble())
  }

  fields <- unique(unlist(lapply(records, names), use.names = FALSE))
  columns <- lapply(fields, function(field) {
    values <- lapply(records, \(record) record[[field]])
    if (any(vapply(values, is.list, logical(1)))) {
      return(values)
    }
    unlist(
      lapply(values, function(value) {
        if (is.null(value) || identical(value, "nan")) {
          return(NA)
        }
        value
      }),
      use.names = FALSE
    )
  })
  names(columns) <- fields
  tb <- dplyr::as_tibble(columns)
  numeric_cols <- c(
    "admUnitCount",
    "meanVertices",
    "minVertices",
    "maxVertices",
    "meanPerimeterLengthKM",
    "minPerimeterLengthKM",
    "maxPerimeterLengthKM",
    "meanAreaSqKM",
    "minAreaSqKM",
    "maxAreaSqKM"
  )
  tb <- gb_hlp_as_numeric(tb, numeric_cols)

  # Convert date fields.
  if ("sourceDataUpdateDate" %in% names(tb)) {
    tb$sourceDataUpdateDate <- gb_hlp_parse_api_datetime(
      tb$sourceDataUpdateDate
    )
  }
  if ("buildDate" %in% names(tb)) {
    tb$buildDate <- gb_hlp_parse_api_date(tb$buildDate)
  }

  tb
}

#' @rdname gb_get_metadata
#' @usage NULL
#' @export
gb_get_meta <- gb_get_metadata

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
#' Each successful response is saved in the active cache directory. It is used
#' only when the connection fails and the same query is repeated. A message
#' shows the date when the metadata were saved.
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
  gb_hlp_query_metadata(country, adm_lvl, release_type)
}

#' Query boundary metadata for validated inputs
#'
#' @param country A character vector of ISO 3166-1 alpha-3 codes or `"ALL"`.
#' @param adm_lvl A validated ADM or native OSM level.
#' @param release_type A validated release type.
#' @param cache_dir A path to a cache directory. If `NULL`, use the active cache
#'   directory.
#'
#' @returns
#' A [tibble][tibble::tbl_df] from \CRANpkg{tibble} with one row per matching
#' boundary.
#'
#' @noRd
gb_hlp_query_metadata <- function(
  country,
  adm_lvl,
  release_type,
  cache_dir = NULL
) {
  # Prepare query URLs.
  urls <- paste(
    "https://www.geoboundaries.org/api/current",
    release_type,
    country,
    adm_lvl,
    sep = "/"
  )

  records <- unlist(
    lapply(urls, gbnds_dev_meta_query, cache_dir = cache_dir),
    recursive = FALSE
  )
  gb_hlp_metadata_table(records)
}

#' Request the metadata records for one API query
#'
#' Save successful responses in the cache directory. Reuse a saved response only
#' when the connection fails.
#'
#' @param url An API URL.
#' @param cache_dir A path to a cache directory. If `NULL`, use the active cache
#'   directory.
#'
#' @returns
#' A [list][base::list] of metadata records or [`NULL`][base::NULL] when the
#' request fails and no saved response applies.
#'
#' @noRd
gbnds_dev_meta_query <- function(url, cache_dir = NULL) {
  q <- gb_hlp_request(url)
  resp <- gb_hlp_req_perform(q)

  if (is.null(resp)) {
    # Without a connection, reuse the last response saved for this query.
    resp <- gb_hlp_read_saved_metadata(url, cache_dir)
    if (is.null(resp)) {
      return(NULL)
    }
  } else if (httr2::resp_is_error(resp)) {
    gb_hlp_alert_http_error(url, resp)
    return(NULL)
  } else {
    gb_hlp_save_metadata(resp, url, cache_dir)
  }

  records <- httr2::resp_body_json(resp)
  if ("boundaryID" %in% names(records)) {
    return(list(records))
  }
  records
}

#' Build the path of a saved metadata response
#'
#' @param url An API URL.
#' @param cache_dir A path to a cache directory. If `NULL`, use the active cache
#'   directory.
#'
#' @returns
#' A [character][base::character] scalar containing the file path.
#'
#' @noRd
gb_hlp_metadata_path <- function(url, cache_dir = NULL) {
  if (is.null(cache_dir)) {
    cache_dir <- gb_hlp_detect_cache_dir()
  }

  # Identify each query by its release type, country and ADM level.
  key <- basename(c(dirname(dirname(url)), dirname(url), url))
  file.path(cache_dir, "metadata", paste0(paste(key, collapse = "-"), ".json"))
}

#' Save a metadata response
#'
#' @param resp An \CRANpkg{httr2} response object.
#' @param url An API URL.
#' @param cache_dir A path to a cache directory. If `NULL`, use the active cache
#'   directory.
#'
#' @returns
#' [`NULL`][base::NULL], returned invisibly. This function is called for its
#' side effects.
#'
#' @noRd
gb_hlp_save_metadata <- function(resp, url, cache_dir = NULL) {
  # Saving is optional, so a read-only cache must not stop the request.
  try(
    suppressWarnings({
      path <- gb_hlp_metadata_path(url, cache_dir)
      gb_hlp_create_dir(dirname(path))
      # Write the complete response before replacing the saved copy.
      temp <- tempfile(".metadata-", tmpdir = dirname(path))
      on.exit(unlink(temp), add = TRUE)
      writeBin(httr2::resp_body_raw(resp), temp)
      file.rename(temp, path)
    }),
    silent = TRUE
  )
  invisible()
}

#' Read a saved metadata response
#'
#' @param url An API URL.
#' @param cache_dir A path to a cache directory. If `NULL`, use the active cache
#'   directory.
#'
#' @returns
#' An [httr2 response][httr2::response] object from \CRANpkg{httr2} or
#' [`NULL`][base::NULL] when there is no valid saved response.
#'
#' @noRd
gb_hlp_read_saved_metadata <- function(url, cache_dir = NULL) {
  path <- gb_hlp_metadata_path(url, cache_dir)
  if (!file.exists(path)) {
    return(NULL)
  }

  resp <- httr2::response(
    url = url,
    headers = list(`content-type` = "application/json"),
    body = readBin(path, "raw", file.size(path))
  )
  # Ignore a saved copy that is not valid JSON.
  records <- tryCatch(httr2::resp_body_json(resp), error = \(e) NULL)
  if (is.null(records)) {
    return(NULL)
  }

  saved <- format(file.mtime(path), "%Y-%m-%d") # nolint
  cli::cli_alert_info("Using metadata saved on {saved}.")
  resp
}

#' Convert metadata records to a table
#'
#' @param records A list of metadata records returned by the API.
#'
#' @returns
#' A [tibble][tibble::tbl_df] from \CRANpkg{tibble} with one row per record.
#' Nested fields are kept in list columns, and numeric and date fields are
#' converted.
#'
#' @noRd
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

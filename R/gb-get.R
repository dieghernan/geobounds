#' Download individual country boundaries from **geoBoundaries**
#'
#' @description
#' Returns individual country boundaries as represented by the selected
#' product and its source providers.
#'
#' Use [gb_get_world()] for global composite boundaries that standardize
#' disputed areas and fill gaps between borders.
#'
#' Always acknowledge **geoBoundaries** and follow the boundary's license.
#' See `vignette("metadata", package = "geobounds")` for sources and licensing.
#'
#' The wrappers [gb_get_adm0()], [gb_get_adm1()], [gb_get_adm2()],
#' [gb_get_adm3()], [gb_get_adm4()] and [gb_get_adm5()] are also available for
#' requesting a single ADM level.
#'
#' @details
#' These are terrestrial boundaries, not maritime boundaries. For product
#' selection and mapping workflows, see
#' `vignette("geobounds", package = "geobounds")`.
#'
#' This function uses current API metadata and reuses cached files without
#' checking for upstream changes. The metadata are saved in the cache directory
#' and used only when the connection fails, so a previous request can be
#' repeated offline. Historical versions cannot be selected. See
#' `vignette("metadata", package = "geobounds")` for cache limitations and
#' provenance.
#'
#' The `"gbOpen"` product is read from ZIP shapefile bundles. The other
#' supported products are read from their standardized GeoPackages.
#'
#' The `"gbSALB"` product covers only ADM1 and ADM2, so set `adm_lvl`
#' explicitly. The default `"adm0"` returns `NULL` for this product.
#'
#' For `"gbSALB"`, the terms restrict use to non-commercial purposes and
#' require contributor consent to change geometry or source content. See the
#' [SALB terms and citation guidance](https://www.geoboundaries.org/api#salb).
#' Credit the United Nations and the national contributor.
#'
#' Setting `quiet = TRUE` does not suppress the `"gbSALB"` license notice or
#' warnings about failed requests and requests without matching boundaries.
#'
#' @param country A character vector of country names or ISO 3166-1 alpha-3
#'   country codes. Use `"all"` to include all countries. See
#'   also [countrycode::countrycode()] from \CRANpkg{countrycode}.
#' @param adm_lvl ADM level. Accepted values are `"all"` (all available
#'   levels) or the ADM level (`"adm0"` is the country boundary,
#'   `"adm1"` is the first level of subnational boundaries, `"adm2"` is the
#'   second level and so on). Uppercase versions (`"ADM1"`) and level numbers
#'   (`0`, `1`, `2`, `3`, `4`, `5`) are also accepted, including numbers
#'   supplied as text (for example, `"1"`). For `"gbOSM"`, native selectors
#'   such as `"OSM8"` and `"OSMUNK"` are also accepted, and `"all"` includes
#'   the native OSM layers.
#' @param simplified A logical value. If `TRUE`, read simplified boundaries
#'   from the `"gbOpen"` ZIP archive. Simplification is available for
#'   `"gbOpen"` only.
#' @param release_type A character string, one of `"gbOpen"` (the default),
#'   `"gbOCHA"`, `"gbSALB"`, `"gbOSM"` or `"gbNaturalEarth"`. Use
#'   `"gbOCHA"` or `"gbSALB"` for current data from the providers of the
#'   retired `"gbHumanitarian"` and `"gbAuthoritative"` products, respectively.
#'   `"gbSALB"` provides only ADM1 and ADM2.
#'   For earlier datasets, see the provider's
#'   [release archive](https://www.geoboundaries.org/api#archive).
#' @param quiet A logical value. If `TRUE`, suppress informational messages.
#' @param overwrite A logical value. If `TRUE`, force a fresh download of the
#'   boundary file.
#' @param cache_dir A path to a cache directory. If `NULL`, use the configured
#'   directory, or a temporary directory when none is configured. See
#'   [gb_set_cache_dir()].
#'
#' @returns
#' An [sf][sf::st_sf] object from \CRANpkg{sf} containing the requested
#' boundaries. If some requests fail, the result includes only the boundaries
#' that were downloaded. Returns [`NULL`][base::NULL] if no boundaries are
#' available. Some products can include features with empty geometries.
#'
#' @source
#' [**geoBoundaries** API](https://www.geoboundaries.org/api).
#'
#' @inherit geobounds-package references
#'
#' @seealso
#' [gb_get_metadata()] inspects boundary metadata and licensing.
#' [gb_get_max_adm_lvl()] checks the ADM levels available for individual
#' country boundaries.
#' [gb_set_cache_dir()] configures where downloaded files are cached.
#'
#' @family api
#'
#' @export
#' @encoding UTF-8
#'
#' @examplesIf identical(Sys.getenv("NOT_CRAN"), "true") || interactive()
#' \donttest{
#' # Map ADM2 in Sri Lanka.
#' sri_lanka <- gb_get(
#'   "Sri Lanka",
#'   adm_lvl = 2,
#'   simplified = TRUE
#' )
#'
#' sri_lanka
#'
#' library(ggplot2)
#' ggplot(sri_lanka) +
#'   geom_sf() +
#'   labs(
#'     caption = paste(
#'       "Sources: geoBoundaries, OpenStreetMap and Wambacher,",
#'       "license: ODbL 1.0"
#'     )
#'   )
#' }
#'
gb_get <- function(
  country,
  adm_lvl = "adm0",
  simplified = FALSE,
  release_type = c("gbOpen", "gbOCHA", "gbSALB", "gbOSM", "gbNaturalEarth"),
  quiet = TRUE,
  overwrite = FALSE,
  cache_dir = NULL
) {
  # Prepare input parameters.
  source <- gb_hlp_release_type(release_type)
  adm_lvl <- assert_adm_lvl(adm_lvl, allow_osm = source == "gbOSM")
  valid_cache_dir <- is.null(cache_dir)
  if (!valid_cache_dir) {
    valid_cache_dir <- is.character(cache_dir) &&
      length(cache_dir) == 1L &&
      !is.na(cache_dir) &&
      nzchar(cache_dir)
  }
  valid_simplified <- isTRUE(simplified) || isFALSE(simplified)
  valid_overwrite <- isTRUE(overwrite) || isFALSE(overwrite)
  valid_quiet <- isTRUE(quiet) || isFALSE(quiet)

  gb_abort_if_not(
    "{.arg simplified} must be TRUE or FALSE." = valid_simplified,
    "{.arg overwrite} must be TRUE or FALSE." = valid_overwrite,
    "{.arg quiet} must be TRUE or FALSE." = valid_quiet,
    "{.arg cache_dir} must be NULL or nonempty text, not NA." = valid_cache_dir
  )

  gb_abort_if_not(
    "{.arg simplified} is only supported for {.str gbOpen}." = !simplified ||
      source == "gbOpen"
  )

  country <- gbnds_dev_country2iso(country)
  gb_hlp_license_notice(source)

  meta_df <- gb_hlp_query_metadata(
    country = country,
    adm_lvl = adm_lvl,
    release_type = source,
    cache_dir = cache_dir
  )

  if (nrow(meta_df) == 0) {
    cli::cli_alert_warning(
      "No matching boundaries found. Returning {.code NULL}."
    )
    return(NULL)
  }

  # The GeoPackages are ready to read. gbOpen still publishes ZIP archives.
  if (source == "gbOpen") {
    urls <- gb_hlp_unique_values(meta_df$staticDownloadLink)
    res_sf <- lapply(urls, function(url) {
      gbnds_dev_shp_query(
        url,
        source,
        quiet,
        overwrite,
        cache_dir,
        simplified = simplified
      )
    })
  } else {
    urls <- gb_hlp_unique_values(meta_df$gpkgDownloadURL)
    res_sf <- lapply(urls, function(url) {
      path <- gb_hlp_boundary_path(basename(url), source, cache_dir)
      gb_hlp_read_boundary(path, url, quiet, overwrite, gb_hlp_read_gpkg)
    })
  }

  meta_sf <- dplyr::bind_rows(res_sf)
  if (nrow(meta_sf) == 0L) {
    return(NULL)
  }

  meta_sf
}

#' Show the UN SALB license notice
#'
#' @param source The selected **geoBoundaries** release type.
#'
#' @inherit gb_clear_cache return
#'
#' @noRd
gb_hlp_license_notice <- function(source) {
  if (!identical(source, "gbSALB")) {
    return(invisible())
  }

  # nolint start: object_usage_linter.
  terms <- paste0(
    "https://www.un.org/geospatial/sites/default/files/wysiwyg_uploads/",
    "docs_uploads/SALB_DataSpecifications.pdf#page=33"
  )
  # nolint end

  cli::cli_bullets(c(
    "!" = "{.strong UN SALB} boundaries are restricted to non-commercial use.",
    "i" = "Review the terms at {.url {terms}} before reusing the boundaries."
  ))
}

#' Download and read one boundary archive
#'
#' @param url A boundary archive URL.
#' @param subdir The cache subdirectory for the archive.
#' @inheritParams gb_get quiet overwrite
#' @param cache_dir A path to a cache directory.
#' @param simplified A logical value. If `TRUE`, read simplified boundaries.
#'
#' @returns
#' An [sf][sf::st_sf] object from \CRANpkg{sf} or [`NULL`][base::NULL] when the
#' archive download fails.
#'
#' @noRd
gbnds_dev_shp_query <- function(
  url,
  subdir,
  quiet,
  overwrite,
  cache_dir,
  simplified = FALSE
) {
  path <- gb_hlp_boundary_path(basename(url), subdir, cache_dir)
  gb_hlp_read_boundary(
    path,
    url,
    quiet,
    overwrite,
    \(file) gb_hlp_read_shapefile(file, simplified)
  )
}

#' Read a shapefile from a boundary archive
#'
#' @param file_local A path to a ZIP archive.
#' @param simplified A logical value. If `TRUE`, read simplified boundaries.
#'
#' @returns
#' An [sf][sf::st_sf] object from \CRANpkg{sf} with standardized
#' geometries and text encoding.
#'
#' @noRd
gb_hlp_read_shapefile <- function(file_local, simplified) {
  # Select the requested shapefile from the archive.
  shp_zip <- gb_hlp_list_archive(file_local)
  shp_end <- gb_hlp_select_shapefile(shp_zip$Name, simplified = simplified)

  # Read through GDAL's `/vsizip/` virtual file system.
  shp_read <- file.path("/vsizip/", file_local, shp_end)
  shp_read <- gsub("//", "/", shp_read, fixed = TRUE)

  # Open a nested ZIP archive as a directory holding one shapefile.
  if (grepl("[.]zip$", shp_end, ignore.case = TRUE)) {
    shp_read <- paste0("/vsizip/", shp_read)
  }
  gbnds_dev_sf_helper(sf::read_sf(shp_read))
}

#' Read boundaries from a GeoPackage
#'
#' @param path A path to a GeoPackage.
#' @param country A character vector of ISO 3166-1 alpha-3 codes or `"ALL"` for
#'   CGAZ files. If `NULL`, read the file without filtering by country.
#'
#' @returns
#' An [sf][sf::st_sf] object from \CRANpkg{sf} with standardized
#' geometries and text encoding.
#'
#' @noRd
gb_hlp_read_gpkg <- function(path, country = NULL) {
  data <- tryCatch(
    if (is.null(country)) {
      sf::read_sf(path)
    } else {
      gb_hlp_read_cgaz(path, country)
    },
    error = \(cnd) gb_hlp_abort_unreadable_gpkg(path, cnd)
  )
  gbnds_dev_sf_helper(data)
}

#' Report a GeoPackage read error
#'
#' Remove the file only when it cannot be opened as a GeoPackage.
#'
#' @param path A path to a GeoPackage.
#' @param cnd The original error condition.
#' @param call The call to display in the error message.
#'
#' @returns
#' This function always throws an error.
#'
#' @noRd
gb_hlp_abort_unreadable_gpkg <- function(path, cnd, call = parent.frame()) {
  layers <- tryCatch(sf::st_layers(path)$name, error = \(e) NULL)
  if (length(layers) == 0L) {
    gb_hlp_abort_invalid_boundary(path, "GeoPackage", cnd, call)
  }

  # The file opens, so only the layer or the country query failed. This also
  # runs on temporary downloads, so refer to the cached copy in general terms.
  cli::cli_abort(
    c(
      "Could not read the boundaries in GeoPackage {.file {basename(path)}}.",
      "i" = paste0(
        "Any cached copy was kept. Set {.arg overwrite} to {.code TRUE} to ",
        "download a fresh copy."
      )
    ),
    call = call,
    parent = cnd
  )
}

#' Build the path of a cached boundary file
#'
#' Create the cache directory when it does not exist.
#'
#' @param filename A file name.
#' @param subdir The cache subdirectory for the file.
#' @param cache_dir A path to a cache directory. If `NULL`, use the active cache
#'   directory.
#'
#' @returns
#' A [character][base::character] scalar containing the file path.
#'
#' @noRd
gb_hlp_boundary_path <- function(filename, subdir, cache_dir) {
  file.path(gb_hlp_cachedir(cache_dir), subdir, filename)
}

#' Read a cached boundary file or download it
#'
#' @param path The path of the cached file.
#' @param url The download URL. It is evaluated only when a download is needed.
#' @inheritParams gb_get quiet overwrite
#' @param read_file A function that takes a file path and returns boundaries.
#'
#' @returns
#' The value returned by `read_file` or [`NULL`][base::NULL] when the URL is
#' `NULL` or the download fails.
#'
#' @noRd
gb_hlp_read_boundary <- function(path, url, quiet, overwrite, read_file) {
  if (!overwrite && file.exists(path)) {
    if (!quiet) {
      cli::cli_alert_success("Using cached file {.file {path}}.")
    }
    return(read_file(path))
  }

  # Resolve the source URL only when a download is needed.
  if (is.null(url)) {
    return(NULL)
  }

  cache_dir <- gb_hlp_cachedir(dirname(path))
  if (!quiet) {
    cli::cli_alert_info("Downloading boundary file from {.url {url}}.")
    cli::cli_alert_info("Cache directory is {.path {cache_dir}}.")
  }

  # Read the complete download before replacing an existing cached file.
  download_dir <- gb_hlp_cachedir(tempfile(".download-", tmpdir = cache_dir))
  on.exit(unlink(download_dir, recursive = TRUE), add = TRUE)
  download <- file.path(download_dir, basename(path))
  response <- gb_hlp_download_to_path(gb_hlp_request(url, quiet), download)
  if (is.null(response)) {
    return(NULL)
  }
  if (httr2::resp_is_error(response)) {
    gb_hlp_alert_http_error(url, response)
    return(NULL)
  }

  boundary <- read_file(download)
  if (!suppressWarnings(file.rename(download, path))) {
    cli::cli_abort("Could not save the boundary file to {.file {path}}.")
  }
  boundary
}

#' Download a file to a path
#'
#' @param request An [httr2 request][httr2::request] object from
#'   \CRANpkg{httr2}.
#' @param path A path to save the response body.
#'
#' @returns
#' An [httr2 response][httr2::response] object from \CRANpkg{httr2} or
#' [`NULL`][base::NULL] when the connection fails.
#'
#' @noRd
gb_hlp_download_to_path <- function(request, path) {
  gb_hlp_req_perform(request, path = path)
}

#' Remove an invalid boundary file and report the error
#'
#' @param path A path to the invalid file.
#' @param type The file type to display in the error message.
#' @param cnd The original error condition or `NULL`.
#' @param call The call to display in the error message.
#'
#' @returns
#' This function always throws an error.
#'
#' @noRd
gb_hlp_abort_invalid_boundary <- function(
  path,
  type,
  cnd = NULL,
  call = parent.frame()
) {
  status <- gb_hlp_unlink(path, recursive = FALSE, force = TRUE)
  if (!identical(status, 0L) || file.exists(path)) {
    cli::cli_abort(
      c(
        "Invalid {type} {.file {path}} could not be removed.",
        "i" = "Delete the file manually before retrying the request."
      ),
      call = call,
      parent = cnd
    )
  }

  cli::cli_abort(
    c(
      "Invalid {type} {.file {path}} was removed.",
      "i" = "Retry the request to download a fresh copy."
    ),
    call = call,
    parent = cnd
  )
}

#' List a boundary archive or remove it when invalid
#'
#' @param path A path to a ZIP archive.
#' @param call The call to display in the error message.
#'
#' @returns
#' A [data frame][base::data.frame] describing the files in the archive.
#'
#' @noRd
gb_hlp_list_archive <- function(path, call = parent.frame()) {
  invalid_archive <- \(cnd = NULL) {
    gb_hlp_abort_invalid_boundary(path, "boundary archive", cnd, call)
  }

  archive <- tryCatch(
    gb_hlp_unzip_list(path),
    error = invalid_archive,
    warning = invalid_archive
  )

  if (!is.data.frame(archive) || !("Name" %in% names(archive))) {
    invalid_archive()
  }

  archive
}

#' List files in a ZIP archive
#'
#' @param path A path to a ZIP archive.
#'
#' @returns
#' A [data frame][base::data.frame] describing the files in the archive.
#'
#' @noRd
gb_hlp_unzip_list <- function(path) {
  unzip(path, list = TRUE)
}

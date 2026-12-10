#' Download global composite boundaries from **geoBoundaries**
#'
#' @description
#' Returns global composite boundaries for the requested ADM level. Boundaries
#' are clipped to international borders, with gaps between borders filled.
#'
#' Always acknowledge **geoBoundaries** and follow the terms in the
#' CGAZ archive.
#'
#' @details
#' CGAZ uses extensive simplification and standardizes disputed areas. See
#' `vignette("geobounds", package = "geobounds")` for product differences.
#' Archives come from the repository's `main` branch and historical versions
#' cannot be selected. See
#' `vignette("metadata", package = "geobounds")` for provenance.
#'
#' @inheritParams gb_get quiet overwrite cache_dir
#' @param country A character vector of country names or ISO 3166-1 alpha-3
#'   codes. Use `"all"` to return all countries. The complete global layer is
#'   downloaded and read before filtering, so country selection does not reduce
#'   the initial download size or the memory needed to read it.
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
#'   <https://www.geoboundaries.org/globalDownloads.html>.
#' - CGAZ release files:
#'   <https://github.com/wmgeolab/geoBoundaries/tree/main/releaseData/CGAZ>.
#'
#' @inherit geobounds-package references
#'
#' @seealso
#' [gb_get()] downloads individual country boundaries instead of CGAZ layers.
#' [gb_set_cache_dir()] configures where downloaded archives are cached.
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

  # Build the CGAZ download URL - GeoPackage.
  q <- gb_hlp_request(
    "https://www.geoboundaries.org/data/current/files.json",
    quiet = quiet
  )

  resp <- httr2::req_perform(q)

  # Report request errors and return `NULL`.
  if (httr2::resp_is_error(resp)) {
    gb_hlp_alert_http_error(url, resp)

    return(NULL)
  }

  # Parse the metadata.
  resp_body <- httr2::resp_body_json(resp)
  # Extract CGAZ
  is_cgaz <- vapply(
    resp_body,
    function(x) {
      grepl("CGAZ", x$path, fixed = TRUE)
    },
    FUN.VALUE = logical(1)
  )

  cgaz_json <- resp_body[is_cgaz]
  cgaz_df <- dplyr::bind_rows(lapply(cgaz_json, dplyr::as_tibble))

  # Filter
  filter_cgaz <- grepl(adm_lvl, cgaz_df$url) & grepl(".gpkg$", cgaz_df$url)
  urlend <- cgaz_df[filter_cgaz, ]$url

  world <- gbnds_dev_gpkg_query(
    url = urlend,
    subdir = "CGAZ",
    cache_dir = cache_dir,
    overwrite = overwrite,
    quiet = quiet,
    cgaz_country = country,
    simplified = FALSE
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


gbnds_dev_gpkg_query <- function(
  url,
  subdir,
  quiet,
  overwrite,
  cache_dir,
  cgaz_country = "ALL",
  simplified = FALSE
) {
  filename <- basename(url)
  # Prepare the cache directory.
  path <- gb_hlp_cachedir(cache_dir)
  path <- gb_hlp_cachedir(file.path(path, subdir))

  # Create the destination path.
  file_local <- file.path(path, filename)
  file_local <- gsub("//", "/", file_local, fixed = TRUE)

  fileoncache <- file.exists(file_local)

  # Reuse cached files when available.
  if (isFALSE(overwrite) && fileoncache) {
    if (!quiet) {
      cli::cli_alert_success("Using cached file {.file {file_local}}.")
    }
  } else {
    # Download the source archive.
    if (!quiet) {
      cli::cli_alert_info("Downloading source archive from {.url {url}}.")
      cli::cli_alert_info("Cache directory is {.path {path}}.")
    }

    q <- gb_hlp_request(url, quiet = quiet)
    get <- httr2::req_perform(q, path = file_local) # nolint

    # Report download errors and return `NULL`.
    if (httr2::resp_is_error(get)) {
      unlink(file_local, force = TRUE)
      gb_hlp_alert_http_error(url, get)

      return(NULL)
    }
  }

  # Prepare query
  if ("ALL" %in% cgaz_country) {
    outsf <- sf::read_sf(file_local)
  } else {
    q <- gb_build_sf_filter_query(file_local, list(shapeGroup = cgaz_country))
    outsf <- sf::read_sf(file_local, query = q)
  }

  gbnds_dev_sf_helper(outsf)
}


#' Build an `sf` SQL filter query
#'
#' @param file_local Local file path or URL to the geospatial file.
#' @param filters A named list where names are column names and values are the
#'   values to match.
#' @param operator A character string used to combine filters.
#'
#' @return A SQL query string or `NULL` if no filters are supplied.
#' @noRd
gb_build_sf_filter_query <- function(file_local, filters, operator = "AND") {
  filters <- filters[lengths(filters) != 0]
  if (length(filters) == 0) {
    return(NULL)
  }

  layer <- gb_get_sf_layer_name(file_local)
  where <- Map(
    function(column, values) {
      paste0(column, " IN (", paste0("'", values, "'", collapse = ", "), ")")
    },
    names(filters),
    filters
  )

  paste0(
    "SELECT * from \"",
    layer,
    "\" WHERE ",
    paste(unlist(where), collapse = paste0(" ", operator, " "))
  )
}

gb_get_sf_layer_name <- function(file_local) {
  layer <- sf::st_layers(file_local)
  layer <- layer[which.max(layer$features), ]$name

  layer
}

#' Validate an ADM level
#'
#' @param adm_lvl An ADM level to validate.
#' @param dict Accepted values for `adm_lvl`.
#' @param allow_osm A logical value. Allow native OSM levels when `TRUE`.
#' @param call The call to display in the error message.
#'
#' @returns
#' A [character][base::character] scalar containing the validated ADM level in
#' uppercase.
#'
#' @noRd
assert_adm_lvl <- function(
  adm_lvl,
  dict = c("all", paste0("adm", 0:5), 0:5),
  call = parent.frame(),
  allow_osm = FALSE
) {
  if (length(adm_lvl) == 0L) {
    cli::cli_abort("Supply a single {.arg adm_lvl} value.", call = call)
  }
  if (length(adm_lvl) > 1) {
    cli::cli_abort(
      "Use a single {.arg adm_lvl} value. You supplied {.val {adm_lvl}}.",
      call = call
    )
  }
  adm_lvl_clean <- tolower(as.character(adm_lvl))
  if (allow_osm && grepl("^osm([0-9]+|unk)$", adm_lvl_clean)) {
    return(toupper(adm_lvl_clean))
  }
  if (!adm_lvl_clean %in% dict) {
    cli::cli_abort(
      c(
        "Invalid {.arg adm_lvl} value: {.val {adm_lvl_clean}}.",
        "i" = "Accepted values are {.or {.val {dict}}}."
      ),
      call = call
    )
  }

  # Convert numeric levels to the ADM code format.
  if (adm_lvl_clean %in% as.character(0:5)) {
    adm_lvl <- paste0("ADM", adm_lvl)
  }
  toupper(adm_lvl)
}

#' Build an HTTP request
#'
#' @param url A URL to request.
#' @param quiet A logical value. If `TRUE`, do not show request progress.
#'
#' @returns
#' An [httr2 request][httr2::request] object from \CRANpkg{httr2}.
#'
#' @noRd
gb_hlp_request <- function(url, quiet = TRUE) {
  q <- httr2::request(url)
  q <- httr2::req_error(q, is_error = function(x) {
    FALSE
  })
  q <- httr2::req_retry(q, max_tries = 3, is_transient = function(resp) {
    httr2::resp_status(resp) %in% c(429, 500, 503)
  })

  if (quiet) {
    return(q)
  }

  httr2::req_progress(q)
}

#' Perform an HTTP request and report connection failures
#'
#' @param request An [httr2 request][httr2::request] object from
#'   \CRANpkg{httr2}.
#' @param path A path to save the response body. If `NULL`, keep the body in
#'   memory.
#'
#' @returns
#' An [httr2 response][httr2::response] object from \CRANpkg{httr2} or
#' [`NULL`][base::NULL] when the connection fails.
#'
#' @noRd
gb_hlp_req_perform <- function(request, path = NULL) {
  # Catch only transport failures, such as DNS errors and timeouts.
  tryCatch(
    httr2::req_perform(request, path = path),
    httr2_failure = function(cnd) {
      cli::cli_alert_warning("Could not connect to {.url {request$url}}.")
      NULL
    }
  )
}

#' Format an HTTP status
#'
#' @param resp An \CRANpkg{httr2} response object.
#'
#' @returns
#' A [character][base::character] scalar containing the HTTP status code and
#' description.
#'
#' @noRd
gb_hlp_http_error <- function(resp) {
  paste0(
    c(httr2::resp_status(resp), httr2::resp_status_desc(resp)),
    collapse = " - "
  )
}

#' Report an HTTP request error
#'
#' @param url The URL used for the failed request.
#' @param resp An \CRANpkg{httr2} response object.
#'
#' @returns
#' [`NULL`][base::NULL], returned invisibly. This function is called for its
#' side effects.
#'
#' @noRd
gb_hlp_alert_http_error <- function(url, resp) {
  cli::cli_alert_warning(paste0(
    "Request to {.url {url}} failed with HTTP status ",
    "{.code {gb_hlp_http_error(resp)}}."
  ))
}

#' Return unique non-missing values
#'
#' @param x A vector.
#'
#' @returns
#' A [vector][base::vector] containing the unique non-missing values in `x`.
#'
#' @noRd
gb_hlp_unique_values <- function(x) {
  x <- unique(x)
  x[!is.na(x)]
}

#' Select a shapefile from an archive listing
#'
#' @param files A character vector of file paths.
#' @param simplified A logical value. If `TRUE`, select simplified shapefiles.
#'
#' @param call The call to display in the error message.
#'
#' @returns
#' A [character][base::character] scalar containing the matching shapefile path
#' or, when the archive has no shapefile at the top level, the path of the
#' nested ZIP archive that holds the shapefile.
#'
#' @noRd
gb_hlp_select_shapefile <- function(
  files,
  simplified = FALSE,
  call = parent.frame()
) {
  shp_files <- files[grepl("[.]shp$", files, ignore.case = TRUE)]

  # Archives built since November 2026 nest each shapefile in its own ZIP
  # archive.
  if (length(shp_files) == 0L) {
    shp_files <- files[grepl("[.]zip$", files, ignore.case = TRUE)]
  }

  simplified_file <- grepl("simplified", shp_files, ignore.case = TRUE)

  if (simplified) {
    shp_files <- shp_files[simplified_file]
  } else {
    shp_files <- shp_files[!simplified_file]
  }

  if (length(shp_files) != 1L) {
    cli::cli_abort(
      paste0(
        "Expected exactly one ",
        if (simplified) "simplified " else "",
        "shapefile in the boundary archive, found {length(shp_files)}."
      ),
      call = call
    )
  }

  shp_files
}

#' Convert selected columns to numeric
#'
#' @param data A data frame.
#' @param cols A character vector of column names to convert.
#'
#' @returns
#' A [data frame][base::data.frame] containing `data` with matching columns
#' converted to numeric vectors.
#'
#' @noRd
gb_hlp_as_numeric <- function(data, cols) {
  cols <- intersect(cols, names(data))
  data[cols] <- lapply(data[cols], as.numeric)
  data
}

#' Parse API date-time values
#'
#' @param x A character vector of date-time values returned by the API.
#'
#' @returns
#' A [POSIXlt][base::DateTimeClasses] vector parsed in the GMT time zone.
#'
#' @noRd
gb_hlp_parse_api_datetime <- function(x) {
  iso <- grepl("^[0-9]{4}-[0-9]{2}-[0-9]{2}T", x)
  x[!iso] <- trimws(gsub("Mon|Tue|Wed|Thu|Fri|Sat|Sun", "", x[!iso]))
  x[!iso] <- gb_hlp_replace_month_abbr(x[!iso])
  formats <- ifelse(iso, "%Y-%m-%dT%H:%M:%OS", "%m %d %H:%M:%OS %Y")
  strptime(x, formats, tz = "GMT")
}

#' Parse API date values
#'
#' @param x A character vector of date values returned by the API.
#'
#' @returns
#' A [Date][base::Dates] vector.
#'
#' @noRd
gb_hlp_parse_api_date <- function(x) {
  x <- gb_hlp_replace_month_abbr(x)
  x <- gsub(",", "", x, fixed = TRUE)
  iso <- grepl("^\\d{4}-\\d{2}-\\d{2}", x)
  date <- as.Date(x, "%m %d %Y")
  date[iso] <- as.Date(substr(x[iso], 1L, 10L), "%Y-%m-%d")
  date
}

#' Replace month abbreviations with numbers
#'
#' @param x A character vector containing English month abbreviations.
#'
#' @returns
#' A [character][base::character] vector with month abbreviations replaced by
#' two-digit month numbers.
#'
#' @noRd
gb_hlp_replace_month_abbr <- function(x) {
  mnum <- sprintf("%02d", seq_along(month.abb))

  for (i in seq_along(month.abb)) {
    x <- gsub(month.abb[i], mnum[i], x)
  }

  x
}

#' Convert country names to codes
#'
#' @param names A vector of country names or codes.
#' @param call The call to display in the error message.
#'
#' @returns
#' A [character][base::character] vector of ISO 3166-1 alpha-3 country codes.
#'
#' @noRd
gbnds_dev_country2iso <- function(names, call = parent.frame()) {
  valid_names <- is.character(names) && length(names) > 0L && !anyNA(names)
  gb_abort_if_not(
    "{.arg country} must be a non-empty character vector." = valid_names,
    call = call
  )

  names <- trimws(names)
  gb_abort_if_not(
    "{.arg country} cannot contain empty strings." = all(nzchar(names)),
    call = call
  )

  names[tolower(names) == "antartica"] <- "Antarctica"
  if (any(tolower(names) == "all")) {
    return("ALL")
  }

  # Vectorize country name conversion.
  outnames <- lapply(names, function(x) {
    if (toupper(x) %in% c("KOSOVO", "XKX")) {
      return("XKX")
    }
    maxname <- max(nchar(x))
    if (maxname > 3) {
      outnames <- countrycode::countryname(x, "iso3c", warn = FALSE)
    } else if (maxname == 3) {
      outnames <- countrycode::countrycode(
        x,
        "iso3c",
        "iso3c",
        warn = FALSE
      )
    } else {
      cli::cli_abort(
        paste0(
          "Invalid value for {.arg country}. Use a country name or ",
          "an ISO 3166-1 alpha-3 code."
        ),
        call = call
      )
    }
    outnames
  })

  outnames <- unlist(outnames)
  linit <- length(outnames)
  outnames2 <- outnames[!is.na(outnames)]
  lend <- length(outnames2)
  if (lend == 0L) {
    cli::cli_abort(
      "No value supplied to {.arg country} could be matched.",
      call = call
    )
  }
  if (linit != lend) {
    ff <- names[is.na(outnames)] # nolint
    cli::cli_warn(c(
      paste0(
        "{length(ff)} value{?s} supplied to {.arg country} could not ",
        "be matched unambiguously: {.val {ff}}."
      ),
      "i" = paste0("Review the input or use ISO 3166-1 alpha-3 ", "codes.")
    ))
  }

  outnames2
}

#' Standardize a simple features object
#'
#' @param data_sf An [sf][sf::st_sf] object from \CRANpkg{sf}.
#'
#' @returns
#' An [sf][sf::st_sf] object from \CRANpkg{sf} with character fields encoded as
#' UTF-8 and polygon geometries cast to multipolygons.
#'
#' @noRd
gbnds_dev_sf_helper <- function(data_sf) {
  # Adapted from sf/read.R.
  # https://github.com/r-spatial/sf/blob/master/R/read.R
  set_utf8 <- function(x) {
    n <- names(x)
    Encoding(n) <- "UTF-8"
    to_utf8 <- function(x) {
      if (is.character(x)) {
        Encoding(x) <- "UTF-8"
      }
      x
    }
    structure(lapply(x, to_utf8), names = n)
  }
  # End adapted code.

  g <- sf::st_geometry(data_sf)
  # Cast polygon geometries to multipolygons.
  geomtype <- sf::st_geometry_type(g)

  if (any(geomtype == "POLYGON")) {
    g <- sf::st_cast(g, "MULTIPOLYGON")
  }

  geometry_name <- attr(data_sf, "sf_column")
  Encoding(geometry_name) <- "UTF-8"
  columns <- set_utf8(sf::st_drop_geometry(data_sf))
  columns[[geometry_name]] <- g

  sf::st_as_sf(dplyr::as_tibble(columns), sf_column_name = geometry_name)
}

#' Match an argument with a clear error message
#'
#' @param arg The argument to match.
#' @param choices The possible choices for the argument.
#' @param call The call to display in the error message.
#'
#' @returns
#' A [character][base::character] scalar containing the matched argument.
#'
#' @noRd
match_arg_pretty <- function(arg, choices, call = parent.frame()) {
  arg_name <- as.character(substitute(arg)) # nolint

  sys_par <- sys.parent()
  if (missing(choices)) {
    formal_args <- formals(sys.function(sys_par))
    choices <- eval(
      formal_args[[as.character(substitute(arg))]],
      envir = sys.frame(sys_par)
    )
  }
  choices <- as.character(choices)

  if (is.null(arg)) {
    return(choices[1L])
  }

  arg <- as.character(arg)

  if (length(arg) == 0L) {
    cli::cli_abort("Supply a single {.arg {arg_name}} value.", call = call)
  }

  if (identical(arg, choices)) {
    return(arg[1])
  }

  lmatch <- match(arg, choices)
  # Compute a suggested match for the error message.
  aproxmatch <- pmatch(arg, choices)[1]

  if (length(arg) > 1 || is.na(lmatch)) {
    # Format values separately so braces in input remain literal.
    formatted_choices <- vapply(
      choices,
      \(value) cli::format_inline("{.str {value}}"),
      character(1)
    )
    # Create the error message for invalid values.
    if (length(choices) == 1) {
      msg <- formatted_choices
    } else {
      l_choices <- length(choices)
      msg <- paste(formatted_choices[-l_choices], collapse = ", ")
      msg <- paste0(msg, " or ", formatted_choices[l_choices])
      # Add "one of" before multiple valid choices.
      msg <- paste0("one of ", msg)
    }

    msg <- paste0(msg, ", not ")
    bad_arg <- paste(
      vapply(arg, \(value) cli::format_inline("{.str {value}}"), character(1)),
      collapse = " or "
    )
    msg <- paste0(msg, bad_arg, ".")

    # Suggest a partial match when possible.
    reg_msg <- NULL
    if (!is.na(aproxmatch)) {
      aprox_val <- cli::format_inline("{.str {choices[aproxmatch]}}")
      reg_msg <- paste0("Did you mean ", aprox_val, "?")
    }

    cli::cli_abort(
      c(
        "{.arg {arg_name}} must be {msg}",
        "i" = if (!is.null(reg_msg)) "{reg_msg}"
      ),
      call = call
    )
  }

  choices[lmatch]
}

#' Abort unless every condition is true
#'
#' @param ... Named logical conditions. Each name is the error message emitted
#'   when that condition is not true.
#' @param call The call to display in the error message.
#' @param .envir The environment used to evaluate \CRANpkg{cli} expressions.
#' @param .frame The throwing context passed to [cli::cli_abort()] from
#'   \CRANpkg{cli}.
#'
#' @returns
#' [`NULL`][base::NULL], returned invisibly when every condition is true.
#'
#' @noRd
gb_abort_if_not <- function(
  ...,
  call = .envir,
  .envir = parent.frame(),
  .frame = .envir
) {
  checks <- list(...)
  messages <- names(checks)

  if (length(checks) == 0L) {
    return(invisible(NULL))
  }

  if (is.null(messages) || !all(nzchar(messages))) {
    cli::cli_abort(
      "Every condition supplied to {.fn gb_abort_if_not} must be named.",
      call = call,
      .envir = .envir,
      .frame = .frame
    )
  }

  passed <- vapply(
    checks,
    function(condition) {
      length(condition) > 0L && isTRUE(all(condition))
    },
    logical(1)
  )

  failed <- which(!passed)
  if (length(failed) > 0L) {
    cli::cli_abort(
      messages[[failed[[1L]]]],
      call = call,
      .envir = .envir,
      .frame = .frame
    )
  }

  invisible(NULL)
}

#' Validate a release type
#'
#' @param release_type A release type to validate.
#' @param call The call to display in the error message.
#'
#' @returns
#' A [character][base::character] scalar containing the release type.
#'
#' @noRd
gb_hlp_release_type <- function(release_type, call = parent.frame()) {
  choices <- c("gbOpen", "gbOCHA", "gbSALB", "gbOSM", "gbNaturalEarth")
  retired <- c(gbHumanitarian = "gbOCHA", gbAuthoritative = "gbSALB")
  if (
    is.character(release_type) &&
      length(release_type) == 1L &&
      release_type %in% names(retired)
  ) {
    cli::cli_abort(
      c(
        "{.val {release_type}} is no longer served by the current API.",
        "i" = "Use {.val {retired[[release_type]]}} for current data."
      ),
      call = call
    )
  }
  match_arg_pretty(release_type, choices, call = call)
}

test_that("missing boundaries return NULL", {
  local_metadata_responses(list(`gbOpen/ATA/ADM2` = NULL))
  tmpd <- local_test_cache("geobounds-test-get-null-")

  expect_snapshot(
    err2 <- gb_get(country = "ATA", adm_lvl = "ADM2", cache_dir = tmpd)
  )

  expect_null(err2)
})

test_that("SALB boundaries display their license notice", {
  expect_silent(gb_hlp_license_notice("gbOpen"))
  expect_snapshot(gb_hlp_license_notice("gbSALB"))
})

test_that("boundary downloads reject non-scalar options", {
  expect_error(gb_get("ESP", simplified = NA), class = "rlang_error")
  expect_error(gb_get("ESP", overwrite = logical()), class = "rlang_error")
  expect_error(
    gb_get("ESP", quiet = c(TRUE, FALSE)),
    class = "rlang_error"
  )
  expect_error(
    gb_get("ESP", cache_dir = c("first", "second")),
    class = "rlang_error"
  )
  expect_error(gb_get("ESP", cache_dir = ""), class = "rlang_error")
})

test_that("invalid boundary archives are removed", {
  archive <- withr::local_tempfile(lines = "not a ZIP archive")

  expect_error(gb_hlp_list_archive(archive), class = "rlang_error")
  expect_false(file.exists(archive))
})

test_that("invalid boundary archives report deletion failures", {
  archive <- withr::local_tempfile(lines = "not a ZIP archive")
  local_mocked_bindings(
    gb_hlp_unlink = function(...) 1L
  )

  expect_error(
    gb_hlp_list_archive(archive),
    "could not be removed",
    class = "rlang_error"
  )
})

test_that("boundary archives reject malformed file listings", {
  archive <- withr::local_tempfile(lines = "placeholder")
  local_mocked_bindings(
    gb_hlp_unzip_list = function(...) data.frame(Size = 1L)
  )

  expect_error(gb_hlp_list_archive(archive), class = "rlang_error")
  expect_false(file.exists(archive))
})

test_that("live gbOpen downloads read the published shapefile archive", {
  skip_on_cran()
  skip_if_offline("www.geoboundaries.org")
  cache_dir <- local_test_cache()

  result <- gb_get_adm0("San Marino", simplified = TRUE, cache_dir = cache_dir)
  expect_s3_class(result, "sf")
  expect_identical(unique(result$shapeGroup), "SMR")
})

test_that("boundary downloads report download and cache messages", {
  cache_dir <- local_test_cache()
  url <- "https://example.com/boundary.zip"
  fixture <- test_path("fixtures", "boundary-flat.zip")
  local_mocked_bindings(
    gb_hlp_download_to_path = function(request, path) {
      expect_identical(request$url, url)
      file.copy(fixture, path)
      httr2::response(status_code = 200L, url = request$url)
    }
  )

  expect_message(
    first <- gbnds_dev_shp_query(url, "gbOpen", FALSE, FALSE, cache_dir),
    "Downloading boundary file"
  )
  local_mocked_bindings(
    gb_hlp_download_to_path = function(...) {
      stop("A cached archive should not be downloaded again.", call. = FALSE)
    }
  )
  expect_message(
    cached <- gbnds_dev_shp_query(url, "gbOpen", FALSE, FALSE, cache_dir),
    "Using cached file"
  )
  expect_equal(cached, first)
})

test_that("failed boundary downloads return NULL", {
  local_mocked_bindings(
    gb_hlp_query_metadata = function(...) {
      dplyr::tibble(staticDownloadLink = c("failed", "also-failed"))
    },
    gbnds_dev_shp_query = function(...) NULL
  )

  result <- gb_get("ESP")

  expect_null(result)
})

test_that("a failed refresh preserves the cached boundary archive", {
  cache_dir <- local_test_cache("geobounds-test-http-failure-")
  release_dir <- file.path(cache_dir, "gbOpen")
  dir.create(release_dir)
  archive <- file.path(release_dir, "boundary.zip")
  file.copy(test_path("fixtures", "boundary-flat.zip"), archive)
  checksum <- tools::md5sum(archive)
  sentinel <- file.path(release_dir, "other.zip")
  writeLines("keep", sentinel)
  withr::local_options(
    httr2_mock = function(req) {
      httr2::response(
        status_code = 404L,
        url = req$url,
        body = charToRaw("Not found")
      )
    }
  )

  expect_message(
    result <- gbnds_dev_shp_query(
      url = "https://example.com/boundary.zip",
      subdir = "gbOpen",
      quiet = TRUE,
      overwrite = TRUE,
      cache_dir = cache_dir
    ),
    "failed with HTTP status.*404"
  )

  expect_null(result)
  expect_identical(tools::md5sum(archive), checksum)
  expect_identical(readLines(sentinel), "keep")
  expect_setequal(
    list.files(release_dir, all.files = TRUE, no.. = TRUE),
    c(
      "boundary.zip",
      "other.zip"
    )
  )
})

test_that("a failed connection preserves the cached boundary archive", {
  cache_dir <- local_test_cache("geobounds-test-connection-failure-")
  release_dir <- file.path(cache_dir, "gbOpen")
  dir.create(release_dir)
  archive <- file.path(release_dir, "boundary.zip")
  file.copy(test_path("fixtures", "boundary-flat.zip"), archive)
  checksum <- tools::md5sum(archive)
  local_failed_connection()

  expect_message(
    result <- gbnds_dev_shp_query(
      url = "https://example.com/boundary.zip",
      subdir = "gbOpen",
      quiet = TRUE,
      overwrite = TRUE,
      cache_dir = cache_dir
    ),
    "Could not connect"
  )

  expect_null(result)
  expect_identical(tools::md5sum(archive), checksum)
  expect_identical(
    list.files(release_dir, all.files = TRUE, no.. = TRUE),
    "boundary.zip"
  )
})

test_that("boundary requests return NULL without a connection", {
  local_failed_connection()

  expect_snapshot(result <- gb_get("ESP", cache_dir = local_test_cache()))
  expect_null(result)
})

test_that("a previous boundary request can be repeated offline", {
  cache_dir <- local_test_cache()
  dir.create(file.path(cache_dir, "gbOpen"))
  archive <- file.path(cache_dir, "gbOpen", "boundary.zip")
  file.copy(test_path("fixtures", "boundary-flat.zip"), archive)
  record <- metadata_record("ESP", "ADM0")
  record$staticDownloadLink <- "https://example.com/boundary.zip"
  local_metadata_responses(list(`gbOpen/ESP/ADM0` = record))
  online <- gb_get("ESP", cache_dir = cache_dir)

  local_failed_connection()
  expect_message(
    offline <- gb_get("ESP", cache_dir = cache_dir),
    "Using metadata saved on"
  )
  expect_identical(offline, online)

  # Combine the saved countries and report the missing one.
  expect_message(
    partial <- gb_get(c("ESP", "PRT"), cache_dir = cache_dir),
    "Could not connect.*PRT"
  )
  expect_identical(partial, online)

  unlink(archive)
  expect_message(
    result <- gb_get("ESP", cache_dir = cache_dir),
    "Could not connect.*boundary.zip"
  )
  expect_null(result)
})

test_that("a failed boundary save reports the error and removes the download", {
  cache_dir <- local_test_cache()
  release_dir <- file.path(cache_dir, "gbOpen")
  archive <- file.path(release_dir, "boundary.zip")
  dir.create(archive, recursive = TRUE)
  sentinel <- file.path(archive, "keep.txt")
  writeLines("keep", sentinel)

  record <- metadata_record("ESP", "ADM0")
  record$staticDownloadLink <- "https://example.com/boundary.zip"
  local_metadata_responses(list(`gbOpen/ESP/ADM0` = record))
  fixture <- test_path("fixtures", "boundary-flat.zip")
  local_mocked_bindings(
    gb_hlp_download_to_path = function(request, path) {
      file.copy(fixture, path)
      httr2::response(status_code = 200L, url = request$url)
    }
  )

  expect_error(
    gb_get("ESP", overwrite = TRUE, cache_dir = cache_dir),
    "Could not save the boundary file",
    class = "rlang_error"
  )
  expect_identical(readLines(sentinel), "keep")
  expect_identical(
    list.files(release_dir, all.files = TRUE, no.. = TRUE),
    "boundary.zip"
  )
})

test_that("boundary archives are read with top-level or nested shapefiles", {
  cache_dir <- local_test_cache("geobounds-test-archive-layouts-")
  release_dir <- file.path(cache_dir, "gbOpen")
  dir.create(release_dir)
  fixtures <- c("boundary-flat.zip", "boundary-nested.zip")
  file.copy(test_path("fixtures", fixtures), release_dir)

  read_archive <- function(fixture, simplified) {
    gbnds_dev_shp_query(
      url = paste0("https://example.com/", fixture),
      subdir = "gbOpen",
      quiet = TRUE,
      overwrite = FALSE,
      cache_dir = cache_dir,
      simplified = simplified
    )
  }

  nested <- read_archive("boundary-nested.zip", simplified = FALSE)
  nested_simplified <- read_archive("boundary-nested.zip", simplified = TRUE)

  expect_s3_class(nested, "sf")
  expect_identical(nested$shapeName, "Test")
  expect_identical(nrow(sf::st_coordinates(nested)), 6L)
  expect_identical(nrow(sf::st_coordinates(nested_simplified)), 5L)
  expect_equal(nested, read_archive("boundary-flat.zip", simplified = FALSE))
  expect_equal(
    nested_simplified,
    read_archive("boundary-flat.zip", simplified = TRUE)
  )
})

test_that("mixed downloads retain successes when the failure is first", {
  expected <- sf::st_sf(
    shapeGroup = c("AND", "VAT"),
    geometry = sf::st_sfc(
      sf::st_point(c(1, 2)),
      sf::st_point(c(3, 4)),
      crs = 4326
    )
  )
  local_mocked_bindings(
    gb_hlp_query_metadata = function(...) {
      dplyr::tibble(staticDownloadLink = c("failed", "AND", "VAT"))
    },
    gbnds_dev_shp_query = function(url, ...) {
      if (url == "failed") {
        return(NULL)
      }
      expected[expected$shapeGroup == url, ]
    }
  )

  result <- gb_get(c("AND", "VAT", "ESP"), simplified = TRUE)

  expect_s3_class(result, "sf")
  expect_identical(result$shapeGroup, c("AND", "VAT"))
  expect_equal(sf::st_geometry(result), sf::st_geometry(expected))
})

test_that("mixed downloads retain successes when the failure is last", {
  expected <- sf::st_sf(
    shapeGroup = c("AND", "VAT"),
    geometry = sf::st_sfc(
      sf::st_point(c(1, 2)),
      sf::st_point(c(3, 4)),
      crs = 4326
    )
  )
  local_mocked_bindings(
    gb_hlp_query_metadata = function(...) {
      dplyr::tibble(staticDownloadLink = c("AND", "VAT", "failed"))
    },
    gbnds_dev_shp_query = function(url, ...) {
      if (url == "failed") {
        return(NULL)
      }
      expected[expected$shapeGroup == url, ]
    }
  )

  result <- gb_get(c("AND", "VAT", "ESP"), simplified = TRUE)

  expect_s3_class(result, "sf")
  expect_identical(result$shapeGroup, c("AND", "VAT"))
  expect_equal(sf::st_geometry(result), sf::st_geometry(expected))
})

test_that("standardized products read the GeoPackage linked in metadata", {
  cache_dir <- local_test_cache("geobounds-test-standardized-")
  product_dir <- file.path(cache_dir, "gbNaturalEarth")
  dir.create(product_dir)
  record <- metadata_record("USA", "ADM0")
  record$gpkgDownloadURL <- "https://example.com/usa.gpkg"
  record$staticDownloadLink <- "https://example.com/usa.zip"
  local_metadata_responses(list(`gbNaturalEarth/USA/ADM0` = record))
  boundary <- sf::st_sf(
    shapeName = "United States",
    geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326)
  )
  sf::st_write(boundary, file.path(product_dir, "usa.gpkg"), quiet = TRUE)

  result <- gb_get_adm0(
    "USA",
    release_type = "gbNaturalEarth",
    cache_dir = cache_dir
  )
  expect_s3_class(result, "sf")
  expect_identical(result$shapeName, "United States")
})

test_that("failed GeoPackage downloads return NULL without caching a file", {
  cache_dir <- local_test_cache()
  url <- "https://example.com/usa.gpkg"
  local_mocked_bindings(
    gb_hlp_query_metadata = function(...) dplyr::tibble(gpkgDownloadURL = url)
  )
  withr::local_options(httr2_mock = function(req) {
    expect_identical(req$url, url)
    httr2::response(status_code = 404L, url = req$url)
  })

  expect_message(
    result <- gb_get_adm0("USA", release_type = "gbOSM", cache_dir = cache_dir),
    "404"
  )
  expect_null(result)
  expect_length(list.files(cache_dir, recursive = TRUE), 0L)
})

test_that("standardized products reject requests for simplified geometries", {
  expect_error(
    gb_get_adm0("USA", simplified = TRUE, release_type = "gbOSM"),
    "simplified.*gbOpen",
    class = "rlang_error"
  )
})

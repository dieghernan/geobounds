test_that("live CGAZ manifest resolves the ADM0 GeoPackage", {
  skip_on_cran()
  skip_if_offline("www.geoboundaries.org")

  url <- gb_hlp_cgaz_url("ADM0", quiet = TRUE)
  expect_identical(basename(url), "geoBoundariesCGAZ_ADM0.gpkg")
})

test_that("world downloads reject unsupported ADM levels", {
  tmpd <- local_test_cache("geobounds-test-world-levels-")

  expect_snapshot(
    gb_get_world("Andorra", adm_lvl = "4", cache_dir = tmpd),
    error = TRUE
  )
})

test_that("world downloads reject non-scalar options", {
  expect_error(gb_get_world(overwrite = NA), class = "rlang_error")
  expect_error(
    gb_get_world(quiet = c(TRUE, FALSE)),
    class = "rlang_error"
  )
  expect_error(
    gb_get_world(cache_dir = character()),
    class = "rlang_error"
  )
})

test_that("world downloads reject a missing ADM selector", {
  expect_error(
    gb_get_world(adm_lvl = NULL),
    "Supply a single `adm_lvl` value.",
    fixed = TRUE,
    class = "rlang_error"
  )
})

test_that("world downloads return NULL after a failed request", {
  cache_dir <- local_test_cache()
  url <- "https://example.com/world.gpkg"
  local_mocked_bindings(gb_hlp_cgaz_url = function(...) url)
  withr::local_options(httr2_mock = function(req) {
    expect_identical(req$url, url)
    httr2::response(status_code = 404L, url = req$url)
  })

  expect_message(
    result <- gb_get_world("Andorra", cache_dir = cache_dir),
    "404"
  )
  expect_null(result)
  expect_length(list.files(cache_dir, recursive = TRUE), 0L)
})

test_that("world downloads report a manifest HTTP error", {
  cache_dir <- local_test_cache()
  withr::local_options(httr2_mock = function(req) {
    httr2::response(status_code = 404L, url = req$url)
  })

  expect_message(
    result <- gb_get_world(cache_dir = cache_dir),
    "404"
  )
  expect_null(result)
})

test_that("world downloads return NULL when the manifest connection fails", {
  cache_dir <- local_test_cache()
  local_failed_connection()

  expect_message(
    result <- gb_get_world(cache_dir = cache_dir),
    "Could not connect.*files.json"
  )
  expect_null(result)
})

test_that("world downloads select one exact GeoPackage from the manifest", {
  cache_dir <- local_test_cache()
  url <- "https://example.com/CGAZ/geoBoundariesCGAZ_ADM1.gpkg"
  records <- list(
    list(path = "CGAZ/geoBoundariesCGAZ_ADM1.gpkg", url = url),
    list(url = url),
    list(url = sub("ADM1", "ADM10", url, fixed = TRUE)),
    list(url = sub(".gpkg", ".zip", url, fixed = TRUE)),
    list(path = "missing-url")
  )
  withr::local_options(httr2_mock = function(req) {
    httr2::response(
      status_code = 200L,
      url = req$url,
      headers = list(`content-type` = "application/json"),
      body = charToRaw(jsonlite::toJSON(records, auto_unbox = TRUE))
    )
  })

  expect_identical(gb_hlp_cgaz_url("ADM1", TRUE), url)
  expect_message(
    result <- gb_get_world(adm_lvl = "ADM2", cache_dir = cache_dir),
    "found 0"
  )
  expect_null(result)

  records[[2]]$url <- sub("example.com", "example.org", url, fixed = TRUE)
  expect_message(
    result <- gb_get_world(adm_lvl = "ADM1", cache_dir = cache_dir),
    "found 2"
  )
  expect_null(result)
})

test_that("world boundaries filter a cached GeoPackage offline", {
  cache_dir <- local_test_cache("geobounds-test-world-gpkg-")
  dir.create(file.path(cache_dir, "CGAZ"))
  filename <- "geoBoundariesCGAZ_ADM0.gpkg"
  polygon <- sf::st_polygon(list(rbind(c(0, 0), c(1, 0), c(0, 1), c(0, 0))))
  world <- sf::st_sf(
    shapeGroup = c("AND", "ESP", "PRT"),
    geometry = sf::st_sfc(polygon, polygon, polygon, crs = 4326)
  )
  sf::st_write(world, file.path(cache_dir, "CGAZ", filename), quiet = TRUE)
  withr::local_options(httr2_mock = function(...) {
    stop(
      "Reading a cached GeoPackage must not contact the server.",
      call. = FALSE
    )
  })

  expect_identical(
    gb_get_world(cache_dir = cache_dir)$shapeGroup,
    world$shapeGroup
  )
  expect_identical(
    gb_get_world(c("Andorra", "Spain"), cache_dir = cache_dir)$shapeGroup,
    c("AND", "ESP")
  )
  expect_null(gb_get_world("France", cache_dir = cache_dir))
})

test_that("world boundaries remove an unreadable cached GeoPackage", {
  cache_dir <- local_test_cache()
  dir.create(file.path(cache_dir, "CGAZ"))
  filename <- "geoBoundariesCGAZ_ADM0.gpkg"
  path <- file.path(cache_dir, "CGAZ", filename)
  writeLines("not a GeoPackage", path)
  boundary <- sf::st_sf(
    shapeGroup = "AND",
    geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326)
  )
  fixture <- withr::local_tempfile(fileext = ".gpkg")
  sf::st_write(boundary, fixture, quiet = TRUE)
  local_mocked_bindings(
    gb_hlp_cgaz_url = function(...) paste0("https://example.com/", filename),
    gb_hlp_download_to_path = function(request, path) {
      file.copy(fixture, path)
      httr2::response(status_code = 200L, url = request$url)
    }
  )

  expect_error(
    gb_get_world("Andorra", cache_dir = cache_dir),
    "was removed",
    class = "rlang_error"
  )
  expect_false(file.exists(path))
  expect_identical(
    gb_get_world("Andorra", cache_dir = cache_dir)$shapeGroup,
    "AND"
  )
  expect_identical(list.files(dirname(path)), filename)
})

test_that("a failed country query preserves the cached GeoPackage", {
  cache_dir <- local_test_cache()
  cgaz_dir <- file.path(cache_dir, "CGAZ")
  dir.create(cgaz_dir)
  filename <- "geoBoundariesCGAZ_ADM0.gpkg"
  path <- file.path(cgaz_dir, filename)
  boundary <- sf::st_sf(
    other = "AND",
    geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326)
  )
  sf::st_write(boundary, path, quiet = TRUE)
  fixture <- withr::local_tempfile(fileext = ".gpkg")
  sf::st_write(boundary, fixture, quiet = TRUE)
  checksum <- tools::md5sum(path)
  local_mocked_bindings(
    gb_hlp_cgaz_url = function(...) paste0("https://example.com/", filename),
    gb_hlp_download_to_path = function(request, path) {
      file.copy(fixture, path)
      httr2::response(status_code = 200L, url = request$url)
    }
  )

  for (overwrite in c(FALSE, TRUE)) {
    # GDAL also reports the failed query as a warning.
    expect_error(
      suppressWarnings(
        gb_get_world("Andorra", overwrite = overwrite, cache_dir = cache_dir)
      ),
      "Any cached copy was kept",
      class = "rlang_error"
    )
    expect_identical(tools::md5sum(path), checksum)
  }
  expect_identical(gb_get_world(cache_dir = cache_dir)$other, "AND")
})

test_that("world refreshes replace the cache only with a readable GeoPackage", {
  cache_dir <- local_test_cache()
  cgaz_dir <- file.path(cache_dir, "CGAZ")
  dir.create(cgaz_dir)
  filename <- "geoBoundariesCGAZ_ADM0.gpkg"
  path <- file.path(cgaz_dir, filename)
  boundary <- sf::st_sf(
    shapeGroup = "AND",
    geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326)
  )
  sf::st_write(boundary, path, quiet = TRUE)
  checksum <- tools::md5sum(path)
  local_mocked_bindings(
    gb_hlp_cgaz_url = function(...) paste0("https://example.com/", filename),
    gb_hlp_download_to_path = function(request, path) {
      writeLines("not a GeoPackage", path)
      httr2::response(status_code = 200L, url = request$url)
    }
  )

  expect_error(
    gb_get_world(overwrite = TRUE, cache_dir = cache_dir),
    "was removed",
    class = "rlang_error"
  )
  expect_identical(tools::md5sum(path), checksum)

  local_mocked_bindings(
    gb_hlp_download_to_path = function(request, path) {
      boundary$shapeGroup <- "ESP"
      sf::st_write(boundary, path, quiet = TRUE)
      httr2::response(status_code = 200L, url = request$url)
    }
  )
  refreshed <- gb_get_world(overwrite = TRUE, cache_dir = cache_dir)
  expect_identical(refreshed$shapeGroup, "ESP")
  expect_identical(sf::read_sf(path)$shapeGroup, "ESP")
  expect_identical(
    list.files(cgaz_dir, all.files = TRUE, no.. = TRUE),
    filename
  )
})

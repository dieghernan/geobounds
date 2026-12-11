test_that("world downloads return valid sf objects and filter countries", {
  skip_on_cran()
  skip_if_offline()
  tmpd <- local_test_cache("geobounds-test-world-")

  expect_silent(wrld <- gb_get_world(cache_dir = tmpd))

  # Check .gpkg
  expect_identical(
    list.files(tmpd, recursive = TRUE),
    "CGAZ/geoBoundariesCGAZ_ADM0.gpkg"
  )

  expect_identical(
    unique(as.character(sf::st_geometry_type(wrld))),
    "MULTIPOLYGON"
  )
  expect_true(sf::st_is_longlat(wrld))
  expect_s3_class(wrld, "sf")
  expect_gt(nrow(wrld), 150)

  and <- gb_get_world("Andorra", cache_dir = tmpd)

  expect_s3_class(and, "sf")
  expect_equal(nrow(and), 1)
  expect_identical(and$shapeName, "Andorra")

  # What about level 2?
  lvl2 <- gb_get_world("Andorra", adm_lvl = "adm1", cache_dir = tmpd)
  expect_true(sf::st_is_longlat(lvl2))
  expect_s3_class(lvl2, "sf")
  expect_gt(nrow(lvl2), 1)
  expect_identical(unique(lvl2$shapeGroup), "AND")
  expect_identical(unique(lvl2$shapeType), "ADM1")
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

test_that("world downloads return NULL after a failed request", {
  local_mocked_bindings(
    gb_hlp_cgaz_url = function(...) "https://example.com/world.gpkg",
    gbnds_dev_gpkg_query = function(...) NULL
  )

  expect_null(gb_get_world("Andorra"))
})

test_that("world downloads return NULL when no country matches", {
  empty_world <- sf::st_sf(
    shapeGroup = character(),
    geometry = sf::st_sfc(crs = 4326)
  )
  local_mocked_bindings(
    gb_hlp_cgaz_url = function(...) "https://example.com/world.gpkg",
    gbnds_dev_gpkg_query = function(...) empty_world
  )

  expect_null(gb_get_world("Andorra"))
})

test_that("world downloads report a manifest HTTP error", {
  withr::local_options(httr2_mock = function(req) {
    httr2::response(status_code = 404L, url = req$url)
  })

  expect_message(
    result <- gb_get_world(),
    "404"
  )
  expect_null(result)
})

test_that("world downloads select one exact GeoPackage from the manifest", {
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
  expect_message(result <- gb_get_world(adm_lvl = "ADM2"), "found 0")
  expect_null(result)

  records[[2]]$url <- sub("example.com", "example.org", url, fixed = TRUE)
  expect_message(result <- gb_get_world(adm_lvl = "ADM1"), "found 2")
  expect_null(result)
})

test_that("world downloads filter a cached GeoPackage by country", {
  cache_dir <- local_test_cache("geobounds-test-world-gpkg-")
  dir.create(file.path(cache_dir, "CGAZ"))
  filename <- "geoBoundariesCGAZ_ADM0.gpkg"
  polygon <- sf::st_polygon(list(rbind(c(0, 0), c(1, 0), c(0, 1), c(0, 0))))
  world <- sf::st_sf(
    shapeGroup = c("AND", "ESP", "PRT"),
    geometry = sf::st_sfc(polygon, polygon, polygon, crs = 4326)
  )
  sf::st_write(world, file.path(cache_dir, "CGAZ", filename), quiet = TRUE)
  local_mocked_bindings(
    gb_hlp_cgaz_url = function(...) paste0("https://example.com/", filename)
  )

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

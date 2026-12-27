test_that("metadata converts a single response without losing text fields", {
  local_metadata_responses(list(`gbOpen/PRT/ADM0` = metadata_record()))

  result <- gb_get_metadata("Portugal", "adm0")

  expect_s3_class(result, "tbl_df")
  expect_identical(result$boundaryISO, "PRT")
  expect_identical(result$boundaryType, "ADM0")
  expect_identical(result$boundaryLicense, "CC BY 4.0")
  expect_identical(result$admUnitCount, 2)
  expect_identical(result$meanAreaSqKM, NA_real_)
  expect_identical(result$buildDate, as.Date("2023-01-03"))
  expect_identical(
    format(result$sourceDataUpdateDate, "%Y-%m-%d %H:%M:%S", tz = "GMT"),
    "2023-01-02 03:04:05"
  )
})

test_that("metadata combines multiple countries and administrative levels", {
  local_metadata_responses(list(
    `gbOpen/PRT/ALL` = list(metadata_record(), metadata_record("PRT", "ADM1")),
    `gbOpen/ITA/ALL` = list(metadata_record("ITA", "ADM0"))
  ))

  result <- gb_get_metadata(c("Portugal", "Italy"))

  expect_identical(result$boundaryISO, c("PRT", "PRT", "ITA"))
  expect_identical(result$boundaryType, c("ADM0", "ADM1", "ADM0"))
})

test_that("metadata selects the release and level for all countries", {
  local_metadata_responses(list(
    `gbOCHA/ALL/ADM1` = list(metadata_record("PRT", "ADM1"))
  ))

  result <- gb_get_metadata(c("all", "Spain"), "adm1", "gbOCHA")

  expect_identical(result$boundaryISO, "PRT")
  expect_identical(result$boundaryType, "ADM1")
})

test_that("metadata returns an empty table when a boundary is unavailable", {
  local_metadata_responses(list(`gbOpen/ESP/ADM5` = NULL))

  expect_message(result <- gb_get_metadata("ESP", "ADM5"), "404")

  expect_s3_class(result, "tbl_df")
  expect_identical(nrow(result), 0L)
})

test_that("metadata keeps successes alongside missing boundaries", {
  local_metadata_responses(list(
    `gbOpen/ESP/ADM2` = NULL,
    `gbOpen/AND/ADM2` = metadata_record("AND", "ADM2"),
    `gbOpen/ATA/ADM2` = NULL
  ))

  expect_message(
    result <- gb_get_metadata(c("ESP", "AND", "ATA"), "ADM2"),
    "404"
  )

  expect_identical(result$boundaryISO, "AND")
  expect_identical(result$boundaryType, "ADM2")
})

test_that("metadata returns an empty table when the connection fails", {
  local_test_cache()
  local_failed_connection()

  expect_message(
    result <- gb_get_metadata("ESP", "ADM0"),
    "Could not connect"
  )

  expect_identical(result, dplyr::tibble())
})

test_that("metadata keeps successes alongside failed connections", {
  local_metadata_responses(list(
    `gbOpen/ESP/ADM2` = fail_connection,
    `gbOpen/AND/ADM2` = metadata_record("AND", "ADM2")
  ))

  expect_message(
    result <- gb_get_metadata(c("ESP", "AND"), "ADM2"),
    "Could not connect"
  )

  expect_identical(result$boundaryISO, "AND")
})

test_that("saved metadata are used only when the connection fails", {
  record <- metadata_record("ESP", "ADM0")
  local_metadata_responses(list(`gbOpen/ESP/ADM0` = record))
  online <- gb_get_metadata("ESP", "adm0")

  status <- 404L
  withr::local_options(httr2_mock = function(req) {
    httr2::response(status_code = status, url = req$url)
  })
  expect_message(result <- gb_get_metadata("ESP", "adm0"), "404")
  expect_identical(nrow(result), 0L)
  status <- 502L
  expect_message(result <- gb_get_metadata("ESP", "adm0"), "502")
  expect_identical(nrow(result), 0L)

  local_failed_connection()
  expect_message(
    offline <- gb_get_metadata("ESP", "adm0"),
    "Using metadata saved on"
  )
  expect_identical(offline, online)

  # A corrupt copy or a cleared cache gives the usual empty result.
  path <- gb_hlp_metadata_path("gbOpen/ESP/ADM0")
  writeLines("{", path)
  expect_message(result <- gb_get_metadata("ESP", "adm0"), "Could not connect")
  expect_identical(nrow(result), 0L)
  gb_clear_cache(quiet = TRUE)
  expect_false(file.exists(path))
})

test_that("metadata queries continue when the response cannot be saved", {
  record <- metadata_record("ESP", "ADM0")
  local_metadata_responses(list(`gbOpen/ESP/ADM0` = record))
  blocked <- dirname(gb_hlp_metadata_path("gbOpen/ESP/ADM0"))
  writeLines("not a directory", blocked)

  expect_identical(gb_get_metadata("ESP", "adm0")$boundaryISO, "ESP")
  expect_identical(readLines(blocked), "not a directory")
})

test_that("live metadata is available for each remaining product", {
  skip_on_cran()
  skip_if_offline("www.geoboundaries.org")

  ocha <- gb_get_metadata("AND", "ADM0", "gbOCHA")
  expect_identical(ocha$boundaryISO, "AND")
  expect_match(ocha$gpkgDownloadURL, "[.]gpkg$")

  osm <- gb_get_metadata("USA", "OSM8", "gbOSM")
  expect_identical(osm$boundaryType, "OSM8")
  expect_match(osm$gpkgDownloadURL, "[.]gpkg$")

  natural_earth <- gb_get_metadata("USA", "ADM0", "gbNaturalEarth")
  expect_identical(natural_earth$boundaryISO, "USA")
  expect_match(natural_earth$gpkgDownloadURL, "[.]gpkg$")
})

test_that("standardized metadata preserves nested fields across requests", {
  record <- metadata_record("USA", "OSM8")
  record["boundaryCanonical"] <- list(NULL)
  record$displayFields <- list(name = "displayName")
  record$artifacts <- list(
    list(role = "geopackage", url = "https://example.com/usa.gpkg"),
    list(role = "geojson", url = "https://example.com/usa.geojson")
  )
  record$buildDate <- "2026-12-09T11:00:03Z"
  record$sourceDataUpdateDate <- "2022-04-15T09:13:30Z"
  local_metadata_responses(list(
    `gbOSM/USA/OSM8` = record,
    `gbOSM/ESP/OSM8` = list(metadata_record("ESP", "OSM8"))
  ))

  result <- gb_get_metadata(c("USA", "ESP"), "osm8", "gbOSM")
  expect_identical(result$boundaryISO, c("USA", "ESP"))
  expect_identical(result$artifacts, list(record$artifacts, NULL))
  expect_identical(result$displayFields, list(record$displayFields, NULL))
  expect_identical(result$boundaryCanonical, c(NA, NA))
  expect_identical(result$buildDate, as.Date(c("2026-12-09", "2023-01-03")))
  expect_identical(
    format(result$sourceDataUpdateDate, "%Y-%m-%d %H:%M:%S"),
    c("2022-04-15 09:13:30", "2023-01-02 03:04:05")
  )
})

test_that("retired product names offer migration guidance before requesting", {
  expect_error(
    gb_get_metadata(release_type = "gbHumanitarian"),
    "gbOCHA",
    class = "rlang_error"
  )
  expect_error(
    gb_get_metadata(release_type = "gbAuthoritative"),
    "gbSALB",
    class = "rlang_error"
  )
})

test_that("metadata rejects empty level and product selectors", {
  expect_error(
    gb_get_metadata(adm_lvl = character(), release_type = "gbOSM"),
    "Supply a single `adm_lvl` value.",
    fixed = TRUE,
    class = "rlang_error"
  )
  expect_error(
    gb_get_metadata(release_type = character()),
    "Supply a single `release_type` value.",
    fixed = TRUE,
    class = "rlang_error"
  )
})

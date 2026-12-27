test_that("ADM wrappers forward levels zero through five", {
  testthat::local_mocked_bindings(gb_get = function(
    country,
    release_type,
    adm_lvl = "ADM0",
    simplified = FALSE,
    quiet = TRUE,
    overwrite = FALSE,
    cache_dir = NULL
  ) {
    list(
      country = country,
      release_type = release_type,
      adm_lvl = adm_lvl,
      simplified = simplified,
      quiet = quiet,
      overwrite = overwrite,
      cache_dir = cache_dir
    )
  })

  forwarded <- gb_get_adm0(
    country = "ESP",
    simplified = TRUE,
    release_type = "gbOCHA",
    quiet = FALSE,
    overwrite = TRUE,
    cache_dir = "cache"
  )
  expect_identical(
    forwarded,
    list(
      country = "ESP",
      release_type = "gbOCHA",
      adm_lvl = "ADM0",
      simplified = TRUE,
      quiet = FALSE,
      overwrite = TRUE,
      cache_dir = "cache"
    )
  )

  levels <- c(
    gb_get_adm0("ESP")$adm_lvl,
    gb_get_adm1("ESP")$adm_lvl,
    gb_get_adm2("ESP")$adm_lvl,
    gb_get_adm3("ESP")$adm_lvl,
    gb_get_adm4("ESP")$adm_lvl,
    gb_get_adm5("ESP")$adm_lvl
  )
  expect_identical(levels, paste0("ADM", 0:5))
})

test_that("live gbSALB downloads read the published GeoPackage", {
  skip_on_cran()
  skip_if_offline("www.geoboundaries.org")
  cache_dir <- local_test_cache()

  result <- gb_get_adm2("BDI", release_type = "gbSALB", cache_dir = cache_dir)
  expect_s3_class(result, "sf")
  expect_identical(unique(result$shapeType), "ADM2")
  expect_match(list.files(file.path(cache_dir, "gbSALB")), "[.]gpkg$")
})

test_that("ADM wrappers resolve country names and codes for one request", {
  ata <- metadata_record("ATA")
  ata$staticDownloadLink <- "https://example.com/ATA"
  xkx <- metadata_record("XKX")
  xkx$staticDownloadLink <- "https://example.com/XKX"
  local_metadata_responses(list(
    `gbOpen/ATA/ADM0` = ata,
    `gbOpen/XKX/ADM0` = xkx
  ))
  local_mocked_bindings(gbnds_dev_shp_query = function(url, ...) {
    sf::st_sf(
      shapeGroup = basename(url),
      geometry = sf::st_sfc(sf::st_point(c(0, 0)), crs = 4326)
    )
  })

  result <- gb_get_adm0(c("Antartica", "XKX"))
  expect_identical(result$shapeGroup, c("ATA", "XKX"))
})

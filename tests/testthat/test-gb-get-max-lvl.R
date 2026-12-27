test_that("maximum ADM levels are returned by country and release type", {
  local_metadata_responses(list(
    `gbOpen/ALL/ALL` = list(
      metadata_record("FRA", "ADM1"),
      metadata_record("ITA", "ADM5"),
      metadata_record("ESP", "ADM0")
    ),
    `gbOpen/ESP/ALL` = list(metadata_record("ESP", "ADM0")),
    `gbOpen/ITA/ALL` = list(metadata_record("ITA", "ADM5")),
    `gbOpen/FRA/ALL` = list(metadata_record("FRA", "ADM1")),
    `gbSALB/ALL/ALL` = list(metadata_record("BDI", "ADM2"))
  ))

  all <- gb_get_max_adm_lvl()
  expect_identical(all$boundaryISO, c("ESP", "FRA", "ITA"))
  expect_identical(all$maxBoundaryType, c(0L, 1L, 5L))
  expect_identical(gb_get_max_adm_lvl("Spain")$maxBoundaryType, 0L)
  expect_identical(
    gb_get_max_adm_lvl(c("ITA", "FRA"))$boundaryISO,
    c("FRA", "ITA")
  )
  expect_identical(
    gb_get_max_adm_lvl(release_type = "gbSALB")$maxBoundaryType,
    2L
  )
})

test_that("maximum ADM levels do not assume consecutive metadata", {
  local_mocked_bindings(
    gb_get_metadata = function(...) {
      dplyr::tibble(
        boundaryISO = c("ESP", "ESP"),
        boundaryType = c("ADM0", "ADM2")
      )
    }
  )

  result <- gb_get_max_adm_lvl("ESP")

  expect_identical(result$boundaryISO, "ESP")
  expect_identical(result$maxBoundaryType, 2L)
})

test_that("maximum ADM levels return stable empty results", {
  local_mocked_bindings(
    gb_get_metadata = function(...) dplyr::tibble()
  )

  result <- gb_get_max_adm_lvl("ESP")

  expect_named(result, c("boundaryISO", "maxBoundaryType"))
  expect_identical(nrow(result), 0L)
  expect_type(result$boundaryISO, "character")
  expect_type(result$maxBoundaryType, "integer")
})

test_that("maximum ADM levels are empty without a connection", {
  local_failed_connection()

  expect_no_warning(
    expect_message(
      result <- gb_get_max_adm_lvl("ESP", release_type = "gbOSM"),
      "Could not connect"
    )
  )
  expect_identical(
    result,
    dplyr::tibble(boundaryISO = character(), maxBoundaryType = integer())
  )
})

test_that("maximum ADM levels reject malformed metadata", {
  local_mocked_bindings(
    gb_get_metadata = function(...) {
      dplyr::tibble(boundaryISO = "ESP", boundaryType = "LEVEL2")
    }
  )

  expect_error(gb_get_max_adm_lvl("ESP"), class = "rlang_error")
})

test_that("maximum ADM levels exclude native OSM levels", {
  local_metadata_responses(list(
    `gbOSM/ALL/ALL` = list(
      metadata_record("USA", "ADM2"),
      metadata_record("USA", "OSM8"),
      metadata_record("ESP", "OSMUNK")
    )
  ))

  result <- gb_get_max_adm_lvl(release_type = "gbOSM")
  expect_identical(result$boundaryISO, "USA")
  expect_identical(result$maxBoundaryType, 2L)
})

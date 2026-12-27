test_that("maximum OSM levels use native metadata across selectors", {
  record <- function(country, selector, level) {
    c(metadata_record(country, selector), list(osmAdminLevel = level))
  }
  local_metadata_responses(list(
    `gbOSM/AND/ALL` = list(
      record("AND", "OSM7", "7"),
      record("AND", "OSM10", "10"),
      record("AND", "OSMUNK", "unrecorded")
    ),
    `gbOSM/ESP/ALL` = list(
      record("ESP", "ADM2", "6"),
      record("ESP", "OSM5", "5")
    ),
    `gbOSM/SMR/ALL` = record("SMR", "OSMUNK", "unrecorded")
  ))

  expect_identical(
    gb_get_max_osm_lvl(c("Spain", "Andorra", "SMR")),
    dplyr::tibble(
      boundaryISO = c("AND", "ESP", "SMR"),
      maxOsmAdminLevel = c(10L, 6L, NA_integer_)
    )
  )
})

test_that("countries without a native level retain an unknown maximum", {
  local_metadata_responses(list(
    `gbOSM/ALL/ALL` = list(metadata_record("AND", "ADM0"))
  ))

  expect_identical(
    gb_get_max_osm_lvl(),
    dplyr::tibble(boundaryISO = "AND", maxOsmAdminLevel = NA_integer_)
  )
})

test_that("an empty OSM catalog returns a typed table", {
  local_metadata_responses(list(`gbOSM/ALL/ALL` = list()))

  expect_identical(
    gb_get_max_osm_lvl(),
    dplyr::tibble(boundaryISO = character(), maxOsmAdminLevel = integer())
  )
})

test_that("maximum OSM levels are empty without a connection", {
  local_failed_connection()

  expect_message(
    result <- gb_get_max_osm_lvl("AND"),
    "Could not connect"
  )
  expect_identical(
    result,
    dplyr::tibble(boundaryISO = character(), maxOsmAdminLevel = integer())
  )
})

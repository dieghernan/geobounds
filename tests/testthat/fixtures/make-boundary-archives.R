# Create the boundary archives used in `test-gb-get.R`. Run from the package
# root with `source("tests/testthat/fixtures/make-boundary-archives.R")`.
#
# `boundary-flat.zip` holds the shapefiles at the top level, as in archives
# built before November 2026. `boundary-nested.zip` holds each shapefile in
# its own ZIP archive, as in archives built since November 2026.

boundary <- function(coords) {
  sf::st_sf(
    shapeName = "Test",
    shapeISO = "TST",
    shapeID = "TST-ADM0-1",
    shapeGroup = "TST",
    shapeType = "ADM0",
    geometry = sf::st_sfc(sf::st_polygon(list(coords)), crs = 4326)
  )
}

write_shapefile <- function(x, name) {
  dir <- tempfile("geobounds-fixture-")
  dir.create(dir)
  sf::st_write(x, file.path(dir, paste0(name, ".shp")), quiet = TRUE)
  list.files(dir, full.names = TRUE)
}

zip_files <- function(zipfile, files) {
  unlink(zipfile)
  utils::zip(zipfile, files, flags = "-jqX")
}

full <- boundary(rbind(c(0, 0), c(0, 0.5), c(0, 1), c(1, 1), c(1, 0), c(0, 0)))
simplified <- boundary(rbind(c(0, 0), c(0, 1), c(1, 1), c(1, 0), c(0, 0)))
fixtures <- file.path("tests", "testthat", "fixtures")

# Shapefiles at the top level.
zip_files(
  file.path(fixtures, "boundary-flat.zip"),
  c(
    write_shapefile(full, "geoBoundaries-TST-ADM0"),
    write_shapefile(simplified, "geoBoundaries-TST-ADM0_simplified")
  )
)

# Shapefiles in nested ZIP archives, next to a GeoJSON file.
nested <- tempfile("geobounds-fixture-")
dir.create(nested)
nested_files <- file.path(
  nested,
  c(
    "geoBoundaries-TST-ADM0.zip",
    "geoBoundaries-TST-ADM0_simplified.zip",
    "geoBoundaries-TST-ADM0.geojson"
  )
)
zip_files(nested_files[[1]], write_shapefile(full, "TSTADM0gbOpen"))
zip_files(nested_files[[2]], write_shapefile(simplified, "TSTADM0gbOpen"))
sf::st_write(full, nested_files[[3]], quiet = TRUE)
zip_files(file.path(fixtures, "boundary-nested.zip"), nested_files)

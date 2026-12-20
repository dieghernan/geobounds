coverage_map <- function(src) {
  world <- geobounds::gb_get_world()
  if (src == "gbOSM") {
    coverage <- geobounds::gb_get_max_osm_lvl() |>
      dplyr::rename(level = maxOsmAdminLevel) # nolint
    levels <- sort(unique(coverage$level))
    legend <- "Highest recorded OpenStreetMap admin_level"
  } else {
    coverage <- geobounds::gb_get_max_adm_lvl(release_type = src) |>
      dplyr::rename(level = maxBoundaryType) # nolint
    levels <- 0:5
    legend <- "Highest available ADM level"
  }

  map <- world |>
    dplyr::left_join(coverage, by = c("shapeGroup" = "boundaryISO")) |>
    dplyr::mutate(level = factor(level, levels = levels)) # nolint

  palette <- c("#0e221b", "#0f4a38", "#0b6e4f", "#719384", "#b9975a", "#936e28")
  colors <- if (src == "gbOSM") {
    grDevices::colorRampPalette(palette)(length(levels))
  } else {
    palette
  }
  names(colors) <- levels

  ggplot2::ggplot(map) +
    ggplot2::geom_sf(
      ggplot2::aes(fill = level), # nolint
      color = NA,
      show.legend = TRUE
    ) +
    ggplot2::scale_fill_manual(
      values = colors,
      limits = as.character(levels),
      na.value = "#e5e5e5"
    ) +
    ggplot2::guides(
      fill = ggplot2::guide_legend(
        direction = "horizontal",
        nrow = max(1, ceiling(length(levels) / 7))
      )
    ) +
    ggplot2::coord_sf(expand = TRUE, crs = "+proj=robin") +
    ggplot2::theme_void() +
    ggplot2::theme(
      plot.background = ggplot2::element_rect(fill = "white", color = NA),
      plot.margin = ggplot2::margin(0, 8, 0, 8),
      text = ggplot2::element_text(family = "sans", face = "bold"),
      legend.position = "bottom",
      legend.byrow = TRUE,
      legend.title.position = "top",
      legend.title = ggplot2::element_text(
        size = ggplot2::rel(0.75),
        face = "plain"
      ),
      legend.text = ggplot2::element_text(size = ggplot2::rel(1)),
      legend.text.position = "right",
      legend.key.height = grid::unit(1, "line"),
      legend.key.width = grid::unit(1, "line")
    ) +
    ggplot2::labs(
      fill = legend,
      caption = paste0("Source: geoBoundaries (CGAZ and ", src, " metadata)")
    )
}

metadata_table <- function(src) {
  meta <- geobounds::gb_get_metadata(release_type = src)
  if (nrow(meta) == 0L) {
    return(htmltools::tags$p("No boundary metadata available."))
  }

  downloads <- c(
    staticDownloadLink = "ZIP bundle",
    gpkgDownloadURL = "GeoPackage",
    gjDownloadURL = "GeoJSON",
    tjDownloadURL = "TopoJSON",
    simplifiedGeometryGeoJSON = "Simplified GeoJSON",
    mapPreviewGeoJSON = "Map preview GeoJSON",
    sourceDownloadURL = "Source file"
  )
  resources <- c(
    boundarySourceURL = "Boundary source",
    sourceURL = "Source website",
    licenseSource = "License source",
    metadataURL = "Metadata file",
    schemaURL = "Schema",
    manifestURL = "Manifest",
    fieldDictionaryURL = "Field dictionary"
  )
  meta <- meta |>
    dplyr::mutate(dplyr::across(
      dplyr::where(\(x) inherits(x, "POSIXlt")),
      as.POSIXct
    )) |>
    dplyr::select(!dplyr::where(is.list)) |>
    dplyr::select(
      dplyr::any_of(c(
        "boundaryISO",
        "boundaryName",
        "boundaryType",
        "osmAdminLevel",
        "admUnitCount",
        "boundarySource",
        "boundaryLicense",
        "mapScale",
        "naturalEarthVersion",
        names(downloads),
        "imagePreview"
      )),
      dplyr::everything()
    )

  link_column <- function(label, action) {
    reactable::colDef(
      name = label,
      align = "center",
      minWidth = 120,
      cell = function(value, index) {
        if (is.na(value) || !nzchar(value)) {
          return(NULL)
        }
        if (!grepl("^(https?:)?//[^[:space:]]+$", value)) {
          return(value)
        }
        htmltools::tags$a(
          href = value,
          class = "external-link",
          "aria-label" = paste(
            action,
            label,
            "for",
            meta$boundaryName[index],
            meta$boundaryType[index]
          ),
          action
        )
      }
    )
  }
  columns <- c(
    list(
      boundaryISO = reactable::colDef(name = "Country code"),
      boundaryName = reactable::colDef(name = "Country", minWidth = 140),
      boundaryType = reactable::colDef(
        name = if (src == "gbOSM") "Selector" else "ADM level"
      ),
      osmAdminLevel = reactable::colDef(name = "Native level"),
      admUnitCount = reactable::colDef(name = "Units", minWidth = 80),
      boundarySource = reactable::colDef(name = "Source", minWidth = 150),
      boundaryLicense = reactable::colDef(name = "License", minWidth = 125),
      mapScale = reactable::colDef(name = "Source scale"),
      naturalEarthVersion = reactable::colDef(name = "Source version"),
      imagePreview = reactable::colDef(
        name = "Preview",
        align = "center",
        cell = function(value, index) {
          if (is.na(value) || !nzchar(value)) {
            return(NULL)
          }
          htmltools::tags$a(
            href = value,
            htmltools::tags$img(
              src = value,
              alt = paste(
                "Open boundary map preview for",
                meta$boundaryName[index],
                meta$boundaryType[index]
              ),
              class = "img-thumbnail",
              style = "max-height: 3rem; width: auto;",
              loading = "lazy"
            )
          )
        }
      )
    ),
    lapply(downloads, \(label) link_column(label, "Download")),
    lapply(resources, \(label) link_column(label, "View"))
  )
  table <- reactable::reactable(
    meta,
    compact = TRUE,
    wrap = FALSE,
    filterable = TRUE,
    resizable = TRUE,
    defaultColDef = reactable::colDef(minWidth = 105, vAlign = "center"),
    columns = columns[intersect(names(columns), names(meta))],
    searchable = TRUE,
    showPageSizeOptions = TRUE,
    paginationType = "jump",
    defaultPageSize = 5,
    pageSizeOptions = c(5, 10, 25, 50, 100),
    elementId = src
  )
  htmltools::div(class = "geobounds-metadata", table)
}

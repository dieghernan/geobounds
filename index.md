

<!-- index.md is generated from index.qmd. Please edit that file -->

# geobounds <a href="https://dieghernan.github.io/geobounds/"><img src="man/figures/logo.png" alt="geobounds package website" align="right" height="139"/></a>

<!-- badges: start -->

[![CRAN-status](https://www.r-pkg.org/badges/version/geobounds)](https://CRAN.R-project.org/package=geobounds)
[![CRAN-results](https://badges.cranchecks.info/worst/geobounds.svg)](https://cran.r-project.org/web/checks/check_results_geobounds.html)
[![Downloads](https://cranlogs.r-pkg.org/badges/geobounds)](https://CRAN.R-project.org/package=geobounds)
[![r-universe](https://dieghernan.r-universe.dev/badges/geobounds)](https://dieghernan.r-universe.dev/geobounds)
[![R-CMD-check](https://github.com/dieghernan/geobounds/actions/workflows/check-full.yaml/badge.svg)](https://github.com/dieghernan/geobounds/actions/workflows/check-full.yaml)
[![codecov](https://codecov.io/gh/dieghernan/geobounds/graph/badge.svg)](https://app.codecov.io/gh/dieghernan/geobounds)
[![DOI](https://img.shields.io/badge/DOI-%2010.32614/CRAN.package.geobounds%20-blue)](https://doi.org/10.32614/CRAN.package.geobounds)
[![Project Status: Active - The project has reached a stable, usable
state and is being actively
developed.](https://www.repostatus.org/badges/latest/active.svg)](https://www.repostatus.org/#active)
[![CodeFactor](https://www.codefactor.io/repository/github/dieghernan/geobounds/badge)](https://www.codefactor.io/repository/github/dieghernan/geobounds)

<!-- badges: end -->

## Why this package?

The **geobounds** package provides an **R**-friendly interface for
downloading administrative boundaries from
[**geoBoundaries**](https://www.geoboundaries.org/), the Global Database
of Political Administrative Boundaries. With **geobounds**, you can:

- Download individual country boundaries and global composite boundaries
  from **geoBoundaries**.
- Use **tidyverse** and **sf** workflows in **R** to map, analyze and
  join administrative boundaries with your own data.
- Check data sources and license terms with `gb_get_metadata()`.

<div class="callout callout-style-default callout-important callout-titled">
<div class="callout-header d-flex align-content-center">
<div class="callout-icon-container"><i class="callout-icon"></i></div>
<div class="callout-title-container flex-fill">Important</div>
</div>
<div class="callout-body-container callout-body">
<p><a href="https://www.geoboundaries.org/#usage" class="external-link">Attribution</a> is required when sharing
<strong>geoBoundaries</strong> boundaries or derived products.</p>
</div>
</div>

The download functions return **sf** objects. The default `gbOpen`
product uses ZIP shapefile bundles. The `gbOCHA`, `gbSALB`, `gbOSM` and
`gbNaturalEarth` products and the CGAZ global composites are downloaded
as GeoPackages. Check the [product
guidance](https://www.geoboundaries.org/api) for attribution and use
conditions.

## Installation

Install the published version of **geobounds** from
[**CRAN**](https://CRAN.R-project.org/package=geobounds):

``` r
install.packages("geobounds")
```

<div class="pkgdown-devel">

Check the documentation for the development version at
<https://dieghernan.github.io/geobounds/dev/>

To use features that are not yet on **CRAN**, install the development
version of **geobounds** from GitHub or **r-universe**:

``` r
# install.packages("pak")
pak::pak("dieghernan/geobounds")
```

Alternatively, you can install **geobounds** from
[**r-universe**](https://dieghernan.r-universe.dev/geobounds):

``` r
# Install geobounds.
install.packages(
  "geobounds",
  repos = c(
    "https://dieghernan.r-universe.dev",
    "https://cloud.r-project.org"
  )
)
```

</div>

## Usage

``` r
library(geobounds)

sri_lanka_adm1 <- gb_get_adm1("Sri Lanka")
sri_lanka_adm2 <- gb_get_adm2("Sri Lanka")
sri_lanka_adm3 <- gb_get_adm3("Sri Lanka")

library(ggplot2)

ggplot(sri_lanka_adm3) +
  geom_sf(fill = "#DFDFDF", color = "white") +
  geom_sf(data = sri_lanka_adm2, fill = NA, color = "#F0B323") +
  geom_sf(data = sri_lanka_adm1, fill = NA, color = "black") +
  labs(
    caption = paste(
      "geoBoundaries ADM1–2: OpenStreetMap contributors and Wambacher (ODbL 1.0)",
      "geoBoundaries ADM3: OCHA ROAP and Survey Department of Sri Lanka",
      "ADM3 license: CC BY 3.0 IGO",
      sep = "\n"
    )
  ) +
  theme_void() +
  theme(
    plot.caption.position = "plot",
    plot.caption = element_text(hjust = 0),
    plot.margin = margin(6, 6, 6, 6)
  )
```

<img src="man/figures/README-simple_plot-1.png" style="width:100.0%"
data-fig-alt="Map of Sri Lanka with three nested administrative levels. Black outlines mark ADM1 boundaries, gold outlines mark ADM2 boundaries and white outlines divide the gray ADM3 areas."
alt="ADM1, ADM2 and ADM3 boundaries for Sri Lanka." />

## Documentation and resources

- [Get
  started](https://dieghernan.github.io/geobounds/articles/geobounds.html):
  choose, download and map boundaries.
- [Explore
  metadata](https://dieghernan.github.io/geobounds/articles/metadata.html):
  availability, dates, sources, licensing and reproducibility.
- Visit the **pkgdown** site for full documentation:
  <https://dieghernan.github.io/geobounds/>
- Articles on **geoBoundaries** release types:
  - [gbOpen](https://dieghernan.github.io/geobounds/articles/gbopen.html)
  - [gbOCHA](https://dieghernan.github.io/geobounds/articles/gbocha.html)
  - [gbSALB](https://dieghernan.github.io/geobounds/articles/gbsalb.html)
  - [gbOSM](https://dieghernan.github.io/geobounds/articles/gbosm.html)
  - [gbNaturalEarth](https://dieghernan.github.io/geobounds/articles/gbnaturalearth.html)
- Explore the **geoBoundaries** homepage:
  <https://www.geoboundaries.org/>
- Read the original paper describing the **geoBoundaries** dataset
  ([Runfola et al. 2020](#ref-10.1371/journal.pone.0231866)).
- Report [boundary data
  problems](https://github.com/wmgeolab/geoBoundaries/issues) to
  **geoBoundaries** and [package
  problems](https://github.com/dieghernan/geobounds/issues) to
  **geobounds**. See [reporting
  guidance](https://dieghernan.github.io/geobounds/articles/metadata.html#report-a-problem).

## License

The package code is [MIT licensed](https://opensource.org/license/mit).
Downloaded data retain their own licensing terms. Always acknowledge
**geoBoundaries** and check the boundary metadata before sharing data or
figures. See [sources and
licenses](https://dieghernan.github.io/geobounds/articles/metadata.html#inspect-sources-and-licenses)
and the package’s `COPYRIGHTS` file for details.

## Acknowledgments

- Thanks to the **geoBoundaries** team and the [William & Mary
  geoLab](https://sites.google.com/view/wmgeolab/) for creating and
  maintaining the dataset.
- Thanks to the **R** package community and all **geobounds**
  contributors.
- If you use **geobounds** with **geoBoundaries** boundaries, please
  cite both.

## Contributing

Report bugs in the [issue
tracker](https://github.com/dieghernan/geobounds/issues) and see the
[contributing
guide](https://dieghernan.github.io/geobounds/CONTRIBUTING.html) before
proposing changes.

## Citation

<p>

Hernangómez D (2026). <em>geobounds: Download Administrative Boundary
Data from geoBoundaries</em>.
<a href="https://doi.org/10.32614/CRAN.package.geobounds">doi:10.32614/CRAN.package.geobounds</a>.
<a href="https://dieghernan.github.io/geobounds/">https://dieghernan.github.io/geobounds/</a>.
</p>

A **BibTeX** entry for **LaTeX** users:

    @Manual{R-geobounds,
      title = {{geobounds}: Download Administrative Boundary Data from geoBoundaries},
      author = {Diego Hernangómez},
      year = {2026},
      version = {1.1.0},
      url = {https://dieghernan.github.io/geobounds/},
      abstract = {Provides tools to download individual country boundaries and global composite boundaries from geoBoundaries <https://www.geoboundaries.org/> across multiple administrative (ADM) levels. Returns boundaries as sf objects for mapping and spatial analysis. Runfola et al. (2020) <doi:10.1371/journal.pone.0231866> describe the underlying database.},
      doi = {10.32614/CRAN.package.geobounds},
    }

## References

<div id="refs" class="references csl-bib-body hanging-indent">

<div id="ref-10.1371/journal.pone.0231866" class="csl-entry">

Runfola, Daniel, Austin Anderson, Heather Baier, et al. 2020.
“<span class="nocase">geoBoundaries</span>: A Global Database of
Political Administrative Boundaries.” *PLOS ONE* 15 (4): e0231866.
<https://doi.org/10.1371/journal.pone.0231866>.

</div>

</div>

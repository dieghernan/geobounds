# geobounds

## Why this package?

The **geobounds** package provides an **R**-friendly interface for
downloading administrative boundaries from
[**geoBoundaries**](https://www.geoboundaries.org/), the Global Database
of Political Administrative Boundaries. With **geobounds**, you can:

- Download individual country boundaries and global composite boundaries
  from **geoBoundaries**.
- Use **tidyverse** and **sf** workflows in **R** to map, analyze and
  join administrative boundaries with your own data.
- Check data sources and license terms with
  [`gb_get_metadata()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get_metadata.md).

Important

[Attribution](https://www.geoboundaries.org/#usage) is required when
sharing **geoBoundaries** boundaries or derived products.

The download functions return **sf** objects. The default `gbOpen`
product uses ZIP shapefile bundles. The development version also
downloads GeoPackages for `gbOCHA`, `gbSALB`, `gbOSM`, `gbNaturalEarth`
and CGAZ global composites. Check the [product
guidance](https://www.geoboundaries.org/api) for attribution and use
conditions.

## Installation

Install the published version of **geobounds** from
[**CRAN**](https://CRAN.R-project.org/package=geobounds):

``` r

install.packages("geobounds")
```

Check the documentation for the development version at
<https://dieghernan.github.io/geobounds/dev/>

For the GeoPackage workflow described above, install the development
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

## Example usage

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

![ADM1, ADM2 and ADM3 boundaries for Sri
Lanka.](reference/figures/README-simple_plot-1.png)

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
  - [gbOCHA](https://dieghernan.github.io/geobounds/dev/articles/gbocha.html)
  - [gbSALB](https://dieghernan.github.io/geobounds/dev/articles/gbsalb.html)
- Explore the **geoBoundaries** homepage:
  <https://www.geoboundaries.org/>
- Read the original paper describing the **geoBoundaries** dataset
  ([Runfola et al. 2020](#ref-10.1371/journal.pone.0231866)).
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

## Citation

Hernangómez D (2026). *geobounds: Download Administrative Boundary Data
from geoBoundaries*.
[doi:10.32614/CRAN.package.geobounds](https://doi.org/10.32614/CRAN.package.geobounds).
<https://dieghernan.github.io/geobounds/>.

A **BibTeX** entry for **LaTeX** users:

``` R
@Manual{R-geobounds,
  title = {{geobounds}: Download Administrative Boundary Data from geoBoundaries},
  author = {Diego Hernangómez},
  year = {2026},
  version = {1.0.1.9000},
  url = {https://dieghernan.github.io/geobounds/},
  abstract = {Provides tools to download individual country boundaries and global composite boundaries from geoBoundaries <https://www.geoboundaries.org/> across multiple administrative (ADM) levels. Returns boundaries as sf objects for mapping and spatial analysis. Runfola et al. (2020) <doi:10.1371/journal.pone.0231866> describe the underlying database.},
  doi = {10.32614/CRAN.package.geobounds},
}
```

## References

Runfola, Daniel, Austin Anderson, Heather Baier, et al. 2020.
“geoBoundaries: A Global Database of Political Administrative
Boundaries.” *PLOS ONE* 15 (4): e0231866.
<https://doi.org/10.1371/journal.pone.0231866>.

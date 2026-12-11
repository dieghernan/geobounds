# gbOSM coverage and boundary metadata

**gbOSM** uses administrative boundaries from the OpenStreetMap US
Layercake extract. For a worked example with the parishes of Andorra,
see [Choose OpenStreetMap administrative
levels](https://dieghernan.github.io/geobounds/dev/articles/osm.md).

## Available layers

The table lists published selectors by country. Search for a country or
selector, such as `OSM7`. The selector is the value to pass to
[`gb_get()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get.md)
as `adm_lvl`. The native level is the OpenStreetMap `admin_level`
reported by the source. Its meaning varies by country.


    Attaching package: 'dplyr'

    The following objects are masked from 'package:stats':

        filter, lag

    The following objects are masked from 'package:base':

        intersect, setdiff, setequal, union

Use
[`gb_get_max_osm_lvl()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get_max_osm_lvl.md)
for a summary of the highest numeric native level by country. Consult
the [OpenStreetMap conventions by
country](https://wiki.openstreetmap.org/wiki/Tag:boundary%3Dadministrative#Country_specific_values_of_the_key_admin_level=*)
when comparing layers.

## Source and attribution

Record the country, selector and source snapshot date. Credit
[OpenStreetMap contributors](https://www.openstreetmap.org/copyright)
and acknowledge geoBoundaries. See the [product
documentation](https://www.geoboundaries.org/api#osm) for formats and
use conditions.

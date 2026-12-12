# gbOSM coverage and boundary metadata

## gbOSM coverage

The map shows the highest recorded numeric OpenStreetMap `admin_level`
for each country in the **gbOSM** release type. The meaning of a level
varies by country. See the [OpenStreetMap conventions by
country](https://wiki.openstreetmap.org/wiki/Tag:boundary%3Dadministrative#Country_specific_values_of_the_key_admin_level=*).

Boundaries come from the OpenStreetMap US Layercake extract. Record the
country, selector and source snapshot date. Credit [OpenStreetMap
contributors](https://www.openstreetmap.org/copyright) and acknowledge
geoBoundaries. See the [product
documentation](https://www.geoboundaries.org/api#osm) for formats and
use conditions.

![World map colored by the highest recorded numeric OpenStreetMap
admin_level. Gray countries have no matching numeric level in the
metadata.](gbosm_files/figure-html/map-coverage-1.png)

Highest recorded OpenStreetMap admin_level by country in gbOSM.

## gbOSM metadata

For field definitions, sources and licensing, see [the metadata
vignette](https://dieghernan.github.io/geobounds/dev/articles/metadata.md).

The table lists boundary metadata and available downloads for **gbOSM**.
Use the filters or search box to find a country, selector or native
level.

Pass the selector, such as `OSM7`, to
[`gb_get()`](https://dieghernan.github.io/geobounds/dev/reference/gb_get.md)
as `adm_lvl`. For an example with the parishes of Andorra, see [Choose
OpenStreetMap administrative
levels](https://dieghernan.github.io/geobounds/dev/articles/osm.md).

# missing boundaries return NULL

    Code
      err2 <- gb_get(country = "ATA", adm_lvl = "ADM2", cache_dir = tmpd)
    Message
      ! Request to <https://www.geoboundaries.org/api/current/gbOpen/ATA/ADM2> failed with HTTP status `404 - Not Found`.
      ! No matching boundaries found. Returning `NULL`.

# SALB boundaries display their license notice

    Code
      gb_hlp_license_notice("gbSALB")
    Message
      ! UN SALB boundaries are restricted to non-commercial use.
      i Review the terms at
        <https://www.un.org/geospatial/sites/default/files/wysiwyg_uploads/docs_uploads/SALB_DataSpecifications.pdf#page=33>
        before reusing the boundaries.

# boundary requests return NULL without a connection

    Code
      result <- gb_get("ESP", cache_dir = local_test_cache())
    Message
      ! Could not connect to <https://www.geoboundaries.org/api/current/gbOpen/ESP/ADM0>.
      ! No matching boundaries found. Returning `NULL`.


# country names and ISO codes are normalized to ISO3 codes

    Code
      gbnds_dev_country2iso(c("Espagne", "United Kingdom"))
    Output
      [1] "ESP" "GBR"

---

    Code
      gbnds_dev_country2iso(c("ESP", "Alemania"))
    Output
      [1] "ESP" "DEU"

# invalid country identifiers are rejected or omitted

    Code
      gbnds_dev_country2iso("UA")
    Condition
      Error:
      ! Invalid value for `country`. Use a country name or an ISO 3166-1 alpha-3 code.

---

    Code
      gbnds_dev_country2iso(c("ESP", "POR"))
    Condition
      Warning:
      1 value supplied to `country` could not be matched unambiguously: "POR".
      i Review the input or use ISO 3166-1 alpha-3 codes.
    Output
      [1] "ESP"

---

    Code
      gbnds_dev_country2iso(c("ESP", "POR", "RTA", "USA"))
    Condition
      Warning:
      2 values supplied to `country` could not be matched unambiguously: "POR" and "RTA".
      i Review the input or use ISO 3166-1 alpha-3 codes.
    Output
      [1] "ESP" "USA"

---

    Code
      gbnds_dev_country2iso(c("Spain", "Rea", "Kosovo", "Antartica", "Murcua"))
    Condition
      Warning:
      2 values supplied to `country` could not be matched unambiguously: "Rea" and "Murcua".
      i Review the input or use ISO 3166-1 alpha-3 codes.
    Output
      [1] "ESP" "XKX" "ATA"

# Antarctica misspellings and Kosovo aliases are normalized

    Code
      gbnds_dev_country2iso(c("Espagne", "Antartica"))
    Output
      [1] "ESP" "ATA"

---

    Code
      gbnds_dev_country2iso(c("spain", "antartica"))
    Output
      [1] "ESP" "ATA"

---

    Code
      gbnds_dev_country2iso(c("Spain", "Kosovo", "Antartica"))
    Output
      [1] "ESP" "XKX" "ATA"

---

    Code
      gbnds_dev_country2iso(c("ESP", "XKX", "DEU"))
    Output
      [1] "ESP" "XKX" "DEU"

---

    Code
      gbnds_dev_country2iso("Kosovo")
    Output
      [1] "XKX"

---

    Code
      gbnds_dev_country2iso("XKX")
    Output
      [1] "XKX"

# ADM validation accepts valid and rejects invalid values

    Code
      assert_adm_lvl(1:2)
    Condition
      Error:
      ! Use a single `adm_lvl` value. You supplied 1 and 2.

---

    Code
      assert_adm_lvl(adm_lvl = 10)
    Condition
      Error:
      ! Invalid `adm_lvl` value: "10".
      i Accepted values are "all", "adm0", "adm1", "adm2", "adm3", "adm4", "adm5", "0", "1", "2", "3", "4", or "5".

---

    Code
      my_fun("adm9")
    Condition
      Error in `my_fun()`:
      ! Invalid `adm_lvl` value: "adm9".
      i Accepted values are "all", "adm0", "adm1", "adm2", "adm3", "adm4", "adm5", "0", "1", "2", "3", "4", or "5".

# requests report connection failures and return NULL

    Code
      result <- gb_hlp_req_perform(request)
    Message
      ! Could not connect to <https://example.com/data.zip>.

# argument matching reports invalid values and suggestions

    Code
      my_fun("error here")
    Condition
      Error in `my_fun()`:
      ! `arg_one` must be one of "10", "1000", "3000" or "5000", not "error here".

---

    Code
      my_fun(c("an", "error"))
    Condition
      Error in `my_fun()`:
      ! `arg_one` must be one of "10", "1000", "3000" or "5000", not "an" or "error".

---

    Code
      my_fun("5")
    Condition
      Error in `my_fun()`:
      ! `arg_one` must be one of "10", "1000", "3000" or "5000", not "5".
      i Did you mean "5000"?

---

    Code
      my_fun("00")
    Condition
      Error in `my_fun()`:
      ! `arg_one` must be one of "10", "1000", "3000" or "5000", not "00".

---

    Code
      my_fun2(c(1, 2))
    Condition
      Error in `my_fun2()`:
      ! `year` must be "20", not "1" or "2".

---

    Code
      my_fun3("3")
    Condition
      Error in `my_fun3()`:
      ! `an_arg` must be one of "30" or "20", not "3".
      i Did you mean "30"?

# gb_abort_if_not rejects unnamed conditions

    Code
      gb_abort_if_not(isFALSE(TRUE))
    Condition
      Error:
      ! Every condition supplied to `gb_abort_if_not()` must be named.

# gb_abort_if_not reports the first false condition

    Code
      gb_abort_if_not(`First condition failed.` = FALSE, `Second condition failed.` = FALSE)
    Condition
      Error:
      ! First condition failed.

# cache setup rejects invalid argument types

    Code
      gb_set_cache_dir(cache_dir = 34)
    Condition
      Error in `gb_set_cache_dir()`:
      ! `cache_dir` must be a non-empty string, not NA.

---

    Code
      gb_set_cache_dir(overwrite = "a")
    Condition
      Error in `gb_set_cache_dir()`:
      ! `overwrite` must be TRUE or FALSE.

---

    Code
      gb_set_cache_dir(install = "a")
    Condition
      Error in `gb_set_cache_dir()`:
      ! `install` must be TRUE or FALSE.

---

    Code
      gb_set_cache_dir(quiet = "a")
    Condition
      Error in `gb_set_cache_dir()`:
      ! `quiet` must be TRUE or FALSE.


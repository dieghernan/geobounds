# Keep every test away from the cache directory configured by the user.
withr::local_envvar(
  GEOBOUNDS_CACHE_DIR = withr::local_tempdir(
    "geobounds-test-",
    .local_envir = teardown_env()
  ),
  .local_envir = teardown_env()
)

fail_connection <- function(req) {
  cli::cli_abort("Failed to perform HTTP request.", class = "httr2_failure")
}

local_failed_connection <- function(env = parent.frame()) {
  withr::local_options(httr2_mock = fail_connection, .local_envir = env)
}

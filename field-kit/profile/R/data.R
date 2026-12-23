library(yaml)
library(digest)

specs <- read_yaml("config/indicators.yml")
ids <- vapply(specs, function(s) s$id, "")
countries <- read.csv("data/countries.csv", fileEncoding = "UTF-8")

offline.ids <- vapply(specs, function(s) s$offline_id, "")

lookup_country <- function(code, mode) {
  if (code %in% countries$iso3) return(countries[countries$iso3 == code, ])
  if (mode == "live") {
    if (!requireNamespace("DSIR", quietly = TRUE)) stop("Install DSIR for live queries.")
    catalog <- new.env(parent = emptyenv())
    utils::data("who_countries", package = "DSIR", envir = catalog)
    country <- catalog$who_countries
    if (!code %in% country$iso3) stop("Unknown ISO3 code in DSIR.")
    return(as.data.frame(country[country$iso3 == code, c("iso3", "name_short", "who_region")]))
  }
  file <- file.path("data/local", paste0(code, ".csv"))
  if (!file.exists(file)) stop("Unknown or unavailable offline ISO3 code. Use live mode first.")
  verify_file(file)
  header <- read.csv(file, nrows = 1, fileEncoding = "UTF-8")
  header[c("iso3", "name_short", "who_region")]
}

profile_request <- function(iso3, data_mode = "offline", year_from = 2015, year_to = 2025) {
  if (!is.character(iso3) || length(iso3) != 1L ||
      !grepl("^[A-Za-z]{3}$", trimws(iso3))) stop("Enter a three-letter ISO3 code.")
  code <- toupper(trimws(iso3))
  if (length(data_mode) != 1L || !data_mode %in% c("offline", "live")) {
    stop("Use offline or live for data_mode.")
  }
  valid_year <- function(x) {
    length(x) == 1L && is.numeric(x) && is.finite(x) && x == floor(x) &&
      x >= 1900 && x <= 2100
  }
  if (!valid_year(year_from) || !valid_year(year_to) || year_from > year_to) {
    stop("Use ordered whole years between 1900 and 2100.")
  }
  list(country = lookup_country(code, data_mode), code = code,
       mode = data_mode, years = year_from:year_to,
       bundled = data_mode == "offline" && code %in% countries$iso3)
}

check_series <- function(d, id, code, years) {
  if (anyDuplicated(d$year) || !all(d$year %in% years) ||
      !isTRUE(all(d$id == id & d$iso3 == code))) stop(id, " has inconsistent keys.")
  for (x in d[c("value_num", "low", "high")]) {
    if (any(!is.na(x) & (!is.finite(x) | x < 0)) || any(is.nan(x))) {
      stop(id, " has an invalid value.")
    }
    if (id %in% ids[1:2] && any(x > 100, na.rm = TRUE)) stop("Invalid coverage.")
  }
  if (any(xor(is.na(d$low), is.na(d$high))) ||
      any(!is.na(d$low) & is.na(d$value_num)) ||
      any(d$low > d$value_num | d$value_num > d$high, na.rm = TRUE)) {
    stop(id, " has inconsistent bounds.")
  }
  invisible(TRUE)
}

national_rows <- function(d, meta, s, request) {
  if (!isTRUE(meta$result$complete) || !meta$result$status %in% c("success", "empty") ||
      !isTRUE(meta$result$rows == nrow(d)) ||
      (meta$result$status == "empty") != (nrow(d) == 0L)) {
    stop(s$id, " request failed or was incomplete. Check the service and retry.")
  }
  if (!isTRUE(meta$sources$backend == "legacy") ||
      !isTRUE(meta$sources$retrieval_status == "live")) stop("Unexpected data source.")
  if (nrow(d)) {
    required <- c("id", "iso3", "year", "provider", "spatial_type", "time_type",
                  "value_num", "low", "high", "dim1", "dim2", "dim3")
    if (!all(required %in% names(d)) ||
        !isTRUE(all(d$provider == "legacy" & d$spatial_type == "COUNTRY" &
                    d$time_type == "YEAR" & d$id == s$id & d$iso3 == request$code &
                    d$year %in% request$years))) stop(s$id, " returned unexpected rows.")
    for (key in c("dim1", "dim2", "dim3")) {
      keep <- if (is.null(s[[key]])) is.na(d[[key]]) else d[[key]] %in% s[[key]]
      d <- d[keep, , drop = FALSE]
    }
    if (!nrow(d)) stop("No matching national stratum for ", s$id, ". Check dimensions.")
    check_series(d, s$id, request$code, request$years)
  }
  out <- data.frame(iso3 = request$code, id = s$id, year = request$years,
                    retrieved_at = meta$sources$retrieved_at, status = meta$result$status,
                    dsir_version = as.character(packageVersion("DSIR")))
  for (key in c("value_num", "low", "high")) {
    out[[key]] <- if (nrow(d)) d[[key]][match(out$year, d$year)] else NA_real_
  }
  out
}

fetch_profile <- function(request) {
  if (!requireNamespace("DSIR", quietly = TRUE) ||
      utils::packageVersion("DSIR") < "0.15.0" ||
      !all(c("backend", "keep_metadata", "keep_dimensions") %in%
           names(formals(DSIR::gho_data)))) stop("Install a compatible DSIR. See README.md.")
  # Older DSIR country lookups need the attached dataset in a fresh session.
  if (utils::packageVersion("DSIR") == "0.15.0") library(DSIR)
  fetch_one <- function(s) {
    x <- DSIR::gho_data(s$id, "country", area = request$code,
                        year_from = min(request$years), year_to = max(request$years),
                        backend = "legacy", keep_dimensions = TRUE, keep_metadata = TRUE)
    national_rows(as.data.frame(x), DSIR::dsir_metadata(x), s, request)
  }
  do.call(rbind, lapply(specs, fetch_one))
}

snapshot_hash <- function(path) digest(file = path, algo = "sha256")

verify_file <- function(path) {
  if (!identical(snapshot_hash(path), readLines(paste0(path, ".sha256")))) {
    stop("Snapshot checksum mismatch.")
  }
}

save_snapshot <- function(request, folder = "data/local") {
  if (request$code %in% countries$iso3) stop("An example snapshot already exists. Use live mode.")
  if (request$mode != "live") stop("Use a live request to create a snapshot.")
  path <- file.path(folder, paste0(request$code, ".csv"))
  checksum <- paste0(path, ".sha256")
  if (file.exists(path) || file.exists(checksum)) stop("Snapshot already exists.")
  d <- fetch_profile(request)
  if (!dir.exists(folder)) dir.create(folder, recursive = TRUE)
  d$name_short <- request$country$name_short
  d$who_region <- request$country$who_region
  write.csv(d, path, row.names = FALSE, fileEncoding = "UTF-8")
  writeLines(snapshot_hash(path), checksum)
  invisible(d)
}

read_snapshot <- function(request, folder = if (request$bundled) "data/example" else "data/local") {
  path <- file.path(folder, paste0(request$code, ".csv"))
  if (!file.exists(path)) stop("No offline snapshot for ", request$code,
                               ". Use live mode or run save-snapshot.R first.")
  verify_file(path)
  d <- read.csv(path, fileEncoding = "UTF-8", colClasses = c(iso3 = "character",
                year = "integer", low = "numeric", high = "numeric"))
  if (request$bundled) {
    registry <- read.csv("data/sources.csv", stringsAsFactors = FALSE)
    idx <- match(d$source_id, registry$source_id)
    if (anyNA(idx) || !setequal(d$source_id, offline.ids) ||
        anyDuplicated(registry$source_id)) stop("Unexpected offline source.")
    for (field in c("data_url", "sha256", "licence_url", "provider", "unit",
                    "conditions", "licence", "accessed_utc", "change_note")) {
      if (!identical(d[[field]], registry[[field]][idx])) stop("Source mismatch in ", field)
    }
    # Match the internal series order without changing the public source identifiers.
    d$id <- ids[match(d$source_id, offline.ids)]
    d$value_num <- d$estimate
    d$retrieved_at <- d$accessed_utc
    stopifnot(all(is.na(d$low[d$source_id == "SH.TBS.INCD"])))
  }
  if (!setequal(d$id, ids) || !all(request$years %in% d$year)) {
    stop("Offline snapshot does not cover the requested indicators and years.")
  }
  for (id in ids) {
    part <- d[d$id == id, ]
    check_series(part, id, request$code, unique(d$year))
    if (!setequal(part$year, d$year)) stop("Incomplete snapshot grid.")
  }
  d[d$year %in% request$years, ]
}

load_profile <- function(request) {
  grid <- if (request$mode == "live") fetch_profile(request) else read_snapshot(request)
  series <- lapply(ids, function(id) {
    rows <- grid[grid$id == id & !is.na(grid$value_num), ]
    rows[order(rows$year), ]
  })
  available <- lapply(series, function(d) d$year)
  latest_year <- function(x) if (length(x)) max(x) else NA_integer_
  list(request = request, grid = grid, series = series,
       last = vapply(available, latest_year, numeric(1)),
       common = latest_year(Reduce(intersect, available)))
}

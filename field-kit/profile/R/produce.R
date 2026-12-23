library(jsonlite)
library(digest)
source("R/field.R", encoding = "UTF-8")
source("R/print.R", encoding = "UTF-8")

check_bundle <- function() {
  sums <- readLines("upstream.sha256", warn = FALSE)
  paths <- substring(sums, 67L)
  stopifnot(length(paths) == 24, !anyDuplicated(paths))
  # Allow local edits to layout and report code while protecting the original evidence.
  for (i in which(grepl("^(data|config)/", paths))) {
    if (!file.exists(paths[i]) || snapshot_hash(paths[i]) != substr(sums[i], 1, 64))
      stop("The upstream file is missing or changed: ", paths[i], ". Use a fresh extraction.")
  }
  invisible(TRUE)
}

# The index is written last. A failed run can never masquerade as a complete set.
write_reports <- function(p, age, out) {
  req <- p$request
  if (dir.exists(out) || file.exists(out)) stop("Choose a new output folder.")
  t <- target_table(p)
  rows <- evidence_table(p)
  if (!dir.create(out, recursive = TRUE, showWarnings = FALSE)) stop("Cannot create a new folder.")
  csv <- function(d, name) write.csv(d, file.path(out, name), row.names = FALSE,
                                     na = "", fileEncoding = "UTF-8")
  csv(rows, "observations.csv")
  csv(cbind(iso3 = req$code, mode = req$mode, rate_unit = "per 1000 live births", t), "targets.csv")
  if (age$status == "ok") csv(cbind(iso3 = req$code, year = age$year, sex = "both",
    source_id = life.code, age_band = life.groups, age$table), "life-table.csv")
  health_page(p, file.path(out, "health.html"))
  sdg_page(p, t, file.path(out, "sdg.html"))
  mortality_page(p, age, file.path(out, "mortality.html"))
  inputs <- if (isTRUE(req$world)) snapshot_hash("data/world.csv") else if (req$bundled)
    snapshot_hash(paste0("data/example/", req$code, ".csv")) else NULL
  fingerprint <- function(file) snapshot_hash(file.path(out, file))
  record <- list(country = req$code, mode = req$mode, year_from = min(req$years), year_to = max(req$years),
    generator = "DSIR Field Kit 1.0", R = as.character(getRversion()),
    DSIR = as.character(packageVersion("DSIR")), source_snapshot_sha256 = inputs,
    data_source = if (req$bundled) "UNICEF Data Warehouse and World Bank WDI" else "WHO GHO legacy OData",
    retrieved = unique(rows$retrieved_utc), available = sum(!is.na(rows$estimate)),
    requested_cells = nrow(rows), common_year = p$common,
    indicators = unique(rows[c("source_id", "indicator", "unit", "selection", "source_url", "terms")]),
    age_source = if (!req$bundled) source_url(req, life.code) else NULL,
    age = age[setdiff(names(age), "table")],
    age_definitions = if (age$status == "ok") list(asr = "Age 5+ per 100000, WHO 2026 weights",
          e0 = "Period life expectancy at birth in years, DSIR default ax") else NULL,
    observations_sha256 = fingerprint("observations.csv"), targets_sha256 = fingerprint("targets.csv"),
    life_table_sha256 = if (age$status == "ok") fingerprint("life-table.csv") else NULL,
    reproduction = paste("Rscript run.R", req$code, req$mode, min(req$years), max(req$years)))
  write_json(record, file.path(out, "record.json"), pretty = TRUE, auto_unbox = TRUE, na = "null",
             null = "null", digits = NA)
  index_page(p, age, file.path(out, "index.html"))
  invisible(normalizePath(file.path(out, "index.html"), winslash = "/"))
}

run_country <- function(iso3 = "PHL", mode = "offline", start = 2015, end = 2025) {
  check_bundle()
  req <- request_country(iso3, mode, start, end)
  message(req$code, " · ", req$mode, " · ", min(req$years), "–", max(req$years))
  if (!req$bundled) message("Querying public WHO GHO indicators. No offline substitutions.")
  p <- load_country(req)
  a <- get_age(req)
  key <- paste(req$code, req$mode, start, end, format(Sys.time(), "%Y%m%d-%H%M%S"), sep = "-")
  out <- file.path("outputs", key)
  j <- 1L
  while (file.exists(out)) {
    j <- j + 1L
    out <- file.path("outputs", paste0(key, "-", j))
  }
  index <- write_reports(p, a, out)
  message("Age schedule · ", a$status, "\nOpen ", index)
  invisible(index)
}

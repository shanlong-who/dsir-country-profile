# Run from the assistant directory in an extracted, trusted copy of the field kit.
library(DSIR)
library(digest)
library(jsonlite)
library(yaml)

require_true <- function(ok, explanation) {
  if (!isTRUE(ok)) stop(explanation, call. = FALSE)
}

require_true(packageVersion("DSIR") >= "1.0.0", "Install DSIR 1.0.0 or later.")
require_true(file.exists("../profile/R/data.R"),
             "Open the assistant folder in the extracted kit before running this script.")

# Reuse the profile's public source register, checksums and validation.
load_profile_reader <- function() {
  previous <- setwd("../profile")
  on.exit(setwd(previous))
  env <- new.env()
  sys.source("R/data.R", envir = env, keep.source = FALSE)
  if (file.exists("R/world.R")) sys.source("R/world.R", envir = env, keep.source = FALSE)
  env
}
profile <- load_profile_reader()

country.codes <- c("PHL", "LAO", "VNM", "PRK")
offline.keys <- c(mcv2 = "IM_MCV2", dtp3 = "IM_DTP3", u5mr = "CME_MRY0T4",
                  nmr = "CME_MRM0", tb = "SH.TBS.INCD")
source.keys <- list(offline = names(offline.keys),
                    gho = c(names(offline.keys), "u5mr-f", "u5mr-m"),
                    sdg = c("u5mr", "u5mr-f", "u5mr-m"), ghe = "deaths")

# Read bytes first. Reject hidden lines and control characters before parsing.
read_request <- function(path = "request.txt") {
  require_true(file.exists(path) && !dir.exists(path), "Save one line in request.txt.")
  bytes <- readBin(path, what = "raw", n = 81L)
  require_true(length(bytes) %in% 1:80, "Use a single short request line.")
  if (identical(head(bytes, 3), as.raw(c(239, 187, 191)))) bytes <- tail(bytes, -3)
  if (identical(tail(bytes, 1), as.raw(10))) {
    bytes <- head(bytes, -1)
    if (identical(tail(bytes, 1), as.raw(13))) bytes <- head(bytes, -1)
  }
  require_true(length(bytes) > 0 && all(as.integer(bytes) %in% 32:126),
               "Use one plain text request line with spaces. Remove formatting.")
  rawToChar(bytes)
}

parse_request <- function(line) {
  pattern <- paste0("\\ADSIR1 (offline|gho|ghe|sdg) ([A-Z]{3}) ",
                    "([a-z0-9-]+) ([0-9]{4}) ([0-9]{4})\\z")
  require_true(is.character(line) && length(line) == 1L && !is.na(line) &&
                 nchar(line, type = "bytes") <= 80L &&
                 grepl(pattern, line, perl = TRUE, useBytes = TRUE),
               "Use exactly one line like DSIR1 offline PHL u5mr 2015 2024.")
  parts <- strsplit(line, " ", fixed = TRUE)[[1]]
  src <- parts[2]
  iso <- parts[3]
  key <- parts[4]
  first <- as.integer(parts[5])
  last <- as.integer(parts[6])
  countries <- DSIR::who_countries
  require_true(iso %in% countries$iso3,
               "Country unavailable. Check the code against DSIR::who_countries.")
  require_true(key %in% source.keys[[src]],
               "Measure or population unavailable for this source. See guide.html.")
  limits <- switch(src, offline = c(2015, 2025), ghe = c(2000, 2023),
                   c(1990, as.integer(format(Sys.Date(), "%Y"))))
  require_true(first >= limits[1] && last <= limits[2] && first <= last,
               paste("Use ordered years from", limits[1], "through", limits[2],
                     "for this source."))
  name <- countries$name_short[match(iso, countries$iso3)]
  measure <- sub("-[fm]$", "", key)
  sex <- switch(key, "u5mr-f" = "Female", "u5mr-m" = "Male", "Both sexes")
  label <- switch(measure, mcv2 = "Second measles dose coverage",
                  dtp3 = "Third DTP dose coverage", u5mr = "Under-five mortality rate",
                  nmr = "Neonatal mortality rate", tb = "Tuberculosis incidence",
                  deaths = "Estimated deaths from all causes")
  unit <- switch(measure, mcv2 = , dtp3 = "percent", tb = "per 100,000 people per year",
                 deaths = "deaths", "per 1,000 live births")
  stratum <- switch(measure,
                    mcv2 = "National estimate at the locally recommended age",
                    dtp3 = "National estimate among one-year-olds",
                    nmr = "Both sexes, days 0 to 27, national estimate",
                    tb = "All ages, national estimate",
                    deaths = "Both sexes, all ages, all causes, national estimate",
                    u5mr = paste0(sex, ", under age five, ",
                                  if (src == "sdg") "national estimate, global reporting"
                                  else "national estimate across wealth groups"))
  spec <- NULL
  if (measure != "deaths") {
    slot <- match(offline.keys[[measure]], profile$offline.ids)
    require_true(!is.na(slot), "Recheck the kit's indicator register.")
    spec <- profile$specs[[slot]]
    if (measure == "u5mr") {
      spec$dim1 <- switch(sex, Female = "SEX_FMLE", Male = "SEX_MLE", "SEX_BTSX")
    }
  }
  list(line = line, src = src, iso = iso, country = name, key = key,
       measure = measure, years = first:last, first = first, last = last,
       sex = sex, label = label, unit = unit, stratum = stratum, spec = spec)
}

# Never replace a failed download with an offline example.
check_access <- function(q, allow.live) {
  require_true(q$src == "offline" || identical(allow.live, TRUE),
               "Network access is off. Check the request first. Only a deliberate --live run can contact a public data source.")
}

fetch_live <- function(q, allow.live = FALSE) {
  check_access(q, allow.live)
  switch(q$src,
    gho = DSIR::gho_data(q$spec$id, spatial_type = "country", area = q$iso,
                         year_from = q$first, year_to = q$last, backend = "legacy",
                         keep_dimensions = TRUE, keep_metadata = TRUE, cache = "off"),
    ghe = DSIR::ghe_data(q$iso, year = q$years, age = "TOTAL", sex = "TOTAL",
                         cause = 0, measure = "deaths", clean = TRUE,
                         keep_dimensions = TRUE),
    sdg = DSIR::sdg_data("3.2.1", area = q$iso, series = "SH_DYN_MORT",
                         year_from = q$first, year_to = q$last, keep_dimensions = TRUE,
                         keep_metadata = TRUE),
    stop("Choose a live source for a network query.", call. = FALSE)
  )
}

# Keep local and provider selection checks separate from the display.
offline_selection <- function(q) {
  require_true(q$src == "offline", "Use the requested live source.")
  previous <- setwd("../profile")
  on.exit(setwd(previous))
  if (q$iso %in% country.codes) {
    request <- profile$profile_request(q$iso, "offline", q$first, q$last)
    all.rows <- profile$read_snapshot(request)
    path <- file.path("data/example", paste0(q$iso, ".csv"))
    all.rows$age_code <- ifelse(grepl("age code ", all.rows$unit, fixed = TRUE),
                                sub(".*age code ", "", all.rows$unit), NA_character_)
  } else {
    require_true(is.function(profile$world_rows) && file.exists("data/world.csv"),
                 "The global offline extract is missing. Extract the complete field kit.")
    all.rows <- profile$world_rows(q$iso, q$first, q$last)
    path <- "data/world.csv"
  }
  need_fields(all.rows, c("iso3", "source_id", "year", "value_num", "low", "high", "age_code"))
  require_true(all(all.rows$iso3 == q$iso), "Unexpected country in the offline extract.")
  d <- all.rows[all.rows$source_id == q$spec$offline_id, ]
  require_true(nrow(d) == length(q$years) && setequal(d$year, q$years),
               "The offline grid does not match the request.")
  require_true(all((d$availability == "available") == !is.na(d$value_num)),
               "A value disagrees with the availability flag.")
  original <- d[1, ]
  info <- list(mode = "offline", backend = "bundled CSV", source = original$provider,
               source_id = original$source_id, retrieved_at = original$accessed_utc,
               source_url = original$data_url, original_sha256 = original$sha256,
               file_sha256 = profile$snapshot_hash(path),
               terms = original$conditions, licence = original$licence,
               licence_url = original$licence_url, changes = original$change_note,
               selection_status = "verified file", input_rows = nrow(all.rows),
               selected_rows = nrow(d))
  data <- d[c("year", "value_num", "low", "high", "note", "status", "age_code")]
  list(data = data, info = info)
}

need_fields <- function(d, fields) {
  require_true(all(fields %in% names(d)),
               "The source schema has changed. Recheck the selection before reporting.")
}

check_response <- function(q, d, meta) {
  result <- meta$result
  ok <- isTRUE(result$complete) && result$status %in% c("success", "empty") &&
    isTRUE(result$rows == nrow(d)) &&
    identical(result$status == "empty", nrow(d) == 0L)
  require_true(ok, "Query failed or is incomplete. Retry the same source later. Missing data cannot be inferred.")
  backend <- switch(q$src, gho = "legacy", ghe = "xmart", sdg = "unsdg")
  s <- meta$sources
  require_true(identical(meta$source, q$src) && isTRUE(nrow(s) == 1L) &&
                 isTRUE(s$backend == backend) && isTRUE(s$retrieval_status == "live") &&
                 isTRUE(s$complete) &&
                 (isTRUE(s$status == result$status) ||
                    (identical(result$status, "empty") && isTRUE(s$status == "success"))) &&
                 isTRUE(nzchar(s$retrieved_at, keepNA = TRUE)),
               "The requested live source and returned metadata do not agree.")
  require_true(isTRUE(meta$query$area == q$iso), "The provider query used a different country.")
  if (nrow(d) == 0L) return(invisible(TRUE))
  need_fields(d, c("source", "iso3", "year", "id", "value_num", "low", "high"))
  require_true(all(d$iso3 == q$iso & d$year %in% q$years & d$source == q$src),
               "Unexpected country, year or source. No result was produced.")
  invisible(TRUE)
}

select_gho <- function(d, q) {
  need_fields(d, c("dim1", "dim2", "dim3", "dim1_type", "dim2_type", "dim3_type",
                   "provider", "spatial_type", "time_type"))
  require_true(all(d$provider == "legacy" & d$id == q$spec$id &
                   d$spatial_type == "COUNTRY" & d$time_type == "YEAR"),
               "Unexpected GHO indicator, geography, period or backend.")
  for (key in c("dim1", "dim2", "dim3")) {
    expected <- q$spec[[key]]
    type <- d[[paste0(key, "_type")]]
    if (is.null(expected)) {
      take <- is.na(d[[key]]) & is.na(type)
    } else {
      take <- d[[key]] %in% expected & type %in% sub("_.*", "", expected)
    }
    d <- d[take, , drop = FALSE]
  }
  d
}

select_sdg <- function(d, q) {
  need_fields(d, c("id", "series", "dim_sex", "dim_age", "dim_reporting_type",
                   "attr_units", "data_source", "indicator_codes"))
  require_true(all(d$id == "3.2.1" & d$series == "SH_DYN_MORT" &
                   d$attr_units == "PER_1000_LIVE_BIRTHS" & d$data_source == "UN_IGME") &&
                 all(vapply(d$indicator_codes, function(x) "3.2.1" %in% x, logical(1))),
               "Check the UN SDG indicator, series, source and units.")
  fields <- setdiff(grep("^dim_", names(d), value = TRUE),
                    c("dim_age", "dim_sex", "dim_reporting_type"))
  require_true(!length(fields), "An extra SDG dimension requires a review of the population.")
  expected <- switch(q$sex, Female = "FEMALE", Male = "MALE", "BOTHSEX")
  keep <- d$dim_sex %in% expected & d$dim_age %in% "<5Y" & d$dim_reporting_type %in% "G"
  d[keep, , drop = FALSE]
}

select_ghe <- function(d) {
  need_fields(d, c("series", "dim_age", "dim_sex", "unit"))
  require_true(all(d$id == "0" & d$unit == "deaths" & d$series == "deaths" &
                   d$dim_age == "TOTAL" & d$dim_sex == "TOTAL"),
               "Unexpected GHE cause, measure, unit or population.")
  d
}

filter_live <- function(q, d, meta) {
  check_response(q, d, meta)
  if (!nrow(d)) return(data.frame(year = integer(), value_num = numeric(),
                                  low = numeric(), high = numeric(), note = character(),
                                  status = character()))
  selected <- switch(q$src, gho = select_gho(d, q), sdg = select_sdg(d, q),
                     ghe = select_ghe(d))
  require_true(nrow(selected) > 0L,
               "Rows returned, but the required population is absent. Inspect the source dimensions.")
  require_true(!anyDuplicated(selected$year),
               "More than one row per year remains. Do not average or sum these values.")
  notes <- rep("", nrow(selected))
  if ("footnotes" %in% names(selected)) {
    notes <- vapply(selected$footnotes, function(x) {
      parts <- as.character(unlist(x, use.names = FALSE))
      paste(unique(parts[!is.na(parts) & nzchar(parts)]), collapse = " ")
    }, "")
  }
  selected$note <- notes
  selected$status <- "source row"
  selected[c("year", "value_num", "low", "high", "note", "status")]
}

live_selection <- function(q, raw) {
  meta <- DSIR::dsir_metadata(raw)
  d <- filter_live(q, as.data.frame(raw), meta)
  s <- meta$sources
  source <- switch(q$src, gho = "WHO Global Health Observatory",
                   ghe = "WHO Global Health Estimates",
                   sdg = "UN Statistics Division, Global SDG Indicators Database, UN IGME")
  label <- switch(q$src, gho = q$spec$id, ghe = "GHE_FULL / cause 0 / deaths",
                  sdg = "3.2.1 / SH_DYN_MORT")
  link <- switch(q$src, gho = "https://www.who.int/data/gho/info/gho-odata-api",
                 ghe = "https://www.who.int/data/global-health-estimates",
                 sdg = "https://unstats.un.org/sdgs/metadata/files/Metadata-03-02-01.pdf")
  info <- list(mode = "live", backend = s$backend, source = source, source_id = label,
               retrieved_at = s$retrieved_at, source_url = link,
               endpoint = s$endpoint, query = meta$query, request = s$query[[1]],
               transport_status = s$status, transport_rows = s$record_count,
               citation = if (nrow(raw)) as.character(DSIR::dsir_citation(raw)) else NULL,
               selection_status = meta$result$status, input_rows = nrow(raw),
               selected_rows = nrow(d), licence = "Check source-specific terms before sharing.",
               changes = "Selected one population and aligned the requested years. No imputation.")
  list(data = d, info = info)
}

summarize_series <- function(q, d, changing.age = FALSE) {
  observed <- which(!is.na(d$value_num))
  last.index <- length(q$years)
  ends <- d$value_num[c(1L, last.index)]
  compare <- length(q$years) > 1L && all(is.finite(ends)) && !changing.age
  delta <- if (compare) diff(ends) else NA_real_
  reduction <- NA_real_
  if (compare && all(ends > 0) && q$measure %in% c("u5mr", "nmr", "tb")) {
    reduction <- 100 * DSIR::aarr(c(q$first, q$last), ends, method = "endpoint")
  }
  list(status = if (!length(observed)) "no estimates" else if (length(observed) < last.index)
         "partial coverage" else "complete coverage",
       years_with_values = length(observed), years_requested = last.index,
       missing_years = q$years[is.na(d$value_num)], endpoint_change = delta,
       change_unit = if (q$unit == "percent") "percentage points" else q$unit,
       endpoint_annual_reduction_percent = reduction)
}

assemble_answer <- function(q, selection) {
  d <- selection$data
  require_true(!anyDuplicated(d$year) && all(d$year %in% q$years),
               "A year is duplicated or outside the requested period.")
  for (column in c("value_num", "low", "high")) {
    x <- d[[column]]
    require_true(is.numeric(x) && !any(is.nan(x)) &&
                   all(is.na(x) | (is.finite(x) & x >= 0)),
                 "A negative, non-numeric or non-finite value needs review.")
    if (q$unit == "percent") require_true(all(is.na(x) | x <= 100),
                                          "Coverage above 100 percent needs review.")
    if (q$measure %in% c("u5mr", "nmr")) {
      require_true(all(is.na(x) | x <= 1000), "A probability above 1,000 per 1,000 needs review.")
    }
  }
  require_true(!any(xor(is.na(d$low), is.na(d$high))) &&
                 !any(is.na(d$value_num) & !is.na(d$low)) &&
                 !any(d$low > d$value_num | d$value_num > d$high, na.rm = TRUE),
               "The supplied bounds and estimates are inconsistent.")
  idx <- match(q$years, d$year)
  grid <- data.frame(iso3 = q$iso, source = q$src, source_id = selection$info$source_id,
                     measure = q$key, year = q$years, estimate = d$value_num[idx],
                     lower = d$low[idx], upper = d$high[idx], unit = q$unit,
                     stratum = q$stratum, available = !is.na(d$value_num[idx]))
  notes <- unique(as.character(d$note[!is.na(d$note) & nzchar(d$note)]))
  if (q$iso == "PRK" && q$measure %in% c("u5mr", "nmr") && !length(notes)) {
    notes <- "UN IGME estimates for DPR Korea should not be described as national official statistics."
  }
  changed <- FALSE
  if (q$unit == "percent" && "age_code" %in% names(d)) {
    age <- as.character(d$age_code[idx])
    age[!nzchar(age)] <- NA_character_
    require_true(all(is.na(age) | grepl("^[A-Za-z0-9][A-Za-z0-9_+-]*$", age)),
                 "Check the age-code format in the indicator source.")
    grid$age_code <- age
    changed <- length(unique(na.omit(age[grid$available]))) > 1L
    if (changed) notes <- c(notes, "The reported age group changes during this period. Check the age codes in the annual table before comparing estimates.")
  }
  status <- summarize_series(q, data.frame(value_num = grid$estimate), changed)
  status$age_group_changed <- changed
  provenance <- list(request = q$line, indicator = q$label,
                     country = q$country, iso3 = q$iso, unit = q$unit, stratum = q$stratum,
                     source = selection$info, coverage = status, notes = notes,
                     year_notes = d[c("year", "note", "status")],
                     versions = list(R = as.character(getRversion()),
                                     DSIR = as.character(packageVersion("DSIR"))))
  list(request = q, grid = grid, provenance = provenance)
}

answer_request <- function(line, allow.live = FALSE) {
  q <- parse_request(line)
  check_access(q, allow.live)
  if (q$src == "offline") {
    selected <- offline_selection(q)
  } else {
    raw <- fetch_live(q, allow.live)
    selected <- live_selection(q, raw)
  }
  assemble_answer(q, selected)
}

# This script is for inspection and reproduction by a human. The local runner
# accepts only a request line and never executes text provided by an assistant.
reproduction <- function(q) {
  header <- c("# Work in the extracted kit's assistant directory.",
              "library(DSIR)", 'source("engine.R")', 'source("render.R")',
              sprintf('q <- parse_request("%s")', q$line))
  live <- c('check_access(q, "--live" %in% commandArgs(trailingOnly = TRUE))',
            switch(q$src,
                   gho = c(sprintf('x <- DSIR::gho_data("%s", spatial_type = "country",', q$spec$id),
                           sprintf('  area = "%s", year_from = %s, year_to = %s,', q$iso, q$first, q$last),
                           '  backend = "legacy", keep_dimensions = TRUE,',
                           '  keep_metadata = TRUE, cache = "off")'),
                   sdg = c(sprintf('x <- DSIR::sdg_data("3.2.1", area = "%s", series = "SH_DYN_MORT",', q$iso),
                           sprintf('  year_from = %s, year_to = %s,', q$first, q$last),
                           '  keep_dimensions = TRUE, keep_metadata = TRUE)'),
                   ghe = c(sprintf('x <- DSIR::ghe_data("%s", year = %s:%s,', q$iso, q$first, q$last),
                           '  age = "TOTAL", sex = "TOTAL", cause = 0,',
                           '  measure = "deaths", clean = TRUE, keep_dimensions = TRUE)')),
            "print(DSIR::dsir_metadata(x)$result)",
            "selected <- live_selection(q, x)")
  selection <- if (q$src == "offline") {
    c("# Check the supplied file, source IDs and country before selecting the years.",
      "selected <- offline_selection(q)")
  } else live
  c(header, selection,
    "result <- assemble_answer(q, selected)",
    "print(result$grid)", "print(result$provenance$coverage)",
    "write_answer(result)")
}

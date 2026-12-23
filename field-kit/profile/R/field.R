# Report calculations use the public DSIR API and the upstream country profile.
library(DSIR)
library(htmltools)
library(digest)
library(yaml)
library(jsonlite)
source("R/data.R", encoding = "UTF-8")
source("R/world.R", encoding = "UTF-8")
source("R/charts.R", encoding = "UTF-8")
source("R/report.R", encoding = "UTF-8")

if (packageVersion("DSIR") < "1.0.0") stop("Install DSIR 1.0.0 or later.")
# Preserve fractional TB rates in the field reports, including values below one.
format_original <- fmt
fmt <- function(x, i) {
  if (i != 5L) return(format_original(x, i))
  result <- formatC(x, format = "f", digits = 2, big.mark = ",")
  result[is.na(x)] <- "—"
  result[!is.na(x) & x > 0 & round(x, 2) == 0] <- "&lt;0.01"
  result
}
goal <- c(25, 12)
goal.ids <- c("3.2.1", "3.2.2")
life.code <- "LIFE_0000000029"
life.ages <- c(0, 1, seq(5, 85, 5))
life.keys <- paste0("AGEGROUP_YEARS", c("00-01", "01-04",
    sprintf("%02d-%02d", seq(5, 80, 5), seq(9, 84, 5)), "85PLUS"))
life.groups <- c("<1", "1–4", paste0(seq(5, 80, 5), "–", seq(9, 84, 5)), "85+")

request_country <- function(iso3, mode, start, end) {
  if (!is.character(iso3) || length(iso3) != 1 || is.na(iso3) ||
      !grepl("^[A-Za-z]{3}$", trimws(iso3))) stop("Use an ISO3 code such as PHL.")
  iso3 <- toupper(trimws(iso3))
  if (!iso3 %in% DSIR::who_countries$iso3) stop("Unknown code. Check DSIR::who_countries.")
  if (!identical(mode, "live") && !identical(mode, "offline")) stop("Use offline or live.")
  world <- mode == "offline" && !iso3 %in% countries$iso3
  # The upstream live-mode lookup reads DSIR's local country table only.
  req <- profile_request(iso3, if (world) "live" else mode, start, end)
  req$world <- world
  req$mode <- mode
  req$bundled <- mode == "offline"
  if (min(req$years) < 1990 || max(req$years) > min(2029L, as.integer(format(Sys.Date(), "%Y"))))
    stop("Choose years from 1990 to the current year, before 2030.")
  if (mode == "offline" && !all(req$years %in% 2015:2025))
    stop("Bundled data cover 2015 through 2025 only.")
  req
}

make_profile <- function(req, grid) {
  stopifnot(nrow(grid) == 5L * length(req$years), !anyDuplicated(grid[c("id", "year")]),
            all(grid$iso3 == req$code), all(grid$id %in% ids), all(grid$year %in% req$years))
  series <- lapply(ids, function(id) {
    d <- grid[grid$id == id & !is.na(grid$value_num), , drop = FALSE]
    d[order(d$year), , drop = FALSE]
  })
  years <- lapply(series, function(d) d$year)
  latest <- function(x) if (length(x)) max(x) else NA_integer_
  list(grid = grid, series = series, request = req,
    last = vapply(years, latest, numeric(1)), common = latest(Reduce(intersect, years)))
}

load_country <- function(req) {
  if (isTRUE(req$world)) {
    grid <- world_rows(req$code, min(req$years), max(req$years))
  } else if (req$bundled) {
    grid <- read_snapshot(req)
    grid$age_code <- ifelse(is.na(grid$value_num), NA_character_,
      ifelse(grid$id == ids[1], "Y02", ifelse(grid$id == ids[2], "M12T23", "")))
  } else {
    grid <- fetch_profile(req)
  }
  make_profile(req, grid)
}

# Work from point estimates. Bounds describe the source series, not fitted trends.
target_row <- function(x, i) {
  stopifnot(i %in% 1:2, !anyDuplicated(x$year))
  x <- x[order(x$year), , drop = FALSE]
  x <- x[!is.na(x$value_num), , drop = FALSE]
  if (any(!is.finite(x$value_num) | x$value_num < 0) || anyNA(x$year) ||
      any(x$year >= 2030)) stop("Invalid mortality observations.")
  cap <- goal[i]
  n <- nrow(x)
  first <- if (n) x$year[1] else NA_integer_
  last <- if (n) x$year[n] else NA_integer_
  now <- if (n) x$value_num[n] else NA_real_
  trend <- endpoint <- required <- path <- NA_real_
  if (n >= 2 && all(x$value_num > 0)) {
    trend <- DSIR::aarr(x$year, x$value_num, method = "regression", na.rm = FALSE)
    endpoint <- DSIR::aarr(x$year, x$value_num, method = "endpoint", na.rm = FALSE)
    path <- now * (1 - trend) ^ (2030 - last)
    if (!is.finite(path)) path <- NA_real_
  }
  if (n) required <- if (now <= cap) 0 else 1 - (cap / now) ^ (1 / (2030 - last))
  position <- function(value) {
    if (is.na(value)) "Unavailable" else if (value <= cap) "At or below" else "Above"
  }
  data.frame(sdg = goal.ids[i], indicator = specs[[i + 2]]$title,
    observed_years = n, first_year = first, latest_year = last, latest_rate = now,
    target_2030 = cap, difference_from_target = now - cap,
    current_position = position(now), annual_reduction_pct = 100 * trend,
    endpoint_reduction_pct = 100 * endpoint,
    opposite_directions = trend * endpoint < 0, required_reduction_pct = 100 * required,
    scenario_2030 = path, scenario_position = position(path), stringsAsFactors = FALSE)
}

target_table <- function(p) {
  do.call(rbind, lapply(1:2, function(i) target_row(p$series[[i + 2]], i)))
}

# Distinguish a completed empty query from an incomplete or unrecognized age series.
age_result <- function(status, detail, retrieved = NA_character_) {
  list(status = status, detail = detail, retrieved = retrieved)
}

life_estimates <- function(mx) {
  if (!is.numeric(mx) || length(mx) != length(life.ages) || any(!is.finite(mx)) ||
      any(mx < 0) || tail(mx, 1) <= 0) stop("The age schedule is incomplete or invalid.")
  tab <- DSIR::life_table(life.ages, mx, sex = "total")
  if (any(!is.finite(tab$lx)) || any(diff(tab$lx) > 0) ||
      any(tab$qx < 0 | tab$qx > 1) || !is.finite(tab$ex[1])) stop("Check the life table.")
  # Match 5–9 to 85+ exactly. No invented exposure split for the two youngest groups.
  keep <- life.ages >= 5
  std <- DSIR::who_std_pop
  wi <- match(life.ages[keep], std$age_start)
  if (anyNA(wi) || anyDuplicated(wi) || !identical(as.character(std$age_group[wi]),
      gsub("–", "-", life.groups[keep], fixed = TRUE))) stop("Standard age groups differ.")
  w <- std$std_million[wi]
  expected <- mx[keep] * w
  asr <- DSIR::age_standardize(count = expected, pop = w, stdpop = w, per = 1e5,
                                na.rm = FALSE, ci = FALSE)
  stopifnot(isTRUE(all.equal(asr, 1e5 * weighted.mean(mx[keep], w), tolerance = 1e-10)))
  list(table = as.data.frame(tab), asr = asr, e0 = tab$ex[1])
}

parse_age <- function(x, meta, req) {
  stamp <- as.character(meta$sources$retrieved_at)
  if (length(stamp) != 1 || is.na(stamp) || !nzchar(stamp) ||
      !isTRUE(meta$result$complete) || !isTRUE(meta$result$rows == nrow(x)) ||
      !isTRUE(meta$sources$backend == "legacy") ||
      !isTRUE(meta$sources$retrieval_status == "live") ||
      !identical(meta$result$status, if (nrow(x)) "success" else "empty"))
    stop("Age request did not complete.")
  if (!nrow(x)) return(age_result("empty", "The service returned no age schedule for this selection.", stamp))
  needed <- c("id", "iso3", "dim1", "dim2", "dim3", "year", "value_num", "dim1_type",
              "dim2_type", "time_type", "spatial_type", "provider")
  if (!all(needed %in% names(x)) || !isTRUE(all(x$id == life.code & x$iso3 == req$code &
      x$year %in% req$years & x$spatial_type == "COUNTRY" & x$time_type == "YEAR" &
      x$provider == "legacy" & x$dim1 == "SEX_BTSX" & x$dim1_type == "SEX" &
      x$dim2_type == "AGEGROUP" & is.na(x$dim3)))) stop("Age query dimensions changed.")
  latest <- max(x$year)
  d <- x[x$year == latest, , drop = FALSE]
  if (anyDuplicated(d$dim2) || !setequal(d$dim2, life.keys) || anyNA(d$value_num))
    return(age_result("incomplete", paste("The latest returned year", latest,
      "does not have one rate in each required age band. No earlier year was substituted."), stamp))
  mx <- d$value_num[match(life.keys, d$dim2)]
  c(age_result("ok", "Complete schedule for both sexes.", stamp), list(year = latest),
    life_estimates(mx))
}

get_age <- function(req) {
  if (req$mode == "offline")
    return(age_result("offline", "The offline extract has child mortality probabilities only. A live run can also request age-specific death rates."))
  tryCatch({
    x <- DSIR::gho_data(life.code, "country", area = req$code, year_from = min(req$years),
      year_to = max(req$years), dim1 = "SEX_BTSX", backend = "legacy",
      keep_dimensions = TRUE, keep_metadata = TRUE)
    parse_age(as.data.frame(x), DSIR::dsir_metadata(x), req)
  }, error = function(e) {
    message("Age schedule unavailable. ", conditionMessage(e))
    age_result("failed", "The age query or its validation failed. Retry before using this section. Coverage is unknown.")
  })
}

source_url <- function(req, id) {
  query <- sprintf("SpatialDimType eq 'COUNTRY' and SpatialDim eq '%s' and TimeDim ge %d and TimeDim le %d",
                   req$code, min(req$years), max(req$years))
  if (id == life.code) query <- paste0(query, " and Dim1 eq 'SEX_BTSX'")
  paste0("https://ghoapi.azureedge.net/api/", id, "?$filter=", utils::URLencode(query, reserved = TRUE))
}

evidence_table <- function(p) {
  req <- p$request
  g <- p$grid
  i <- match(g$id, ids)
  rows <- data.frame(iso3 = req$code, year = g$year,
    source_id = if (req$bundled) g$source_id else g$id,
    indicator = vapply(specs, function(s) s$title, "")[i],
    unit = vapply(specs, function(s) s$unit, "")[i],
    selection = vapply(specs, function(s) s$selection, "")[i],
    age_code = if ("age_code" %in% names(g)) g$age_code else NA_character_,
    source_status = g$status,
    estimate = g$value_num, low = g$low, high = g$high,
    availability = ifelse(is.na(g$value_num), "missing", "available"),
    retrieved_utc = g$retrieved_at,
    provider = if (req$bundled) g$provider else paste("WHO GHO legacy", vapply(specs, function(s) s$producer, "")[i]),
    source_url = if (req$bundled) g$data_url else vapply(ids, function(id) source_url(req, id), "")[i],
    note = if (req$bundled) g$note else NA_character_,
    terms = if (req$bundled) g$licence_url else "https://www.who.int/about/policies/publishing/data-policy/terms-and-conditions",
    stringsAsFactors = FALSE)
  rows
}

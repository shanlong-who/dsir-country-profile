# Optional provider coverage check. Run from profile/ in a temporary working copy.
# Set DSIR_WORLD_CHECK to true to permit six public queries and local test output.
library(DSIR)
library(xml2)
source("R/produce.R", encoding = "UTF-8")
if (Sys.getenv("DSIR_WORLD_CHECK") != "true") stop("Opt in to the public data check first.")
check_bundle()
cache <- Sys.getenv("DSIR_WORLD_INPUTS", unset = tempfile("country-inputs-"))
if (!dir.exists(cache)) dir.create(cache)
country.codes <- sort(who_countries$iso3)
stopifnot(!anyDuplicated(country.codes))
keys <- c(ids, life.code)
items <- lapply(keys, function(id) {
  file <- file.path(cache, paste0(id, ".rds"))
  if (!file.exists(file)) {
    is.age <- id == life.code
    x <- gho_data(id, "country", year_from = if (is.age) 2021 else 2015,
                  year_to = if (is.age) 2021 else 2025, backend = "legacy",
                  dim1 = if (is.age) "SEX_BTSX" else NULL,
                  keep_dimensions = TRUE, keep_metadata = TRUE)
    stopifnot(isTRUE(dsir_metadata(x)$result$complete), nrow(x) > 0)
    saveRDS(x, file)
  }
  x <- readRDS(file)
  meta <- dsir_metadata(x)
  stopifnot(isTRUE(meta$result$complete), meta$result$status == "success",
            meta$result$rows == nrow(x), all(x$id == id))
  list(by.country = split(as.data.frame(x), x$iso3), blank = as.data.frame(x)[0, ], meta = meta)
})
# Replay a verified national subset of each public query. This exercises the
# selection and report logic separately from individual-country HTTP requests.
subset_for <- function(k, code) {
  ob <- items[[k]]
  rows <- ob$by.country[[code]]
  if (is.null(rows)) rows <- ob$blank
  meta <- ob$meta
  meta$result$rows <- nrow(rows)
  meta$result$status <- if (nrow(rows)) "success" else "empty"
  list(rows = rows, meta = meta)
}
out <- tempfile("country-check-")
dir.create(out)
check_code <- function(code) {
  req <- request_country(code, "live", 2015, 2025)
  grid <- do.call(rbind, lapply(1:5, function(k) {
    zz <- subset_for(k, code)
    national_rows(zz$rows, zz$meta, specs[[k]], req)
  }))
  p <- make_profile(req, grid)
  series <- p$series
  zz <- subset_for(6, code)
  a <- parse_age(zz$rows, zz$meta, req)
  t <- target_table(p)
  stopifnot(nrow(grid) == 55, !anyDuplicated(grid[c("id","year")]), nrow(t) == 2)
  for (i in 1:2) {
    d <- series[[i + 2]]
    if (nrow(d) >= 2 && all(d$value_num > 0)) {
      b <- cov(d$year, log(d$value_num)) / var(d$year)
      val <- tail(d$value_num, 1)
      n <- 2030 - max(d$year)
      stopifnot(abs(t$annual_reduction_pct[i] + 100 * expm1(b)) < 1e-7,
                abs(t$scenario_2030[i] - val * exp(b * n)) < 1e-7,
                abs(val * (1 - t$required_reduction_pct[i] / 100)^n - min(val, goal[i])) < 1e-7)
    }
  }
  if (a$status == "ok") {
    life <- a$table
    stopifnot(nrow(life) == 19, abs(sum(life$dx) - 1e5) < 1e-5,
      abs(sum(life$Lx) / 1e5 - a$e0) < 1e-7,
      abs(weighted.mean(life$mx[3:19], who_std_pop$weight[2:18]) * 1e5 - a$asr) < 1e-6)
  }
  folder <- file.path(out, code)
  write_reports(p, a, folder)
  files <- list.files(folder, pattern = "html$", full.names = TRUE)
  stopifnot(length(files) == 4)
  for (file in files) {
    doc <- read_html(file, encoding = "UTF-8")
    title <- xml_text(xml_find_first(doc, "//title"))
    stopifnot(grepl(req$country$name_short, title, fixed = TRUE),
              !grepl("{{", xml_text(xml_find_first(doc, "//body")), fixed = TRUE))
  }
  c(setNames(vapply(series, nrow, integer(1)), ids), age_ok = as.integer(a$status == "ok"))
}
checks <- lapply(country.codes, function(code) {
  tryCatch(check_code(code), error = function(e) {
    message("Check failed for ", code, " · ", conditionMessage(e))
    rep(NA_integer_, length(keys))
  })
})
m <- do.call(rbind, checks)
print(colSums(m > 0, na.rm = TRUE))
stopifnot(!anyNA(m))
cat("Validated", nrow(m), "country sets over 2015–2025, age schedules for 2021 only.\n")

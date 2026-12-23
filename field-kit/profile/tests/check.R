# Exhaustive offline report tests. Run in a fresh working copy of profile/.
library(DSIR)
library(xml2)
library(jsonlite)
source("R/produce.R", encoding = "UTF-8")
check_bundle()
fails <- function(expr) inherits(try(force(expr), silent = TRUE), "try-error")
stopifnot(fails(request_country("XYZ", "live", 2015, 2024)),
          fails(request_country("../", "offline", 2015, 2024)),
          fails(request_country("PHL", "online", 2015, 2024)),
          fails(request_country("LAO", "offline", 2015.5, 2021)),
          fails(request_country("THA", "offline", 2014, 2024)),
          fails(request_country("PHL", "offline", 2021, 2020)),
          fails(request_country("LAO", "offline", 2015, 2026)))
tr <- function(x, yrs = seq_along(x) + 2010) target_row(data.frame(year = yrs, value_num = x), 1)
stopifnot(tr(c(25,25))$required_reduction_pct == 0,
          tr(25.000001)$current_position == "Above",
          tr(25)$current_position == "At or below",
          is.na(tr(c(1,0,3))$scenario_2030), is.na(tr(NA_real_)$latest_year),
          is.na(tr(22)$annual_reduction_pct), tr(c(12,13))$annual_reduction_pct < 0,
          abs(tr(c(25, NA, 16))$annual_reduction_pct - 20) < 1e-8,
          fails(tr(c(12,13), c(2020,2020))), fails(tr(-1)))
test.age <- c(0.02, 0.001, exp(seq(log(.0003), log(.19), length.out = 17)))
standard <- DSIR::who_std_pop$weight[-1]
sim <- life_estimates(test.age)
stopifnot(abs(sim$asr - 1e5 * sum(standard * test.age[-(1:2)]) / sum(standard)) < 1e-6,
          abs(sum(sim$table$dx) - 1e5) < 1e-6,
          abs(sum(sim$table$Lx) / 1e5 - sim$e0) < 1e-7,
          fails(life_estimates(test.age[-3])), fails(life_estimates(c(test.age[-19], 0))))
req <- request_country("phl", "live", 2015, 2025)
meta <- list(sources = list(retrieved_at = "2026-01-01T00:00:00Z", backend = "legacy",
  retrieval_status = "live"), result = list(complete = TRUE, rows = 0L, status = "empty"))
stopifnot(parse_age(data.frame(), meta, req)$status == "empty")
meta$result$complete <- FALSE
stopifnot(fails(parse_age(data.frame(), meta, req)),
          fails(national_rows(data.frame(), meta, specs[[1]], req)))
meta$result <- list(complete = TRUE, rows = 19L, status = "success")
z <- data.frame(id = life.code, iso3 = "PHL", year = 2021, spatial_type = "COUNTRY",
      time_type = "YEAR", dim1 = "SEX_BTSX", dim2 = life.keys, dim3 = NA_character_,
      value_num = test.age, dim1_type = "SEX", dim2_type = "AGEGROUP", provider = "legacy")
stopifnot(parse_age(z[19:1, ], meta, req)$status == "ok")
z$dim2[19] <- z$dim2[1]
stopifnot(parse_age(z, meta, req)$status == "incomplete")
z$dim1[10] <- "SEX_FMLE"
stopifnot(fails(parse_age(z, meta, req)))
# Look for distribution-wide changes in values, bounds, ages and source notes.
all.codes <- sort(who_countries$iso3, method = "radix")
dir.out <- Sys.getenv("DSIR_OFFLINE_REPORTS", unset = tempfile("reports-"))
stopifnot(!file.exists(dir.out), dir.create(dir.out, recursive = TRUE))
check_country <- function(iso) {
  req <- request_country(iso, "offline", 2015, 2025)
  p <- load_country(req)
  x <- world_rows(iso, 2015, 2025)
  stopifnot(nrow(x) == 55L, identical(p$grid$year, x$year), identical(p$grid$id, x$id))
  for (k in c("value_num", "low", "high"))
    stopifnot(isTRUE(all.equal(p$grid[[k]], x[[k]], tolerance = 1e-10)))
  t <- target_table(p)
  for (i in 1:2) {
    d <- x[x$source_id == offline.ids[i+2] & !is.na(x$value_num), ]
    b <- cov(d$year, log(d$value_num)) / var(d$year)
    r <- tail(d$value_num, 1)
    n <- 2030 - max(d$year)
    stopifnot(abs(t$annual_reduction_pct[i] + 100 * expm1(b)) < 1e-8,
              abs(t$scenario_2030[i] - r * exp(b * n)) < 1e-7,
              abs(r * (1 - t$required_reduction_pct[i] / 100)^n - min(r, goal[i])) < 1e-7)
  }
  changed <- different_schedule(p$series[[1]])
  folder <- file.path(dir.out, iso)
  index <- write_reports(p, get_age(req), folder)
  info <- read_json(file.path(folder, "record.json"))
  stopifnot(info$available == sum(!is.na(x$value_num)), info$mode == "offline",
            info$country == iso, info$age$status == "offline",
            info$observations_sha256 == snapshot_hash(file.path(folder, "observations.csv")),
            info$targets_sha256 == snapshot_hash(file.path(folder, "targets.csv")))
  html <- list.files(folder, pattern = "html$", full.names = TRUE)
  stopifnot(length(html) == 4)
  for (file in html) {
    page <- read_html(file, encoding = "UTF-8")
    title <- xml_text(xml_find_first(page, "//title"))
    body <- xml_text(xml_find_first(page, "//body"))
    stopifnot(grepl(req$country$name_short, title, fixed = TRUE), !grepl("{{", body, fixed = TRUE),
       length(xml_find_all(page, "//style")) > 0, !grepl("NaN|undefined|\\bInf\\b", body))
    if (basename(file) == "health.html") {
      stopifnot(grepl("changing MCV2 age", body, fixed = TRUE) == changed)
      if (changed) stopifnot(grepl("Age changed", body, fixed = TRUE))
    }
    if (basename(file) != "health.html" && length(country_notes(p)))
      stopifnot(grepl(substr(country_notes(p)[1], 1, 24), body, fixed = TRUE))
    links <- xml_attr(xml_find_all(page, "//a[@href]"), "href")
    local <- links[!grepl("^https://|^#", links)]
    stopifnot(all(file.exists(file.path(folder, local))))
  }
  c(n = sum(!is.na(x$value_num)), gaps = sum(is.na(x$value_num)), changes = as.integer(changed))
}
result <- t(vapply(all.codes, check_country, numeric(3)))
sums <- colSums(result)
print(sums)
stopifnot(identical(as.numeric(sums), c(9877, 793, 39)))
stopifnot(is.na(load_country(request_country("PRK", "offline", 2015, 2025))$common))
for (code in c("PHL", "CAF", "COK")) {
  p <- load_country(request_country(code, "offline", 2025, 2025))
  stopifnot(all(is.na(target_table(p)$scenario_2030)))
  d <- tempfile("single-")
  write_reports(p, get_age(p$request), d)
  stopifnot(fails(write_reports(p, get_age(p$request), d)))
}
cat(nrow(result), "offline country sets passed with DSIR", as.character(packageVersion("DSIR")), "\n")

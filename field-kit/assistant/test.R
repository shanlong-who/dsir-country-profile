# Run from a fresh kit's assistant directory. Tests use a new temporary directory.
source("build.R")
work <- tempfile("dsir-assistant-")
stopifnot(dir.create(work))

reject <- function(expr, contains = NULL) {
  outcome <- tryCatch({force(expr); NULL}, error = function(e) conditionMessage(e))
  stopifnot(!is.null(outcome))
  if (!is.null(contains)) stopifnot(grepl(contains, outcome, fixed = TRUE))
  invisible(TRUE)
}

standard <- "DSIR1 offline PHL u5mr 2015 2024"
bad <- c("", "DSIR1", "DSIR1 offline phl u5mr 2015 2024",
         "DSIR1 offline PHL u5mr 2024 2015", "DSIR1 offline PHL u5mr 2014 2024",
         "DSIR1 offline PHL u5mr 2015 2026", "DSIR1 offline PHL u5mr-f 2015 2024",
         "DSIR1 offline ZZZ u5mr 2015 2024", "DSIR1 offline THA u5mr 1994 1995",
         "DSIR1 offline PHL u5mr 2015.0 2024", "DSIR1 offline PHL mortality 2015 2024",
         "DSIR1 auto PHL u5mr 2015 2024", "DSIR1 offline PHL/LAO u5mr 2015 2024",
         "DSIR1 ghe PHL deaths 1999 2021", "DSIR1 ghe PHL deaths 2000 2024",
         "DSIR1 ghe PHL u5mr 2021 2021", "DSIR1 gho PHL deaths 2021 2021",
         "DSIR1 sdg PHL nmr 2021 2021", "DSIR1 sdg PHL u5mr 1980 2021",
         "DSIR1 sdg PHL u5mr 1990 2099", "DSIR1 gho ZZZ u5mr 2000 2024",
         "DSIR1 gho PHL u5mr 1990 2000 --live", "DSIR1 offline ../ u5mr 2015 2024",
         paste0(standard, " "), paste0(" ", standard), paste0(standard, "\n"),
         paste0(standard, "\n", standard), paste0(standard, " # extra"),
         paste0(standard, " | extra"), paste0(standard, " <tag>"), NA_character_)
for (entry in bad) reject(parse_request(entry))
reject(parse_request(c(standard, standard)))
reject(parse_request(list(standard)))
input <- file.path(work, "line.txt")
bytes <- charToRaw(standard)
writeBin(c(as.raw(c(239, 187, 191)), bytes, as.raw(c(13, 10))), input)
stopifnot(identical(read_request(input), standard))
for (failure in list(c(bytes, as.raw(0), bytes), c(bytes, as.raw(c(10, 10))),
                     c(bytes, as.raw(127)), rep(bytes, 3), raw(0))) {
  writeBin(failure, input)
  reject(read_request(input))
}
cases <- read.csv("cases.csv", colClasses = "character", na.strings = "")
stopifnot(nrow(cases) == 24L, !anyDuplicated(cases$case_id),
          all(is.na(cases$request) == cases$action %in% c("clarify", "decline")))
for (i in which(!is.na(cases$request))) {
  line <- cases$request[i]
  q <- parse_request(line)
  if (cases$action[i] == "live") {
    reject(answer_request(line), "Network access is off")
    reject(fetch_live(q, 1), "Network access is off")
  } else stopifnot(answer_request(line)$request$line == line)
}
message(length(bad) + 2L, " invalid request forms, five byte-level rejections and 24 routing fixtures passed.")

# Independently compare all browser-ready results against the source CSVs.
results <- suppressMessages(build_examples(work))
reject(build_examples(work), "fresh output folder")
evidence <- readLines(file.path(work, "evidence.txt"), encoding = "UTF-8")
lines <- grep("^[A-Z]{3}\\|", evidence, value = TRUE)
stopifnot(length(lines) == 220L, !anyDuplicated(lines))
table <- read.table(text = lines, sep = "|", na.strings = "NA",
                    col.names = c("iso", "key", "year", "value", "low", "high"))
observed <- 0L
for (id in names(results)) {
  res <- results[[id]]
  q <- res$request
  path <- file.path(work, "library", id)
  file <- file.path("../profile/data/example", paste0(q$iso, ".csv"))
  expected <- read.csv(file, stringsAsFactors = FALSE)
  expected <- expected[expected$source_id == offline.keys[[q$key]], ]
  expected <- expected[order(expected$year), ]
  actual <- read.csv(file.path(path, "data.csv"))
  p <- jsonlite::read_json(file.path(path, "provenance.json"), simplifyVector = TRUE)
  compact <- table[table$iso == q$iso & table$key == q$key, ]
  stopifnot(nrow(actual) == 11L, all(actual$year == 2015:2025),
            identical(expected$year, actual$year), identical(expected$iso3, actual$iso3),
            identical(expected$source_id, actual$source_id),
            isTRUE(all.equal(as.numeric(expected$estimate), as.numeric(actual$estimate))),
            isTRUE(all.equal(as.numeric(expected$low), as.numeric(actual$lower))),
            isTRUE(all.equal(as.numeric(expected$high), as.numeric(actual$upper))),
            all(actual$available == !is.na(expected$estimate)),
            p$source$source_id == expected$source_id[1],
            p$source$retrieved_at == expected$accessed_utc[1],
            p$source$file_sha256 == digest(file = file, algo = "sha256"),
            p$csv_sha256 == digest(file = file.path(path, "data.csv"), algo = "sha256"),
            p$script_sha256 == digest(file = file.path(path, "reproduce.R"), algo = "sha256"),
            identical(compact$year, expected$year), nrow(compact) == 11L)
  for (column in c("value", "low", "high")) {
    source <- expected[[if (column == "value") "estimate" else column]]
    stopifnot(identical(is.na(compact[[column]]), is.na(source)),
              all(abs(source - compact[[column]]) <= 0.00501, na.rm = TRUE))
  }
  observed <- observed + sum(actual$available)
  html <- paste(readLines(file.path(path, "answer.html"), encoding = "UTF-8"), collapse = "\n")
  stopifnot(grepl("<head>", html, fixed = TRUE), grepl("<style>", html, fixed = TRUE),
            grepl(paste0("<pre><code>", q$line, "</code></pre>"), html, fixed = TRUE),
            !grepl("<script", html, fixed = TRUE),
            grepl("data:image/png;base64", html, fixed = TRUE) == any(actual$available),
            grepl("srcset=", html, fixed = TRUE) == any(actual$available))
}
stopifnot(length(results) == 20L, observed == 196L,
          any(grepl("not the official statistics", evidence, fixed = TRUE)),
          results[["PRK-tb"]]$provenance$coverage$status == "no estimates",
          results[["LAO-mcv2"]]$provenance$coverage$status == "partial coverage",
          is.na(results[["PHL-u5mr"]]$provenance$coverage$endpoint_change),
          results[["PHL-dtp3"]]$provenance$coverage$endpoint_change == -5,
          results[["VNM-mcv2"]]$grid$estimate[10] == 95)
ph <- answer_request(standard)
endpoints <- ph$grid$estimate[c(1, 10)]
manual <- 100 * (1 - (endpoints[2] / endpoints[1])^(1 / 9))
stopifnot(abs(ph$provenance$coverage$endpoint_annual_reduction_percent - manual) < 1e-10,
          round(manual, 6) == 0.572223, ph$provenance$coverage$years_with_values == 10L)
single <- answer_request("DSIR1 offline VNM mcv2 2024 2024")
stopifnot(is.na(single$provenance$coverage$endpoint_change))
suppressMessages(write_answer(single, file.path(work, "single")))
reject(write_answer(single, file.path(work, "single")), "fresh destination")
missing <- answer_request("DSIR1 offline LAO mcv2 2015 2015")
stopifnot(!missing$grid$available, is.na(missing$grid$estimate))
vacc <- parse_request("DSIR1 offline VNM mcv2 2020 2024")
selected <- offline_selection(vacc)
selected$data$age_code[1] <- "Y10"
changed <- assemble_answer(vacc, selected)
stopifnot(changed$provenance$coverage$age_group_changed,
          is.na(changed$provenance$coverage$endpoint_change),
          "age_code" %in% names(changed$grid))
suppressMessages(write_answer(changed, file.path(work, "changed")))
message("20 offline series, 220 rows, 196 estimates, 24 gaps, 21 answer pages and endpoint arithmetic passed.")

# Also check the complete national grid, including the four independently bundled files.
world <- read.csv("../profile/data/world.csv", fileEncoding = "UTF-8")
series <- split(world, paste(world$iso3, world$source_id))
countries <- DSIR::who_countries$iso3
stopifnot(length(countries) == 194L, length(series) == 970L)
count <- observed <- age.changes <- empty <- 0L
for (iso in countries) {
  for (key in names(offline.keys)) {
    res <- answer_request(paste("DSIR1 offline", iso, key, "2015 2025"))
    g <- res$grid
    expected <- series[[paste(iso, offline.keys[[key]])]]
    expected <- expected[order(expected$year), ]
    stopifnot(identical(g$iso3, expected$iso3),
              identical(g$source_id, expected$source_id),
              identical(g$year, expected$year),
              isTRUE(all.equal(g$estimate, expected$estimate)),
              isTRUE(all.equal(g$lower, expected$low)),
              isTRUE(all.equal(g$upper, expected$high)))
    if (key %in% c("mcv2", "dtp3")) {
      stopifnot(all(g$age_code[g$available] == expected$age_code[g$available]))
      if (length(unique(g$age_code[g$available])) > 1L) {
        stopifnot(res$provenance$coverage$age_group_changed,
                  is.na(res$provenance$coverage$endpoint_change))
        age.changes <- age.changes + 1L
      }
    }
    count <- count + nrow(g)
    observed <- observed + sum(g$available)
    empty <- empty + as.integer(!any(g$available))
  }
}
stopifnot(count == 10670L, observed == 9877L, age.changes == 39L, empty == 5L)
message("194 country codes, 970 series, 10,670 annual rows, 9,877 estimates and 39 age changes passed.")

# Synthetic metadata and rows model each API contract without storing any live data.
fixture_meta <- function(src, n, transport = if (n) "success" else "empty") {
  backend <- switch(src, gho = "legacy", ghe = "xmart", sdg = "unsdg")
  list(source = src, query = list(area = "PHL"),
       result = list(status = if (n) "success" else "empty", complete = TRUE, rows = n),
       sources = data.frame(backend = backend, retrieval_status = "live", complete = TRUE,
                            status = transport, retrieved_at = "2026-01-01T12:00:00Z"))
}
q <- parse_request("DSIR1 gho PHL u5mr 2022 2023")
base <- data.frame(source = "gho", iso3 = "PHL", id = "MDG_0000000007", year = 2022L,
                   value_num = c(10, 12, 14, 8), low = 5, high = 17, provider = "legacy",
                   spatial_type = "COUNTRY", time_type = "YEAR",
                   dim1 = c("SEX_BTSX", "SEX_FMLE", "SEX_MLE", "SEX_BTSX"),
                   dim2 = "AGEGROUP_YEARSUNDER5", dim1_type = "SEX", dim2_type = "AGEGROUP",
                   dim3 = c(rep("WEALTHQUINTILE_TOTL", 3), "WEALTHQUINTILE_WQ5"),
                   dim3_type = "WEALTHQUINTILE")
m <- fixture_meta("gho", 4)
stopifnot(identical(filter_live(q, base, m)$value_num, 10))
for (key in c("u5mr-f", "u5mr-m")) {
  test <- parse_request(paste("DSIR1 gho PHL", key, "2022 2023"))
  stopifnot(filter_live(test, base, m)$value_num == if (key == "u5mr-f") 12 else 14)
}
reject(filter_live(q, rbind(base, base[1, ]), fixture_meta("gho", 5)), "More than one")
reject(filter_live(q, base[-1, ], fixture_meta("gho", 3)), "population is absent")
reject(filter_live(q, transform(base, iso3 = "VNM"), m), "Unexpected")
reject(filter_live(q, transform(base, year = 2021L), m), "Unexpected")
reject(filter_live(q, transform(base, dim2_type = "OTHER"), m), "population is absent")
reject(filter_live(q, transform(base, provider = "xmart"), m), "Unexpected GHO")
failed <- m
failed$result$status <- "failed"
failed$result$complete <- FALSE
reject(filter_live(q, base, failed), "failed or is incomplete")
reject(filter_live(q, base, fixture_meta("gho", 2)), "failed or is incomplete")
wrong <- m
wrong$sources$retrieval_status <- "cache"
reject(filter_live(q, base, wrong), "do not agree")
stopifnot(nrow(filter_live(q, base[0, ], fixture_meta("gho", 0))) == 0L)
s <- parse_request("DSIR1 sdg PHL u5mr-f 2022 2023")
sdg <- data.frame(source = "sdg", iso3 = "PHL", id = "3.2.1", year = 2022L,
                  value_num = c(10, 12, 14), low = 5, high = 17, series = "SH_DYN_MORT",
                  dim_age = "<5Y", dim_sex = c("BOTHSEX", "FEMALE", "MALE"),
                  dim_reporting_type = "G", attr_units = "PER_1000_LIVE_BIRTHS",
                  data_source = "UN_IGME", indicator_codes = "3.2.1")
sm <- fixture_meta("sdg", 3)
stopifnot(filter_live(s, sdg, sm)$value_num == 12,
          nrow(filter_live(s, sdg[0, ], fixture_meta("sdg", 0, "success"))) == 0L)
reject(filter_live(s, transform(sdg, attr_units = "NUMBER"), sm), "units")
reject(filter_live(s, transform(sdg, series = "SH_DYN_MORTN"), sm), "series")
reject(filter_live(s, transform(sdg, dim_wealth = "Q1"), sm), "extra SDG dimension")
g <- parse_request("DSIR1 ghe PHL deaths 2021 2021")
ghe <- data.frame(source = "ghe", iso3 = "PHL", id = "0", year = 2021L,
                  value_num = 100, low = 95, high = 105, series = "deaths",
                  dim_sex = "TOTAL", dim_age = "TOTAL", unit = "deaths")
gm <- fixture_meta("ghe", 1)
stopifnot(filter_live(g, ghe, gm)$value_num == 100)
reject(filter_live(g, transform(ghe, dim_age = "Y40T44"), gm), "Unexpected GHE")
reject(filter_live(g, transform(ghe, unit = "death_rate"), gm), "Unexpected GHE")
bad.grid <- offline_selection(ph$request)
bad.grid$data$low[1] <- bad.grid$data$value_num[1] + 1
reject(assemble_answer(ph$request, bad.grid), "inconsistent")
bad.grid$data$value_num[1] <- -1
reject(assemble_answer(ph$request, bad.grid), "negative")
message("Synthetic source contracts, population filters, explicit empty results and failure handling passed.")

if (identical(Sys.getenv("DSIR_RUN_LIVE_TESTS"), "true")) {
  for (line in c("DSIR1 gho PHL u5mr 2022 2023",
                 "DSIR1 sdg PHL u5mr-f 2022 2023",
                 "DSIR1 ghe PHL deaths 2021 2021")) {
    result <- answer_request(line, allow.live = TRUE)
    stopifnot(result$provenance$source$selection_status == "success",
              all(result$grid$available), !anyDuplicated(result$grid$year))
    suppressMessages(write_answer(result, file.path(work, result$request$src)))
    message("Live public selection passed for ", result$request$src, ".")
  }
} else message("Optional live tests skipped. Set DSIR_RUN_LIVE_TESTS=true to include them.")
message("DSIR assistant checks passed.")

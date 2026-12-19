# Run from the project root. No network connection or DSIR installation is needed.
source("R/data.R")
source("tests/verify-public.R")
source("R/charts.R")
source("R/report.R")

must_fail <- function(expr, text) {
  message <- tryCatch({ force(expr); "" }, error = conditionMessage)
  stopifnot(grepl(text, message, fixed = TRUE))
}

stopifnot(!anyDuplicated(countries$iso3), length(ids) == 5,
          identical(profile_request(" lao ")$code, "LAO"))
must_fail(profile_request("XX"), "three-letter")
must_fail(profile_request("ZZZ"), "Unknown")
must_fail(profile_request("PHL", "auto"), "offline or live")
must_fail(profile_request("PHL", "offline", 2025, 2023), "ordered")
must_fail(profile_request("PHL", "offline", 2015.5, 2023), "ordered")
must_fail(load_profile(profile_request("VNM", "offline", 2014, 2019)), "does not cover")
must_fail(read_snapshot(profile_request("PHL"), tempfile()), "No offline snapshot")
must_fail(save_snapshot(profile_request("PHL", "live")), "already exists")
must_fail(national_rows(data.frame(), list(result = list(complete = FALSE)),
                        specs[[1]], profile_request("LAO")), "incomplete")

for (code in c("PHL", "LAO", "VNM", "PRK")) {
  p <- load_profile(profile_request(code))
  stopifnot(nrow(p$grid) == 55, nchar(country_map(code)) > 100L,
            sum(!is.na(p$grid$value_num)) == c(PHL = 52, LAO = 50, VNM = 52, PRK = 42)[code],
            identical(p$last[1:4], c(2025, 2025, 2024, 2024)))
  stopifnot(sum(is.finite(p$grid$low)) == 20,
            sum(is.finite(p$grid$high)) == 20,
            !grepl("ghoapi", source_tables(p)),
            grepl("SH.TBS.INCD", source_tables(p), fixed = TRUE))
  if (code == "LAO") stopifnot(p$series[[1]]$year[1] == 2017, p$series[[1]]$value_num[1] == 0)
  if (code == "PRK") {
    stopifnot(is.na(p$common), is.na(p$last[5]), nrow(p$series[[5]]) == 0,
              grepl("No estimate", chart(p, 5, "TB")), grepl("unavailable", tb_text(p$series[[5]])))
  } else {
    stopifnot(p$common == 2024, p$last[5] == 2024)
  }
}

p <- load_profile(profile_request("VNM", "offline", 2025, 2025))
stopifnot(is.na(p$common), nrow(p$grid) == 5, is.na(p$last[3]),
          !grepl("NaN|Inf", summary_table(p, p$last)),
          !grepl("NaN|Inf", chart(p, 1:2, "Coverage")))
d <- p$series[[1]]
d$value_num <- 0
stopifnot(check_series(d, ids[1], "VNM", 2025), fmt(0, 1) == "0", fmt(NA_real_, 1) == "—")
must_fail(check_series(rbind(d, d), ids[1], "VNM", 2025), "keys")
must_fail(check_series(transform(d, value_num = 101), ids[1], "VNM", 2025), "coverage")
must_fail(check_series(transform(d, low = 1, high = 2), ids[1], "VNM", 2025), "bounds")
stopifnot(length(runs(c(2015, 2016, 2018, 2019))) == 2)
d <- data.frame(year = c(2015, 2016, 2018, 2019), value_num = rep(0, 4))
svg <- spark(1, d, 2015:2019)
stopifnot(!grepl("NaN|Inf", svg), length(gregexpr("<polyline", svg)[[1]]) == 2L)
bad <- tempfile()
dir.create(bad)
file.copy(c("data/example/PHL.csv", "data/example/PHL.csv.sha256"), bad)
cat("corruption", file = file.path(bad, "PHL.csv"), append = TRUE)
must_fail(read_snapshot(profile_request("PHL"), bad), "checksum")
stopifnot(!"DSIR" %in% loadedNamespaces())
message("Offline profile checks passed.")

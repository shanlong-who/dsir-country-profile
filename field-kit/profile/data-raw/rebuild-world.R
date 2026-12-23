# Run from profile/ with two directory arguments. Verify exact source bytes before use.
library(DSIR)
library(digest)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("Usage: Rscript data-raw/rebuild-world.R INPUT NEW_OUTPUT")
input <- args[1]
out <- args[2]
if (file.exists(out)) stop("Choose an unused output folder.")
register <- read.csv("data/sources.csv", fileEncoding = "UTF-8", stringsAsFactors = FALSE)
register$data_url <- sub("PHL+LAO+VNM+PRK", "", register$data_url, fixed = TRUE)
register$sha256[1:2] <- "2e92da1313828e1f9a3714b34ac593323f166bee480a6538d2fc2792ed3fd65c"
register$sha256[3:4] <- "bc6e03e59279cc38ef1053052b621a78c08f4dbdb09cd78dcab4ea4edd9e5468"
register$accessed_utc[1:2] <- "2026-12-23T13:01:09Z"
register$accessed_utc[3:4] <- "2026-12-23T13:01:13Z"
register$unit[1] <- "MCV2, percent, locally recommended age in age_code"
register$change_note <- "National selection for 194 DSIR codes. Annual grid, 2015-2025. Names standardized. Missing observations retained without imputation. UNICEF vaccine age codes and UN IGME country notes preserved."
files <- file.path(input, register$file)
for (i in seq_along(files)) {
  if (!file.exists(files[i]) || digest(file = files[i], algo = "sha256") != register$sha256[i])
    stop("Input version mismatch for ", register$file[i], ". Review new editions before rebuilding.")
}
codes <- sort(DSIR::who_countries$iso3, method = "radix")
keys <- register$source_id
stopifnot(length(codes) == 194, !anyDuplicated(codes),
  identical(keys, c("IM_MCV2", "IM_DTP3", "CME_MRY0T4", "CME_MRM0", "SH.TBS.INCD")))
im <- subset(read.csv(files[1], fileEncoding = "UTF-8"), REF_AREA %in% codes)
cm <- subset(read.csv(files[3], fileEncoding = "UTF-8"), REF_AREA %in% codes &
    SEX == "_T" & WEALTH_QUINTILE == "_T" & DATA_SOURCE == "UN_IGME")
stopifnot(all(im$INDICATOR %in% keys[1:2]), all(im$VACCINE == sub("^IM_", "", im$INDICATOR)),
  all(im$UNIT_MULTIPLIER == 0), all(im$UNIT_MEASURE == "PCNT"), all(im$OBS_STATUS == "E"),
  all(is.na(im$OBS_CONF)), all(is.na(im$SERIES_FOOTNOTE)), all(is.na(im$OBS_FOOTNOTE)),
  all(im$AGE[im$INDICATOR == "IM_DTP3"] == "M12T23"), all(nzchar(im$AGE)),
  all(im$OBS_VALUE >= 0 & im$OBS_VALUE <= 100),
  all(im$DATA_SOURCE == "WHO/UNICEF estimates of national immunization coverage, 2025 revision"),
  all(cm$INDICATOR %in% keys[3:4]), nrow(cm) == 194 * 2 * 10,
  all(cm$UNIT_MEASURE == "D_PER_1000_B"), all(cm$OBS_STATUS == "A"),
  all(cm$LOWER_BOUND <= cm$OBS_VALUE & cm$UPPER_BOUND >= cm$OBS_VALUE))
member <- grep("^API_SH[.]TBS[.]INCD.*[.]csv$", unzip(files[5], list = TRUE)$Name, value = TRUE)
stopifnot(length(member) == 1)
wdi <- read.csv(unz(files[5], member), skip = 4, check.names = FALSE)
wdi <- wdi[wdi[["Country Code"]] %in% codes, ]
stopifnot(all(wdi[["Indicator Code"]] == keys[5]), nrow(wdi) == 192,
          setequal(setdiff(codes, wdi[["Country Code"]]), c("COK", "NIU")))
observations <- rbind(
  data.frame(iso3 = im$REF_AREA, source_id = im$INDICATOR, year = im$TIME_PERIOD,
    estimate = im$OBS_VALUE, low = NA_real_, high = NA_real_, note = "", status = im$OBS_STATUS,
    age_code = im$AGE),
  data.frame(iso3 = cm$REF_AREA, source_id = cm$INDICATOR, year = cm$TIME_PERIOD,
    estimate = cm$OBS_VALUE, low = cm$LOWER_BOUND, high = cm$UPPER_BOUND,
    note = cm$COUNTRY_NOTES, status = cm$OBS_STATUS, age_code = ""),
  do.call(rbind, lapply(2015:2025, function(y)
    data.frame(iso3 = wdi[["Country Code"]], source_id = keys[5], year = y,
      estimate = wdi[[as.character(y)]], low = NA_real_, high = NA_real_,
      note = "", status = "", age_code = ""))))
key <- c("iso3", "source_id", "year")
stopifnot(!anyDuplicated(observations[key]), all(observations$year %in% 2015:2025))
grid <- expand.grid(iso3 = codes, source_id = keys, year = 2015:2025, stringsAsFactors = FALSE)
d <- merge(grid, observations, by = key, all.x = TRUE, sort = FALSE)
d <- d[order(match(d$iso3, codes), match(d$source_id, keys), d$year), ]
d$availability <- ifelse(is.na(d$estimate), "missing", "available")
stopifnot(nrow(d) == 10670, all(d$estimate >= 0, na.rm = TRUE))
for (iso in c("PHL", "LAO", "VNM", "PRK")) {
  x <- read.csv(file.path("data/example", paste0(iso, ".csv")), fileEncoding = "UTF-8",
                colClasses = c(note = "character"))
  y <- d[d$iso3 == iso, ]
  for (field in c(key, "estimate", "low", "high", "note", "availability")) {
    stopifnot(isTRUE(all.equal(x[[field]], y[[field]], tolerance = 1e-11)))
  }
}
stopifnot(dir.create(out, recursive = TRUE))
save_verified <- function(data, filename) {
  path <- file.path(out, filename)
  options.orig <- options(digits = 15, scipen = 0, OutDec = ".")
  on.exit(options(options.orig))
  stream <- file(path, open = "wb")
  write.table(data, stream, sep = ",", row.names = FALSE, col.names = TRUE,
              qmethod = "double", eol = "\n", na = "NA")
  close(stream)
  writeLines(digest(file = path, algo = "sha256"), paste0(path, ".sha256"))
}
save_verified(d, "world.csv")
save_verified(register, "world-sources.csv")
print(table(d$source_id, d$availability))
cat("Matched all four original examples, including gaps and source bounds.\n")

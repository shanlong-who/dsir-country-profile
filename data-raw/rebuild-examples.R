# Reconstruct the public examples from verified source files.
library(digest)
args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2L) stop("Usage: Rscript data-raw/rebuild-examples.R INPUT_FOLDER NEW_OUTPUT_FOLDER")
input <- args[1]
out <- args[2]
if (file.exists(out)) stop("Use a fresh output folder")
registry <- read.csv("data/sources.csv", stringsAsFactors = FALSE)
codes <- c("PHL", "LAO", "VNM", "PRK")
series <- c("IM_MCV2", "IM_DTP3", "CME_MRY0T4", "CME_MRM0", "SH.TBS.INCD")
for (i in seq_len(nrow(registry))) {
  record <- registry[i, ]
  file <- file.path(input, record$file)
  if (!file.exists(file)) stop("Missing source file ", file)
  if (!identical(digest(file = file, algo = "sha256"), record$sha256)) {
    stop("Source version changed. Verify rights and numbers before accepting ", file)
  }
}
im <- read.csv(file.path(input, "im.csv"), stringsAsFactors = FALSE)
cm <- read.csv(file.path(input, "cme.csv"), stringsAsFactors = FALSE)
stopifnot(all(im$UNIT_MEASURE == "PCNT"), all(im$UNIT_MULTIPLIER == 0),
          all(im$INDICATOR %in% series[1:2]),
          all(im$AGE == ifelse(im$INDICATOR == "IM_MCV2", "Y02", "M12T23")),
          all(im$VACCINE == sub("^IM_", "", im$INDICATOR)),
          all(im$OBS_VALUE >= 0 & im$OBS_VALUE <= 100))
cm <- subset(cm, SEX == "_T" & WEALTH_QUINTILE == "_T" & DATA_SOURCE == "UN_IGME")
stopifnot(all(cm$INDICATOR %in% series[3:4]), all(cm$UNIT_MEASURE == "D_PER_1000_B"),
          all(cm$LOWER_BOUND <= cm$OBS_VALUE & cm$UPPER_BOUND >= cm$OBS_VALUE))
wdi <- file.path(input, "tb.zip")
member <- grep("^API_SH[.]TBS[.]INCD.*[.]csv$", unzip(wdi, list = TRUE)$Name, value = TRUE)
stopifnot(length(member) == 1)
wb <- read.csv(unz(wdi, member), skip = 4, check.names = FALSE, stringsAsFactors = FALSE)
wb <- wb[wb[["Country Code"]] %in% codes, ]
stopifnot(nrow(wb) == 4, setequal(wb[["Country Code"]], codes),
          all(wb[["Indicator Code"]] == series[5]))
vaccines <- data.frame(iso3 = im$REF_AREA, source_id = im$INDICATOR, year = im$TIME_PERIOD,
                       estimate = im$OBS_VALUE, low = NA_real_, high = NA_real_,
                       note = "", status = im$OBS_STATUS)
mortality <- data.frame(iso3 = cm$REF_AREA, source_id = cm$INDICATOR, year = cm$TIME_PERIOD,
                        estimate = cm$OBS_VALUE, low = cm$LOWER_BOUND, high = cm$UPPER_BOUND,
                        note = cm$COUNTRY_NOTES, status = cm$OBS_STATUS)
tb <- do.call(rbind, lapply(2015:2025, function(y) {
  data.frame(iso3 = wb[["Country Code"]], source_id = "SH.TBS.INCD", year = y,
             estimate = wb[[as.character(y)]], low = NA_real_, high = NA_real_,
             note = "", status = "")
}))
observed <- rbind(vaccines, mortality, tb)
key <- c("iso3", "source_id", "year")
stopifnot(!anyDuplicated(observed[key]), all(observed$iso3 %in% codes),
          all(observed$year %in% 2015:2025))
grid <- expand.grid(iso3 = codes, source_id = series, year = 2015:2025, stringsAsFactors = FALSE)
result <- merge(grid, observed, by = key, all.x = TRUE, sort = FALSE)
result <- result[order(match(result$iso3, codes), match(result$source_id, series), result$year), ]
result$availability <- ifelse(is.na(result$estimate), "missing", "available")
source.row <- match(result$source_id, registry$source_id)
stopifnot(!anyNA(source.row))
for (key in c("provider", "unit", "accessed_utc", "data_url", "licence", "licence_url",
              "conditions", "sha256", "change_note")) result[[key]] <- registry[[key]][source.row]
stopifnot(nrow(result) == 220, !anyDuplicated(result[c("iso3", "source_id", "year")]),
          sum(!is.na(result$estimate)) == 196,
          all(is.na(result$low[result$source_id == "SH.TBS.INCD"])))
stopifnot(dir.create(out))
for (code in codes) {
  filename <- file.path(out, paste0(code, ".csv"))
  d <- result[result$iso3 == code, ]
  stopifnot(nrow(d) == 55)
  write.csv(d, filename, row.names = FALSE, fileEncoding = "UTF-8")
  writeLines(digest(file = filename, algo = "sha256"), paste0(filename, ".sha256"))
}
message("Reconstructed ", sum(!is.na(result$estimate)), " national estimates from three pinned files.")

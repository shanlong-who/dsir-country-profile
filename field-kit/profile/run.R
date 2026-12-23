# Open the profile RStudio project, change only the code below, then click Source.
# All 194 listed countries have offline data. To query WHO online, set mode to "live".
# The live sources may have different estimates and reference years.
country.code <- "PHL"
mode <- "offline"
first.year <- 2015
last.year <- 2025

if (!file.exists("R/produce.R")) stop("Open the RStudio project in the profile folder first.")
source("R/produce.R", encoding = "UTF-8")
args <- if (sys.nframe() == 0L) commandArgs(trailingOnly = TRUE) else character()
if (!length(args) %in% c(0, 1, 2, 4)) stop("Usage: Rscript run.R ISO3 [offline|live [FROM TO]]")
if (length(args)) country.code <- args[1]
if (length(args) >= 2) {
  mode <- args[2]
  if (!mode %in% c("offline", "live")) stop("Use offline or live.")
}
if (length(args) == 4) {
  if (!all(grepl("^[0-9]{4}$", args[3:4]))) stop("Enter two four-digit years.")
  first.year <- as.integer(args[3])
  last.year <- as.integer(args[4])
}

report.path <- run_country(country.code, mode, first.year, last.year)
if (interactive()) utils::browseURL(report.path)

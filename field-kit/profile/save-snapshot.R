# Run from the project root with a new country code.
source("R/data.R")
args <- commandArgs(trailingOnly = TRUE)
if (!length(args) %in% c(1, 3)) stop("Usage: Rscript save-snapshot.R ISO3 [FROM TO]")
years <- if (length(args) == 3) as.numeric(args[2:3]) else c(2015, 2025)
request <- profile_request(args[1], "live", years[1], years[2])
save_snapshot(request)
message("Saved data/local/", request$code, ".csv and its SHA-256 checksum.")

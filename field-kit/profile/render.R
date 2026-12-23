library(quarto)
source("R/data.R")
args <- commandArgs(trailingOnly = TRUE)
if (!length(args) %in% c(2, 4)) stop("Usage: Rscript render.R ISO3 MODE [FROM TO]")
years <- if (length(args) == 4) as.numeric(args[3:4]) else c(2015, 2025)
request <- profile_request(args[1], args[2], years[1], years[2])
destination <- if (request$mode == "live") "outputs/live" else "outputs"
quarto_render("country-profile.qmd", quarto_args = c("--output-dir", destination),
              output_file = sprintf("%s-%s-%d-%d.html", request$code, request$mode,
                                    years[1], years[2]),
              execute_params = list(iso3 = request$code, data_mode = request$mode,
                                    year_from = years[1], year_to = years[2]))

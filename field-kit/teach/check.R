# Classroom setup check. Run from teach/ before opening the lab.
# Only inputs and software are checked. The assessment is independent.
library(DSIR)
library(digest)
library(ggplot2)

if (!all(file.exists(c("data.R", "lab.R", "assignment.R")))) {
  stop("Open the extracted teach/ directory and run the setup check there.")
}
source("data.R", encoding = "UTF-8")
for (path in c("lab.R", "assignment.R")) invisible(parse(file = path))
stopifnot(is.function(DSIR::aarr), is.function(DSIR::theme_dsi),
          all(c("year", "value", "method", "na.rm") %in% names(formals(DSIR::aarr))))
for (code in c("PHL", "LAO", "VNM")) {
  d <- read_country(code)
  stopifnot(all(c("year", "estimate", "low", "high", "availability") %in% names(d)))
  for (id in unique(d$source_id)) invisible(select_series(d, id))
}
message("Classroom files and packages are ready. DSIR ", packageVersion("DSIR"), ".")

# Read-only. Run from a fresh RStudio console to see which DSIR installation is active.
packages <- c("DSIR", "digest", "yaml", "htmltools", "jsonlite", "ggplot2", "base64enc")
installed <- vapply(packages, requireNamespace, logical(1), quietly = TRUE)
cat(R.version.string, "\n")
for (p in packages[installed]) {
  cat(p, " ", as.character(getNamespaceVersion(p)), " · ", find.package(p), "\n", sep = "")
}
if (any(!installed)) {
  cat("Install these packages before class: ", paste(packages[!installed], collapse = ", "), "\n")
} else {
  stopifnot(packageVersion("DSIR") >= "1.0.0")
  needed <- c("aarr", "age_standardize", "life_table", "gho_data", "ghe_data", "sdg_data",
              "dsir_metadata", "theme_dsi")
  stopifnot(all(needed %in% getNamespaceExports("DSIR")))
  stopifnot(abs(DSIR::aarr(2019:2021, c(100, 90, 81)) - 0.1) < 1e-10)
  cat("The offline examples and supported DSIR functions are ready. No network request was made.\n")
}

# Run from a clean project copy with an external destination.
library(yaml)
library(jsonlite)
library(htmltools)
library(digest)
library(quarto)
library(zip)
library(rmarkdown)
source("R/data.R")
source("R/charts.R")
source("tests/verify-public.R")
source("website/metadata.R")

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Usage: Rscript website/build.R NEW_DIRECTORY")
if (file.exists(args[1])) stop("Choose a new destination.")
if (!dir.exists(dirname(args[1]))) stop("Create the parent directory first.")
out <- file.path(normalizePath(dirname(args[1]), winslash = "/"), basename(args[1]))
if (startsWith(tolower(out), paste0(tolower(normalizePath(".", winslash = "/")), "/"))) {
  stop("Build outside the project.")
}
stopifnot(dir.create(out))
for (s in c("zh", "fr", "assets", "reports", "downloads")) dir.create(file.path(out, s))
copy_asset <- function(file) {
  stopifnot(file.copy(file, file.path(out, "assets", basename(file))))
}
copy_asset("website/philippines.png")
copy_asset("website/site.css")
for (language in names(labels)) copy_asset(file.path("website", share_image(language)))

codes <- c("PHL", "LAO", "VNM", "PRK")
profiles <- setNames(lapply(codes, function(code) load_profile(profile_request(code))), codes)

# Archive before rendering. Quarto can append a pattern to .gitignore.
# Keep local sessions, extra snapshots and generated output out of the template.
members <- c("README.md", "NEWS.md", "CITATION.cff", "LICENSE", "DATA-SOURCES.md",
             "dsir-country-profile.Rproj", "_quarto.yml", "country-profile.qmd",
             "render.R", "save-snapshot.R", "renv.lock", ".gitignore", ".gitattributes",
             "R/data.R", "R/report.R", "R/charts.R", "tests/check.R",
             "assets/profile.css", "assets/report.html", "assets/outlines.tsv",
             "data/sources.csv", "data-raw/rebuild-examples.R", "tests/verify-public.R",
             "config/indicators.yml", "data/countries.csv",
             paste0("data/example/", codes, ".csv"),
             paste0("data/example/", codes, ".csv.sha256"),
             "website/build.R", "website/site.css", "website/philippines.png",
             "website/index.html", "website/languages.yml", "website/metadata.R",
             "website/share.R", paste0("website/", share_image(names(labels))),
             "tests/check-site.R")
stopifnot(all(file.exists(members)), !anyDuplicated(members))
downloads <- file.path(out, "downloads")
zip::zip(file.path(downloads, "dsir-country-profile.zip"), members, mode = "mirror")

for (code in codes) {
  name <- paste0(code, ".html")
  quarto_render("country-profile.qmd", output_file = name,
                execute_params = list(iso3 = code, data_mode = "offline",
                                      year_from = 2015, year_to = 2025), quiet = TRUE)
  report_page(code, out)
}

notices <- c("DATA-SOURCES.md", "data/sources.csv", "LICENSE")
stopifnot(all(file.copy(notices, file.path(out, "reports"))))
reports <- c(paste0(codes, ".html"), basename(notices))
zip::zip(file.path(downloads, "example-reports.zip"), reports,
         root = file.path(out, "reports"), mode = "mirror")
zips <- list.files(downloads, full.names = TRUE)
for (z in zips) {
  names.in.zip <- zip::zip_list(z)$filename
  expected <- if (basename(z) == "example-reports.zip") reports else members
  stopifnot(!anyDuplicated(names.in.zip), setequal(names.in.zip, expected))
}
writeLines(paste(vapply(zips, snapshot_hash, ""), basename(zips), sep = "  "),
           file.path(downloads, "SHA256SUMS.txt"))

# The source and provenance pages also work as local files.
info_page <- function(source, name, title, description) {
  md <- paste(readLines(source, encoding = "UTF-8"), collapse = "\n")
  md <- gsub(paste0("](", base.url, ")"), "](index.html)", md, fixed = TRUE)
  release <- paste0(project[["repository-code"]], "/releases/latest/download/")
  md <- gsub(paste0("](", release), "](downloads/", md, fixed = TRUE)
  md <- gsub("website/philippines.png", "assets/philippines.png", md, fixed = TRUE)
  md <- gsub("DATA-SOURCES.md", "data.html", md, fixed = TRUE)
  md <- gsub("](data/sources.csv)", "](reports/sources.csv)", md, fixed = TRUE)
  temp <- tempfile(fileext = ".md")
  body <- tempfile(fileext = ".html")
  writeLines(md, temp, useBytes = TRUE)
  pandoc_convert(temp, to = "html", output = body)
  writeLines(c('<!doctype html><html lang="en"><head><meta charset="utf-8">',
               '<meta name="viewport" content="width=device-width, initial-scale=1">',
               '<link rel="stylesheet" href="assets/site.css">',
               page_meta(title, description, name), '</head><body>',
               '<article class="wrap"><a href="index.html">← Country health profiles</a>',
               if (name == "data.html") '<p><a href="downloads/dsir-country-profile.zip" download>Download project ZIP ↓</a></p>',
               readLines(body, encoding = "UTF-8"), '</article></body></html>'),
             file.path(out, name), useBytes = TRUE)
}
info_page("README.md", "source.html", "Run the country health profile template · DSIR",
          "Render an offline report with R and Quarto or install DSIR from CRAN for live WHO GHO queries.")
info_page("DATA-SOURCES.md", "data.html", "Country health profiles and data reuse · DSIR",
          "Check UNICEF and World Bank sources, licences, changes and attribution for four example reports.")

build_page <- function(language) {
  t <- translations[[language]]
  up <- if (language == "en") "" else "../"
  lang <- tags.lang[[language]]
  dsir <- paste0("https://shanlong-who.github.io/DSIR/", prefixes[[language]])
  stamp <- paste(unique(unlist(lapply(profiles, function(p) substr(p$grid$retrieved_at, 1, 10)))),
                 collapse = ", ")
  languages <- collapse(vapply(names(labels), function(l) {
    sprintf('<a href="%s" lang="%s" hreflang="%s"%s>%s</a>', paste0(up, page_url(l)),
            tags.lang[[l]], tags.lang[[l]], if (l == language) ' aria-current="page"' else "", labels[[l]])
  }, ""))
  cards <- collapse(vapply(codes, function(code) {
    p <- profiles[[code]]
    n <- sum(!is.na(p$grid$value_num))
    m <- nrow(p$grid)
    map <- gsub("grid", paste0("grid-", code), country_map(code), fixed = TRUE)
    map <- sub('role="img" aria-label="Country outline"', 'aria-hidden="true"', map, fixed = TRUE)
    gap <- is.na(p$common)
    note <- if (gap) t$none else paste(t$common, "·", p$common)
    paste0('<a class="card" href="', up, 'reports/', code, '.html" hreflang="en">',
           map, '<span class="iso">', code, '</span><h3>', t[[code]], '</h3>',
           '<span class="count">', n, ' / ', m, '</span>',
           '<span class="track"><i style="width:', round(100 * n / m), '%"></i></span>',
           '<small class="', if (gap) "gap" else "year", '">', note, '</small>',
           '<span class="open">', t$report, ' ↗</span></a>')
  }, ""))
  steps <- collapse(vapply(1:3, function(i) {
    paste0('<li><h3><span>0', i, '</span>', t[[paste0("step", i)]],
           '</h3><p>', t[[paste0("body", i)]], '</p></li>')
  }, ""))
  meta <- page_meta(t$meta, t$lead, prefixes[[language]], language, translated = TRUE)
  page <- htmlTemplate("website/index.html", document_ = FALSE, lang = lang, meta = meta,
                       t = t, up = up, dsir = dsir, stamp = stamp,
                       languages = languages, cards = cards, steps = steps)
  writeLines(as.character(page), file.path(out, page_url(language)), useBytes = TRUE)
}
for (language in names(labels)) build_page(language)
write_sitemap(codes, out)
stopifnot(file.create(file.path(out, ".nojekyll")))
message("Site and downloads ready in ", out)

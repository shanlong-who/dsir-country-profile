# Add one audited public Field Kit to a clean copy of the existing Pages site.
# This script creates local files only. Run from the repository root.
library(DSIR)
library(xml2)
library(digest)
library(htmltools)
library(zip)
library(pdftools)
args <- commandArgs(trailingOnly = TRUE)
if (!length(args) %in% 2:3) stop("Use Rscript website/attach-field-kit.R SITE PUBLIC_ZIP [PREVIOUS_PUBLIC_ZIP]")
site <- normalizePath(args[1], winslash = "/", mustWork = TRUE)
file <- normalizePath(args[2], winslash = "/", mustWork = TRUE)
stopifnot(basename(file) == "DSIR-Field-Kit-1.0.1-Public.zip")
base <- "https://shanlong-who.github.io/dsir-country-profile/field-kit/"
dest <- file.path(site, "field-kit")
if (dir.exists(dest)) stop("Use a fresh base-site copy.")
routes <- c("index.html", "zh/index.html", "fr/index.html")
originals <- file.path(site, c(routes, "sitemap.xml", "downloads/dsir-country-profile.zip",
                                "downloads/example-reports.zip", "downloads/SHA256SUMS.txt"))
stopifnot(all(file.exists(originals)))
sha <- function(path) unname(vapply(path, function(z) digest(file = z, algo = "sha256"), ""))
old.downloads <- sha(originals[5:7])
if (length(args) == 3L) {
  previous <- normalizePath(args[3], winslash = "/", mustWork = TRUE)
  stopifnot(basename(previous) == "DSIR-Field-Kit-1.0-Public.zip",
            sha(previous) == "6021f229c56b334634fb38d6dc7fcc62436b03c736239bedb61185f20089b66d")
}
check_zip <- function(path) {
  z <- zip_list(path)$filename
  if (anyDuplicated(tolower(z)) || any(grepl(intToUtf8(92), z, fixed = TRUE)) || any(grepl("(^/|:|[.][.]|(^|/)(answers|solution)[.]|(^|/)[.]git|(^|/)[.]R)", z, ignore.case = TRUE)))
    stop("Unexpected archive member. Inspect the source list.")
  z
}
pins <- readLines("website/field-kit-SHA256SUMS.txt", warn = FALSE)
expected <- setNames(substr(pins, 1, 64), substring(pins, 67))
stopifnot(identical(sha(file), unname(expected[basename(file)])))
members <- check_zip(file)
stopifnot(all(startsWith(members, "DSIR-Field-Kit/")))
tmp <- tempfile("field-kit-")
zip::unzip(file, exdir = tmp)
kit <- file.path(tmp, "DSIR-Field-Kit")
public <- readLines("field-kit/tools/source-files.txt", warn = FALSE)
stopifnot(length(public) == 71, !anyDuplicated(public),
          identical(sha(file.path(kit, public)), sha(file.path("field-kit", public))))
material <- substring(members, nchar("DSIR-Field-Kit/")+1L)
stopifnot(length(material) == 1525L, setequal(material, c("SHA256SUMS.txt", substring(readLines(file.path(kit,"SHA256SUMS.txt")),67))))
student <- file.path(kit, "student-kit.zip")
stopifnot(identical(sha(file.path(kit, names(expected)[-1])), unname(expected[-1])))
student.files <- check_zip(student)
student.expected <- c("SHA256SUMS.txt", "START.txt", readLines(file.path(kit,"tools/student-files.txt"),warn = FALSE))
stopifnot(setequal(student.files, paste0("DSIR-Student/", student.expected)))
student.dir <- tempfile("students-")
zip::unzip(student, exdir = student.dir)
sf <- setdiff(student.expected, c("SHA256SUMS.txt","START.txt"))
stopifnot(identical(sha(file.path(student.dir,"DSIR-Student",sf)), sha(file.path(kit,sf))))
read_page <- function(f) readLines(f, encoding = "UTF-8", warn = FALSE)
save_page <- function(d, f) writeLines(enc2utf8(d), f, useBytes = TRUE)
slides <- read_html(file.path(kit,"teach/workshop.html"), encoding = "UTF-8", options = c("HUGE","NONET"))
stopifnot(length(xml_find_all(slides, "//aside[contains(@class,'notes')]")) == 0L,
          length(xml_find_all(slides, "//section[contains(@class,'slide')]")) == 19L)
for (path in material[grepl("^(teach|print)/", material)]) {
  what <- file.path(kit, path)
  contents <- if (endsWith(path, ".pdf")) pdf_text(what) else read_page(what)
  if (any(grepl("(answers|solution)[.](R|qmd|html|pdf)|[.]notes[}]|model paragraph|worked answers|marking guide|instructor answer key",
                contents, ignore.case = TRUE))) stop("Check teaching material in ",path)
}
check_kit <- function(folder) {
  prev <- setwd(folder)
  on.exit(setwd(prev))
  stopifnot(system2(file.path(R.home("bin"), "Rscript"),c("--vanilla","tools/verify.R")) == 0)
}
check_kit(kit)
stopifnot(dir.create(dest))
for (name in material) {
  target <- file.path(dest,name)
  if (!dir.exists(dirname(target))) dir.create(dirname(target),recursive = TRUE)
  stopifnot(file.copy(file.path(kit,name),target))
}
# The offline archive remains unchanged. The hosted edition adds in-site navigation.
headline <- "DSIR Field Kit · 194 countries"
summary.text <- "Country reports, classroom materials and AI tools"
for (i in seq_along(routes)) {
  f <- file.path(site, routes[i])
  lines <- read_page(f)
  k <- which(lines == '<main id="main">')
  stopifnot(length(k) == 1L, !any(grepl("field-kit/", lines, fixed = TRUE)))
  href <- if (i == 1) "field-kit/" else "../field-kit/"
  banner <- paste0('<div style="background:#103848;color:white"><a class="wrap" href="', href,
    '" lang="en" hreflang="en" style="display:flex;align-items:baseline;flex-wrap:wrap;gap:4px 20px;',
    'padding:13px 0;text-decoration:none;color:white"><strong>', headline,
    '</strong><span style="font-size:16px;font-weight:400;color:#dbf5f1">',
    summary.text, if (i > 1L) " (English)" else "", ' &nbsp;→</span></a></div>')
  save_page(append(lines, banner, after = k), f)
}
add_meta <- function(lines, rel, feature) {
  canonical <- paste0(base, sub("index[.]html$", "", rel))
  site.title <- htmlEscape(feature, attribute = TRUE)
  page.title <- grep("^[[:space:]]*<title>", lines, value = TRUE)
  stopifnot(length(page.title) == 1L)
  page.title <- sub("</title>.*$", "", sub("^.*<title>", "", page.title))
  page.title <- gsub('"', "&quot;", page.title, fixed = TRUE)
  extra <- paste0('<meta property="og:title" content="', page.title, '"/>',
    '<link rel="canonical" href="', canonical, '"/>',
    '<meta name="description" content="', site.title, '"/>',
    '<meta property="og:type" content="website"/><meta property="og:url" content="', canonical, '"/>',
    '<meta property="og:description" content="', site.title, '"/>')
  stopifnot(sum(grepl("</head>",lines,fixed = TRUE)) == 1)
  sub("</head>", paste0(extra,"</head>"), lines, fixed = TRUE)
}
intro <- "Explore five national health indicators for 194 countries, compare SDG 3.2 thresholds and teach a reproducible R workshop with DSIR."
front <- add_meta(read_page(file.path(dest,"START.html")), "index.html", intro)
front <- sub('href="https://github.com/shanlong-who/dsir-country-profile/releases/download/field-kit-v1.0.1/DSIR-Field-Kit-1.0.1-Public.zip"',
             'href="DSIR-Field-Kit-1.0.1-Public.zip" download', front, fixed = TRUE)
save_page(front, file.path(dest, "index.html"))
save_page(front, file.path(dest, "START.html"))
stopifnot(file.copy(file, file.path(dest, basename(file))), any(grepl('href="DSIR-Field-Kit-1.0.1-Public.zip"', front, fixed = TRUE)))
if (length(args) == 3L) stopifnot(file.copy(previous, file.path(dest, basename(previous))))
atlas <- read_page(file.path(dest, "atlas.html"))
headings <- grep('<article class="country" id="',atlas, fixed = TRUE)
jump <- grep('href="#directory">← All countries', atlas, fixed = TRUE)
codes <- substr(sub('.*id="', '', atlas[headings]), 1, 3)
stopifnot(length(codes)==194, setequal(codes,who_countries$iso3), length(jump)==194,all(jump-headings==2))
add_home <- function(lines, href) {
  k <- grep('<header class="mast">', lines, fixed = TRUE)
  stopifnot(length(k) == 1L)
  append(lines, paste0('<a href="', href, '">DSIR Field Kit</a>'), after = k)
}
atlas[jump] <- paste0(atlas[jump],'<a href="reports/',codes,'/index.html">Open all three reports →</a>')
save_page(add_meta(add_home(atlas,"index.html"),"atlas.html","Look up national vaccination coverage, child mortality, SDG 3.2 and TB rates, with source notes for 194 countries."), file.path(dest,"atlas.html"))
directory <- file.path(dest, "reports/index.html")
lines <- add_home(read_page(directory), "../index.html")
lines <- sub("<title>Country health indicators in 194 countries · DSIR</title>",
             "<title>Country report directory · DSIR Field Kit</title>", lines, fixed = TRUE)
save_page(add_meta(lines, "reports/index.html", "Browse 194 sets of health, SDG 3.2 and mortality reports. Each includes annual observations and a source record."), directory)
reports <- file.path("reports", rep(codes,each=4), rep(c("health.html","index.html","sdg.html","mortality.html"),length(codes)))
descriptions <- c(health = "Vaccination, child mortality and TB incidence", index = "Three reproducible national health reports",
                  sdg = "Child survival estimates and SDG 3.2 thresholds", mortality = "National mortality in early life and reported bounds")
for (path in reports) {
  code <- strsplit(path, "/", fixed = TRUE)[[1]][2]
  name <- who_countries$name_short[match(code, who_countries$iso3)]
  feature <- paste0(descriptions[tools::file_path_sans_ext(basename(path))], " for ", name, " in 2015–2025. Check the years, source notes and downloadable data.")
  lines <- add_meta(read_page(file.path(dest,path)),path,feature)
  k <- grep('class="suite" role="navigation"',lines,fixed = TRUE)
  stopifnot(length(k)==1L)
  lines[k] <- paste0(lines[k],'<a href="../../index.html">DSIR Field Kit</a><a href="../../atlas.html#',code,'">Country summary</a>')
  save_page(lines,file.path(dest,path))
}
# Make the online report directory and the atlas discoverable without duplicating URLs.
extra <- c("index.html","atlas.html","reports/index.html",reports,"teach/workshop.html",
           "teach/instructor.html","teach/student.html","assistant/guide.html")
stopifnot(all(file.exists(file.path(dest,extra))))
sitemap <- file.path(site,"sitemap.xml")
map <- read_page(sitemap)
stopifnot(tail(map,1)=="</urlset>", !any(grepl("/field-kit/",map,fixed=TRUE)))
add <- paste0("  <url><loc>",base,sub("index[.]html$","",extra),"</loc></url>")
save_page(c(head(map,-1),add,"</urlset>"),sitemap)
stopifnot(identical(old.downloads,sha(originals[5:7])))
# Update hosted checksums only. The ZIP keeps its original manifest and byte identity.
hosted <- setdiff(sort(list.files(dest,recursive=TRUE),method="radix"),"SHA256SUMS.txt")
save_page(paste(sha(file.path(dest,hosted)),hosted,sep="  "),file.path(dest,"SHA256SUMS.txt"))
check_kit(dest)
message("Verified hosted edition and unchanged original ZIP downloads.")

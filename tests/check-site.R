# Run from the project root after building to an external directory.
library(xml2)
library(jsonlite)
library(zip)
source("R/data.R")
source("tests/verify-public.R")

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 1) stop("Usage: Rscript tests/check-site.R SITE_DIRECTORY")
site <- normalizePath(args[1], winslash = "/", mustWork = TRUE)
project <- read_yaml("CITATION.cff")
base.url <- "https://shanlong-who.github.io/dsir-country-profile/"
languages <- c(en = "en", zh = "zh-CN", fr = "fr")
locales <- c(en = "en_US", zh = "zh_CN", fr = "fr_FR")
prefixes <- c(en = "", zh = "zh/", fr = "fr/")
codes <- c("PHL", "LAO", "VNM", "PRK")
pages <- c(paste0(prefixes, "index.html"), "source.html", "data.html",
           paste0("reports/", codes, ".html"))
urls <- paste0(base.url, sub("index.html$", "", pages))
expected.pages <- pages
kit.site <- file.path(site, "field-kit")
if (dir.exists(kit.site)) {
  country.codes <- DSIR::who_countries$iso3
  files <- c("index.html", "health.html", "sdg.html", "mortality.html")
  report.pages <- unlist(lapply(country.codes, function(id) file.path("reports", id, files)))
  public <- c("index.html", "atlas.html", "reports/index.html", report.pages,
              "teach/workshop.html", "teach/student.html", "teach/instructor.html",
              "assistant/guide.html")
  example.ids <- as.vector(outer(codes, c("mcv2","dtp3","u5mr","nmr","tb"), paste, sep = "-"))
  # The original checkout may use CRLF. The distributed source retains its reviewed bytes.
  template <- file.path(kit.site, "profile/assets/report.html")
  stopifnot(snapshot_hash(template) == snapshot_hash("field-kit/profile/assets/report.html"),
            identical(readLines(template, encoding = "UTF-8"), readLines("assets/report.html", encoding = "UTF-8")))
  local <- c("START.html", "profile/assets/report.html", "assistant/example/answer.html",
             file.path("assistant/library", example.ids, "answer.html"))
  expected.pages <- c(pages, file.path("field-kit", c(public, local)))
  urls <- c(urls, paste0(base.url, "field-kit/", sub("index[.]html$", "", public)))
  stopifnot(length(country.codes) == 194L, length(public) == 783L,
            length(urls) == 792L, length(expected.pages) == 815L)
  for (path in c("index.html", "atlas.html", "reports/index.html", report.pages)) {
    page <- read_html(file.path(kit.site, path), encoding = "UTF-8", options = c("HUGE", "NONET"))
    canonical <- xml_attr(xml_find_all(page, "//link[@rel='canonical']"), "href")
    expected <- paste0(base.url, "field-kit/", sub("index[.]html$", "", path))
    stopifnot(identical(canonical, expected),
              identical(xml_attr(xml_find_all(page, "//meta[@property='og:url']"), "content"), expected),
              identical(xml_attr(xml_find_all(page, "//meta[@property='og:title']"), "content"),
                        xml_text(xml_find_all(page, "//head/title"))),
              length(xml_find_all(page, "//meta[@name='description']")) == 1L)
  }
  for (i in 1:3) {
    doc <- read_html(file.path(site, pages[i]), encoding = "UTF-8")
    href <- xml_attr(xml_find_all(doc, "//main//a[@hreflang]"), "href")
    stopifnot(sum(href == if (i == 1) "field-kit/" else if (dir.exists(file.path(kit.site,"zh"))) paste0("../field-kit/", prefixes[i]) else "../field-kit/") == 1L)
  }
  stopifnot(snapshot_hash(file.path(kit.site, "START.html")) ==
            snapshot_hash(file.path(kit.site, "index.html")))
  message("Verified 194 country sets, teaching and assistant routes, site map and search metadata.")
}
if (dir.exists(file.path(kit.site, "zh"))) {
  for (lang in c("zh", "fr")) {
    translated <- setdiff(c(public, local), "profile/assets/report.html")
    expected.pages <- c(expected.pages, file.path("field-kit", lang, translated))
    urls <- c(urls, paste0(base.url, "field-kit/", lang, "/", sub("index[.]html$", "", public)))
  }
  stopifnot(length(urls) == 2358L, length(expected.pages) == 2425L)
}
map <- read_xml(file.path(site, "sitemap.xml"), options = "NONET")
locations <- xml_text(xml_find_all(map, "//s:url/s:loc",
  ns = c(s = "http://www.sitemaps.org/schemas/sitemap/0.9")))
stopifnot(project$url == base.url, !anyDuplicated(locations), setequal(locations, urls),
          setequal(list.files(site, pattern = "[.]html$", recursive = TRUE), expected.pages))

# Real hrefs are relative in the offline copy. Search metadata always uses public URLs.
check_link <- function(href, file) {
  if (startsWith(href, "https://") || startsWith(href, "data:")) return(invisible(NULL))
  target <- sub("#.*$", "", href)
  path <- if (nzchar(target)) file.path(dirname(file), target) else file
  path <- normalizePath(path, winslash = "/", mustWork = TRUE)
  stopifnot(startsWith(path, paste0(site, "/")))
  if (grepl("#", href, fixed = TRUE)) {
    ids <- xml_attr(xml_find_all(read_html(path), "//*[@id]"), "id")
    stopifnot(sub("^[^#]*#", "", href) %in% ids)
  }
}
for (i in seq_along(pages)) {
  file <- file.path(site, pages[i])
  doc <- read_html(file, encoding = "UTF-8")
  nodes <- function(xpath) xml_find_all(doc, xpath)
  field <- function(xpath, attr) {
    found <- nodes(paste0("//head/", xpath))
    stopifnot(length(found) == 1)
    xml_attr(found, attr)
  }
  og <- function(key) field(sprintf("meta[@property='og:%s']", key), "content")
  card <- function(key) field(sprintf("meta[@name='twitter:%s']", key), "content")
  language <- if (i <= 3) names(languages)[i] else "en"
  title <- xml_text(nodes("//head/title"))
  desc <- field("meta[@name='description']", "content")
  stopifnot(length(title) == 1, nzchar(title), nzchar(desc),
            field("link[@rel='canonical']", "href") == urls[i],
            og("url") == urls[i], og("locale") == locales[[language]],
            og("title") == title, card("title") == title,
            og("description") == desc, card("description") == desc)
  alts <- nodes("//head/link[@rel='alternate']")
  if (i <= 3) {
    expected <- c(languages, "x-default")
    schema <- fromJSON(xml_text(nodes("//head/script[@type='application/ld+json']")))
    other <- xml_attr(nodes("//head/meta[@property='og:locale:alternate']"), "content")
    paths <- xml_attr(nodes("//body//a[@href]"), "href")
    guide <- paste0("https://shanlong-who.github.io/DSIR/", prefixes[[language]],
                    "articles/country-profile.html")
    stopifnot(length(alts) == 4, setequal(xml_attr(alts, "hreflang"), expected),
              all(xml_attr(alts, "href")[match(expected, xml_attr(alts, "hreflang"))] == urls[c(1:3, 1)]),
              xml_attr(nodes("//html"), "lang") == languages[[language]],
              length(other) == 2, setequal(other, setdiff(locales, locales[[language]])),
              identical(schema[["@type"]], "SoftwareSourceCode"), identical(schema$url, urls[i]),
              identical(schema$codeRepository, project[["repository-code"]]),
              identical(schema$version, project$version),
              identical(schema$inLanguage, languages[[language]]),
              guide %in% paths,
              all(paste0(if (i == 1) "" else "../", "downloads/",
                         c("dsir-country-profile.zip", "example-reports.zip", "SHA256SUMS.txt")) %in% paths),
              length(nodes("//section[@class='wrap feedback']/a[@href='https://github.com/shanlong-who/DSIR/issues/new?template=use-case.yml']")) == 1,
              grepl("DSIR 1.0.0", xml_text(nodes("//body")), fixed = TRUE))
  } else stopifnot(length(alts) == 0)
  if (i <= 5) {
    asset <- paste0("share-", language, ".png")
    stopifnot(og("image") == paste0(base.url, "assets/", asset),
              card("image") == og("image"), card("image:alt") == og("image:alt"),
              card("card") == "summary_large_image", nzchar(og("image:alt")),
              og("image:width") == "1200", og("image:height") == "630", og("image:type") == "image/png",
              snapshot_hash(file.path(site, "assets", asset)) == reviewed[[paste0("website/", asset)]])
  } else {
    stopifnot(length(nodes("//section[@id='sources']//details")) == 5,
              length(nodes("//section[@id='sources']//tbody/tr")) == 55,
              all(startsWith(xml_attr(nodes("//link[@rel='stylesheet']"), "href"), "data:")),
              all(startsWith(xml_attr(nodes("//script[@src]|//img[@src]"), "src"), "data:")),
              grepl("Offline snapshot", xml_text(nodes("//body")), fixed = TRUE))
  }
  for (href in c(xml_attr(nodes("//body//a[@href]|//link[@rel='stylesheet']"), "href"),
                 xml_attr(nodes("//body//img[@src]"), "src"))) check_link(href, file)
  message("Verified ", pages[i])
}

downloads <- file.path(site, "downloads")
zips <- file.path(downloads, c("dsir-country-profile.zip", "example-reports.zip"))
sums <- readLines(file.path(downloads, "SHA256SUMS.txt"))
stopifnot(length(sums) == 2, setequal(sums, paste(vapply(zips, snapshot_hash, ""),
                                                 basename(zips), sep = "  ")))
for (z in zips) {
  members <- zip_list(z)$filename
  stopifnot(!anyDuplicated(members), !any(grepl("(^/|^[A-Za-z]:|(^|/)[.][.](/|$)|^data/local/|^outputs/)", members)))
  if (basename(z) == "example-reports.zip") {
    stopifnot(setequal(members, c(paste0(codes, ".html"), "LICENSE", "DATA-SOURCES.md", "sources.csv")))
  } else stopifnot(all(c(names(reviewed), "LICENSE", "DATA-SOURCES.md", "tests/check-site.R") %in% members))
  message("Verified ", basename(z), " (", length(members), " files)")
}
message("Offline site checks passed.")

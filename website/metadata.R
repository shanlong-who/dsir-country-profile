# Each translated page describes the Quarto template, not the DSIR package or a dataset.
project <- read_yaml("CITATION.cff")
base.url <- project$url
stopifnot(startsWith(base.url, "https://"), endsWith(base.url, "/"))
translations <- read_yaml("website/languages.yml")
prefixes <- c(en = "", zh = "zh/", fr = "fr/")
labels <- c(en = "English", zh = "简体中文", fr = "Français")
tags.lang <- c(en = "en", zh = "zh-CN", fr = "fr")
locales <- c(en = "en_US", zh = "zh_CN", fr = "fr_FR")
page_url <- function(language) paste0(prefixes[[language]], "index.html")
share_image <- function(language) paste0("share-", language, ".png")

template_schema <- function(language, url) {
  author <- project$authors[[1]]
  schema <- list(
    "@context" = "https://schema.org", "@type" = "SoftwareSourceCode",
    name = project$title, url = url, description = translations[[language]]$lead,
    inLanguage = tags.lang[[language]], version = project$version,
    codeRepository = project[["repository-code"]], programmingLanguage = "R",
    runtimePlatform = "Quarto", codeSampleType = "template",
    license = paste0("https://spdx.org/licenses/", project$license, ".html"),
    author = list("@type" = "Person", givenName = author[["given-names"]],
                  familyName = author[["family-names"]], url = author$orcid)
  )
  json <- toJSON(schema, auto_unbox = TRUE)
  tags$script(type = "application/ld+json", HTML(gsub("<", "\\u003c", json, fixed = TRUE)))
}

page_meta <- function(title, description, path, language = "en",
                      translated = FALSE, report = FALSE) {
  url <- paste0(base.url, path)
  og <- function(property, value) tags$meta(property = paste0("og:", property), content = value)
  card <- function(key, value) tags$meta(name = paste0("twitter:", key), content = value)
  head <- tagList(
    tags$title(title), tags$meta(name = "description", content = description),
    tags$link(rel = "canonical", href = url),
    og("url", url), og("title", title), og("description", description),
    og("type", if (report) "article" else "website"),
    og("site_name", project$title), og("locale", locales[[language]]),
    card("card", if (report) "summary" else "summary_large_image"),
    card("title", title), card("description", description)
  )
  # The Philippines example is a template preview, not a thumbnail for other countries.
  if (!report) {
    image <- paste0(base.url, "assets/", share_image(language))
    alt <- translations[[language]]$image
    head <- tagList(head,
      og("image", image), og("image:type", "image/png"), og("image:alt", alt),
      og("image:width", "1200"), og("image:height", "630"),
      card("image", image), card("image:alt", alt))
  }
  if (translated) {
    head <- tagList(head,
      lapply(names(prefixes), function(l) {
        tags$link(rel = "alternate", hreflang = tags.lang[[l]], href = paste0(base.url, prefixes[[l]]))
      }),
      tags$link(rel = "alternate", hreflang = "x-default", href = base.url),
      lapply(setdiff(names(locales), language), function(l) og("locale:alternate", locales[[l]])),
      template_schema(language, url))
  }
  as.character(head)
}

# Only public copies get canonical links. User-generated reports remain independent.
report_page <- function(code, out) {
  name <- paste0(code, ".html")
  source <- file.path("outputs", name)
  html <- rawToChar(readBin(source, "raw", n = file.size(source)))
  Encoding(html) <- "UTF-8"
  title <- paste0(translations$en[[code]], " health profile, 2015–2025 · DSIR")
  desc <- paste0("Explore vaccination, child survival and TB data availability for ",
                 translations$en[[code]], " in a Quarto report using UNICEF and World Bank data.")
  before <- "<title>Country health profile | DSIR</title>"
  stopifnot(grepl(before, html, fixed = TRUE))
  after <- page_meta(title, desc, paste0("reports/", name), report = TRUE)
  html <- sub(before, after, html, fixed = TRUE)
  writeBin(charToRaw(enc2utf8(html)), file.path(out, "reports", name))
}

write_sitemap <- function(codes, out) {
  pages <- c(prefixes, "source.html", "data.html", paste0("reports/", codes, ".html"))
  stopifnot(!anyDuplicated(pages), all(file.exists(file.path(out, pages))))
  writeLines(c('<?xml version="1.0" encoding="UTF-8"?>',
               '<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">',
               paste0("  <url><loc>", htmlEscape(paste0(base.url, pages)), "</loc></url>"),
               '</urlset>'), file.path(out, "sitemap.xml"), useBytes = TRUE)
}

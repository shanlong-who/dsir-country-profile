# Optional. Render review copies outside the project with a local Chromium browser.
library(base64enc)
library(htmltools)
library(yaml)
library(processx)

args <- commandArgs(trailingOnly = TRUE)
if (length(args) != 2) stop("Usage: Rscript website/share.R BROWSER NEW_DIRECTORY")
browser <- normalizePath(args[1], mustWork = TRUE)
out <- file.path(normalizePath(dirname(args[2]), winslash = "/", mustWork = TRUE),
                 basename(args[2]))
if (file.exists(out) ||
    startsWith(tolower(out), paste0(tolower(normalizePath(".", winslash = "/")), "/"))) {
  stop("Choose a new directory outside the project.")
}
stopifnot(dir.create(out))
translations <- read_yaml("website/languages.yml")
image <- dataURI(file = "website/philippines.png", mime = "image/png")

# The screenshot stays intact. Include credits on the card itself for shared copies.
css <- "
*{box-sizing:border-box}
body{margin:0;width:1200px;height:630px;font:16px 'Segoe UI','Microsoft YaHei',Arial,sans-serif;
color:#14354b;background:linear-gradient(112deg,#f1f9fd,#dfedf7);border-top:8px solid #0093d5}
main{display:grid;grid-template-columns:1fr 540px;gap:44px;align-items:center;
height:526px;padding:0 52px}
b{display:block;color:#00658f;letter-spacing:.1em;font-size:24px}
h1{margin:28px 0 30px;font-size:72px;line-height:1.05;letter-spacing:-.04em;text-wrap:balance}
:lang(fr) h1{font-size:62px}
:lang(zh) h1{font-size:75px;letter-spacing:0}
p{font-size:32px;font-weight:600;line-height:1.3;color:#00658f;margin:0 0 8px}
span{font-size:28px;color:#405c6f;font-weight:500}
img{width:540px;border:5px solid white;border-radius:12px;box-shadow:0 15px 30px #385c7033}
footer{height:96px;background:white;font-size:15px;line-height:1.5;color:#405c6f;padding:13px 52px}
"
for (language in names(translations)) {
  t <- translations[[language]]
  content <- tags$body(
      tags$main(
        tags$div(tags$b("DSIR    /    R    /    Quarto"), tags$h1(t$name),
                 tags$p(t$heading), tags$span("2015–2025")),
        tags$img(src = image, alt = t$image)),
      tags$footer(
        "Adapted from UNICEF Data Warehouse · WHO/UNICEF WUENIC 2025 and UN IGME · CC BY 3.0 IGO · Accessed 19 December 2026",
        tags$br(),
        "The World Bank: World Development Indicators: Global Tuberculosis Report, World Health Organization (WHO) · CC BY 4.0",
        tags$br(),
        "https://www.worldbank.org/ext/en/legal/terms-conditions/datasets · https://shanlong-who.github.io/dsir-country-profile/data.html"
      ))
  doc <- c(paste0('<!doctype html><html lang="', language, '"><head><meta charset="utf-8">'),
           "<style>", css, "</style></head>", as.character(content), "</html>")
  file <- tempfile(fileext = ".html")
  writeLines(doc, file, useBytes = TRUE)
  path <- normalizePath(file, winslash = "/")
  url <- paste0("file://", if (.Platform$OS.type == "windows") "/", URLencode(path))
  png <- file.path(out, paste0("share-", language, ".png"))
  run(browser, c("--headless", "--no-first-run", "--no-default-browser-check",
                 "--disable-background-networking", "--disable-sync", "--disable-gpu",
                 "--force-device-scale-factor=1", "--hide-scrollbars", "--window-size=1200,630",
                 "--virtual-time-budget=5000", paste0("--user-data-dir=", tempfile()),
                 paste0("--screenshot=", png), url), timeout = 60000)
  stopifnot(file.exists(png), file.size(png) > 10000)
  message("Review credits and layout before use: ", png)
}

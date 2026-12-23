# Local integrity, links and offline completeness. Run at the full kit root.
library(xml2)
library(digest)
library(jsonlite)
library(DSIR)
if (file.exists("SHA256SUMS.txt")) {
  sums <- readLines("SHA256SUMS.txt")
  files <- substring(sums, 67)
  stopifnot(!anyDuplicated(files), all(file.exists(files)))
  for (i in seq_along(files))
    if (digest(file = files[i], algo = "sha256") != substr(sums[i], 1, 64))
      stop("Changed file: ", files[i])
  cat("Verified", length(files), "SHA-256 entries\n")
}
country <- sort(who_countries$iso3)
expected <- unlist(lapply(country, function(x) file.path("reports", x,
  c("health.html", "sdg.html", "mortality.html", "index.html"))))
stopifnot(all(file.exists(expected)))
files <- c("START.html", "atlas.html", "reports/index.html", expected,
  paste0("teach/", c("workshop","student","instructor"), ".html"),
  "assistant/guide.html", "assistant/example/answer.html",
  list.files("assistant/library", pattern = "answer.html$", recursive = TRUE, full.names = TRUE))
stopifnot(length(files) == 804)
files <- c(files, "index.html")
files <- c(files, file.path("zh", files), file.path("fr", files))
external <- character()
links <- 0
anchors <- new.env(parent = emptyenv())
fragments <- list()
root <- normalizePath(".", winslash = "/")
for (f in files) {
  d <- read_html(f, encoding = "UTF-8", options = c("RECOVER", "NOERROR", "NOWARNING", "HUGE", "NONET"))
  title <- xml_text(xml_find_first(d, "//title"))
  stopifnot(!is.na(title), nzchar(title))
  anchors[[f]] <- xml_attr(xml_find_all(d, "//*[@id]"), "id")
  href <- xml_attr(xml_find_all(d, "//a[@href]"), "href")
  src <- xml_attr(xml_find_all(d, "//*[@src]"), "src")
  if (any(grepl("^https?://", src))) stop("Remote asset: ", f)
  external <- union(external, href[grepl("^https?://", href)])
  u <- c(href,src)
  u <- u[!grepl("^(https?://|data:|mailto:)", u)]
  for (q in u) {
    item <- URLdecode(sub("[#?].*$", "", q))
    dest <- if (!nzchar(item)) f else file.path(dirname(f), item)
    if (grepl("^[a-z]+:|^/|^[A-Z]:", item) || !file.exists(dest))
      stop("Missing or nonportable link ", f, " to ", q)
    canon <- normalizePath(dest, winslash = "/")
    if (!startsWith(canon, paste0(root, "/"))) stop("External local path in ", f)
    name <- substring(canon, nchar(root)+2)
    if (grepl("#.", q) && !grepl("#/", q, fixed = TRUE))
      fragments[[length(fragments)+1]] <- c(name, URLdecode(sub(".*#", "", q)), f)
    links <- links + 1
  }
  if (f == "atlas.html") {
    entries <- xml_find_all(d, "//article[@class='country']")
    stopifnot(length(entries) == 194, setequal(xml_attr(entries, "id"), country))
    for (entry in entries) {
      s <- xml_attr(entry, "id")
      text <- xml_text(xml_find_first(entry, ".//textarea"))
      stopifnot(grepl(paste("Rscript run.R", s, "offline"), text, fixed = TRUE),
        sum(grepl("^20[0-9]{2}[|]", strsplit(text, "\n", fixed = TRUE)[[1]])) == 55)
    }
  }
}
for (x in fragments) if (!x[2] %in% anchors[[x[1]]]) stop("Broken anchor: ", paste(x, collapse = " "))
if (nzchar(Sys.getenv("DSIR_KIT_URLS"))) writeLines(external, Sys.getenv("DSIR_KIT_URLS"))
cat(length(files), "HTML files,", links, "local references,", length(fragments), "anchors and",
    length(external), "external destinations inventoried. No remote display assets.\n")

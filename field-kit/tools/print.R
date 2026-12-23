# Optional A4 print edition of the Quarto handouts. Run from the extracted kit root.
library(chromote)
library(jsonlite)
library(xml2)
library(pdftools)

print_handouts <- function(output) {
  if (dir.exists(output)) stop("Use an unused print directory.")
  stopifnot(dir.create(output, recursive = TRUE))
  b <- ChromoteSession$new()
  on.exit(b$close())
  for (doc in c("student", "instructor")) {
    original <- file.path("teach", paste0(doc, ".html"))
    page <- read_html(original, encoding = "UTF-8")
    # Local hyperlinks would leak a device-specific path in a printed document.
    a <- xml_find_all(page, "//a[@href]")
    local <- !grepl("^https?://", xml_attr(a, "href"))
    xml_attr(a[local], "href") <- NULL
    temp <- tempfile(fileext = ".html")
    write_html(page, temp, encoding = "UTF-8")
    url <- paste0("file:///", URLencode(normalizePath(temp, winslash = "/")))
    if (.Platform$OS.type != "windows") url <- sub("^file:////", "file:///", url)
    done <- b$Page$loadEventFired(wait_ = FALSE)
    b$Page$navigate(url)
    b$wait_for(done)
    out <- b$Page$printToPDF(printBackground = TRUE, preferCSSPageSize = TRUE,
                             displayHeaderFooter = FALSE, paperWidth = 8.27, paperHeight = 11.69)
    fname <- file.path(output, paste0(doc, ".pdf"))
    writeBin(base64_dec(out$data), fname)
    pages <- pdf_text(fname)
    strings <- readBin(fname, "raw", n = file.size(fname))
    stopifnot(all(nchar(pages) > 100),
      !length(grepRaw("file://", strings, fixed = TRUE)),
      !length(grepRaw("Codex-Local", strings, fixed = TRUE)),
      !length(grepRaw("OneDrive", strings, fixed = TRUE)))
    cat(doc, length(pages), "pages,", nchar(pages), "characters per page\n")
  }
}
if (sys.nframe() == 0L) print_handouts("print")

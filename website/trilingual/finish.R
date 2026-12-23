finish_site <- function(site) {
  kit <- file.path(site, "field-kit")
  map <- file.path(site, "sitemap.xml")
  lines <- readLines(map, encoding = "UTF-8")
  entries <- grep("/field-kit/", lines, value = TRUE)
  stopifnot(length(entries) == 783L, tail(lines, 1) == "</urlset>")
  lines <- head(lines, -1)
  for (lang in c("zh", "fr")) {
    path <- file.path(site, lang, "index.html")
    page <- readLines(path, encoding = "UTF-8")
    tag <- if (lang == "zh") "zh-CN" else "fr"
    i <- grep('href="../field-kit/"', page, fixed = TRUE)
    stopifnot(length(i) == 1)
    page[i] <- sub('href="../field-kit/" lang="en" hreflang="en"',
      sprintf('href="../field-kit/%s/" lang="%s" hreflang="%s"', lang, tag, tag), page[i], fixed = TRUE)
    page[i] <- sub("DSIR Field Kit · 194 countries",
      if (lang == "zh") "DSIR 实用工具包 · 194 个国家" else "Guide pratique DSIR · 194 pays", page[i], fixed = TRUE)
    page[i] <- sub("Country reports, classroom materials and AI tools (English)",
      if (lang == "zh") "国别报告、教学资料和 AI 工具" else "Rapports par pays, ressources pédagogiques et outils d’IA", page[i], fixed = TRUE)
    save_lines(page, path)
    lines <- c(lines, sub("/field-kit/", paste0("/field-kit/", lang, "/"), entries, fixed = TRUE))
  }
  save_lines(c(lines, "</urlset>"), map)
  check <- file.path(kit, "tools/verify.R")
  code <- readLines(check)
  code <- append(code, c('files <- c(files, "index.html")',
    'files <- c(files, file.path("zh", files), file.path("fr", files))'),
    after = match("stopifnot(length(files) == 804)",code))
  save_lines(code, check)
  files <- sort(setdiff(list.files(kit, recursive = TRUE, all.files = TRUE), "SHA256SUMS.txt"), method = "radix")
  hashes <- vapply(file.path(kit, files), function(f) digest::digest(file = f, algo = "sha256"), "")
  save_lines(paste(hashes, files, sep = "  "), file.path(kit, "SHA256SUMS.txt"))
}

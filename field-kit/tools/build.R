# Local release builder. Usage from the source directory: Rscript tools/build.R NEW_FOLDER
# Only allowlisted source inputs can enter a new work area. No uploads.
library(digest)
library(zip)
library(DSIR)
library(htmltools)
library(xml2)

copy_set <- function(from, to, paths) {
  if (anyDuplicated(paths) || any(grepl("(^/|:|[.][.])", paths))) stop("Check relative file names.")
  for (name in paths) {
    a <- file.path(from, name)
    b <- file.path(to, name)
    if (!file.exists(a) || file.exists(b)) stop("Check source or destination for ", name)
    if (!dir.exists(dirname(b))) dir.create(dirname(b), recursive = TRUE)
    stopifnot(file.copy(a, b), digest(file = a, algo = "sha256") == digest(file = b, algo = "sha256"))
  }
}
at_folder <- function(folder, action) {
  prev <- setwd(folder)
  on.exit(setwd(prev))
  force(action)
}
local_script <- function(name) {
  r <- file.path(R.home("bin"), "Rscript")
  stopifnot(system2(r, c("--vanilla", name)) == 0)
}
hash_list <- function(folder) {
  files <- sort(list.files(folder, recursive = TRUE, all.files = TRUE, no.. = TRUE),
                method = "radix")
  files <- setdiff(files, "SHA256SUMS.txt")
  hashes <- vapply(file.path(folder, files), function(f) digest(file = f, algo = "sha256"), "")
  writeLines(paste(hashes, files, sep = "  "), file.path(folder, "SHA256SUMS.txt"))
}
zip_set <- function(parent, name, destination) {
  at_folder(parent, {
    files <- list.files(name, recursive = TRUE, full.names = TRUE, all.files = TRUE, no.. = TRUE)
    stopifnot(!file.exists(destination), length(files) > 0)
    zip::zip(destination, files, mode = "mirror", include_directories = FALSE)
    stopifnot(setequal(files, zip::zip_list(destination)$filename))
  })
}
build_kit <- function(output, use.pages = FALSE) {
  input <- normalizePath(".", winslash = "/")
  if (file.exists(output) || !dir.create(output, recursive = TRUE)) stop("Choose a new build area.")
  out <- normalizePath(output, winslash = "/")
  kit <- file.path(out, "DSIR-Field-Kit")
  student <- file.path(out, "DSIR-Student")
  inputs <- readLines("tools/source-files.txt", warn = FALSE)
  if (any(grepl("(^|/)(answers|solution)[.]", inputs, ignore.case = TRUE)))
    stop("Non-public material in the input list.")
  stopifnot("tools/source-files.txt" %in% inputs)
  copy_set(input, kit, inputs)
  if (use.pages) {
    if (!file.exists("teach/workshop.html")) stop("Build the public slides first.")
    # Reuse inspected HTML and print editions without converting classroom material.
    pages <- c(paste0("teach/", c("workshop","student","instructor"), ".html"),
               paste0("print/", c("student","instructor"), ".pdf"))
    copy_set(input, kit, pages)
  }
  at_folder(kit, {
    local_script("check-setup.R")
    at_folder("teach", {
      local_script("check.R")
      if (!use.pages) {
        for (name in c("student", "instructor", "workshop"))
          quarto::quarto_render(paste0(name, ".qmd"), quiet = TRUE)
      }
    })
    if (!use.pages) local_script("tools/print.R")
    at_folder("assistant", {
      local_script("test.R")
      local_script("build.R")
    })
    source("tools/atlas.R", encoding = "UTF-8")
    source("tools/start.R", encoding = "UTF-8")
    profiles <- read_atlas()
    at_folder("profile", {
      for (id in names(profiles)) {
        p <- load_country(request_country(id, "offline", 2015, 2025))
        write_reports(p, get_age(p$request), file.path(kit, "reports", id))
      }
    })
    write_atlas(profiles)
    write_atlas(profiles, "reports/index.html", directory = TRUE)
    write_start(profiles)
    copy_set(kit, student, readLines("tools/student-files.txt", warn = FALSE))
    writeLines(c("DSIR student workshop", "",
      "Open teach/student.html after extraction. The printable copy is print/student.pdf.",
      "Keep profile and teach together. Follow the instructions in the workbook."),
      file.path(student, "START.txt"))
    hash_list(student)
    zip_set(out, "DSIR-Student", file.path(kit, "student-kit.zip"))
    local_script("tools/verify.R")
    # Rebuild the package from known inputs and approved outputs only.
    outputs <- c("atlas.html", "START.html", "student-kit.zip", "assistant/guide.html",
      "assistant/evidence.txt", paste0("teach/", c("workshop", "student", "instructor"), ".html"),
      paste0("print/", c("student", "instructor"), ".pdf"), "reports/index.html",
      unlist(lapply(names(profiles), function(id) file.path("reports", id,
        c("health.html", "index.html", "mortality.html", "sdg.html", "record.json", "observations.csv", "targets.csv")))),
      unlist(lapply(c("example", paste0("library/", as.vector(outer(c("PHL","LAO","PRK","VNM"),
        c("mcv2","dtp3","u5mr","nmr","tb"), paste, sep = "-")))), function(id)
           file.path("assistant", id, c("answer.html","provenance.json","data.csv","reproduce.R")))))
    final <- file.path(out, "distribution", "DSIR-Field-Kit")
    copy_set(kit, final, c(inputs, outputs))
    hash_list(final)
    zip_set(dirname(final), basename(final), file.path(out, "DSIR-Field-Kit-1.0.1-Public.zip"))
  })
  message("Ready in ", out)
  invisible(out)
}
if (sys.nframe() == 0L) {
  a <- commandArgs(trailingOnly = TRUE)
  if (length(a) != 1) stop("Supply one new output folder.")
  build_kit(a[1])
}

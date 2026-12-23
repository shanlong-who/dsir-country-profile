# Load after R/data.R, from the profile folder. Inputs contain national aggregates only.
world_rows <- local({
  cached <- NULL
  function(iso, first, last) {
    if (!is.character(iso) || length(iso) != 1 || !iso %in% DSIR::who_countries$iso3 ||
        !is.numeric(first) || !is.numeric(last) || length(first) != 1 || length(last) != 1 ||
        !first %in% 2015:2025 || !last %in% 2015:2025 || first > last)
      stop("Choose a DSIR country code and ordered years within 2015–2025.")
    paths <- c("data/world.csv", "data/world-sources.csv")
    stamps <- vapply(paths, snapshot_hash, "")
    for (j in seq_along(paths)) if (!identical(unname(stamps[j]), readLines(paste0(paths[j], ".sha256"))))
      stop("The offline extract changed. Use a fresh copy.")
    if (is.null(cached) || !identical(cached$stamps, stamps)) {
      data <- read.csv(paths[1], fileEncoding = "UTF-8", stringsAsFactors = FALSE,
        colClasses = c(iso3 = "character", year = "integer", low = "numeric", high = "numeric"))
      register <- read.csv(paths[2], fileEncoding = "UTF-8", stringsAsFactors = FALSE)
      if (!identical(register$source_id, offline.ids) || nrow(data) != 10670 ||
          anyDuplicated(data[c("iso3", "source_id", "year")]) ||
          !setequal(data$iso3, DSIR::who_countries$iso3) ||
          !all(data$source_id %in% offline.ids) || !all(data$year %in% 2015:2025) ||
          !identical(data$availability, ifelse(is.na(data$estimate), "missing", "available")))
        stop("Check the global input grid and source register.")
      cached <<- list(data = split(data, data$iso3), register = register, stamps = stamps)
    }
    d <- cached$data[[iso]]
    d <- d[d$year %in% first:last, , drop = FALSE]
    j <- match(d$source_id, offline.ids)
    for (key in setdiff(names(cached$register), c("source_id", "file")))
      d[[key]] <- cached$register[[key]][j]
    d$id <- ids[j]
    d$value_num <- d$estimate
    d$retrieved_at <- d$accessed_utc
    for (id in ids) check_series(d[d$id == id, ], id, iso, first:last)
    if (nrow(d) != 5 * (last - first + 1)) stop("Incomplete grid.")
    d
  }
})

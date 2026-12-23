# Shared checks and charts for the offline DSIR workshop.
# Run from teach/. Source data and licence details are in ../profile/.
library(DSIR)
library(digest)
library(ggplot2)

if (packageVersion("DSIR") < "1.0.0") {
  stop("Use DSIR 1.0.0 or later for this workshop.")
}

read_country <- function(code) {
  if (length(code) != 1L || !code %in% c("PHL", "LAO", "VNM")) {
    stop("Choose PHL, LAO or VNM for the workshop.")
  }

  folder <- file.path("..", "profile", "data")
  file <- file.path(folder, "example", paste0(code, ".csv"))
  sidecar <- paste0(file, ".sha256")
  register <- file.path(folder, "sources.csv")
  if (!all(file.exists(c(file, sidecar, register)))) {
    stop("Open the extracted kit from teach/ and keep ../profile/data/ alongside it.")
  }
  if (!identical(digest(file = file, algo = "sha256"), readLines(sidecar))) {
    stop("Country checksum mismatch. Restore the unchanged CSV and checksum.")
  }

  d <- read.csv(file, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
  sources <- read.csv(register, fileEncoding = "UTF-8", stringsAsFactors = FALSE)
  fields <- c("source_id", "unit", "provider", "accessed_utc", "sha256",
              "licence", "licence_url", "data_url", "conditions", "change_note")
  stopifnot(all(fields %in% names(d)), all(fields %in% names(sources)),
            !anyDuplicated(sources$source_id))
  index <- match(d$source_id, sources$source_id)
  if (anyNA(index) || !all(vapply(fields, function(x) {
    identical(d[[x]], sources[[x]][index])
  }, logical(1)))) {
    stop("Source register mismatch. Restore the original kit.")
  }

  stopifnot(all(d$iso3 == code), !anyDuplicated(d[c("source_id", "year")]),
            all((d$availability == "missing") == is.na(d$estimate)))
  d
}

# A complete annual grid is a classroom rule. Missing estimates remain visible.
select_series <- function(d, indicator) {
  s <- d[d$source_id == indicator, ]
  s <- s[order(s$year), ]
  if (!identical(s$year, 2015:2025) || length(unique(s$iso3)) != 1L ||
      length(unique(s$unit)) != 1L) {
    stop("Expected one row per year, for one country and one measure.")
  }
  s
}

# Fail explicitly if the chosen period would silently change after dropping NA.
mortality_window <- function(s, years) {
  if (length(years) < 2L || anyNA(years) || any(diff(years) != 1) ||
      !all(years %in% s$year) || anyDuplicated(s$year) ||
      !all(s$source_id == "CME_MRY0T4") || length(unique(s$iso3)) != 1L) {
    stop("Choose consecutive years from one under-five mortality series.")
  }
  x <- s[match(years, s$year), ]
  if (!all(is.finite(x$estimate) & x$estimate > 0)) {
    stop("Choose an explicit period with a positive estimate in every year.")
  }
  x
}

# Show the complete source grid or the chosen period. Keep gaps in the time axis.
rate_plot <- function(x, bounds = FALSE, base.size = 13) {
  ink <- grDevices::hcl.colors(7, "viridis")[3]
  country <- c(PHL = "Philippines", VNM = "Viet Nam", LAO = "Lao PDR")
  chart <- ggplot(x, aes(year, estimate))
  if (bounds) {
    available <- !is.na(x$estimate)
    stopifnot(all(x$low[available] <= x$estimate[available] &
                    x$estimate[available] <= x$high[available]))
    chart <- chart + geom_linerange(aes(ymin = low, ymax = high),
                                    colour = ink, alpha = 0.46, linewidth = 1.3,
                                    na.rm = TRUE)
  }
  chart +
    geom_line(colour = ink, linewidth = 1.2, na.rm = TRUE) +
    geom_point(colour = ink, size = 3, na.rm = TRUE) +
    scale_x_continuous(breaks = x$year, limits = range(x$year)) +
    labs(title = paste(country[x$iso3[1]], "under-five mortality"),
         subtitle = if (bounds) {
           "Annual estimates and provider bounds per 1,000 live births"
         } else {
           "Annual estimates per 1,000 live births"
         },
         x = NULL, y = NULL,
         caption = "Adapted from UN IGME via UNICEF Data Warehouse, 19 Dec 2026. CC BY 3.0 IGO.") +
    DSIR::theme_dsi(base_size = base.size, grid = "y") +
    theme(plot.background = element_rect(fill = "white", colour = NA),
          plot.title = element_text(size = base.size + 2, face = "bold"),
          plot.subtitle = element_text(size = base.size),
          axis.text = element_text(size = base.size - 1),
          plot.caption = element_text(size = base.size - 3, hjust = 0))
}

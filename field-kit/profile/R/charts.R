# All geometry is embedded in the report. Only adjacent years share a segment.
collapse <- function(x) paste(x, collapse = "")
colors <- c("#006995", "#aa4a19", "#006995", "#087567", "#006995")
points_svg <- function(x, y) paste(sprintf("%.2f,%.2f", x, y), collapse = " ")
fmt <- function(x, i) {
  digits <- if (i %in% 3:4) 1 else 0
  out <- formatC(x, format = "f", digits = digits, big.mark = ",")
  out[is.na(x)] <- "—"
  tiny <- !is.na(x) & x > 0 & round(x, digits) == 0
  out[tiny] <- if (digits == 1) "&lt;0.1" else "&lt;1"
  out
}

runs <- function(year) {
  if (!length(year)) return(list())
  split(seq_along(year), cumsum(c(TRUE, diff(year) != 1)))
}

scale_year <- function(year, years) {
  if (length(years) == 1) return(rep(0.5, length(year)))
  (year - min(years)) / diff(range(years))
}

spark <- function(i, d, years) {
  if (!nrow(d)) return("—")
  x <- 4 + 120 * scale_year(d$year, years)
  span <- diff(range(d$value_num))
  y <- if (span == 0) rep(16, length(x)) else 27 - 21 * (d$value_num - min(d$value_num)) / span
  lines <- vapply(runs(d$year), function(j) {
    if (length(j) == 1) return(sprintf('<circle cx="%.1f" cy="%.1f" r="2"/>', x[j], y[j]))
    sprintf('<polyline fill="none" stroke-width="2.2" points="%s"/>', points_svg(x[j], y[j]))
  }, "")
  sprintf(paste0('<svg width="129" height="33" viewBox="0 0 129 33" aria-hidden="true">',
                 '<path d="M4 30H124" stroke="#cfdee5"/><g stroke="%s" fill="%s">%s',
                 '<circle cx="%.1f" cy="%.1f" r="3"/></g></svg>'),
          colors[i], colors[i], collapse(lines), tail(x, 1), tail(y, 1))
}

chart <- function(profile, indices, panel) {
  years <- profile$request$years
  data <- profile$series
  active <- indices[vapply(data[indices], nrow, 0L) > 0]
  if (!length(active)) {
    return(paste0('<figure><figcaption>', panel, '</figcaption>',
                  '<p class="empty">No estimate returned for this period.</p></figure>'))
  }
  scale.ids <- if (any(indices %in% 3:4)) 3:4 else indices
  values <- unlist(lapply(data[scale.ids], function(d) c(d$value_num, d$high)))
  ticks <- if (all(indices < 3)) seq(0, 100, 20) else pretty(c(0, max(1, values, na.rm = TRUE)), n = 4)
  X <- function(t) 52 + scale_year(t, years) * 380
  Y <- function(v) 202 - 180 * v / max(ticks)
  labels <- vapply(active, function(i) {
    d <- tail(data[[i]], 1)
    paste(specs[[i]]$title, fmt(d$value_num, i), "in", d$year)
  }, "")
  parts <- sprintf('<svg class="series" viewBox="0 0 510 243" role="img" aria-label="%s">',
                   paste(labels, collapse = ". "))
  for (z in ticks) {
    parts <- c(parts, sprintf(paste0('<path d="M52 %.1fH432" stroke="#dce7ec"/>',
                        '<text x="42" y="%.1f" text-anchor="end">%s</text>'),
                        Y(z), Y(z) + 4, format(z, trim = TRUE, big.mark = ",")))
  }
  for (z in unique(round(seq(min(years), max(years), length.out = 6)))) {
    parts <- c(parts, sprintf('<text x="%.1f" y="226" text-anchor="middle">%d</text>', X(z), z))
  }
  ends <- vapply(active, function(i) Y(tail(data[[i]]$value_num, 1)), 0)
  if (length(ends) == 2 && abs(diff(ends)) < 19) {
    ends[order(ends)] <- mean(ends) + c(-10, 10)
  }
  for (i in active) {
    d <- data[[i]]
    x <- X(d$year)
    y <- Y(d$value_num)
    color <- colors[i]
    bounds <- which(!is.na(d$low))
    for (idx in runs(d$year[bounds])) {
      j <- bounds[idx]
      if (length(j) == 1) {
        parts <- c(parts, sprintf('<path d="M%.1f %.1fV%.1f" stroke="%s" opacity=".45"/>',
                                  x[j], Y(d$low[j]), Y(d$high[j]), color))
      } else {
        polygon <- points_svg(c(x[j], rev(x[j])), Y(c(d$low[j], rev(d$high[j]))))
        parts <- c(parts, sprintf('<polygon points="%s" fill="%s" opacity=".13"/>', polygon, color))
      }
    }
    dash <- if (i == 2) 'stroke-dasharray="8 4"' else ""
    for (j in runs(d$year)) {
      if (length(j) > 1) parts <- c(parts, sprintf(
        '<polyline points="%s" stroke="%s" %s fill="none" stroke-width="3" stroke-linejoin="round"/>',
        points_svg(x[j], y[j]), color, dash))
    }
    parts <- c(parts, sprintf(paste0('<circle cx="%.1f" cy="%.1f" r="4" fill="%s" stroke="white"',
                      ' stroke-width="1.3"><title>%s · %d · %s</title></circle>'),
                      x, y, color, specs[[i]]$title, d$year, fmt(d$value_num, i)))
    parts <- c(parts, sprintf(
      '<text x="%.1f" y="%.1f" style="font-weight:700;fill:%s;font-size:15px">%s%s</text>',
      tail(x, 1) + 10, ends[match(i, active)] + 4, color,
      fmt(tail(d$value_num, 1), i), if (i < 3) "%" else ""))
  }
  paste0('<figure><figcaption>', panel, '</figcaption>', collapse(parts), '</svg></figure>')
}

country_map <- function(code) {
  paths <- readLines("assets/outlines.tsv")
  path <- paths[startsWith(paths, paste0(code, "\t"))]
  if (!length(path)) return("")
  outline <- substring(path, 5)
  sprintf('<svg class="map" viewBox="0 0 280 212" role="img" aria-label="Country outline"><defs><pattern id="grid" width="34" height="34" patternUnits="userSpaceOnUse"><path d="M34 0H0V34" stroke="#b6d7e8" stroke-width="1" fill="none"/></pattern></defs><circle cx="140" cy="106" r="101" stroke="#b6d7e8" fill="url(#grid)"/><path d="%s" fill="#086e99" fill-rule="evenodd"/></svg>', outline)
}

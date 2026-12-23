library(htmltools)

summary_table <- function(profile, years) {
  rows <- vapply(seq_along(ids), function(i) {
    d <- profile$series[[i]]
    r <- d[d$year %in% years[i], ]
    section <- c("vaccines", "vaccines", "survival", "survival", "tb")[i]
    heading <- sprintf('<th scope="row"><a href="#%s">%s</a><small>%s</small></th>',
                       section, specs[[i]]$title, specs[[i]]$unit)
    if (!nrow(r)) {
      cells <- '<td>—</td><td class="measure">No data</td><td>—</td><td>—</td>'
    } else {
      bounds <- if (is.na(r$low)) "Not provided" else paste0(fmt(r$low, i), "–", fmt(r$high, i))
      cells <- sprintf('<td>%d</td><td class="measure">%s%s</td><td>%s</td><td>%s</td>',
                       r$year, fmt(r$value_num, i), if (i < 3) "%" else "", bounds,
                       spark(i, d[d$year <= r$year, ], profile$request$years))
    }
    paste0('<tr>', heading, cells, '</tr>')
  }, "")
  paste0('<div class="scroll"><table><thead><tr><th>Indicator</th><th>Year</th>',
         '<th>Estimate</th><th>Reported interval</th><th>Trend from ',
         min(profile$request$years), '</th></tr></thead><tbody>', collapse(rows),
         '</tbody></table></div>')
}

availability <- function(profile) {
  years <- profile$request$years
  rows <- vapply(seq_along(ids), function(i) {
    present <- years %in% profile$series[[i]]$year
    cells <- sprintf('<span class="%s" aria-label="%d %s">%s</span>',
                     ifelse(present, "found", "gap"), years,
                     ifelse(present, "available", "missing"), ifelse(present, "•", "–"))
    paste0('<div class="avail"><b>', specs[[i]]$title, '</b>', collapse(cells), '</div>')
  }, "")
  paste0('<div class="scroll"><div class="matrix" style="--count:', length(years), '">',
         '<div class="avail years"><b>Observation year</b>',
         collapse(paste0('<span>', years, '</span>')), '</div>', collapse(rows), '</div></div>')
}

source_tables <- function(profile) {
  req <- profile$request
  sections <- vapply(seq_along(ids), function(i) {
    d <- profile$grid[profile$grid$id == ids[i], ]
    if (req$bundled) {
      label <- d$source_id[1]
      link <- htmlEscape(d$data_url[1], attribute = TRUE)
      credit <- paste0(htmlEscape(d$provider[1]), ' · <a href="', d$licence_url[1],
                       '">', d$licence[1], '</a>')
    } else {
      label <- ids[i]
      query <- sprintf("SpatialDimType eq 'COUNTRY' and SpatialDim eq '%s' and TimeDim ge %d and TimeDim le %d",
                       req$code, min(req$years), max(req$years))
      link <- paste0("https://ghoapi.azureedge.net/api/", ids[i], "?$filter=",
                     utils::URLencode(query, reserved = TRUE))
      credit <- paste0("WHO Global Health Observatory · ", specs[[i]]$producer,
                       " · DSIR ", htmlEscape(d$dsir_version[1]), " · legacy OData")
    }
    rows <- sprintf('<tr><td>%d</td><td>%s</td><td>%s</td><td>%s</td></tr>',
                    d$year, fmt(d$value_num, i), fmt(d$low, i), fmt(d$high, i))
    paste0('<details><summary>', specs[[i]]$title, '<code>', label, '</code></summary><p>',
           specs[[i]]$selection, ' Unit: ', specs[[i]]$unit, '. <a href="', link,
           '">Access source data ↗</a></p><table><thead><tr><th>Year</th><th>Estimate</th>',
           '<th>Lower</th><th>Upper</th></tr></thead><tbody>', collapse(rows),
           '</tbody></table><p class="note">', credit, ' · ',
           htmlEscape(req$country$name_short), ' (', req$code, ') · ', min(req$years), '–', max(req$years),
           ' · Retrieved ',
           d$retrieved_at[1], '</p></details>')
  }, "")
  collapse(sections)
}

vaccine_text <- function(d, label) {
  if (!nrow(d)) return(paste(label, "has no estimate for this period."))
  last <- tail(d, 1)
  if (nrow(d) < 2) return(sprintf("%s coverage was %s%% in %d.", label,
                                fmt(last$value_num, 1), last$year))
  prior <- head(tail(d, 2), 1)
  change <- last$value_num - prior$value_num
  if (change == 0) return(sprintf("%s coverage was %s%% in both %d and %d.", label,
                                  fmt(last$value_num, 1), prior$year, last$year))
  sprintf("%s coverage %s from %s%% in %d to %s%% in %d.", label,
          if (change > 0) "rose" else "fell", fmt(prior$value_num, 1), prior$year,
          fmt(last$value_num, 1), last$year)
}

mortality_text <- function(profile, i) {
  row <- tail(profile$series[[i]], 1)
  if (!nrow(row)) return(paste(specs[[i]]$title, "has no estimate for this period."))
  sprintf("%s was estimated at %s per 1,000 live births in %d.", specs[[i]]$title,
          fmt(row$value_num, i), row$year)
}

tb_text <- function(d) {
  if (!nrow(d)) return(paste0('<h3>Incidence data unavailable</h3><p>The selected source ',
                              'returned no national estimate for this period. ',
                              'This gap gives no information about the level of incidence.</p>'))
  r <- tail(d, 1)
  interval <- if (is.na(r$low)) "The source supplied no interval." else
    sprintf("The reported interval spans %s to %s.", fmt(r$low, 5), fmt(r$high, 5))
  prior <- if (nrow(d) == 1) "" else sprintf(" The previous estimate was %s in %d.",
           fmt(d$value_num[nrow(d) - 1], 5), d$year[nrow(d) - 1])
  sprintf('<h3>%s per 100,000 people in %d</h3><p>%s%s</p>',
          fmt(r$value_num, 5), r$year, interval, prior)
}

overview_text <- function(profile) {
  missing <- which(is.na(profile$last))
  if (length(missing) == 5) return("No estimates were returned for this country and period.")
  if (length(missing)) {
    topics <- vapply(specs[missing], function(s) s$title, "")
    return(paste0("No estimates for ", paste(topics, collapse = ", "), "."))
  }
  years <- sort(unique(profile$last), decreasing = TRUE)
  if (length(years) == 1) return(sprintf("All five indicators have their latest estimate in %d.", years))
  paste0("Latest estimates by year · ", paste(sprintf("%d (%d of 5)", years,
         vapply(years, function(y) sum(profile$last == y), 0L)), collapse = " · "), ".")
}

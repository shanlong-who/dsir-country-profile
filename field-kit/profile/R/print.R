# Self-contained HTML reports. Local navigation links work when the folder stays together.
html_text <- function(x) as.character(htmlEscape(x))
num <- function(x, digits = 2) {
  z <- formatC(x, digits = digits, format = "f", big.mark = ",")
  tiny <- !is.na(x) & x != 0 & round(x, digits) == 0
  z[tiny] <- format(x[tiny], digits = 3, scientific = TRUE)
  z[is.na(x)] <- "—"
  z
}
pct <- function(x) ifelse(is.na(x), "—", paste0(num(x), "%"))
year_label <- function(x) ifelse(is.na(x), "—", as.character(x))
range_label <- function(years) paste(unique(range(years)), collapse = "–")
flag <- function(x) tags$div(class = "kicker", x)
fine <- function(...) tags$p(class = "hint", ...)
callout <- function(..., caution = FALSE) tags$div(class = if (caution) "note alert" else "note", ...)
link_to <- function(href, text) tags$a(href = href, text)
part <- function(...) tags$section(...)
cols <- function(...) tags$div(class = "band", ...)
metric <- function(x, suffix) tags$div(class = "big", x, " ", tags$small(suffix))

data_grid <- function(labels, columns, label) {
  stopifnot(length(labels) == length(columns), length(unique(lengths(columns))) == 1)
  tags$div(class = "tbl", tags$table(`aria-label` = label,
    tags$thead(tags$tr(lapply(labels, function(z) tags$th(scope = "col", z)))),
    tags$tbody(lapply(seq_along(columns[[1]]), function(j) {
      tags$tr(lapply(seq_along(columns), function(i) {
        if (i == 1) tags$th(scope = "row", columns[[1]][j]) else tags$td(columns[[i]][j])
      }))
    }))))
}

nav_links <- function(active) {
  files <- c("index.html", "health.html", "sdg.html", "mortality.html")
  captions <- c("Report set", "Health profile", "SDG 3.2", "Mortality")
  tags$div(class = "suite", role = "navigation", `aria-label` = "Reports",
    lapply(seq_along(files), function(i) {
      if (i == active) tags$span(class = "active", `aria-current` = "page", captions[i])
      else link_to(files[i], captions[i])
    }))
}

profile_tag <- function(req) if (req$bundled) "Offline example" else "Live query"
write_page <- function(path, title, content, css = "assets/field.css") {
  style <- paste(unlist(lapply(css, readLines, encoding = "UTF-8", warn = FALSE)), collapse = "\n")
  out <- tags$html(lang = "en",
    tags$head(tags$meta(charset = "utf-8"),
      tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
      tags$title(title), tags$style(HTML(style))), tags$body(content))
  writeLines(enc2utf8(paste0("<!doctype html>\n", htmltools::doRenderTags(out))), path, useBytes = TRUE)
}

different_schedule <- function(d) {
  if (!"age_code" %in% names(d)) return(FALSE)
  length(unique(na.omit(d$age_code[!is.na(d$value_num)]))) > 1
}

# Show annual values and reported ages instead of drawing a line across age changes.
schedule_table <- function(p) {
  x <- p$grid[p$grid$id == ids[1], ]
  y <- p$grid[p$grid$id == ids[2], ]
  stopifnot(identical(x$year, y$year))
  rows <- sprintf("<tr><th scope='row'>%s</th><td>%s</td><td>%s</td><td>%s</td></tr>",
    x$year, fmt(x$value_num, 1), ifelse(is.na(x$age_code), "—", html_text(x$age_code)),
    fmt(y$value_num, 2))
  paste0('<div class="scroll"><table><thead><tr><th>Year</th><th>MCV2 (%)</th>',
         '<th>Age code</th><th>DTP3 (%)</th></tr></thead><tbody>',
         collapse(rows), '</tbody></table></div>')
}

health_page <- function(profile, path) {
  request <- profile$request
  country <- request$country$name_short
  regions <- c(WPR = "Western Pacific Region", SEAR = "South-East Asia Region",
               AFR = "African Region", AMR = "Region of the Americas",
               EUR = "European Region", EMR = "Eastern Mediterranean Region")
  region <- regions[[request$country$who_region]]
  mode.label <- profile_tag(request)
  provider <- if (request$bundled) "UNICEF Data Warehouse · World Bank WDI" else "WHO GHO · DSIR"
  notes <- country_notes(profile)
  period <- range_label(request$years)
  retrieved <- paste(unique(substr(profile$grid$retrieved_at, 1, 10)), collapse = ", ")
  available <- sum(!is.na(profile$grid$value_num))
  common <- profile$common
  common.label <- if (is.na(common)) "No common year" else paste("Common year ·", common)
  changes <- different_schedule(profile$series[[1]])
  standard.chart <- chart
  standard.summary <- summary_table
  standard.vaccine <- vaccine_text
  if (changes) {
    chart <- function(profile, indices, panel) {
      if (1 %in% indices) return(schedule_table(profile))
      standard.chart(profile, indices, panel)
    }
    summary_table <- function(profile, years) {
      table <- standard.summary(profile, years)
      x <- profile$series[[1]]
      if (is.na(years[1]) || !nrow(x)) return(table)
      glyph <- spark(1, x[x$year <= years[1], ], profile$request$years)
      sub(glyph, '<a href="#vaccines">Age changed</a>', table, fixed = TRUE)
    }
    vaccine_text <- function(d, label) {
      if (label == "MCV2") return("Check the changing MCV2 age before comparing years.")
      standard.vaccine(d, label)
    }
  } else if (!request$bundled) {
    vaccine_text <- function(d, label) {
      if (label != "MCV2" || !nrow(d)) return(standard.vaccine(d, label))
      paste0(standard.vaccine(tail(d, 1), label),
        " Check the national schedule before comparing years. This source returns no age code.")
    }
  }
  common.view <- if (is.na(common)) "" else paste0(
    '<div class="common"><p>', common, ' is the latest year with all five estimates. ',
    'Trends in this table end in ', common, '.</p>', summary_table(profile, rep(common, 5)), '</div>')
  values <- as.list(environment(), all.names = TRUE)
  page <- do.call(htmlTemplate, c(list(filename = "assets/report.html", document_ = FALSE), values))
  style <- ".suite{width:min(1080px,92%);margin:14px auto 4px;display:flex;flex-wrap:wrap;gap:6px 22px;font-size:15px}.suite .active{font-weight:700}@media print{.suite{display:none}}"
  write_page(path, paste(country, "· Health profile · DSIR"),
             tagList(tags$style(HTML(style)), nav_links(2), page), character())
}

country_notes <- function(p) {
  notes <- unique(na.omit(p$grid$note))
  if (!p$request$bundled && p$request$code == "PRK")
    notes <- "Use UN IGME estimates for this series. Do not label them as official national statistics."
  notes[nzchar(notes)]
}

country_head <- function(p, title, intro) {
  req <- p$request
  tags$div(class = "lead",
    flag(paste(req$country$name_short, req$code, range_label(req$years), sep = "   /   ")),
    tags$h1(title), tags$p(intro), tags$div(class = "stamp",
      if (req$bundled) "UN IGME via UNICEF Data Warehouse" else "WHO Global Health Observatory · legacy OData",
      "  ·  Retrieved ", paste(unique(substr(p$grid$retrieved_at, 1, 10)), collapse = ", ")),
    if (length(country_notes(p))) callout(paste(country_notes(p), collapse = " "), caution = TRUE))
}

report_page <- function(path, p, title, active, body) {
  req <- p$request
  write_page(path, paste(req$country$name_short, title, "DSIR", sep = " · "),
    tagList(tags$header(class = "mast", id = "top", tags$strong(tags$b("DSIR"), "   /   Country reports"),
                       tags$span(class = "stamp", profile_tag(req))),
            nav_links(active), tags$main(body),
            tags$footer(class = "base", paste0("DSIR ", packageVersion("DSIR"), "   /   ", req$code,
              "   /   ", title), link_to("#top", "Back to top ↑"))))
}

child_sources <- function(p) {
  req <- p$request
  links <- lapply(3:4, function(i) {
    g <- p$grid[p$grid$id == ids[i], ]
    code <- if (req$bundled) offline.ids[i] else ids[i]
    url <- if (req$bundled) g$data_url[1] else source_url(req, code)
    tags$p(link_to(url, paste(specs[[i]]$title, code, sep = " · ")), "   ",
           specs[[i]]$selection, " Retrieved ", g$retrieved_at[1], ".")
  })
  part(flag("Sources and reuse"), tags$h2("Check the two national series"), links,
    if (req$bundled) tags$p("Adapted from UN IGME child mortality estimates through the UNICEF Data Warehouse under ",
      link_to("https://creativecommons.org/licenses/by/3.0/igo/", "CC BY 3.0 IGO"),
      ". This analysis selects national series, aligns years, rounds displays and derives comparisons. Source estimates can change.")
    else tags$p("UN IGME estimates via WHO GHO. Review ",
      link_to("https://www.who.int/about/policies/publishing/data-policy/terms-and-conditions", "WHO data terms"),
      " and producer conditions before sharing outputs. Later queries may return different estimates."),
    fine("Open ", link_to("observations.csv", "observations.csv"),
         " for full precision, missing years and source links. A dash means unavailable."))
}

# A solid line joins consecutive observations. The dashed path is a scenario.
trajectory <- function(d, row, start) {
  if (!nrow(d)) return(callout("No point estimate in the requested period."))
  target <- row$target_2030
  yy <- if (is.finite(row$scenario_2030)) row$latest_year:2030 else integer()
  path <- row$latest_rate * (1 - row$annual_reduction_pct / 100) ^ (yy - row$latest_year)
  ticks <- pretty(c(0, d$value_num, path, target), n = 4)
  X <- function(t) 40 + (t - start) / (2030 - start) * 399
  Y <- function(v) 186 - 164 * v / max(ticks)
  svg <- c('<svg viewBox="0 0 480 225" role="img" aria-label="Observed point estimates and 2030 comparison">',
    sprintf('<path d="M40 %.2fH439" stroke="#d3e2e3"/><text x="32" y="%.2f" text-anchor="end">%s</text>',
      Y(ticks), Y(ticks) + 4, ticks),
    sprintf('<path d="M40 %.2fH439" stroke="#a95b08" stroke-width="1.75"/><text x="446" y="%.2f">%s</text>',
      Y(target), Y(target) + 4, target),
    sprintf('<text x="%.2f" y="208" text-anchor="middle">%d</text>',
      X(unique(round(seq(start, 2030, length.out = 4)))), unique(round(seq(start, 2030, length.out = 4)))))
  for (ix in runs(d$year)) if (length(ix) > 1) svg <- c(svg,
    sprintf('<polyline points="%s" stroke="#0072b2" stroke-width="3" fill="none"/>',
            points_svg(X(d$year[ix]), Y(d$value_num[ix]))))
  if (length(yy)) svg <- c(svg,
    sprintf('<polyline points="%s" stroke="#102f3f" stroke-dasharray="6 4" stroke-width="2" fill="none"/>',
            points_svg(X(yy), Y(path))),
    sprintf('<circle cx="439" cy="%.2f" r="4" fill="white" stroke="#102f3f" stroke-width="2"/>', Y(tail(path, 1))))
  svg <- c(svg, sprintf('<circle cx="%.2f" cy="%.2f" r="3.8" fill="#0072b2" stroke="white"><title>%d · %s</title></circle>',
                        X(d$year), Y(d$value_num), d$year, num(d$value_num)), "</svg>")
  tags$figure(HTML(paste(svg, collapse = "")),
    tags$figcaption(paste0("Rates per 1,000 live births. Horizontal line at ", target, ".")))
}

target_panel <- function(p, t, i) {
  d <- p$series[[i + 2]]
  r <- t[i, ]
  tags$div(flag(paste0("Indicator ", r$sdg)), tags$h3(r$indicator),
    if (nrow(d)) metric(num(r$latest_rate), paste("in", r$latest_year)),
    if (nrow(d)) tags$p(paste(r$current_position, "the threshold of", r$target_2030, "per 1,000 live births.")),
    trajectory(d, r, min(p$request$years)),
    if (!is.finite(r$scenario_2030)) fine("A path needs at least two years and strictly positive estimates.")
    else tags$p("At the fitted pace, the 2030 value would be ", tags$strong(num(r$scenario_2030)),
      " per 1,000 live births, ", tolower(r$scenario_position), " the threshold."),
    if (isTRUE(r$opposite_directions)) callout("The fitted trend and the endpoint calculation point in opposite directions. Inspect the annual series before quoting a single pace.", caution = TRUE),
    if (nrow(d)) fine(nrow(d), " observed years in ", range_label(d$year), ". ",
      if (max(d$year) < max(p$request$years)) paste("The last estimate precedes the requested end year", max(p$request$years), "in this extract.") else ""))
}

sdg_page <- function(p, t, path) {
  report_page(path, p, "SDG 3.2", 3, tagList(
    country_head(p, "How far are the two child survival targets?",
      "SDG 3.2 sets two thresholds for 2030. Compare the latest point estimate for each indicator with its own threshold, then examine the pace of change."),
    part(cols(target_panel(p, t, 1), target_panel(p, t, 2)),
      fine("Dots show estimates. Solid lines join consecutive years. The dashed line extends the fitted annual pace from the latest observation. The panels use separate scales."),
      callout("The 2030 values are conditional scenarios. They do not express a probability of reaching a target. See the ",
        link_to("mortality.html", "mortality report"), " for the reported uncertainty bounds.")),
    part(flag("Annual change"), tags$h2("How fast would the rates need to fall?"),
      data_grid(c("Indicator", "Latest year", "Fitted pace", "Endpoints only", "Required to 2030"),
        list(t$indicator, year_label(t$latest_year), pct(t$annual_reduction_pct),
             pct(t$endpoint_reduction_pct), pct(t$required_reduction_pct)), "Annual rates of reduction"),
      tags$p("Each percentage describes a relative change per year. A negative reduction means an increase. A zero required reduction means that holding the latest level would meet the numerical threshold."),
      tags$details(tags$summary("How to reproduce these calculations"),
        tags$p("DSIR::aarr() fits log(rate) against calendar year using every observed year. The annual reduction is 1 − exp(slope). The endpoint method uses only the first and last positive rates when the entire series is positive."),
        tags$p("From the latest rate r in year y, set n = 2030 − y. The scenario is r × (1 − fitted reduction)ⁿ. When r exceeds the threshold T, the required reduction is 1 − (T / r)^(1 / n). Calculations use unrounded rates and reductions as fractions."),
        tags$p("No missing years are filled. A gap between observations does not change calendar time. These calculations omit sampling and model uncertainty. Short windows and revisions can change the result.")),
      fine("Benchmarks from ", link_to("https://sdgs.un.org/goals/goal3", "United Nations, Goal 3, target 3.2"),
           ". These are local comparisons with the thresholds. Download ", link_to("targets.csv", "targets.csv"), ".")),
    child_sources(p)))
}

age_panel <- function(p, age) {
  header <- tagList(flag("Age-specific mortality"), tags$h2("What does the age schedule imply?"))
  if (age$status != "ok") return(part(header, callout(age$detail, caution = age$status != "offline"),
    tags$p("Life expectancy and age standardization require a full age schedule. The two child mortality probabilities cannot supply it."),
    if (age$status == "offline") fine("For an online run from the profile folder, use ",
      tags$code(paste("Rscript run.R", p$request$code, "live", min(p$request$years), max(p$request$years))),
      ". Coverage varies by country and year."),
    if (age$status != "offline") fine("Age request status · ", age$status, ". ",
      link_to(source_url(p$request, life.code), life.code), " · ", year_label(age$retrieved))))
  x <- age$table
  part(header, tags$p("The latest age schedule in this selection is for ", tags$strong(age$year),
        ". It covers both sexes. This reference year may differ from the child mortality series."),
    tags$div(style = "margin-top:22px", cols(
      tags$div(metric(num(age$e0, 1), "years"), tags$h3("Period life expectancy at birth"),
               tags$p("A hypothetical cohort experiences these age-specific rates throughout life.")),
      tags$div(metric(num(age$asr, 1), "per 100,000"), tags$h3("Standardized death rate, ages 5+"),
               tags$p("The weights cover ages 5 and older. Comparisons require the same age range and standard.")))),
    callout("Both results are local calculations. The life table uses DSIR’s default assumptions and can differ from estimates published by the provider."),
    tags$details(tags$summary("Inspect all 19 age bands and assumptions"),
      data_grid(c("Age", "Deaths / person-year", "Survivors", "Years remaining"),
        list(life.groups, num(x$mx, 7), num(x$lx, 0), num(x$ex, 2)), "Abridged life table"),
      tags$p("DSIR::life_table() starts with 100,000 births. The last interval begins at 85 and stays open. The reported under-one and 1–4 rates do not have matching separate standard weights. Combining them would require exposure data."),
      tags$p("For ages 5+, DSIR::age_standardize() uses expected deaths under the WHO 2026 standard weights and their corresponding exposures. This is a weighted mean of the matched age-specific rates, rescaled to 100,000. These expected counts do not represent registered deaths. No count-based interval is attached.")),
    fine(link_to(source_url(p$request, life.code), "WHO GHO · LIFE_0000000029"),
      " · ", age$retrieved, " · ", link_to("life-table.csv", "Life table CSV"), " · ",
      link_to("https://shanlong-who.github.io/DSIR/reference/who_std_pop.html", "Age standard")))
}

mortality_page <- function(p, age, path) {
  d <- lapply(3:4, function(i) p$grid[p$grid$id == ids[i], ])
  stopifnot(identical(d[[1]]$year, d[[2]]$year))
  panel <- function(i) {
    z <- p$series[[i]]
    tags$div(tags$h3(specs[[i]]$title), HTML(chart(p, i, if (i == 3) "Before age five" else "First 28 days")),
      if (nrow(z)) {
        r <- tail(z, 1)
        tags$p("In ", r$year, " the estimate was ", tags$strong(num(r$value_num)),
          " per 1,000 live births. ", if (is.na(r$low)) "The source gave no bounds."
          else paste0("Reported bounds were ", num(r$low), " to ", num(r$high), "."))
      })
  }
  report_page(path, p, "Mortality", 4, tagList(
    country_head(p, "Mortality in early life and across ages",
      "These child mortality rates describe the probability of dying before a specified age, expressed per 1,000 live births. Neonatal deaths are included in under-five deaths."),
    part(cols(panel(3), panel(4)), fine("Shading marks source bounds. Gaps interrupt the lines. Differences in point estimates alone cannot establish a significant change."),
      tags$details(tags$summary("Show annual estimates and bounds"),
        data_grid(c("Year", "Under five", "Lower", "Upper", "Neonatal", "Lower", "Upper"),
          c(list(d[[1]]$year), unlist(lapply(d, function(z) list(num(z$value_num), num(z$low), num(z$high))), recursive = FALSE)),
          "Child mortality per 1,000 live births"))),
    age_panel(p, age), child_sources(p)))
}

index_page <- function(p, age, path) {
  req <- p$request
  n <- sum(!is.na(p$grid$value_num))
  item <- function(id, file, text, subtitle)
    tags$div(class = "index-item", tags$span(id), tags$div(tags$h2(link_to(file, text)),
        tags$p(subtitle)), tags$span(`aria-hidden` = "true", "↗"))
  report_page(path, p, "Country reports", 1, tagList(
    tags$div(class = "lead", flag(paste(req$code, range_label(req$years), sep = "   /   ")),
       tags$h1(req$country$name_short), tags$p(n, " of ", nrow(p$grid), " indicator-years have a point estimate. ",
       if (is.na(p$common)) "The five indicators have no common year." else
          paste("The latest year with all five indicators is", paste0(p$common, "."))),
       tags$div(class = "stamp", if (req$bundled) "UNICEF Data Warehouse and World Bank WDI" else
         "WHO Global Health Observatory · legacy OData", " · Retrieved ",
         paste(unique(substr(p$grid$retrieved_at, 1, 10)), collapse = ", "))),
    item("01", "health.html", "Country health profile", "Compare immunization, child survival and tuberculosis by year."),
    item("02", "sdg.html", "Progress towards SDG 3.2", "Check current estimates against both thresholds and explore a 2030 scenario."),
    item("03", "mortality.html", "Mortality analysis",
         if (age$status == "ok") paste("Child survival, a", age$year, "life table and an age-standardized rate for ages 5+.")
         else paste("Child survival and uncertainty bounds.", age$detail)),
    if (length(country_notes(p))) callout(paste(country_notes(p), collapse = " ")),
    part(tags$h2("Reproduce this selection"), tags$p("From the profile folder, run ",
        tags$code(paste("Rscript run.R", req$code, req$mode, min(req$years), max(req$years))), "."),
      tags$p("Keep these files together. A later live query can revise historical values. Check source terms before sharing results."),
      tags$p(class = "links", link_to("observations.csv", "Observations"), link_to("targets.csv", "Target calculations"),
             link_to("record.json", "Run record")))))
}

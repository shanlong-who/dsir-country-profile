library(ggplot2)
library(htmltools)
library(base64enc)

# Keep copyable request lines free of indentation or inserted newlines.
inline_link <- function(...) tags$a(..., .noWS = "outside")
inline_code <- function(...) tags$code(..., .noWS = "outside")
inline_em <- function(...) tags$em(..., .noWS = "outside")

# Pages are self-contained. All observations and provider strings are escaped.
page <- function(title, content, path, back = "guide.html", link = "Question guide") {
  css <- paste(readLines("style.css", encoding = "UTF-8"), collapse = "\n")
  doc <- tags$html(lang = "en",
    tags$head(tags$meta(charset = "utf-8"),
              tags$meta(name = "viewport", content = "width=device-width, initial-scale=1"),
              tags$title(paste(title, "| DSIR Field Kit")),
              tags$style(HTML(css))),
    tags$body(
      tags$header(tags$div(class = "wrap",
        tags$span(class = "brand", "DSIR / Field Kit"), inline_link(href = back, link))),
      tags$main(class = "wrap", id = "main", content),
      tags$footer(tags$div(class = "wrap", tags$span("DSIR  /  Global health data in R"),
                           inline_link(href = "#main", "Back to top")))))
  writeLines(enc2utf8(c("<!doctype html>", htmltools::doRenderTags(doc))), path, useBytes = TRUE)
}

format_value <- function(x, q, digits = if (q$measure == "deaths") 0 else 2) {
  value <- formatC(x, digits = digits, format = "f", big.mark = ",", decimal.mark = ".")
  value[is.na(x)] <- "NA"
  value
}

format_period <- function(q) {
  if (q$first == q$last) as.character(q$first) else paste(q$first, q$last, sep = "\u2013")
}

reading <- function(result) {
  q <- result$request
  d <- result$grid
  p <- result$provenance
  a <- p$coverage
  idx <- which(d$available)
  if (!length(idx)) {
    message <- if (p$source$selection_status == "empty") {
      "The live source completed the query and returned no matching observations."
    } else "The selected rows contain no usable estimates for this period."
    return(list(title = "No estimate for this selection",
                detail = paste(message, "No change was calculated. A missing value is not zero.")))
  }
  last <- tail(idx, 1)
  title <- paste(format_value(d$estimate[last], q), q$unit, "in", d$year[last])
  detail <- character()
  if (is.finite(a$endpoint_change)) {
    change <- a$endpoint_change
    delta <- format_value(abs(change), q)
    if (change == 0) {
      detail <- "The two requested years have equal point estimates."
    } else {
      direction <- if (change < 0) "lower" else "higher"
      if (as.numeric(gsub(",", "", delta, fixed = TRUE)) == 0) {
        delta <- if (q$measure == "deaths") "less than 1" else "less than 0.01"
      }
      detail <- sprintf("The %s estimate is %s %s %s than the %s estimate of %s.",
                        q$last, delta, a$change_unit, direction, q$first,
                        format_value(d$estimate[1], q))
    }
    reduction <- a$endpoint_annual_reduction_percent
    if (is.finite(reduction)) {
      if (reduction != 0 && abs(reduction) < 0.005) {
        direction <- if (reduction < 0) "increase" else "reduction"
        detail <- c(detail, paste("The annual", direction, "between endpoints is below 0.005% in magnitude."))
      } else {
        detail <- c(detail, sprintf("The annual rate of reduction between these endpoints is %.2f%%.", reduction))
        if (reduction < 0) detail <- c(detail, "A negative rate of reduction means the estimate increased.")
      }
    }
  } else if (a$age_group_changed) {
    detail <- "The age group varies. No endpoint change was calculated."
  } else if (nrow(d) > 1) {
    detail <- "At least one requested endpoint is missing. No endpoint change was calculated."
  } else detail <- "One year was requested. A trend requires observations from more than one year."
  if (!is.na(d$lower[last])) {
    detail <- c(detail, sprintf("Source bounds for %s run from %s to %s.", d$year[last],
                                 format_value(d$lower[last], q), format_value(d$upper[last], q)))
  }
  list(title = title, detail = paste(detail, collapse = " "))
}

chart <- function(result) {
  q <- result$request
  d <- result$grid
  if (!any(d$available)) return(NULL)
  # Draw each pair of consecutive observed years separately. Never bridge a gap.
  d$next_value <- c(tail(d$estimate, -1), NA_real_)
  if ("age_code" %in% names(d)) {
    same.age <- d$age_code == c(tail(d$age_code, -1), NA_character_)
    d$next_value[is.na(same.age) | !same.age] <- NA_real_
  }
  edges <- d[!is.na(d$estimate) & !is.na(d$next_value), ]
  data <- d[d$available, ]
  intervals <- data[!is.na(data$lower), ]
  figure <- ggplot(data, aes(x = year, y = estimate)) +
    geom_segment(data = edges, aes(xend = year + 1, yend = next_value),
                 linewidth = 0.8, colour = "#006c69") +
    geom_errorbar(data = intervals, aes(ymin = lower, ymax = upper), colour = "#496b7c",
                  linewidth = 0.55, width = 0.17) +
    geom_point(size = 3.3, shape = 21, fill = "#006c69", colour = "white", stroke = 0.8) +
    scale_y_continuous(labels = function(x) format(x, trim = TRUE, big.mark = ",",
                                                   scientific = FALSE),
                       expand = expansion(mult = c(0.03, 0.08))) +
    expand_limits(y = 0) +
    labs(x = NULL, y = NULL) +
    DSIR::theme_dsi(base_size = 14, grid = "y", accent = "#006c69") +
    theme(plot.margin = margin(8, 18, 8, 8))
  draw <- function(width, height, number) {
    ticks <- unique(round(seq(q$first, q$last, length.out = min(number, nrow(d)))))
    chart <- figure + scale_x_continuous(limits = range(q$years), breaks = ticks,
                                         expand = expansion(add = 0.35))
    path <- tempfile(fileext = ".png")
    ggsave(path, plot = chart, width = width, height = height, units = "in",
           dpi = 155, bg = "white")
    base64enc::dataURI(file = path, mime = "image/png")
  }
  large <- draw(9, 3.5, if (nrow(d) <= 11L) 11L else 8L)
  small <- draw(4.6, 2.9, 4L)
  desc <- paste(q$label, "in", q$country, format_period(q),
                "in", q$unit, ". See the table for annual values and missing years.")
  tags$figure(tags$picture(tags$source(media = "(max-width: 650px)", srcset = small),
                           tags$img(src = large, alt = desc)),
              tags$figcaption(paste0(q$label, " (", q$unit, "). "),
                if (nrow(intervals)) "Vertical lines show the bounds supplied by the source. "
                else "The selected source gives no bounds for these observations. ",
                "The table gives each available estimate."))
}

data_table <- function(result) {
  q <- result$request
  d <- result$grid
  age <- "age_code" %in% names(d) && !any(!is.na(d$lower))
  headings <- if (age) c("Year", "Estimate", "Age code") else c("Year", "Estimate", "Lower", "Upper")
  rows <- lapply(seq_len(nrow(d)), function(i) {
    tags$tr(tags$th(scope = "row", as.character(d$year[i])),
            tags$td(format_value(d$estimate[i], q)),
            if (age) tags$td(if (is.na(d$age_code[i])) "NA" else d$age_code[i])
            else tagList(tags$td(format_value(d$lower[i], q)), tags$td(format_value(d$upper[i], q))))
  })
  tags$table(class = "numbers", tags$caption(paste(q$label, "in", q$unit, "\u00b7 NA means unavailable.")),
             tags$thead(tags$tr(lapply(headings,
                                       function(x) tags$th(scope = "col", x)))),
             tags$tbody(rows))
}

source_note <- function(result) {
  p <- result$provenance
  s <- p$source
  tags$section(class = "end",
    tags$h2("Source and selection"),
    tags$p(s$source, ". ", inline_code(s$source_id), ". ",
           inline_link(href = s$source_url, if (s$mode == "offline") "Original data" else "Source documentation"), "."),
    tags$p(p$stratum, ". Source retrieval date ", s$retrieved_at, ". ",
           if (s$mode == "offline") "This answer uses the bundled file."
           else paste0("Backend ", s$backend, ".")),
    if (s$mode == "offline") {
      tags$p(inline_link(href = s$licence_url, s$licence), " \u00b7 ",
             inline_link(href = s$terms, "Data use conditions"), ". ", s$changes,
             " This page selects years and one indicator. It rounds values for display.")
    } else {
      tagList(tags$p(s$licence, " ", s$changes,
                     " A new run may retrieve revised estimates."),
              if (!is.null(s$citation)) tags$p(class = "small", s$citation))
    },
    tags$p(class = "small", "Prepared with DSIR ", p$versions$DSIR, " and R ", p$versions$R,
           ". Keep the source, licence, notes and record of changes with any shared extract."))
}

answer_page <- function(result, path, back) {
  q <- result$request
  p <- result$provenance
  stats <- p$coverage
  summary <- reading(result)
  flag <- if (p$source$mode == "offline") "Offline example" else "Live query"
  caveat <- switch(q$measure, deaths = "These are modelled all-cause estimates. Registered death counts can differ.",
                   u5mr = , nmr = "These are mortality rates. The bounds describe individual estimates. Comparing point estimates alone cannot establish a statistically significant change.",
                   tb = "These estimates describe incident cases per population, distinct from case notifications.",
                   "Coverage differences use percentage points. An estimate alone cannot explain why coverage changed.")
  content <- tagList(
    tags$div(class = "meta", paste(flag, q$country, format_period(q), sep = "  /  ")),
    tags$h1(q$label),
    tags$p(class = "lead", q$stratum),
    tags$div(class = "result", tags$strong(summary$title), tags$p(summary$detail)),
    tags$p(if (stats$years_requested > 1)
             paste(stats$years_with_values, "of", stats$years_requested, "requested years with estimates."),
           if (length(stats$missing_years)) paste0(" No estimate for ",
             paste(stats$missing_years, collapse = ", "), ".")),
    if (length(p$notes)) tags$p(class = "warn", paste(p$notes, collapse = " ")),
    chart(result),
    if (stats$years_with_values) tags$p(class = "small", caveat),
    tags$nav(inline_link(href = "data.csv", download = NA, "Annual data (CSV)"),
             inline_link(href = "provenance.json", download = NA, "Source record (JSON)"),
             inline_link(href = "reproduce.R", download = NA, "R script")),
    tags$section(tags$h2("Annual estimates"), data_table(result),
      if ("age_code" %in% names(result$grid))
        tags$p(class = "small", "The source reports age groups in months (M) or years (Y). For instance, M12T23 means 12 to 23 months.")),
    source_note(result),
    tags$section(tags$h2("Reproduce this answer"),
      tags$p("In the extracted kit, work from the ", inline_code("assistant"),
             " folder. Save only this line in ", inline_code("request.txt"), "."),
      tags$pre(inline_code(q$line)),
      if (q$src != "offline") tags$p(class = "warn",
        "The live command contacts a public data service. It sends the country and selection. Use it only if that is your intended source."),
      tags$pre(inline_code(if (q$src == "offline") "Rscript ask.R" else "Rscript ask.R --live")),
      tags$details(tags$summary("Show the R code"), tags$pre(inline_code(paste(reproduction(q), collapse = "\n"))))))
  page(paste(q$country, q$label), content, path, back)
}

write_answer <- function(result, folder = NULL, back = "../../guide.html") {
  if (is.null(folder)) {
    if (!dir.exists("answers")) dir.create("answers")
    prefix <- paste0(result$request$iso, "-", result$request$key, "-")
    folder <- tempfile(prefix, tmpdir = "answers")
  }
  require_true(!file.exists(folder) && dir.create(folder, recursive = TRUE),
               "Use a fresh destination to preserve previous answers.")
  csv <- file.path(folder, "data.csv")
  script <- file.path(folder, "reproduce.R")
  write.csv(result$grid, csv, row.names = FALSE, fileEncoding = "UTF-8", na = "NA")
  writeLines(reproduction(result$request), script, useBytes = TRUE)
  p <- result$provenance
  p$csv_sha256 <- digest::digest(file = csv, algo = "sha256")
  p$script_sha256 <- digest::digest(file = script, algo = "sha256")
  jsonlite::write_json(p, file.path(folder, "provenance.json"), pretty = TRUE,
                       auto_unbox = TRUE, digits = NA, na = "null")
  path <- file.path(folder, "answer.html")
  answer_page(result, path, back)
  message("Open ", normalizePath(path, winslash = "/"))
  invisible(path)
}

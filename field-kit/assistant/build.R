# Build all browser-ready answers in a clean extracted kit. Local examples only.
source("engine.R")
source("render.R")

evidence_lines <- function(results) {
  # Preserve public source credits and the exact retrieval times supplied with the kit.
  heading <- c("DSIR Field Kit | Offline evidence | National annual estimates",
    "The five source records below apply to all observation rows with the same measure key.",
    "Years run from 2015 through 2025. NA = unavailable. The lower and upper fields are source bounds.",
    "Rows are displayed to two decimals. The answer CSV files preserve additional precision.",
    "Retain source credit, licences, links, country notes and this description of changes when sharing.",
    "Changes include selecting national observations, aligning years and rounding for display. No imputation.",
    "Offline data sources are distinct from the live WHO and UN queries. No live results are stored.",
    "Country codes | PHL Philippines | LAO Lao PDR | VNM Viet Nam | PRK DPR Korea",
    "The answer file location is assistant/library/ISO3-measure/answer.html in the extracted kit.")
  descriptions <- lapply(results[seq_along(offline.keys)], function(res) {
    p <- res$provenance
    s <- p$source
    c("", paste("MEASURE", res$request$key, p$indicator, p$unit, sep = " | "),
      paste("Population", p$stratum, sep = " | "),
      paste("Source ID", s$source_id, s$source, sep = " | "),
      paste("Accessed", s$retrieved_at, sep = " | "),
      paste("Data URL", s$source_url, sep = " | "),
      paste("Licence", s$licence, s$licence_url, sep = " | "),
      paste("Conditions", s$terms, sep = " | "))
  })
  rows <- lapply(results, function(res) {
    q <- res$request
    d <- res$grid
    note <- res$provenance$notes
    c("", if (length(note)) paste("NOTE", q$iso, q$key, paste(note, collapse = " "), sep = " | "),
      "ISO3|measure|year|estimate|lower|upper",
      paste(d$iso3, d$measure, d$year, format_value(d$estimate, q),
            format_value(d$lower, q), format_value(d$upper, q), sep = "|"))
  })
  c(heading, unlist(descriptions, use.names = FALSE), unlist(rows, use.names = FALSE))
}

answer_browser <- function(results) {
  labels <- c(mcv2 = "MCV2", dtp3 = "DTP3", u5mr = "Under-five", nmr = "Neonatal", tb = "TB")
  rows <- lapply(country.codes, function(iso) {
    name <- results[[paste0(iso, "-mcv2")]]$request$country
    cells <- lapply(names(labels), function(key) {
      id <- paste(iso, key, sep = "-")
      title <- results[[id]]$request$label
      tags$td(inline_link(href = paste0("library/", id, "/answer.html"),
                     "aria-label" = paste(name, title), labels[[key]]))
    })
    tags$tr(tags$th(scope = "row", paste(name, paste0("(", iso, ")"))), cells)
  })
  tags$table(class = "directory",
    tags$thead(tags$tr(lapply(c("Country", "Measles", "DTP", "Mortality", "Mortality", "Incidence"),
                              function(x) tags$th(scope = "col", x)))),
    tags$tbody(rows))
}

guide <- function(results, example, target) {
  starter <- paste(readLines("starter.txt", encoding = "UTF-8"), collapse = "\n")
  answer <- reading(example)
  content <- tagList(
    tags$div(class = "meta", "Ask a question  /  Check the source  /  Reproduce the answer"),
    tags$h1("Ask about a health indicator"),
    tags$p(class = "lead", "Read the saved answers in your browser, ask an AI assistant for help or use R for a new query. This kit makes no connection to an AI service."),
    tags$div(class = "result",
      tags$strong("How did under-five mortality change in the Philippines from 2015 to 2024?"),
      tags$p(answer$title, ". ", answer$detail),
      tags$p(inline_link(href = "example/answer.html", "Check the chart, annual values and R code"))),
    tags$nav(inline_link(href = "#browse", "Browse offline answers"),
             inline_link(href = "#ask", "Ask an assistant"), inline_link(href = "#run", "Run a request in R"),
             inline_link(href = "#live", "Choose a live source")),
    tags$section(id = "browse",
      tags$h2("Browse the saved answers"),
      tags$p("These four teaching examples cover 2015 to 2025. Select a country and a measure, then use the annual table to check your years. The DPR Korea TB page shows how to report a series with no estimates. For other countries, use the ", inline_link(href = "#run", "offline R runner"), "."),
      answer_browser(results),
      tags$p(class = "small", "MCV2 and DTP3 measure second-dose measles and third-dose DTP coverage. Mortality rates cover both sexes per 1,000 live births. TB incidence is per 100,000 people per year."),
      tags$p("These examples use the UNICEF Data Warehouse and the World Bank. See the ",
             inline_link(href = "../profile/DATA-SOURCES.md", "data sources and reuse notes"), ".")),
    tags$section(id = "ask", class = "end",
      tags$h2("Ask in your own words"),
      tags$ol(
        tags$li("Open the ", inline_link(href = "starter.txt", "starter text"),
                " and copy it into a chat. Add one question. For example, ",
                inline_em("What was second-dose measles coverage in Viet Nam in 2024?")),
        tags$li("For an answer with numbers, attach only the ",
                inline_link(href = "evidence.txt", download = NA, "public evidence file"),
                " if your service allows text attachments. It covers just the four countries above. Read its credits first. For other countries or without the file, expect a request line and no figures."),
        tags$li("Check the country, year, measure and population in the reply. For this example the request is ",
                inline_code("DSIR1 offline VNM mcv2 2024 2024"), ". Compare the answer with the ",
                inline_link(href = "library/VNM-mcv2/answer.html", "Viet Nam table"),
                ". It reports 95 percent for 2024.")),
      tags$p(class = "warn", "Keep private, patient and internal information out of the chat. Do not run code supplied by a chatbot. The local runner reads only one checked request line."),
      tags$details(tags$summary("Read the full assistant instructions"), tags$pre(starter))),
    tags$section(id = "run", class = "end",
      tags$h2("Select your own years in R"),
      tags$p("Open the extracted kit in RStudio. Set the working directory to the ",
             inline_code("assistant"), " folder. Once, with an internet connection, install the required R packages in the R console."),
      tags$pre(inline_code(paste0('install.packages(c("DSIR", "ggplot2", "yaml", "digest",\n',
                                '                   "jsonlite", "htmltools", "base64enc"))'))),
      tags$p("The examples use the CRAN interface in DSIR 1.0.0. After installation the offline runner uses the bundled data for countries in ", inline_code("DSIR::who_countries"), " from 2015 through 2025. Available years vary. Check the age codes when comparing vaccine coverage."),
      tags$ol(
        tags$li("Open ", inline_link(href = "request.txt", "request.txt"),
                " in a text editor. Keep only one request line. The default reproduces the Philippines example."),
        tags$li("In the RStudio console run ", inline_code('source("ask.R")'),
                ". Alternatively run ", inline_code("Rscript ask.R"), " in the terminal."),
        tags$li("Open the printed path to ", inline_code("answer.html"),
                ". The new folder also contains a CSV, a source record and an R script. A failed request produces no new answer. Check the console before opening an earlier file.")),
      tags$pre(inline_code("DSIR1 offline PHL u5mr 2015 2024")),
      tags$p("To try a country outside the four teaching examples, use ", inline_code("DSIR1 offline THA tb 2020 2020"), " for TB incidence in Thailand."),
      tags$p("Use single spaces. Put the source, ISO3 country code, measure, first year and last year after ",
             inline_code("DSIR1"), ". For one year, enter that year twice. Use ",
             inline_code("mcv2"), ", ", inline_code("dtp3"), ", ", inline_code("u5mr"),
             ", ", inline_code("nmr"), " or ", inline_code("tb"), " for the five measures above.")),
    tags$section(id = "live", class = "end",
      tags$h2("Choose a live source"),
      tags$p("To query a public provider, first check the line in ", inline_code("request.txt"),
             ". In the RStudio terminal use ", inline_code("Rscript ask.R --live"),
             ". This sends the selection to the named service. Use countries listed in ",
             inline_code("DSIR::who_countries"), ". Data availability varies by country and year."),
      tags$h3("WHO Global Health Observatory"),
      tags$p("Use ", inline_code("gho"), " with the five indicators above. For under-five mortality ",
             inline_code("u5mr-f"), " selects females and ", inline_code("u5mr-m"),
             " selects males. The legacy OData query keeps population dimensions. Use years from 1990 through the current year."),
      tags$pre(inline_code("DSIR1 gho THA u5mr 2015 2024")),
      tags$h3("UN SDG 3.2.1"),
      tags$p("Use ", inline_code("sdg"), " only for under-five mortality. Select both sexes with ",
             inline_code("u5mr"), " or use a sex-specific key. The runner checks SH_DYN_MORT, age under five, global reporting and units. Request years from 1990 through the current year."),
      tags$pre(inline_code("DSIR1 sdg PHL u5mr-f 2022 2023")),
      tags$h3("WHO Global Health Estimates"),
      tags$p("Use ", inline_code("ghe"), " with ", inline_code("deaths"),
             " to select the estimated all-cause death count for both sexes and all ages via xMart. This kit accepts 2000 through 2023."),
      tags$pre(inline_code("DSIR1 ghe PHL deaths 2021 2021")),
      tags$p(class = "warn", "A successful empty query means the selection returned no observations. A failed or incomplete query stops. Never substitute a different source or fill a missing year with zero."),
      tags$p("For more examples, see the ", inline_link(href = "README.md", "technical guide"), " and ",
             inline_link(href = "cases.csv", "test questions"), ".")))
  page("Ask about a health indicator", content, file.path(target, "guide.html"),
       back = "../START.html", link = "Field kit home")
}

build_examples <- function(target = ".") {
  files <- c("example", "library", "guide.html", "evidence.txt")
  require_true(!any(file.exists(file.path(target, files))),
               "Use a fresh output folder. Existing answers have been left in place.")
  results <- list()
  for (iso in country.codes) {
    for (key in names(offline.keys)) {
      line <- paste("DSIR1 offline", iso, key, "2015 2025")
      id <- paste(iso, key, sep = "-")
      results[[id]] <- answer_request(line)
      write_answer(results[[id]], file.path(target, "library", id))
    }
  }
  example <- answer_request("DSIR1 offline PHL u5mr 2015 2024")
  write_answer(example, file.path(target, "example"), back = "../guide.html")
  writeLines(enc2utf8(evidence_lines(results)), file.path(target, "evidence.txt"), useBytes = TRUE)
  guide(results, example, target)
  invisible(results)
}

if (sys.nframe() == 0L) build_examples()

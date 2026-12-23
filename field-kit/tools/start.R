# Generate a local entry point for both the full and the compact copy.
write_start <- function(profiles, full = TRUE) {
  ph <- profiles[["PHL"]]
  panel <- function(path, name, detail) tags$a(class = "listlink", href = path,
       tags$b(paste(name, "↗")), tags$small(detail))
  lane <- function(n, title, left, right) {
    tags$section(class = "lane", id = c("country","class","ask")[n],
      tags$span(class = "n", sprintf("%02d", n)), tags$div(tags$h2(title), left), tags$aside(right))
  }
  prompt <- paste(readLines("assistant/starter.txt", encoding = "UTF-8"), collapse = "\n")
  example <- "How did under-five mortality change in the Philippines from 2015 to 2024?"
  chart <- trajectory(ph$series[[3]], ph$t[1, ], 2015)
  chart$children <- chart$children[1]
  country.link <- if (full) "reports/index.html" else "atlas.html#PHL"
  header <- tags$header(class = "mast", id = "top", tags$strong(tags$b("DSIR"), "   /   Field Kit"),
    tags$nav(class = "nav", link_to("#country", "Reports"), link_to("#class", "Teaching"),
      link_to("#ask", "Ask with AI")), tags$span(class = "stamp", "Edition 1.0.1    ·    December 2026"))
  hero <- tags$section(class = "cover",
    tags$div(flag("Global health data science with R"),
      tags$h1("Health indicators for 194 countries"),
      tags$p("Explore national estimates, teach a class or check an AI answer. Open the examples offline in your browser. Run the R scripts to change the years or request new data."),
      tags$p(class = "links", link_to("atlas.html", "Choose a country  →"),
        link_to("https://github.com/shanlong-who/dsir-country-profile/releases/download/field-kit-v1.0.1/DSIR-Field-Kit-1.0.1-Public.zip","Download kit ↓"))),
    tags$figure(tags$figcaption("Philippines · Under-five mortality"),
      tags$div(class = "stamp", "Per 1,000 live births   /   Both sexes"),
      chart$children[[1]],
      tags$div(class = "stamp", "Dots show UN IGME estimates. The horizontal line marks the SDG threshold of 25. The dashed path assumes the same annual pace to 2030."),
      tags$p(class = "hint", link_to("reports/PHL/sdg.html", "Explore the scenario →"))))
  reports <- lane(1, "Make a country report",
    tagList(tags$p("Use one country code to generate a health profile, an SDG 3.2 progress report and a mortality analysis. Each set includes data tables and a source record."),
      tags$h3("Run it in RStudio"), tags$p("Open the project in ", tags$code("profile"), ". Edit the country code in ",
        link_to("profile/run.R", "run.R"), " and click Source. Or enter this in the RStudio Terminal."),
      tags$pre("Rscript run.R THA offline"),
      fine("The included period is 2015–2025. Switch to live for WHO GHO and optional age-specific mortality. Historical estimates can change."),
      tags$details(tags$summary("First-time setup for all three modules"),
        tags$p("In the R console, install the packages once with internet access. The kit uses the DSIR 1.0.0 interface or later."),
        tags$pre('install.packages(c("DSIR", "digest", "yaml",\n  "htmltools", "jsonlite", "ggplot2", "base64enc"))'),
        tags$p("Open ", link_to("check-setup.R", "check-setup.R"), " to check your installed versions without changing them."))),
    tagList(flag("Open a report"),
      if (full) panel(country.link, "All country report sets", "Three reports and supporting files for each country"),
      panel("reports/PHL/health.html", "Philippines", "Compare the latest and common years"),
      panel("reports/LAO/health.html#vaccines", "Lao PDR", "Distinguish a recorded zero from a gap"),
      panel("reports/VNM/sdg.html", "Viet Nam", "Compare the fitted and required pace"),
      panel("reports/PRK/mortality.html", "DPR Korea", "Read uncertainty bounds and the source note")))
  classroom <- lane(2, "Teach a class",
    tagList(tags$p("A table has a row for 2025. Can a student use it as the final year of a mortality trend? Learners check the data, calculate annual change in two ways and explain their choice."),
      tags$h3("60 minutes"), tags$p("Use slides 1–10 and the first four exercises."),
      tags$h3("180 minutes"), tags$p("Continue through slide 19 for a vaccine coverage exercise, an AI critique and a Viet Nam assignment."),
      tags$p(class = "links", link_to("student-kit.zip", "Student files only ↓")),
      fine("Extract the student archive before opening the workbook. Keep its data and scripts together.")),
    tagList(flag("Class materials"),
      panel("teach/instructor.html", "Teaching plan", "Timings, setup and troubleshooting"),
      panel("teach/workshop.html", "Presentation", "19 slides · scroll on a phone or use the arrow keys on a computer"),
      panel("teach/student.html", "Student workbook", "Exercises, data checks and the final assignment"),
      tags$p(class = "hint", "A4 print copies    ·    ", link_to("print/student.pdf", "Workbook"), "    ·    ",
        link_to("print/instructor.pdf", "Guide"))))
  assistant <- lane(3, "Check an AI answer",
    tagList(tags$p("Start with a public question. For any country, open its entry in the ",
       link_to("atlas.html", "atlas"), " and expand the AI section. Copy that country’s evidence into a chat and add your question. Check the answer against the table."),
       tags$h3("Try a worked question"), tags$p(tags$em(example)),
       tags$details(tags$summary("Copy the starter and question"),
         tags$p("Select the full text below and copy it. For this example attach only ",
           link_to("assistant/evidence.txt", "evidence.txt"), " if the chat accepts text files."),
         tags$textarea(readonly = "readonly", rows = 7, `aria-label` = "Example starter and question",
             paste(prompt, example, sep = "\n"))),
       fine("This kit sends nothing to an AI service. Keep patient data, internal documents and credentials out of chats.")),
    tagList(flag("Verify the result"),
      panel("assistant/guide.html", "Question guide", "20 ready-made answers and instructions for the local runner"),
      panel("assistant/example/answer.html", "Philippines answer", "Annual rows, a chart and reproducible R code"),
      panel("assistant/starter.txt", "Reusable instructions", "Prepare a single request for GHO, GHE, SDG or offline data"),
      panel("assistant/evidence.txt", "Four-country teaching extract", "Public data for the Philippines, Lao PDR, Viet Nam and DPR Korea")))
  foot <- tags$div(class = "sources", fine("Chart adapted from UN IGME estimates via the ",
    link_to("https://data.unicef.org/resources/dataset/under-five-mortality-data/", "UNICEF Data Warehouse"),
    " under ", link_to("https://creativecommons.org/licenses/by/3.0/igo/", "CC BY 3.0 IGO"),
    ". National total, both sexes, 2015–2024. DSIR calculations use a log-linear fit and a conditional scenario. ",
    link_to("profile/README.md", "Source notes and methods"), " · ", link_to("README.md","Kit guide")))
  write_page("START.html", "DSIR Field Kit · Country reports, teaching and AI",
    tagList(header, tags$main(hero, reports, classroom, assistant, foot),
      tags$footer(class = "base", link_to("https://shanlong-who.github.io/DSIR/", "DSIR documentation"),
        link_to("https://cran.r-project.org/package=DSIR", "DSIR on CRAN"),
        link_to("#top","Back to top ↑"))), c("profile/assets/field.css", "tools/start.css"))
}

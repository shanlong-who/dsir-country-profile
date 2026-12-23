# DSIR Field Kit

[Open the public kit](https://shanlong-who.github.io/dsir-country-profile/field-kit/) or [download the offline edition](https://github.com/shanlong-who/dsir-country-profile/releases/download/field-kit-v1.0.1/DSIR-Field-Kit-1.0.1-Public.zip). Extract the whole archive and open START.html in a browser. Keep the folders together. This edition covers 2015–2025. The last observation varies by indicator and country. The HTML pages, slides, handouts and precomputed answers work locally without R, a server or an account.

## Choose a task

| Task | First step | What you get |
|---|---|---|
| Look up a country | Open [the atlas](https://shanlong-who.github.io/dsir-country-profile/field-kit/atlas.html) and use Find with a country name or ISO3. | A printable country summary, annual estimates and public evidence for a chat. |
| Make a report | Open the RStudio project in `profile`. Change the country in [run.R](profile/run.R) and click Source. | A new country health profile, SDG 3.2 comparison, mortality report, CSVs and a source record. |
| Teach a class | Use [the instructor guide](https://shanlong-who.github.io/dsir-country-profile/field-kit/teach/instructor.html) and [slides](https://shanlong-who.github.io/dsir-country-profile/field-kit/teach/workshop.html). | A 60-minute class or a 180-minute workshop, editable Quarto documents, exercises, a rubric and A4 print copies. |
| Give work to students | Distribute [student-kit.zip](https://shanlong-who.github.io/dsir-country-profile/field-kit/student-kit.zip) on its own. | A workbook, setup check, three R scripts and the required public data. |
| Ask about data | Read [the question guide](https://shanlong-who.github.io/dsir-country-profile/field-kit/assistant/guide.html). | A way to turn a question into a checked local request and verify the answer. |

The complete archive includes reports named by country code. This directory contains the sources for the published kit. The generated pages are in the release and on the website.

## Reproduce with R

Run [check-setup.R](check-setup.R) in a fresh session to see which library and DSIR version are active. It makes no changes. Install any missing packages before going offline.

```r
install.packages(c("DSIR", "digest", "yaml", "htmltools",
                   "jsonlite", "ggplot2", "base64enc"))
```

Use [DSIR](https://cran.r-project.org/package=DSIR) 1.0.0 or later. The examples use its published 1.0.0 interface. They do not require a development build. R 4.6.2 was used for validation. RStudio includes a terminal for commands beginning with `Rscript`. Run R code such as `source("lab.R")` in the R console. Each module has its own working directory.

- [Country methods and source notes](profile/README.md) cover year selection, data gaps, provenance and age standardization.
- [Teaching instructions](teach/README.md) explain how to change the slides or exercises in a working copy.
- [Assistant instructions](assistant/README.md) describe the request grammar and provider checks. Every live request is deliberate. No part of this kit connects to an AI provider.
- [Rebuild and test](tools/README.md) explains how to produce a fresh local copy from the sources and verified inputs.

## Interpretation and reuse

Preserve units, population definitions, time windows, source notes and missing values. The atlas uses point estimates and conditional scenarios. These do not establish causation or forecast probabilities. A later online query may use a different edition or age schedule.

Keep the original [software licence](profile/LICENSE), [source notices](profile/DATA-SOURCES.md) and the [global register](profile/data/world-sources.csv) with copies. Rights in data and other materials remain with their respective holders. Before sharing live outputs, check the terms for the particular series. Cite DSIR with `citation("DSIR")`, credit the original producers and state the selection, access date and changes. Use only public aggregates for the chat exercises.

After using the kit, you may report a reproducible issue through the [DSIR repository](https://github.com/shanlong-who/DSIR). If you want to describe a public application, use the [optional use case form](https://github.com/shanlong-who/DSIR/issues/new?template=use-case.yml). Do not include personal records, private links or internal reports.

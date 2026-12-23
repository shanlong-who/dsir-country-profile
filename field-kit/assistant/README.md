# Ask a health data question with DSIR

Start with [the question guide](https://shanlong-who.github.io/dsir-country-profile/field-kit/assistant/guide.html) or the [Philippines example](https://shanlong-who.github.io/dsir-country-profile/field-kit/assistant/example/answer.html). Offline, open `guide.html` and `example/answer.html` in the extracted `assistant` folder. Both work in a browser without R or an account.

## Three ways to get an answer

1. **Read an existing answer.** The [browser tables](https://shanlong-who.github.io/dsir-country-profile/field-kit/assistant/guide.html#browse) cover the Philippines, Lao PDR, Viet Nam and DPR Korea. They include five measures and all years from 2015 through 2025. Read the annual rows for a shorter period. Each summary describes its own requested period.
2. **Ask in everyday language.** Paste [the starter](starter.txt) into a chat and add one question. For these four countries you can attach [the public evidence file](https://shanlong-who.github.io/dsir-country-profile/field-kit/assistant/evidence.txt) (`evidence.txt` in this folder) if your service accepts text files. It contains rounded observations, source notes and credits. Keep private material out of the chat. Check the answer against the annual table and the source record. The kit itself never contacts an AI service.
3. **Run the exact years.** Use the local R runner for the 194 country codes in the bundled global extract, for a different period or for a deliberate live request. No AI service or key is required. Missing observations remain missing.

## First run in RStudio

Set the working directory to the extracted `assistant` folder. Keep the adjacent `profile` folder intact. Install these packages once while online.

```r
install.packages(c("DSIR", "ggplot2", "yaml", "digest",
                   "jsonlite", "htmltools", "base64enc"))
```

The examples use the [CRAN DSIR](https://cran.r-project.org/package=DSIR) 1.0.0 interface and were checked with R 4.6.2. Save one line in [request.txt](request.txt) as plain UTF-8 text. The default is shown below.

```text
DSIR1 offline PHL u5mr 2015 2024
```

In the RStudio console run the trusted local script.

```r
source("ask.R")
```

Or use `Rscript ask.R` in the RStudio terminal. The terminal also supports `Rscript ask.R --live` for requests to a named live provider. The plain command refuses a live request. A provider request sends the public selection to that service. A local offline request stays offline even with the flag.

Open the printed path to the new `answers/` subfolder. Each successful run creates its own folder. If a run fails, previous results remain in place. A partial folder without an answer page is incomplete.

| File | Contents |
|---|---|
| `answer.html` | Browser summary, source and annual estimates. An embedded chart appears if any estimate is available. |
| `data.csv` | One row per requested year, numeric values, lower and upper bounds, units and population. Offline vaccination extracts include the source age code. |
| `provenance.json` | Original request, source, notes, time of retrieval, selection, coverage, software versions and checksums. |
| `reproduce.R` | R code that uses the trusted helper files in this folder. Run it from `assistant`. Live reproductions require the explicit `--live` flag and may retrieve revised values. |

For example, use `Rscript example/reproduce.R` from this folder. Keep the files together. The copyable request line is data. Never enter it as a shell or R command, and never execute assistant-generated code.

## Request contract

Use six fields separated by single ASCII spaces. The first field is always `DSIR1`, followed by the source, uppercase ISO3 country code, measure, inclusive first year and inclusive last year. Repeat the year for one year. Only one line is accepted. The program has no free-form URL, path or code field. R validates the syntax and supported combinations. You still need to check that the request reflects the question you meant to ask.

| Source | Measures | Years | Interpretation |
|---|---|---|---|
| `offline` | `mcv2`, `dtp3`, `u5mr`, `nmr`, `tb` | 2015–2025 | Bundled national estimates with [source-specific terms](../profile/DATA-SOURCES.md). |
| `gho` | Five measures above, plus `u5mr-f`, `u5mr-m` | 1990–current year | [WHO GHO](https://www.who.int/data/gho/info/gho-odata-api), legacy OData, country and annual records only. |
| `sdg` | `u5mr`, `u5mr-f`, `u5mr-m` | 1990–current year | [UN SDG 3.2.1](https://unstats.un.org/sdgs/metadata/files/Metadata-03-02-01.pdf), SH_DYN_MORT, under five, global reporting. |
| `ghe` | `deaths` | 2000–2023 | [WHO Global Health Estimates](https://www.who.int/data/global-health-estimates), xMart, all causes, all ages and both sexes. A modelled count can differ from a registered count. |

These ranges limit the requests. Actual coverage varies. To list the country codes in R use `DSIR::who_countries[c("iso3", "name_short")]`.

| Measure | Meaning | Offline source ID | GHO ID |
|---|---|---|---|
| `mcv2` | Second measles dose coverage at the locally recommended age, percent | IM_MCV2 | MCV2 |
| `dtp3` | Third DTP dose coverage among one-year-olds, percent | IM_DTP3 | WHS4_100 |
| `u5mr` | Under-five mortality rate per 1,000 live births, both sexes | CME_MRY0T4 | MDG_0000000007 |
| `nmr` | Neonatal mortality rate per 1,000 live births in days 0–27, both sexes | CME_MRM0 | WHOSIS_000003 |
| `tb` | Estimated TB incidence per 100,000 people per year | SH.TBS.INCD | MDG_0000000020 |

The under-five suffixes `-f` and `-m` select females and males in the supported live sources. They do not select separate rates in the national offline files. The GHO selection keeps the total across wealth groups. The SDG selection checks the specific rate series, age, sex, reporting type and units. Never average totals with their components.

## Reading the results

The runner checks the public files against their checksums. The four teaching examples use their original extracts. Other country codes use the global extract. Access dates, source files and notes can differ. The offline files and a new API query may reflect different revisions. Preserve the credits, source links, usage conditions, notes and change history if sharing. Check source terms separately before sharing live results.

A successful response can yield an empty selection, especially after a local series or population filter. A failed or incomplete response stops. A response with unexpected dimensions or duplicate years also stops. No fallback source is substituted. The CSV keeps all requested years. `NA` means unavailable. A supplied zero remains zero.

Endpoint differences use unrounded values. Coverage changes are in percentage points. If both requested endpoints are present and positive, the two mortality rates and TB incidence also report `100 * DSIR::aarr(year, value, method = "endpoint")` on those endpoints. A positive rate of reduction indicates a decline. A missing endpoint prevents a comparison. For vaccination series with different age codes, compare the population definitions first. The runner withholds the change and breaks the chart line where the age code changes. The source bounds concern individual estimates. They do not provide a test of change or a causal explanation.

## Check or rebuild

- Run `Rscript test.R` here for the offline checks. The tests create a fresh temporary output, compare all 970 offline series with the source grid, check 24 question fixtures and test malformed requests, duplicate rows, disaggregation, missingness and failures. Set `DSIR_RUN_LIVE_TESTS=true` in the test process only if you also want three public live queries.
- For a clean rebuild, put the maintained scripts, CSS, CSV, README and starter and request files into a fresh `assistant` folder next to the supplied `profile` folder. Run `Rscript build.R`. The build leaves existing generated examples untouched. It only creates the local evidence file, guide, worked example and four-country answer library.
- To test a chat assistant, use [cases.csv](cases.csv). Provide only the starter, the question and, if applicable, the evidence file. Hide the answer key. Record the first reply, model, date, evidence access and the expected action. Check exact request, population, units, missing years, notes and source. A request-only test cannot establish the correctness of a model's numeric answer. These prompted checks measure the workflow separately from spontaneous discovery of DSIR.

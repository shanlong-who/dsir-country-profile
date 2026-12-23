# DSIR country health profile

[**DSIR Field Kit for 194 countries**](https://shanlong-who.github.io/dsir-country-profile/field-kit/) · [Country atlas](https://shanlong-who.github.io/dsir-country-profile/field-kit/atlas.html) · [Classroom materials](https://shanlong-who.github.io/dsir-country-profile/field-kit/#class) · [Check an AI answer](https://shanlong-who.github.io/dsir-country-profile/field-kit/assistant/guide.html) · [Offline kit and checksums](https://github.com/shanlong-who/dsir-country-profile/releases/tag/field-kit-v1.0.1)

The Field Kit adds three reports per country, a hands-on R workshop and scripts for checking public health estimates. The original four-country template and downloads are below.

[Explore the examples](https://shanlong-who.github.io/dsir-country-profile/) · [Download the template](https://github.com/shanlong-who/dsir-country-profile/releases/latest/download/dsir-country-profile.zip) · [Download four reports](https://github.com/shanlong-who/dsir-country-profile/releases/latest/download/example-reports.zip) · [Release archive](https://github.com/shanlong-who/dsir-country-profile/releases)

[![Philippines report](website/philippines.png)](website/philippines.png)

Screenshot adapted from UNICEF Data Warehouse (WHO/UNICEF WUENIC 2025 revision and UN IGME, [CC BY 3.0 IGO](https://creativecommons.org/licenses/by/3.0/igo/)) and The World Bank: World Development Indicators: Global Tuberculosis Report, World Health Organization (WHO) ([CC BY 4.0](https://creativecommons.org/licenses/by/4.0/), [World Bank dataset terms](https://www.worldbank.org/ext/en/legal/terms-conditions/datasets)). Accessed 19 December 2026. The report selects national series, aligns years and rounds values for display.

Explore vaccination, child survival and TB incidence in a single report.
Try PHL, LAO, VNM or PRK offline, then choose another country for a live query.
See [data sources and rights](DATA-SOURCES.md) before reusing the examples.


Open `dsir-country-profile.Rproj` in RStudio. The project runs independently of
the DSIR source tree. No package checkout, website build or account is required.
The English report is a single HTML file with its styles, charts and outline embedded.

## First render

Install R and the Quarto CLI (or use the version bundled with RStudio).
The tested environment used R 4.6.2 and Quarto 1.10.18. Once, while connected,
install the reporting packages into your preferred R library.

```r
install.packages(c("rmarkdown", "knitr", "quarto", "htmltools", "yaml",
                   "digest", "base64enc"))
```

Open `country-profile.qmd` and click **Render**. The default output is
`outputs/country-profile.html`. The next click replaces that report.
Edit the parameters at the top of the document to change the country or period.

```yaml
params:
  iso3: "LAO"
  data_mode: "offline"
  year_from: 2015
  year_to: 2025
```

Offline mode reads verified CSV snapshots for PHL, LAO, VNM and PRK.
Any subrange of 2015–2025 is valid. No DSIR installation is needed for
this mode. A request outside a snapshot stops with an explanation.
Opening the HTML does not require R or internet access.

## Live data and additional countries

For live queries, install [DSIR 1.0.0 from CRAN](https://CRAN.R-project.org/package=DSIR).
This template uses the legacy WHO GHO OData API explicitly. It needs an
internet connection.

```r
install.packages("DSIR")
packageVersion("DSIR")
```

Choose an ISO3 code supported by `DSIR::who_countries` and change `data_mode` to
`"live"`. Service availability and observation coverage vary. A live render
never changes a snapshot. An incomplete or failed response stops the render.
An earlier HTML file may still exist after a failed run. Check the render log
and the retrieval times in **Sources & data**.

For separate output names, run these commands in the RStudio Terminal
from the project root. The optional year pair defaults to 2015 and 2025.
The same country, mode and dates reuse the same output name.

```sh
Rscript render.R PHL offline
Rscript render.R LAO offline 2019 2024
Rscript render.R VNM live
Rscript render.R PRK offline
Rscript save-snapshot.R THA 2015 2025
Rscript render.R THA offline
```

The snapshot command performs live queries and writes a new CSV and SHA-256
file under `data/local/`. It refuses to overwrite either file. Keep these
pairs together without converting line endings. Use a fresh project copy when updating a saved query.
The four bundled examples are protected. The command-line renderer writes
live reports to `outputs/live/` and offline reports to `outputs/`.
The RStudio Render button uses the same default output name in either mode.
All local snapshots and outputs are excluded from the public build.
Check provider terms before sharing results from the live service.

## Reproduce an earlier environment

Existing installations of DSIR 0.15.0 remain supported. With that version,
the template attaches the package during live queries for the country lookup.
New installations should use the CRAN instructions above.

To reproduce the data client in a separate R library, install the pinned version.

```r
install.packages("remotes")
remotes::install_github("shanlong-who/DSIR@a7bdb937f6e7b80ba86698ac26d0cf35d4de2c39",
                        upgrade = "never")
```

Alternatively, to restore the full recorded environment in a fresh copy of
the project, install `renv`, run `renv::activate()` and then `renv::restore()`
from the project root. This uses the network. There is no automatic restore.

## Reading the report

- Latest available uses each indicator's last numeric year. Common year uses
  the most recent intersection of the five year sets. Only the overview table
  changes. If the intersection is empty the second control is disabled.
- Each miniature chart has its own vertical scale. Larger mortality charts share
  a scale. Gaps break lines. One observation appears as a point. Bounds come
  from the source. No uncertainty level is assumed.
- The availability grid counts numeric indicator–year pairs. It does not measure
  service coverage. An empty result for one endpoint does not establish a
  country's lack of data in other sources.
- Expand the five source panels to inspect rounded annual values and timestamps.
  The CSV snapshots retain unrounded values. Source links may download a larger
  file or return revisions. Public examples cover 2015–2025. The last available
  year is 2025 for immunization and 2024 for both mortality indicators and
  available TB estimates. The WDI series has no TB bounds. DPR Korea has no
  TB estimates in this extract. Lao PDR has no MCV2 rows for 2015–2016.
  Its 2017 value is zero.

## Data and code

- The offline CSVs use UNICEF and World Bank WDI. See
  [data sources and rights](DATA-SOURCES.md) and the [source register](data/sources.csv).
  The MIT licence covers original software. Each dataset retains its own terms.
- To rebuild the examples, save each unique input from the register in a
  separate folder under its listed file name. Run
  `Rscript data-raw/rebuild-examples.R INPUT_FOLDER NEW_OUTPUT_FOLDER`.
  This requires the exact source bytes. Provider updates will stop the check.
  Rendering the bundled CSVs requires no new downloads.
- `config/indicators.yml` lists codes, units and population filters in report
  order. Absent dimensions must be empty. Mortality series select both sexes
  and the stated age groups. Under-five mortality also selects all wealth groups.
  The report layout is designed for these five specific indicators.
- `R/data.R` validates requests, response status, unique annual keys, estimates
  and bounds. Missing numeric values stay missing. `R/charts.R` produces SVG.
  `R/report.R` builds tables and text. `assets/report.html` and
  `assets/profile.css` control layout.
- Run `Rscript tests/check.R` from the project root for offline regression tests.
  Pinning software cannot freeze a live data service. Retain the CSV pair for
  reproducible offline work.

## Rebuild the example site

In a separate build copy, install the reporting packages above and the R
packages `jsonlite` and `zip`. Run `Rscript website/build.R <new-output-directory>` from the
project root. Choose a new directory outside this project. The build uses
only the four snapshots. The resulting directory includes the English, Chinese
and French landing pages, four English reports, the source template, example
reports, SHA-256 checksums and a sitemap. With `xml2` installed, run
`Rscript tests/check-site.R <output-directory>` to verify the generated
pages and downloads offline. No account or publishing credentials are used.

The site uses reviewed sharing images of the Philippines example. To preview
replacement images, install `processx` and run
`Rscript website/share.R <chromium-executable> <new-external-directory>`.
Review the layout, source notices and rights before replacing any image and
its SHA-256 in `tests/verify-public.R`. No browser is needed for a normal build.

For the optional hosted edition, see [the Field Kit website instructions](https://github.com/shanlong-who/dsir-country-profile/blob/main/website/FIELD-KIT.md).

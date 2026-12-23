# Rebuilding the field kit

These instructions are for maintainers. Reading the prebuilt pages and running the examples do not require the release tools.

Use an extracted working copy. Install the packages in the parent [kit guide](../README.md), plus zip, xml2, quarto, rmarkdown, knitr, chromote and pdftools. Install the Quarto command line and a compatible local Chromium browser for the A4 print conversion. The build uses the installed DSIR package. Check the console output before using the results. A clean R 4.6.2 session with DSIR 1.0.0 produced this edition.

Run from the kit root in a fresh local workspace with a new unused output folder outside the source tree.

```sh
Rscript tools/build.R ../new-field-kit
```

The script stages only files named in [source-files.txt](source-files.txt). It runs the checks and generates the classroom HTML, printable handouts, AI examples, country reports, standalone atlas, student archive and complete ZIP. It excludes external queries, local reports, previously generated answers, private material and render caches from its input set. It does not publish anything. The source view and the packaged output tree are separate. Use a newly extracted source copy when adapting the lessons.

To reuse already rendered and reviewed handouts, run these lines from the kit root in a fresh R session.

```r
source("tools/build.R")
build_kit("../new-field-kit", use.pages = TRUE)
```

Run `Rscript tools/verify.R` after extracting the **complete** ZIP. It checks the included SHA-256 file list when present, links and anchors, the country list and all 194 prompt tables. It does not test remote websites. Run this check before editing a distributed copy.

For independent numerical checks use `Rscript tests/check.R` from the profile folder. It validates all countries, synthetic age schedules, endpoint calculations, failed and empty responses, time windows and zero values. Run `Rscript check.R` from teach and `Rscript test.R` from assistant. To test public source contracts with live data, explicitly set DSIR_RUN_LIVE_TESTS to true for the latter check only. To check worldwide provider coverage set DSIR_WORLD_CHECK to true for a separate run of `Rscript tests/world.R` in profile. Keep provider test files local. A 2021 age schedule in that coverage test is independent of the report workflow, which chooses the last returned year in the requested window.

## Source updates

The global [data register](../profile/data/world-sources.csv) identifies three input files, corresponding URLs and hashes. Reproduction of the data grid needs those exact public input files, named im.csv, cme.csv and tb.zip. From profile, use `Rscript data-raw/rebuild-world.R INPUT NEW_OUTPUT`. Preserve original bytes. Newer downloads may differ. Review a changed source, year, age definition, licence, bounds and notes before updating the register or adjusting validation counts. Check the four reference countries against the same vintage. The printed and classroom materials use the fixed examples described in [data notes](../profile/DATA-SOURCES.md).

The original country profile inputs listed in [upstream.sha256](../profile/upstream.sha256) are from revision [e1d87f4](https://github.com/shanlong-who/dsir-country-profile/tree/e1d87f421ff454fc4b6b35fd2f84616267ceb85a). Keep dataset credits and notices. Full re-creation of a visual edition may vary with fonts and the local browser. The hashes cover the distributed files. Use the numerical checks to compare rebuilt analyses.

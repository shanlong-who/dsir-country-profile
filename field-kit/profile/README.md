# Country reports with DSIR

## Change one country code

Open `dsir-country-profile.Rproj` in RStudio. In [run.R](run.R) set `country.code <- "THA"` or choose another ISO3 from [the atlas](https://shanlong-who.github.io/dsir-country-profile/field-kit/atlas.html). Click **Source**. The default mode is offline for all 194 entries in `DSIR::who_countries`. Read the console message and open the new `outputs/<country>-<mode>-<years>-<time>/index.html`. Earlier runs stay intact.

To run from the RStudio Terminal in this folder, choose one command.

```sh
Rscript run.R THA
Rscript run.R PHL offline 2015 2024
Rscript run.R VNM live 2015 2025
```

The live command sends a country, period and public indicator selection to the WHO GHO legacy OData service. It uses six explicit queries through DSIR. Public connections are required. The five core series must return complete responses. A failed or incomplete request stops the run. A successful empty selection retains gaps. The extra age schedule is checked separately, so its absence or failure appears in the mortality report. A failed request is never replaced by another source. The live period starts no earlier than 1990 and must end before 2030 and no later than the current year.

### What to inspect

- `health.html` compares latest and common years. Each indicator has its own scale. When the MCV2 age changes in the offline data, the report shows the annual age codes instead of a connected trend.
- `sdg.html` compares national under-five and neonatal mortality with [UN target 3.2](https://sdgs.un.org/goals/goal3). The thresholds for 2030 are 25 and 12 per 1,000 live births. Both rates use both sexes. Under-five mortality uses all wealth groups. Check the [under-five](https://unstats.un.org/sdgs/metadata/files/Metadata-03-02-01.pdf) and [neonatal](https://unstats.un.org/sdgs/metadata/files/Metadata-03-02-02.pdf) definitions.
- `mortality.html` keeps the supplied bounds and shows gaps. Live runs can also calculate a period life table and an age-standardized mortality rate for **ages 5+**. The offline child probabilities alone cannot provide a life table.
- `observations.csv` includes the full year grid, units, source IDs, access dates, status, notes and links. Empty numeric cells mean unavailable. `targets.csv` preserves the calculations before display rounding. `record.json` identifies the version, selection and file hashes. When an age schedule passes validation, `life-table.csv` supplies all 19 rows. Its last interval is open, so its width is infinite.

## Reading the trend

For every positive observed rate, fit log(rate) against calendar year using `DSIR::aarr()`. If the slope is b, the annual rate of reduction is 1 − exp(b). The endpoint comparison uses only the first and last observations. Multiply each fraction by 100 exactly once to express it as a percentage. A negative reduction means the rate rose. The report flags opposite directions. Look at the yearly values before interpreting a fitted line, particularly in periods with abrupt changes. No outlier has been removed.

For a latest estimate r in year y and threshold T, the required annual reduction is 1 − (T / r)^(1 / (2030 − y)) when r exceeds T. If r is at or below T, holding the level would suffice. The scenario assumes the fitted reduction continues from the last observation, even if it predates the requested end. At least two years with strictly positive values and no observed zeros are required for this scenario. Decisions use full precision. These calculations do not propagate uncertainty.

The live mortality supplement selects [age-specific death rates](https://www.who.int/data/gho/data/themes/mortality-and-global-health-estimates/ghe-life-expectancy-and-healthy-life-expectancy) from `LIFE_0000000029` for both sexes. It requires a complete latest returned year with a unique row per band, beginning at 0, 1, 5, 10, …, 85. DSIR converts deaths per person-year to an abridged life table with its default assumptions, including the open 85+ interval. Life expectancy uses the complete schedule. Reconstructed estimates can differ from published results.

The [WHO 2026 standard in DSIR](https://shanlong-who.github.io/DSIR/reference/who_std_pop.html) has a single 0–4 weight. The death rates below age five cannot be combined without exposure denominators. The direct standardization therefore uses ages 5–9 through 85+ only. Expected counts equal the rate multiplied by the corresponding standard exposure. The resulting rate is the weighted mean over these matching bands, multiplied by 100,000. No confidence interval is inferred from expected counts. Compare only the same age range and standard.

## Sources for the global extract

The [world register](data/world-sources.csv) records the exact source URLs, retrieval times and SHA-256 fingerprints. The global grid aligns 194 ISO3 codes and five indicators over eleven years. It contains 9,877 estimates and 793 missing positions. It preserves vaccination ages, reported bounds, seven countries’ source notes and zeros. It never interpolates. The four teaching CSVs remain byte-identical to the original [country profile project](https://github.com/shanlong-who/dsir-country-profile/tree/e1d87f421ff454fc4b6b35fd2f84616267ceb85a). These four report folders use their original retrieval dates. Their estimates, bounds, missing positions and country notes agree with the global extract.

| Series | Source and selection | Years with at least one value |
|---|---|---|
| IM_MCV2 and IM_DTP3 | UNICEF Data Warehouse, WHO/UNICEF national immunization estimates, WUENIC 2025 revision. Locally recommended second measles dose age and third DTP dose among one-year-olds. | 2015–2025 |
| CME_MRY0T4 and CME_MRM0 | UNICEF Data Warehouse, UN IGME mortality estimates. Both sexes and total wealth. National rates per 1,000 live births. | 2015–2024 |
| SH.TBS.INCD | The World Bank, World Development Indicators, Global Tuberculosis Report, World Health Organization (WHO). Annual incidence per 100,000 population. | 2015–2024 |

UNICEF observations were accessed 23 December 2026 under [CC BY 3.0 IGO](https://creativecommons.org/licenses/by/3.0/igo/). The World Bank file was updated 11 November 2026 and retrieved 19 December 2026, under [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) with [World Bank dataset terms](https://www.worldbank.org/ext/en/legal/terms-conditions/datasets). Keep credits, terms, changes and country notes with derived material. The data are national selections with renamed columns, aligned years, derived comparisons and rounded displays. The kit retains gaps for countries outside an individual source, including Cook Islands and Niue in the WDI file. The upstream [data notes](DATA-SOURCES.md) describe the original four examples, map credits and live-use restrictions.

The original `country-profile.qmd`, `render.R` and `save-snapshot.R` remain available for legacy four-country and live workflows. They are separate from the global entry point. Use **run.R** for the field kit. The new reports require no Quarto installation. For the original template install Quarto, knitr, rmarkdown, base64enc and the R quarto package separately.

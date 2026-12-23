# Country health profiles · Data sources and reuse

The MIT licence in LICENSE covers the original software, templates and website code.
The CSVs, annual estimates, charts, screenshots and rendered profiles retain the
source-specific conditions below. Include the applicable credits, source links,
terms, modification history and notices when sharing them. Avoid suggestions of
endorsement. No rights to institutional marks are granted.

## Immunization

UNICEF Data Warehouse, Immunisation. WHO/UNICEF estimates of national immunization coverage (WUENIC), 2025 revision. [Immunization dataset](https://data.unicef.org/resources/dataset/immunization/). MCV2 and DTP3, indicators IM_MCV2 and IM_DTP3. Accessed 19 December 2026 UTC. [CC BY 3.0 IGO](https://creativecommons.org/licenses/by/3.0/igo/).

## Child survival

UNICEF Data Warehouse, Child Mortality. United Nations Inter-agency Group for Child Mortality Estimation (UN IGME). [Under-five mortality rate](https://data.unicef.org/resources/dataset/under-five-mortality-data/) and [neonatal mortality rate](https://data.unicef.org/resources/dataset/neonatal-mortality-data/), indicators CME_MRY0T4 and CME_MRM0. Both sexes, total wealth group. Accessed 19 December 2026 UTC. [CC BY 3.0 IGO](https://creativecommons.org/licenses/by/3.0/igo/). Retain country-specific notes. For PRK the data provider records that the UN IGME estimates are not national official statistics. The original note is preserved in the relevant CSV rows.

## Tuberculosis

The World Bank: World Development Indicators: Global Tuberculosis Report, World Health Organization (WHO). [Incidence of tuberculosis per 100,000 people](https://data.worldbank.org/indicator/SH.TBS.INCD), SH.TBS.INCD. WDI file updated 11 November 2026, accessed 19 December 2026 UTC. [CC BY 4.0](https://creativecommons.org/licenses/by/4.0/) and [World Bank dataset terms](https://www.worldbank.org/ext/en/legal/terms-conditions/datasets). Retain this credit and the terms link with further distributions. The WDI series supplies point estimates only.

## Selection and changes

Country selection covers the Philippines, Lao PDR, Viet Nam and DPR Korea. Each profile identifies its country and ISO3 code. The project selects national observations for 2015–2025, aligns indicator years on a complete grid, standardizes column names and records gaps explicitly. No missing observations or bounds are inferred. CSVs retain source precision within numeric serialization. Reports round values for display and add charts and summaries. The project authors are responsible for these transformations. The [source register](data/sources.csv) records source identifiers, query URLs, provenance, terms, retrieval timestamps and SHA-256 fingerprints. Preserve prior notices and modification histories. Rights in software, marks and other assets are separate.

## Reuse and provenance

See the [UNICEF open data policy for these indicators](https://data.unicef.org/data-for-action/unicef-indicators-on-the-state-of-children-and-women-now-100-percent-open-data-compliant/) and the dataset links above. The Philippines screenshot shows the opening section of the derived report. The English, Chinese and French sharing images combine that screenshot with a translated heading and credits. The report archive includes the register as sources.csv. The source project keeps it under data/. Each SHA-256 value in the register identifies the respective original input file. Each country CSV also has a separate checksum.

The four short labels, ISO3 codes and region identifiers are included for display.
Country outlines are adapted from [Natural Earth, Admin 0 Countries, 1:50m](https://www.naturalearthdata.com/downloads/50m-cultural-vectors/50m-admin-0-countries-2/), version 5.1.1, converted to SVG paths for illustration. The [map data are public domain](https://www.naturalearthdata.com/about/terms-of-use/). A missing outline leaves the country name in place.

## Local queries

The optional live workflow uses DSIR and the [WHO GHO OData API](https://www.who.int/data/gho/info/gho-odata-api). Live data can differ in coverage, revision and methodology. Local queries, saved copies and derived reports are outside the offline data licences. Check the [WHO dataset terms](https://www.who.int/about/policies/publishing/data-policy/terms-and-conditions) and the specific producers’ conditions before sharing those results. The public build excludes local data and reports. R, Quarto and R packages are installed separately under their own licences.

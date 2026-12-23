# Publish the website with the DSIR Field Kit

The [original site](https://shanlong-who.github.io/dsir-country-profile/) and [Field Kit](https://shanlong-who.github.io/dsir-country-profile/field-kit/) have separate releases. Keep the original template tag as the default release for its existing download links. Read [the build instructions](../field-kit/tools/README.md) to create a fresh Field Kit locally.

For this edition, start with a clean local copy of this repository and an unused external output directory. Use the R dependencies for the original site plus DSIR, xml2, pdftools, zip, htmltools and digest. Download the [public archive](https://github.com/shanlong-who/dsir-country-profile/releases/download/field-kit-v1.0.1/DSIR-Field-Kit-1.0.1-Public.zip) without renaming it. Run these commands at the repository root.

```sh
Rscript tests/check.R
Rscript website/build.R ../site
Rscript tests/check-site.R ../site
Rscript website/attach-field-kit.R ../site ../DSIR-Field-Kit-1.0.1-Public.zip
Rscript tests/check-site.R ../site
```

To preserve the exact original downloads, use a clean local export of the original Pages revision [c2e4708](https://github.com/shanlong-who/dsir-country-profile/tree/c2e47084fd38e980fd3ca21c47adf8de463617d5) as `../site` and skip the build step. Newly generated ZIPs may differ in timestamps, content and compression. The attachment script verifies [the release files](field-kit-SHA256SUMS.txt) and compares the source files before it adds the hosted edition. It adds a link on each language home page and extends the site map. It keeps the two original downloads and their checksums unchanged. Website navigation and search metadata are added to the hosted files only. Use the separately saved offline atlas for stand-alone distribution.

The current release improves the portrait layout of the slides. To keep the previous direct download available on a full rebuild, pass the [1.0 archive](https://github.com/shanlong-who/dsir-country-profile/releases/download/field-kit-v1.0.0/DSIR-Field-Kit-1.0-Public.zip) as the optional third argument after the new ZIP. The script checks both files against their separate digests.

For a future edition, review the source list, nested student archive, data provenance and rendered pages. Update the versioned file names, links, expected counts and hashes together. Run all checks on a fresh local destination before release. These commands never publish files.

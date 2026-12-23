# Field Kit website translations

Use a fresh external export of the English gh-pages revision
8cbb8131635768d43c64f9829b319dc4b9701f0e for each build. Keep the original
release archives intact. Install R packages listed in build.R and handouts.R,
the Field Kit dependencies, Quarto and Chrome. Run from the repository root
with site set to the export directory and work to a new external directory.

```r
script.dir <- normalizePath("website/trilingual", winslash = "/")
source(file.path(script.dir, "build.R"))
source(file.path(script.dir, "handouts.R"))
source(file.path(script.dir, "finish.R"))
prepare_handouts(file.path(site, "field-kit"), script.dir, work)
build_languages(site, script.dir, work)
finish_site(site)
```

Run Rscript tests/check-site.R SITE from the repository and Rscript tools/verify.R
from the exported field-kit directory. Publish only the verified site tree.
The student archives use the student allowlist. Keep grading keys private.
The personal website maintains the short routes /kit/, /atlas/, /teach/ and /ai/
with optional zh/ and fr/ suffixes.

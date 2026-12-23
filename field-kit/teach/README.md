# Teaching under-five mortality with DSIR

Start with [the workshop deck](https://shanlong-who.github.io/dsir-country-profile/field-kit/teach/workshop.html) and [the student workbook](https://shanlong-who.github.io/dsir-country-profile/field-kit/teach/student.html). Scroll vertically on a phone. On a computer, use the arrow keys. The 60-minute class ends on slide 10. The 180-minute class continues through slide 19. [The instructor guide](https://shanlong-who.github.io/dsir-country-profile/field-kit/teach/instructor.html) gives both schedules. Offline, open `workshop.html`, `student.html` and `instructor.html` in the extracted `teach` folder.

## Classroom setup

Extract the kit before use. Keep `teach` and `profile` side by side. Open `teach/check.R` in RStudio. In the Session menu choose Set Working Directory, then To Source File Location. Install the R packages once while connected. DSIR 1.0.0 is sufficient.

```r
install.packages(c("DSIR", "digest", "ggplot2"))
```

In a fresh R session working in `teach`, run the local file and software check.

```r
source("check.R", encoding = "UTF-8")
```

[The lab](lab.R) and [individual assignment](assignment.R) are starters. Work in your own copies. Inspect the annual data before choosing a period. The HTML files and class scripts work offline after setup. External publisher links require an internet connection.

## Files for learners

A smaller download can keep just the following files with their relative folders.

- `teach/student.html`, `teach/lab.R`, `teach/assignment.R`, `teach/data.R`, `teach/check.R`
- `teach/student.qmd` and `teach/paper.css` for the editable workbook
- `profile/DATA-SOURCES.md`, `profile/LICENSE` and `profile/data/sources.csv`
- `profile/data/example/PHL.csv`, `LAO.csv` and `VNM.csv` with their matching `.csv.sha256` files in the same folder

## Adapting the workshop

The supplied HTML files do not need a rendering tool. For edits, use a working copy and RStudio with Quarto, knitr and rmarkdown. The slide source also reads `../profile/assets/outlines.tsv`. Use the RStudio Render command on each edited document, or run these commands from a terminal in `teach`. They replace the same-name HTML in that copy.

```sh
quarto render student.qmd
quarto render workshop.qmd
quarto render instructor.qmd
```

Print the workbook on A4 paper for writing space. When adapting the exercise to a different source, check the indicator definition, population and annual coverage. Preserve the original source identifiers, data notes and applicable reuse terms.

The workshop uses UN IGME mortality and WHO/UNICEF WUENIC immunization estimates from UNICEF Data Warehouse, accessed 19 December 2026 under [CC BY 3.0 IGO](https://creativecommons.org/licenses/by/3.0/igo/). The lab selects and plots national aggregates. The [source register](../profile/data/sources.csv) and [data notes](../profile/DATA-SOURCES.md) document these and other accompanying data.

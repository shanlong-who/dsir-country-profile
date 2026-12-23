# DSIR classroom lab. Open teach/ in RStudio. Save a personal copy first.
# A and E display source data. Complete the other steps in your copy.
library(DSIR)
library(ggplot2)
source("data.R", encoding = "UTF-8")

# A. Inspect the Philippine population, units and availability.
phl <- read_country("PHL")
print(unique(phl[c("source_id", "unit")]))
child <- select_series(phl, "CME_MRY0T4")
print(child[1, c("iso3", "source_id", "unit", "provider", "accessed_utc")])
print(child[c("year", "estimate", "low", "high", "availability")])

# B. Replace integer() with a sequence of consecutive years after inspection.
years <- integer()
if (length(years)) {
  x <- mortality_window(child, years)
  point.chart <- rate_plot(x)
  range.chart <- rate_plot(x, bounds = TRUE)
  if (interactive()) {
    print(point.chart)
    print(range.chart)
  }
}

# C. Practise the calling syntax on this fictional index.
index <- c(80, 77, 79, 75)
practice <- DSIR::aarr(2001:2004, index, method = "regression")
if (interactive()) print(practice)
#    Now compare the two methods on your chosen series. Add your code here.

# D. Write an independent arithmetic check for the endpoint estimate.
#    Compare the fractions before rounding. Explain the elapsed time.

# E. Inspect second-dose measles coverage in Lao PDR.
#    Record missing years and any zeros separately. Compare the two latest
#    coverage values in percentage points and in relative terms.
lao <- read_country("LAO")
mcv <- select_series(lao, "IM_MCV2")
print(mcv[c("year", "estimate", "availability")])

# F. Select a second window for the Philippine analysis and explain your choice.
#    Keep the indicator, population and method fixed. Recalculate the trend.

# G. Check the invented statement in the workbook against your own results.
print(packageVersion("DSIR"))

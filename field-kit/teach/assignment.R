# Independent exercise. Save your own copy. Work from teach/.
# Use the study period your instructor gives you, or the workbook default.
library(DSIR)
library(ggplot2)
source("data.R", encoding = "UTF-8")

vnm <- read_country("VNM")
print(unique(vnm[c("source_id", "unit")]))

# A. Identify the national under-five series. Audit the complete grid first.
#    Record source, unit, missing years and the reason for the chosen window.

# B. Select the assigned years with mortality_window(). Check the row count,
#    uniqueness, estimates and unit. Report both endpoints.

# C. Calculate an average annual rate of reduction using each DSIR method.
#    Keep the unrounded results for comparison. Name the displayed units.

# D. Verify the endpoint result independently and include an assertion
#    that would catch an incorrect time divisor.

# E. Draw a chart with the provider bounds. Save it under a new filename
#    with ggsave(), width = 9, height = 5, units = "in", dpi = 180.

# F. Write the paragraph requested in student.html. Record the DSIR version
#    and include a source line with the access date and licence.

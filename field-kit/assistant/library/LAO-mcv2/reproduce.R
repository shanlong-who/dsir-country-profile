# Work in the extracted kit's assistant directory.
library(DSIR)
source("engine.R")
source("render.R")
q <- parse_request("DSIR1 offline LAO mcv2 2015 2025")
# Check the supplied file, source IDs and country before selecting the years.
selected <- offline_selection(q)
result <- assemble_answer(q, selected)
print(result$grid)
print(result$provenance$coverage)
write_answer(result)

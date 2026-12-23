# In RStudio, set the working directory to assistant and run source("ask.R").
# Live access requires Rscript ask.R --live in the terminal.
local({
  source("engine.R", local = TRUE)
  source("render.R", local = TRUE)
  args <- if (interactive()) character() else commandArgs(trailingOnly = TRUE)
  require_true(!length(args) || identical(args, "--live"),
               "Use Rscript ask.R or Rscript ask.R --live.")
  result <- answer_request(read_request(), allow.live = identical(args, "--live"))
  print(result$grid)
  write_answer(result)
})

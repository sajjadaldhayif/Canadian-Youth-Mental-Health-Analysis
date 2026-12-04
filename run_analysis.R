source("R/analysis.R")
if (requireNamespace("rmarkdown", quietly = TRUE)) {
  rstudio_pandoc <- "C:/Program Files/RStudio/resources/app/bin/quarto/bin/tools"
  if (dir.exists(rstudio_pandoc)) Sys.setenv(RSTUDIO_PANDOC = rstudio_pandoc)
  rmarkdown::render("report/analysis_report.Rmd", output_dir = "report", quiet = TRUE)
} else {
  message("rmarkdown is not installed; charts and processed data were created, but HTML rendering was skipped.")
}

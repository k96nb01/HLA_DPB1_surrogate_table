library(quarto)
library(withr)
library(shiny)
library(tidyverse)
library(shinythemes)
library(httr)
library(jsonlite)

# Fetch IMGT/HLA version tags from GitHub at startup and convert to the
# dotted format expected by HLAtools (e.g. "3620" -> "3.62.0").
get_imgt_versions <- function() {
  tryCatch({
    resp <- httr::GET(
      "https://api.github.com/repos/ANHIG/IMGTHLA/tags?per_page=100",
      httr::add_headers("User-Agent" = "IMGTHLA-shiny-app")
    )
    httr::stop_for_status(resp)
    tags <- jsonlite::fromJSON(httr::content(resp, as = "text", encoding = "UTF-8"),
                               simplifyVector = TRUE)
    versions <- tags$name
    # Keep only .0 release tags (e.g. "v3.63.0-alpha"); HLAtools requires x.x.0
    versions <- versions[grepl("^v\\d+\\.\\d+\\.0-alpha$", versions)]
    # Strip the "v" prefix and "-alpha" suffix to get e.g. "3.63.1"
    sub("^v(.+)-alpha$", "\\1", versions)
  }, error = function(e) {
    warning("Could not fetch IMGT/HLA versions from GitHub: ", e$message)
    c("3.62.0", "3.61.0", "3.60.0")  # fallback
  })
}

imgt_versions <- get_imgt_versions()

# UI
title <- titlePanel("HLA-DPB1 Surrogate Table")

side <- sidebarPanel(
  selectInput(
    "imgt_version",
    "IMGT/HLA Version",
    choices  = setNames(imgt_versions, sub("\\.0$", "", imgt_versions)),
    selected = imgt_versions[1]
  ),
  downloadButton("report", "Generate Report")
)

main <- mainPanel(
  p("Select an IMGT/HLA database version and click 'Generate Report' to
     create a PDF table of DPB1 surrogate alleles.")
)

ui <- fluidPage(
  title,
  sidebarLayout(side, main),
  theme = shinytheme("cerulean")
)

# Server
server <- function(input, output) {

  output$report <- downloadHandler(
    filename = function() {
      paste0("DPB1_surrogates_IMGT_", input$imgt_version, ".pdf")
    },
    content = function(file) {
      withProgress(message = "Generating report...", value = 1, {

        # Copy the .qmd to a temp dir (Posit Connect may not have write
        # permissions to the app directory).
        temp_qmd <- file.path(tempdir(), "temp.qmd")
        file.copy("report.qmd", temp_qmd, overwrite = TRUE)

        # Copy all .rds data files to the same temp dir so the .qmd can
        # find them with relative paths.
        file.copy(
          list.files(pattern = "\\.rds$", full.names = TRUE),
          tempdir(),
          overwrite = TRUE
        )

        # Copy fonts directory if present (needed for Typst rendering).
        if (dir.exists("fonts")) {
          dir.create(file.path(tempdir(), "fonts"), showWarnings = FALSE)
          file.copy(
            list.files("fonts", full.names = TRUE),
            file.path(tempdir(), "fonts"),
            overwrite = TRUE
          )
        }

        withr::with_dir(tempdir(), {
          Sys.setenv(TYPST_FONT_PATHS = "fonts")
          quarto::quarto_render(
            input          = basename(temp_qmd),
            output_file    = "report.pdf",
            execute_params = list(IMGT_version = input$imgt_version)
          )
        })

        file.copy(file.path(tempdir(), "report.pdf"), file)
      })
    }
  )
}

shinyApp(ui = ui, server = server, options = list(port = 5050))

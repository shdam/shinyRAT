#' The application server-side
#'
#' @param input,output,session Internal parameters for {shiny}.
#'     DO NOT REMOVE.
#' @import shiny
#' @import spaceRATScaffolds
#' @import spaceRAT
#' @import magrittr
#' @importFrom plotly ggplotly
#' @importFrom methods is
#' @importFrom utils capture.output help packageVersion read.csv read.delim
#' @noRd
app_server <- function(input, output, session) {
  # Your application server logic

  r <- reactiveValues(warning = FALSE)
  r$session <- session

  # Stop app when window is closed
  session$onSessionEnded(function() {
    stopApp()
  })

  mod_sidebar_server("sidebar_1", r = r)
  mod_body_server("body_1", r = r)
  mod_scaffold_server("scaffold_1", r = r)
  # mod_space_server("space_1", r = r)
  mod_sample_files_server("sample_files_1", r = r)
  mod_loading_server("loading_1", r = r)
  mod_welcome_server("welcome_1", r = r)
  mod_info_server("info_1", r = r)
  mod_prediction_server("prediction_1", r = r)
  mod_download_script_server(
      "download_script_1", r = r
      # scaffold = r$scaffold,
      # sample_exprs = r$sample_exprs,
      # pheno = pheno(),
      # colname = colname(),
      # title = r$title,
      # subset_intersection = r$subset_intersection,
      # dim1 = as.numeric(r$dim1),
      # dim2 = as.numeric(r$dim2),
      # dimred = r$dimred
  )


  observeEvent(input$projection, {
      shinydashboardPlus::updateSidebar(id = "sidebar")
  })
  observeEvent(r$gospaceRAT, {
      mod_space_server("space_1", r = r)
      shinydashboard::updateTabItems(inputId = "projection", selected = "spaceRAT")
  })
  output$version <- renderText({
      r$version <- paste0("v.", as.character(packageVersion("shinyRAT")))
  })
}

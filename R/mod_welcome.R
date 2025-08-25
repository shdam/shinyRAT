#' welcome UI Function
#'
#' @description A shiny Module.
#'
#' @param id,input,output,session Internal parameters for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_welcome_ui <- function(id){
  ns <- NS(id)
  tagList(
      h1("Welcome to spaceRAT!"),

      p("spaceRAT is an interactive tool for projecting samples into reference scaffolds,
       exploring transcriptomics datasets, and visualizing results."),

      p("Use the navigation menu to load your data or click 'Start' below to begin."),

      br(),

      actionBttn(
          inputId = ns("gospaceRAT"),
          label = "Start", style = "gradient"),

      br(),
      br(),
      br(),
      p("Say Hello to spaceRAT!"),
      # Centered image
      div(
          style = "text-align: center;",
          img(
              src = "www/favicon.png",   # put your file in inst/app/www/
              height = "250px",
              style = "margin-bottom:20px;"
          )
      )

  )
}

#' welcome Server Functions
#'
#' @noRd
mod_welcome_server <- function(id, r){
  moduleServer( id, function(input, output, session){
    ns <- session$ns

    observeEvent(input$gospaceRAT, {
        r$gospaceRAT <- input$gospaceRAT
        shinydashboard::updateTabItems(inputId = "projection", selected = "spaceRAT")
    })
  })
}

## To be copied in the UI
# mod_welcome_ui("welcome_1")

## To be copied in the server
# mod_welcome_server("welcome_1")

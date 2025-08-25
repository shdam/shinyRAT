#' prediction UI Function
#'
#' @description A shiny Module.
#'
#' @param id,input,output,session Internal parameters for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_prediction_ui <- function(id){
  ns <- NS(id)
  tagList(
    checkboxInput(ns("do_prediction"), "Run prediction", value = FALSE),
    uiOutput(ns("do_prediction_info")),
    uiOutput(ns("distance_plot"), height = 500),
    br(), br(),
    tableOutput(ns("distance_table")),
    br(), br(),
    uiOutput(ns("temperature")),
    uiOutput(ns("probability_plot"), height = 500),
    br(), br(),
    tableOutput(ns("probability_table")),
    br(), br(),
    # uiOutput(ns("centroid_scaffold_plot"), height = 500)
  )
}

#' prediction Server Functions
#'
#' @noRd
mod_prediction_server <- function(id, r){
  moduleServer( id, function(input, output, session){
    ns <- session$ns

    output$do_prediction_info <- renderUI({
        shinyWidgets::dropdownButton(
            inline = TRUE,
            size = "xs",
            circle = TRUE,
            # status = "danger",
            icon = icon("info"),
            width = "5000px",
            tooltip = shinyWidgets::tooltipOptions(title = "Load expression matrix of sample in order to predict. Prediction can take minutes.")
        )
    })

    output$temperature <- renderUI({
        numericInput(
            inputId = ns("temperature"),
            label   = "Temperature",
            value   = 1e4,
            min     = 0,
            step    = 2000
        )
    })

    observeEvent({r$sample_plot; input$temperature; input$do_prediction}, {

        req(input$do_prediction)   # Stop if checkbox not checked
        req(r$sample_exprs)

        predict <- spaceRAT::predictSample(projection = r$sample_plot(),
                                           temperature = input$temperature)

        dist_plot <- predict$distance_pheatmap
        dist_table <- predict$distance_mat
        prob_plot <- predict$probability_pheatmap
        prob_table <- predict$probability_mat
        # centroid_plot <- predict$centroid_on_scaffold

        # Distance plot
        output$distance_plot <- renderUI({
            renderPlot({dist_plot})
        })

        # Distance table
        output$distance_table <- renderUI({
            tagList(
                # Download button stays above
                downloadButton(ns("download_dist_table"), "Download Table", style = "margin-bottom: 5px;"),

                # Scrollable table
                div(
                    style = "height:200px; overflow-y: scroll;",
                    tableOutput(ns("dist_table"))
                )
            )
        })

        output$dist_table <- renderTable({
            dist_table
        })

        output$download_dist_table <- downloadHandler(
            filename = function() {
                paste0("distance_table_", Sys.Date(), ".xlsx")
            },
            content = function(file) {
                # Use the openxlsx package to write Excel files
                openxlsx::write.xlsx(dist_table, file)
            }
        )

        # Probability plot
        output$probability_plot <- renderUI({
            renderPlot({prob_plot})
        })

        # Probability table
        output$probability_table <- renderUI({
            tagList(
                # Download button stays above
                downloadButton(ns("download_prob_table"), "Download Table", style = "margin-bottom: 5px;"),

                # Scrollable table
                div(
                    style = "height:200px; overflow-y: scroll;",
                    tableOutput(ns("prob_table"))
                )
            )
        })


        output$prob_table <- renderTable({
            prob_table
        })

        output$download_prob_table <- downloadHandler(
            filename = function() {
                paste0("probability_table_", Sys.Date(), ".xlsx")
            },
            content = function(file) {
                # Use the openxlsx package to write Excel files
                openxlsx::write.xlsx(prob_table, file)
            }
        )


        })

  })
}

## To be copied in the UI
# mod_prediction_ui("prediction_1")

## To be copied in the server
# mod_prediction_server("prediction_1")

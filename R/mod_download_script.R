#' download_script UI Function
#'
#' @description A shiny Module.
#'
#' @param id,input,output,session Internal parameters for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_download_script_ui <- function(id){
  ns <- NS(id)
  tagList(
      uiOutput(ns("download_script_ui"))
      # downloadButton(ns("download_script"), "Download Script",
      #                style = "display: flex; justify-content: center; margin-top: 10px; background-color: white; color: #333333; border: 1px solid #333333; padding: 8px 15px; border-radius: 5px;")
  )
}

#' download_script Server Functions
#'
#' @noRd
mod_download_script_server <- function(id, r) {

    moduleServer(id, function(input, output, session) {

        ns <- session$ns

        output$download_script_ui <- renderUI({
            div(
                style = "display: flex; justify-content: center; margin-top: 10px;",
                downloadButton(ns("download_script"), "Download Script",
                               style = "background-color: white; color: #333333; border: 1px solid #333333; padding: 8px 15px; border-radius: 5px;")
            )
        })

        output$download_script <- downloadHandler(
            filename = function() {
            paste0("my_spaceRAT_script_", Sys.Date(), ".R")
        },
            content = function(file) {
                script_lines <- c(
                    "# Auto-generated R script from Shiny app",
                    "library(ggplot2)",
                    "library(plotly)",
                    "library(spaceRATScaffolds)",
                    "library(spaceRAT)",
                    "coconut",
                    "",
                    "# Load scaffold",
                    glue::glue("scaffold <- spaceRAT::buildScaffold(object = '{r$space}')"),
                    "",
                    "# Plot scaffold",
                    "plotScaffold(scaffold = scaffold,",
                    glue("             title = '{r$title}',"),
                    glue("             dims = c({as.numeric(r$dim1)}, {as.numeric(r$dim2)}),"),
                    glue("             dimred = '{r$dimred}'"),
                    ")",
                    ""
                    )

                #,
                    # paste0("sample_exprs <- '", r$sample_exprs, "'"),
                    # paste0("pheno <- '", pheno, "'"),
                    # paste0("colname <- '", colname, "'"),
                    # paste0("title <- '", title, "'"),
                    # paste0("subset_intersection <- '", subset_intersection, "'"),
                    # paste0("dims <- c(", dim1, ", ", dim2, ")"),
                    # paste0("dimred <- '", dimred, "'"),
                    # "",
                    # "# Generate plot",
                    # "sample_plot <- spaceRAT::projectSample(",
                    # "  scaffold = scaffold,",
                    # "  sample = sample_exprs,",
                    # "  pheno = pheno,",
                    # "  colname = colname,",
                    # "  title = title,",
                    # "  subset_intersection = subset_intersection,",
                    # "  dims = dims,",
                    # "  dimred = dimred",
                    # ")",
                    # "",
                    # "ggplotly(sample_plot)"
                # )

                writeLines(script_lines, file)
            }
        )
    })
}

## To be copied in the UI
# mod_download_script_ui("download_script_1")

## To be copied in the server
# mod_download_script_server("download_script_1")

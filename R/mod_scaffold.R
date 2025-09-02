#' scaffold UI Function
#'
#' @description A shiny Module.
#'
#' @param id,input,output,session Internal parameters for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_scaffold_ui <- function(id){
  ns <- NS(id)
  tagList(
      uiOutput(ns("scaffold"), height = 250),
      # actionButton(
      #   inputId = ns("build_scaffold"),
      #   label = "Build Scaffold"),
      # uiOutput(ns("add_sample"), inline = TRUE)
  )
}

#' scaffold Server Functions
#'
#' @noRd
mod_scaffold_server <- function(id, r){
    moduleServer( id, function(input, output, session){
        ns <- session$ns

        # Only build scaffold if classes are subset
        observeEvent({r$classes}, {
            if(!all(r$all_classes %in% r$classes)){
                r$scaffold <- spaceRAT::buildScaffold(
                        r$space,
                        classes = r$classes,
                        data = r$data,
                        # plot_mode = r$plot_mode,
                        add_umap = FALSE
                        # annotation = r$annotation
                        # pheno = r$scaf_pheno,
                        # colname = r$scaf_colname
                    )
                if(!r$add_sample) r$new_scaffold <- r$scaffold
            }

        })


        # Scaffold plot ----
    observeEvent({r$new_scaffold; r$interactive; r$title; r$dim1; r$dim2}, {

      if(is(r$new_scaffold, "NULL")) {
        output$scaffold <- renderUI({NULL})
      }else if(!r$add_sample){
          scaffold_plot <- reactive({

              dims <- if (toupper(r$dimred) == "PCA") {
                  c(as.numeric(r$dim1), as.numeric(r$dim2))
              } else {
                  c(1, 2)  # fixed for UMAP
              }

              spaceRAT::plotScaffold(
                  scaffold = r$new_scaffold,
                  title = r$title, # HW
                  # title = r$scaffold_title,
                  # plot_mode = r$plot_mode,
                  dims = dims,
                  dimred = r$dimred
              )

           })
          if(r$interactive){
              output$scaffold <- renderUI({
                  plotly::ggplotly(scaffold_plot(), width = "1000", height = "800")
              })
          } else{
              output$scaffold <- renderUI({
                  renderPlot({scaffold_plot()}, width = 1000, height = 800)
              })
          }
          r$scaffold_plot <- scaffold_plot()

      }
        waiter_hide()
    })

        # Plot sample ----
        observeEvent({r$add_sample; r$scaffold; r$interactive; r$subset_intersection; r$title; r$dim1; r$dim2}, {
            # r$plot_sample <- input$plot_sample
            if(is(r$scaffold, "NULL")){# | is(input$plot_sample, "NULL")){
                output$scaffold <- renderUI({NULL})
            } else{

                pheno <- reactive({
                  if (is(r$sample_pheno, "NULL")) NULL else r$sample_pheno
                })

                colname <- reactive({
                  if (is(r$sample_colname, "NULL")) "Classes" else r$sample_colname
                })

                sample_plot_reactive <- reactive({spaceRAT::projectSample(
                  scaffold = r$scaffold,
                  sample = r$sample_exprs,
                  pheno = pheno(),
                  colname = colname(),
                  title = r$title,
                  subset_intersection = r$subset_intersection,
                  dims = c(as.numeric(r$dim1), as.numeric(r$dim2)),
                  dimred = r$dimred
                )})

                r$sample_plot <- sample_plot_reactive

                if(r$interactive){
                    output$scaffold <- renderUI({
                        plotly::ggplotly(sample_plot_reactive(), width = "1000", height = "800")
                    })
                } else{
                    output$scaffold <- renderUI({
                        renderPlot({sample_plot_reactive()}, width = 1000, height = 800)
                    })
                }

            }
        })
  })
}

## To be copied in the UI
# mod_scaffold_ui("scaffold_1")

## To be copied in the server
# mod_scaffold_server("scaffold_1")

#' sidebar UI Function
#'
#' @description A shiny Module.
#'
#' @param id,input,output,session Internal parameters for {shiny}.
#'
#' @noRd
#'
#' @importFrom shiny NS tagList
mod_sidebar_ui <- function(id){
    ns <- NS(id)
    tagList(
        mod_space_ui("space_1"),
        # selectInput(
        #     inputId = ns("plot_mode"),
        #     label = "Plot mode",
        #     choices = c("dot", "tiny_label"),
        #     selected = "dot"
        # ) %>% tagAppendAttributes(class = "sidebar"),
        checkboxInput(
            inputId = ns("interactive"),
            label = "Interactive",
            value = TRUE),
    # selectInput(
    #     inputId = ns("annotation"),
    #     label = "Select annotation:",
    #     choices = c(
    #         "ensembl_gene", "ensembl_transcript",
    #         "refseq_mrna", "entrez", "hgnc_symbol"),
    #     selected = "ensembl_gene"
    # ),
    uiOutput(ns("subset_intersection_ui")),
    uiOutput(ns("subset_intersection_info")),
    uiOutput(ns("dimred")),
    uiOutput(ns("dim1")),
    uiOutput(ns("dim2")),
    uiOutput(ns("classes")),
    mod_sample_files_ui("sample_files_1"),
    uiOutput(ns("pheno_colname")),
    uiOutput(ns("plot_title")),
    br(),
    uiOutput(ns("saveScaffold_ui")),
    br(),
    uiOutput(ns("saveProjection_ui")),
    # downloadButton(ns("saveProjection_ui"), "Download Projection"),
    textOutput(ns("plotname"))

  )
}

#' sidebar Server Functions
#'
#' @noRd
mod_sidebar_server <- function(id, r){
  moduleServer( id, function(input, output, session){
    ns <- session$ns

    # Allow large files
    options(shiny.maxRequestSize = 6000*1000^2) # 6 GB
    # Inputs ----
    # observeEvent( input$dimred, {
    #     r$dim_reduction <- input$dimred
    # })
    # observeEvent( input$annotation, {
    #     r$annotation <- input$annotation
    # })
    # observeEvent( input$plot_mode, {
    #   r$plot_mode <- input$plot_mode
    # })
    observeEvent( input$dimred, {
        r$dimred <- input$dimred
    })

    observeEvent( input$interactive, {
        r$interactive <- input$interactive
    })

    output$subset_intersection_ui <- renderUI({
        req(r$sample_exprs)   # ensures not NULL
        checkboxInput(
            inputId = ns("subset_intersection"),
            label   = "Subset interaction",
            value   = FALSE
        )
    })

    observeEvent(input$subset_intersection, {
        r$subset_intersection <- input$subset_intersection
    })

    output$subset_intersection_info <- renderUI({
        req(r$sample_exprs)
        shinyWidgets::dropdownButton(
            inline = TRUE,
            size = "xs",
            circle = TRUE,
            # status = "danger",
            icon = icon("info"), width = "500px",
            tooltip = shinyWidgets::tooltipOptions(title = "Rebuild the scaffold on the overlapping genes between scaffold and sample.")
        )
    })

    observeEvent( input$colname, {
        # Two versions to prevent double plotting
        r$sample_colname <- r$colname <- input$colname
    })

    observeEvent( r$dimreds, {
        output$dimred <- renderUI({
            selectInput(
                inputId = ns("dimred"),
                label = "Dimensionality reduction",
                choices = r$dimreds,
                selected = r$dimred)
        })
    })

    # observeEvent( {r$dimred}, {
        # if (toupper(r$dimred) == "PCA"){

    # Dimensions
    output$dim1 <- renderUI({
        if (is.null(r$dimred)) return(NULL)
        if (!is.character(r$dimred)) return(NULL)
        if (toupper(r$dimred) != "PCA") return(NULL)

        selectInput(
            inputId = ns("dim1"),
            label   = "Principal component (X-axis)",
            choices = 1:10,
            selected = 1
        )
    })

    observeEvent(input$dim1, {
        r$dim1 <- input$dim1
    })

    output$dim2 <- renderUI({
        if (is.null(r$dimred)) return(NULL)
        if (!is.character(r$dimred)) return(NULL)
        if (toupper(r$dimred) != "PCA") return(NULL)

        selectInput(
            inputId = ns("dim2"),
            label   = "Principal component (Y-axis)",
            choices = 1:10,
            selected = 2
        )
    })

    observeEvent(input$dim2, {
        r$dim2 <- input$dim2
    })




    # Plot title
    output$plot_title <- renderUI({
            textInput(
                inputId = ns("title"),
                label = "Plot title",
                value = r$title
            )})

    # Default titles for raw scaffolds
    observeEvent(r$dimred, {
      new_title <- switch(r$dimred,
               "PCA"  = "Scaffold on PCA",
               "UMAP" = "Scaffold on UMAP")

      r$title <- new_title
    })

    # Default titles when sample is loaded
    observeEvent({r$dimred; r$sample_exprs}, {

      new_title <- if (!is.null(r$sample_exprs)){
        switch(r$dimred,
             "PCA"  = "Samples projected onto scaffold PCA",
             "UMAP" = "Samples projected onto scaffold UMAP")}

      r$title <- new_title
    })

    observeEvent( input$title, {
        r$title <- input$title
        # Put here to delay plotting
        # r$add_sample <- TRUE
    })

    # Pheno colnames
    observeEvent( r$sample_pheno, {
        if(!is(r$sample_pheno, "NULL")){
            output$pheno_colname <- renderUI({
                selectInput(
                    inputId = ns("colname"),
                    label = "Phenotype column",
                    choices = r$colnames,
                    selected = r$sample_colname,
                    multiple = FALSE
                )
            })
        }})


    # Classes ----
    observeEvent( input$classes, {
        r$classes <- input$classes
    })
    observeEvent( r$all_classes, {
        if(r$space == "DMAP.v1"){
            # Determine cell types
            output$classes <- renderUI(list(
                selectInput(
                    inputId = ns("classes"),
                    label = "Select classes to include",
                    choices = sort(r$all_classes),
                    multiple = TRUE,
                    selected = r$classes
                ),
                p("Mark and press the 'delete' button to remove classes.") %>%
                    tagAppendAttributes(class = 'msg')
            ))
        } else{output$classes <- NULL; r$classes <- r$all_classes}

    })

    observeEvent( input$title, {
        r$title <- input$title
        # Put here to delay plotting
        # r$add_sample <- TRUE
    })


    # Press save ----

    output$saveScaffold_ui <- renderUI({
        div(
            style = "display: flex; justify-content: center; margin-top: 10px;",
            downloadButton(ns("saveScaffold"), "Download Scaffold",
                           style = "background-color: white; color: #333333; border: 1px solid #333333; padding: 8px 15px; border-radius: 5px;")
        )
    })

    output$saveScaffold <- downloadHandler(filename = function() {
        paste0("scaffold_", Sys.Date(), ".png")
    },
    content = function(file) {
        ggplot2::ggsave(filename = file,
                        plot = r$scaffold_plot,
                        width = 12, height = 8)
    }
    )

    output$saveProjection_ui <- renderUI({
        req(r$sample_exprs)   # ensures not NULL
        div(
            style = "display: flex; justify-content: center; margin-top: 10px;",
            downloadButton(ns("saveProjection"), "Download Projection",
                           style = "background-color: white; color: #333333; border: 1px solid #333333; padding: 8px 15px; border-radius: 5px;")
            )
    })

    output$saveProjection <- downloadHandler(filename = function() {
            paste0("projection_", Sys.Date(), ".png")
        },
        content = function(file) {
            ggplot2::ggsave(filename = file,
                            plot = r$sample_plot(),
                            width = 12, height = 8)
        }
        )

    # Print filename ----
    output$plotname <- renderText({
      if (is.null(r$plotname) ){
        NULL
      } else{
        paste0("Plot saved with filename '", r$plotname, ".", r$format, "'")
      }
    })
    # Download data ----
    output$downloadData <- downloadHandler(
      filename = "spaceRAT_data.csv",
      content = function(file) {
        utils::write.csv(r$data, file, row.names = FALSE)
      }
    )
  })
}

## To be copied in the UI
# mod_sidebar_ui("sidebar_1")

## To be copied in the server
# mod_sidebar_server("sidebar_1")

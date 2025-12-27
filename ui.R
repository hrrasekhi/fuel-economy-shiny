library(shiny)

shinyUI(
  navbarPage(
    title = "Fuel Economy Explorer (mtcars)",
    
    tabPanel(
      "App",
      sidebarLayout(
        sidebarPanel(
          selectInput(
            "xvar", "X variable (predictor):",
            choices = names(mtcars),
            selected = "wt"
          ),
          selectInput(
            "yvar", "Y variable (outcome):",
            choices = names(mtcars),
            selected = "mpg"
          ),
          checkboxGroupInput(
            "cyl", "Filter cylinders:",
            choices = sort(unique(mtcars$cyl)),
            selected = sort(unique(mtcars$cyl))
          ),
          sliderInput(
            "wt_range", "Weight range (1000 lbs):",
            min = min(mtcars$wt), max = max(mtcars$wt),
            value = c(min(mtcars$wt), max(mtcars$wt)), step = 0.1
          ),
          radioButtons(
            "model_type", "Model:",
            choices = c("Linear (lm)" = "lm", "Robust (MASS::rlm)" = "rlm"),
            selected = "lm"
          ),
          checkboxInput("show_smooth", "Show trend line", value = TRUE)
        ),
        mainPanel(
          h4("Interactive Results"),
          plotOutput("scatter", height = 350),
          tags$hr(),
          fluidRow(
            column(6, verbatimTextOutput("metrics")),
            column(6, verbatimTextOutput("model_summary"))
          ),
          tags$hr(),
          h4("Filtered Data"),
          tableOutput("tbl")
        )
      )
    ),
    
    tabPanel(
      "Help / How to use",
      fluidPage(
        h3("Getting started"),
        tags$ol(
          tags$li("Choose X and Y variables (e.g., wt -> mpg)."),
          tags$li("Filter the dataset using cylinders and weight range."),
          tags$li("Pick a model type (Linear or Robust)."),
          tags$li("View the scatter plot, model metrics, and the filtered table.")
        ),
        h3("What this app does"),
        tags$ul(
          tags$li("Filters mtcars based on your inputs."),
          tags$li("Fits a model in server.R using your selected variables."),
          tags$li("Computes RMSE and R-squared for the fitted model."),
          tags$li("Displays reactive outputs: plot + metrics + model summary + data table.")
        ),
        h3("Notes"),
        tags$p("This app is intentionally simple and reproducible for peer assessment."),
        tags$p(strong(paste("Build date:", format(Sys.Date(), "%B %d, %Y"))))
      )
    )
  )
)

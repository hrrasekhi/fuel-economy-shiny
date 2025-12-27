library(shiny)

# Optional robust model
# Install MASS if needed (usually comes with R): install.packages("MASS")
library(MASS)

shinyServer(function(input, output, session) {
  
  # 1) Reactive data filtered by user inputs
  dat <- reactive({
    req(input$cyl)
    df <- mtcars
    df <- df[df$cyl %in% input$cyl, , drop = FALSE]
    df <- df[df$wt >= input$wt_range[1] & df$wt <= input$wt_range[2], , drop = FALSE]
    df
  })
  
  # 2) Fit model (operation in server on ui inputs)
  fit <- reactive({
    df <- dat()
    req(nrow(df) >= 3)
    f <- as.formula(paste(input$yvar, "~", input$xvar))
    
    if (input$model_type == "lm") {
      lm(f, data = df)
    } else {
      MASS::rlm(f, data = df)
    }
  })
  
  # 3) Metrics based on server calculations
  metrics <- reactive({
    m <- fit()
    df <- dat()
    
    y <- df[[input$yvar]]
    preds <- predict(m, newdata = df)
    
    rmse <- sqrt(mean((y - preds)^2))
    
    # R^2 only well-defined for lm; for rlm we compute pseudo R^2 vs mean baseline
    sse <- sum((y - preds)^2)
    sst <- sum((y - mean(y))^2)
    r2 <- 1 - sse / sst
    
    list(rmse = rmse, r2 = r2, n = nrow(df))
  })
  
  output$scatter <- renderPlot({
    df <- dat()
    req(nrow(df) >= 2)
    
    x <- df[[input$xvar]]
    y <- df[[input$yvar]]
    
    plot(x, y,
         xlab = input$xvar, ylab = input$yvar,
         main = paste("mtcars:", input$yvar, "vs", input$xvar))
    
    if (isTRUE(input$show_smooth) && nrow(df) >= 3) {
      m <- fit()
      ord <- order(x)
      lines(x[ord], predict(m, newdata = df[ord, , drop = FALSE]))
    }
  })
  
  output$metrics <- renderPrint({
    mm <- metrics()
    cat("Records:", mm$n, "\n")
    cat("RMSE:", round(mm$rmse, 4), "\n")
    cat("R-squared:", round(mm$r2, 4), "\n")
  })
  
  output$model_summary <- renderPrint({
    summary(fit())
  })
  
  output$tbl <- renderTable({
    head(dat(), 20)
  }, rownames = TRUE)
  
})

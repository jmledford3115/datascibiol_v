library("tidyverse")
library("shiny")
library("shinythemes")
library("rsconnect")

ui <- fluidPage(
  
  theme = shinythemes::shinytheme("cosmo"),
  
  titlePanel("Sleep Variables by Vore Type"),
  
  sidebarLayout(
    
    sidebarPanel(
      
      selectInput("y", 
                  "Select Sleep Variable", 
                  choices = c("sleep_total", 
                              "sleep_rem", 
                              "sleep_cycle", 
                              "awake"), 
                  selected = "sleep_total"
                  
      )
    ),
    
    mainPanel(
      plotOutput("plot", 
                 width = "500px", 
                 height = "450px"),
      
      helpText("V. M. Savage and G. B. West. A quantitative, theoretical framework for understanding mammalian sleep. Proceedings of the National Academy of Sciences, 104 (3):1051-1056, 2007.")
    )
  )
)

server <- function(input, output, session) {
  
  output$plot <- renderPlot({
    
    msleep %>% 
      filter(!is.na(vore)) %>%
      ggplot(aes(x = vore,
                 y = .data[[input$y]],
                 fill = vore))+
      geom_boxplot(na.rm=T, alpha=0.75)+
      labs(x="Vore", 
           fill="Vore Type")+
      theme_minimal()
    
  })
}

shinyApp(ui, server)
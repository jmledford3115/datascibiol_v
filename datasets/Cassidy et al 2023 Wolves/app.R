library(shiny)
library(dplyr)
library(ggplot2)
library(DT)

wolf <- read.csv("NPS_wolfmortalitydata.csv") %>%
  mutate(
    park = as.factor(park),
    biolyr = as.integer(biolyr),
    packsizeAug = as.numeric(packsizeAug)
  )

ui <- fluidPage(
  titlePanel("Wolf Pack Size Explorer"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        "park_select",
        "Park",
        choices = c("All parks", sort(unique(as.character(wolf$park)))),
        selected = "All parks"
      ),
      sliderInput(
        "year_range",
        "Biological year range",
        min = min(wolf$biolyr, na.rm = TRUE),
        max = max(wolf$biolyr, na.rm = TRUE),
        value = c(min(wolf$biolyr, na.rm = TRUE), max(wolf$biolyr, na.rm = TRUE)),
        sep = ""
      ),
      helpText("Plot shows mean August pack size by year.")
    ),
    mainPanel(
      fluidRow(
        column(4, wellPanel(h4("Observations"), textOutput("n_obs"))),
        column(4, wellPanel(h4("Packs"), textOutput("n_packs"))),
        column(4, wellPanel(h4("Mean pack size"), textOutput("mean_packsize")))
      ),
      plotOutput("packsize_trend", height = "420px"),
      br(),
      DTOutput("yearly_table")
    )
  )
)

server <- function(input, output, session) {
  filtered <- reactive({
    dat <- wolf %>%
      filter(biolyr >= input$year_range[1], biolyr <= input$year_range[2])

    if (input$park_select != "All parks") {
      dat <- dat %>% filter(as.character(park) == input$park_select)
    }

    dat
  })

  yearly <- reactive({
    filtered() %>%
      group_by(biolyr) %>%
      summarise(
        mean_packsize = mean(packsizeAug, na.rm = TRUE),
        median_packsize = median(packsizeAug, na.rm = TRUE),
        n_obs = n(),
        .groups = "drop"
      )
  })

  output$n_obs <- renderText({
    scales::comma(nrow(filtered()))
  })

  output$n_packs <- renderText({
    scales::comma(n_distinct(filtered()$packcode))
  })

  output$mean_packsize <- renderText({
    round(mean(filtered()$packsizeAug, na.rm = TRUE), 2)
  })

  output$packsize_trend <- renderPlot({
    ggplot(yearly(), aes(x = biolyr, y = mean_packsize)) +
      geom_line(linewidth = 1, color = "#2C6E49") +
      geom_point(aes(size = n_obs), color = "#1F3B4D", alpha = 0.9) +
      scale_size_continuous(name = "Records") +
      scale_x_continuous(breaks = scales::pretty_breaks(n = 10)) +
      labs(
        x = "Biological year",
        y = "Mean August pack size",
        title = "Pack size over time"
      ) +
      theme_minimal(base_size = 14)
  })

  output$yearly_table <- renderDT({
    datatable(
      yearly() %>% arrange(desc(biolyr)),
      rownames = FALSE,
      options = list(pageLength = 10)
    )
  })
}

shinyApp(ui, server)

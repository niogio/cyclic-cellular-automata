library(shiny)
library(ggplot2)

# Golden angle in radians (~137.508°)
GOLDEN_ANGLE <- pi * (3 - sqrt(5))

# ---------------------------------------------------------------------------
# Pattern generators
# ---------------------------------------------------------------------------

generate_fibonacci <- function(n, size_base, size_grow, angle_mult,
                               void_r, jitter, seed) {
  set.seed(seed)
  idx   <- seq_len(n)
  r     <- sqrt(idx)
  theta <- idx * GOLDEN_ANGLE * angle_mult

  x <- r * cos(theta)
  y <- r * sin(theta)

  if (jitter > 0) {
    x <- x + rnorm(n, 0, jitter * 0.35)
    y <- y + rnorm(n, 0, jitter * 0.35)
  }

  dist <- sqrt(x^2 + y^2)
  keep <- dist > void_r

  df      <- data.frame(x = x[keep], y = y[keep], dist = dist[keep])
  max_d   <- max(df$dist, na.rm = TRUE)
  df$size <- size_base * (1 + size_grow * df$dist / max_d)
  df
}

generate_radial <- function(n_rings, base_dots, min_sz, max_sz,
                            sz_power, ring_offset, jitter, seed) {
  set.seed(seed)
  rows <- vector("list", n_rings)
  for (i in seq_len(n_rings)) {
    r     <- i / n_rings
    n_d   <- max(3L, round(base_dots * i))
    offset <- ring_offset * i * pi / n_rings
    angles <- seq(0, 2 * pi, length.out = n_d + 1L)[-1L] + offset

    x <- r * cos(angles)
    y <- r * sin(angles)

    if (jitter > 0) {
      x <- x + rnorm(n_d, 0, jitter * 0.012)
      y <- y + rnorm(n_d, 0, jitter * 0.012)
    }

    sz       <- min_sz + (max_sz - min_sz) * r^sz_power
    rows[[i]] <- data.frame(x = x, y = y, r = r, size = sz)
  }
  do.call(rbind, rows)
}

# ---------------------------------------------------------------------------
# UI
# ---------------------------------------------------------------------------

ui <- fluidPage(
  tags$head(tags$style(HTML("
    body { background: #f5f5f5; }
    .well { background: #ffffff; border: 1px solid #ddd; }
    h2 { font-family: Georgia, serif; letter-spacing: 1px; }
    .section-label { font-weight: bold; color: #555; margin-top: 12px; }
    #regen { width: 100%; margin-top: 8px; }
    #dl    { width: 100%; margin-top: 6px; }
  "))),

  titlePanel("Generative Dot Art"),

  sidebarLayout(
    sidebarPanel(width = 3,

      # --- Pattern -----------------------------------------------------------
      div(class = "section-label", "Pattern"),
      selectInput("pattern", label = NULL,
                  choices = c("Fibonacci Spiral"  = "fib",
                              "Radial Halftone"   = "rad")),

      hr(),

      # --- Appearance --------------------------------------------------------
      div(class = "section-label", "Appearance"),

      selectInput("dot_col_preset", "Dot colour",
                  choices = c("Dark navy"   = "#1a2744",
                              "Black"       = "#000000",
                              "Charcoal"    = "#333333",
                              "Dark red"    = "#7b1a1a",
                              "Forest green"= "#1a4a2e",
                              "Custom hex"  = "custom")),

      conditionalPanel("input.dot_col_preset === 'custom'",
        textInput("dot_col_custom", "Hex colour", value = "#1a2744")),

      sliderInput("bg_gray", "Background brightness",
                  min = 0, max = 1, value = 0.93, step = 0.01),

      sliderInput("alpha", "Dot opacity",
                  min = 0.05, max = 1, value = 0.82, step = 0.01),

      hr(),

      # --- Fibonacci params --------------------------------------------------
      conditionalPanel("input.pattern === 'fib'",
        div(class = "section-label", "Fibonacci Spiral"),
        sliderInput("n_pts",    "Number of points",
                    min = 200,  max = 40000, value = 8000, step = 200),
        sliderInput("sz_base",  "Base dot size",
                    min = 0.1,  max = 4,     value = 0.7,  step = 0.05),
        sliderInput("sz_grow",  "Size growth toward edge",
                    min = 0,    max = 8,     value = 1.5,  step = 0.1),
        sliderInput("ang_mult", "Angle factor",
                    min = 0.95, max = 1.05,  value = 1.0,  step = 0.001),
        sliderInput("void_r",   "Center void radius",
                    min = 0,    max = 30,    value = 4,    step = 0.5),
        sliderInput("fib_jitter", "Jitter",
                    min = 0,    max = 3,     value = 0,    step = 0.1)
      ),

      # --- Radial halftone params --------------------------------------------
      conditionalPanel("input.pattern === 'rad'",
        div(class = "section-label", "Radial Halftone"),
        sliderInput("rings",     "Number of rings",
                    min = 5,   max = 150, value = 55,  step = 1),
        sliderInput("base_d",   "Base dots per ring",
                    min = 2,   max = 25,  value = 7,   step = 1),
        sliderInput("min_sz",   "Min dot size",
                    min = 0.1, max = 5,   value = 0.5, step = 0.1),
        sliderInput("max_sz",   "Max dot size",
                    min = 0.5, max = 40,  value = 12,  step = 0.5),
        sliderInput("sz_pow",   "Size power (perspective)",
                    min = 0.3, max = 5,   value = 2.0, step = 0.1),
        sliderInput("ring_off", "Ring angle offset",
                    min = 0,   max = 3,   value = 0,   step = 0.05),
        sliderInput("rad_jitter", "Jitter",
                    min = 0,   max = 3,   value = 0,   step = 0.1)
      ),

      hr(),

      numericInput("seed", "Random seed", value = 42, min = 1, max = 99999),

      actionButton("regen", "Regenerate", class = "btn-primary"),
      br(),
      downloadButton("dl", "Save PNG (3000 px)")
    ),

    mainPanel(width = 9,
      plotOutput("art_plot", height = "680px")
    )
  )
)

# ---------------------------------------------------------------------------
# Server
# ---------------------------------------------------------------------------

server <- function(input, output, session) {

  # Enforce max_sz >= min_sz
  observeEvent(input$min_sz, {
    if (!is.null(input$max_sz) && input$min_sz > input$max_sz)
      updateSliderInput(session, "max_sz", value = input$min_sz)
  })

  dot_color <- reactive({
    if (input$dot_col_preset == "custom") {
      col <- trimws(input$dot_col_custom)
      if (!grepl("^#[0-9A-Fa-f]{6}$", col)) "#1a2744" else col
    } else {
      input$dot_col_preset
    }
  })

  bg_color <- reactive({
    g <- input$bg_gray
    rgb(g, g, g)
  })

  # Rebuild data whenever any relevant input changes (or Regenerate clicked)
  art_data <- reactive({
    input$regen  # take dependency on button too

    if (input$pattern == "fib") {
      generate_fibonacci(
        n          = input$n_pts,
        size_base  = input$sz_base,
        size_grow  = input$sz_grow,
        angle_mult = input$ang_mult,
        void_r     = input$void_r,
        jitter     = input$fib_jitter,
        seed       = input$seed
      )
    } else {
      generate_radial(
        n_rings     = input$rings,
        base_dots   = input$base_d,
        min_sz      = input$min_sz,
        max_sz      = input$max_sz,
        sz_power    = input$sz_pow,
        ring_offset = input$ring_off,
        jitter      = input$rad_jitter,
        seed        = input$seed
      )
    }
  })

  make_plot <- function(df, dot_col, bg_col, alpha) {
    ggplot(df, aes(x = x, y = y, size = size)) +
      geom_point(color = dot_col, alpha = alpha, shape = 16, stroke = 0) +
      coord_equal(clip = "off") +
      scale_size_identity() +
      theme_void() +
      theme(
        plot.background  = element_rect(fill = bg_col, colour = NA),
        panel.background = element_rect(fill = bg_col, colour = NA),
        plot.margin      = margin(20, 20, 20, 20)
      )
  }

  output$art_plot <- renderPlot({
    make_plot(art_data(), dot_color(), bg_color(), input$alpha)
  }, res = 110)

  output$dl <- downloadHandler(
    filename = function() {
      pat  <- if (input$pattern == "fib") "fibonacci" else "radial"
      paste0("dot_art_", pat, "_", format(Sys.time(), "%Y%m%d_%H%M%S"), ".png")
    },
    content = function(file) {
      p <- make_plot(art_data(), dot_color(), bg_color(), input$alpha)
      ggsave(file, p,
             width = 10, height = 10, dpi = 300,
             bg = bg_color())
    }
  )
}

shinyApp(ui, server)

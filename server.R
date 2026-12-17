############################################################
# HilogramaR - Lógica do Servidor (server.R)
# Autor: Ivo Moreira Barbosa (2026)
#
# Versão 2.2 — Mantém a correção do loop reativo de n e k (v2.1)
# e adequa o download da Declaração de Uso de IAG e IAP à
# Portaria CNPq nº 3.004, de 16 de novembro de 2026 (fonte única).
############################################################

library(shiny)
library(markdown)
library(DT)

shinyServer(function(input, output, session) {

  # --------------------------------------------------
  # Parâmetros internos fixos de cada figura
  # (Ajuste os valores abaixo se quiser mudar proporções)
  # --------------------------------------------------
  fixed_params <- reactive({
    req(input$figura)

    switch(
      input$figura,

      "Círculo" = list(
        r = 5
      ),

      "Cardioide" = list(
        r = 4,
        rotate = 0
      ),

      "Elipse" = list(
        a = 4,
        b = 2.5
      ),

      "Triângulo" = list(
        side = 5
      ),

      "Polígono regular" = list(
        sides = 5,
        radius = 4,
        rotate = pi / 2
      ),

      "Estrela" = list(
        radius = 4,
        rotate = pi / 2,
        draw_polygon = FALSE
      ),

      "Parábola" = list(
        width = 6,
        height = 6,
        show_envelope = FALSE
      ),

      "Rede" = list(
        length1 = 6,
        length2 = 6,
        angle = pi / 2,
        rotate = 0,
        show_envelope = FALSE
      ),

      "Hexaflower" = list(
        r = 3,
        scale_mid = 0.72,
        scale_inner = 0.42,
        offset_mid = 0,
        offset_inner = 0
      ),

      "Radial" = list(
        m = 6,
        r = 1.2,
        spread = pi / 5,
        rotate = 0,
        show_center = TRUE,
        center_col = "black",
        center_cex = 0.9
      ),

      "Lótus" = list(
        petals = 5,
        outer_radius = 4,
        petal_radius = 1.35,
        petal_center_radius = 1.35,
        inner_radius = 0.7,
        rotate = 0
      ),

      "Rosa" = list(
        petals = 6,
        amplitude = 4,
        rotate = 0
      ),

      "Espiral" = list(
        turns = 3,
        spacing = 1.2,
        inner_radius = 0,
        rotate = 0
      ),

      "Lissajous" = list(
        a = 3,
        b = 2,
        phase = pi / 2,
        amplitude_x = 4,
        amplitude_y = 4,
        rotate = 0
      ),

      "Região" = list(
        contour = NULL
      ),

      "Grade retangular" = list(
        width = 6,
        height = 4,
        rotate = 0
      ),

      "Decimal" = list(
        numerator = 1,
        denominator = 7,
        radius = 4,
        rotate = pi / 2,
        include_integer_part = TRUE
      )
    )
  })

  # --------------------------------------------------
  # Limites de n por figura
  # --------------------------------------------------
  min_n_by_figure <- reactive({
    req(input$figura)

    switch(
      input$figura,
      "Decimal" = 2L,
      "Região" = 4L,
      "Hexaflower" = 6L,
      "Polígono regular" = 5L,
      "Estrela" = 5L,
      3L
    )
  })

  max_n_by_figure <- reactive({
    req(input$figura)

    switch(
      input$figura,
      "Decimal" = 10L,
      300L
    )
  })

  # --------------------------------------------------
  # Debounce (atraso suave de 250 ms) para n e k
  # Evita redesenhos a cada tecla digitada ou clique rápido
  # nas setinhas, deixando a edição fluida.
  # --------------------------------------------------
  n_deb <- shiny::debounce(reactive(input$n), millis = 250)
  k_deb <- shiny::debounce(reactive(input$k), millis = 250)

  # --------------------------------------------------
  # Valores iniciais sugeridos e limites ao trocar de figura
  # Só envia 'value' para o navegador quando o valor atual
  # precisa realmente mudar (evita sobrescrita indevida).
  # --------------------------------------------------
  observeEvent(input$figura, {
    fig <- input$figura
    n_cur <- input$n
    k_cur <- input$k
    n_min <- min_n_by_figure()
    n_max <- max_n_by_figure()

    if (fig == "Estrela") {
      n_target <- 5L
      k_min <- 2L
      k_max <- 2L
      k_target <- 2L
    } else if (fig == "Polígono regular") {
      n_target <- 60L
      k_min <- 1L
      k_max <- 59L
      k_target <- 7L
    } else if (fig == "Decimal") {
      n_target <- 10L
      k_min <- 1L
      k_max <- 20L
      k_target <- 2L
    } else {
      n_base <- if (is.finite(n_cur)) as.integer(round(n_cur)) else 30L
      n_target <- max(n_min, min(n_max, n_base))
      if (fig == "Hexaflower") {
        n_target <- max(6L, as.integer(round(n_target / 6) * 6))
      }

      k_min <- 1L
      k_max <- max(1L, n_target - 1L)

      if (fig %in% c("Parábola", "Rede", "Região")) {
        k_target <- 1L
      } else {
        k_base <- if (is.finite(k_cur)) as.integer(round(k_cur)) else 5L
        k_target <- max(k_min, min(k_max, k_base))
      }
    }

    if (!is.finite(n_cur) || as.integer(round(n_cur)) != n_target) {
      updateNumericInput(session, "n", min = n_min, max = n_max, value = n_target)
    } else {
      updateNumericInput(session, "n", min = n_min, max = n_max)
    }

    if (!is.finite(k_cur) || as.integer(round(k_cur)) != k_target) {
      updateNumericInput(session, "k", min = k_min, max = k_max, value = k_target)
    } else {
      updateNumericInput(session, "k", min = k_min, max = k_max)
    }
  }, ignoreInit = TRUE)

  # --------------------------------------------------
  # Número efetivo de pregos (calculado SEM alterar o campo!)
  # Garante um valor seguro para desenhar, mesmo se o usuário
  # digitar um número temporariamente fora da faixa.
  # --------------------------------------------------
  effective_n <- reactive({
    req(input$figura)
    n_val <- n_deb()
    validate(need(is.finite(n_val), "Digite um número inteiro válido para o número de pregos (n)."))

    n0 <- as.integer(round(n_val))
    n_min <- min_n_by_figure()
    n_max <- max_n_by_figure()
    n_clamped <- max(n_min, min(n_max, n0))

    if (input$figura == "Hexaflower") {
      return(max(6L, as.integer(round(n_clamped / 6) * 6)))
    }

    n_clamped
  })

  # --------------------------------------------------
  # Limites e valor efetivo de k (calculado SEM alterar o campo!)
  # --------------------------------------------------
  k_limits <- reactive({
    req(input$figura, effective_n())

    if (input$figura == "Decimal") {
      list(min = 1L, max = 20L)
    } else if (input$figura == "Estrela") {
      list(
        min = 2L,
        max = max(2L, floor((effective_n() - 1L) / 2L))
      )
    } else {
      list(
        min = 1L,
        max = max(1L, effective_n() - 1L)
      )
    }
  })

  effective_k <- reactive({
    req(input$figura, effective_n())
    k_val <- k_deb()
    validate(need(is.finite(k_val), "Digite um número inteiro válido para o salto / fator (k)."))

    limits <- k_limits()
    k0 <- as.integer(round(k_val))

    max(limits$min, min(k0, limits$max))
  })

  # --------------------------------------------------
  # Atualiza APENAS os atributos min/max de k quando n muda.
  # IMPORTANTE: o argumento 'value' NÃO é passado de propósito,
  # para impedir o loop reativo que alterava n e k sozinhos.
  # --------------------------------------------------
  observeEvent(n_deb(), {
    req(input$figura)
    n_val <- n_deb()
    req(is.finite(n_val))

    limits <- k_limits()
    updateNumericInput(
      session,
      "k",
      min = limits$min,
      max = limits$max
    )
  }, ignoreInit = TRUE)

  # --------------------------------------------------
  # Título padronizado do gráfico
  # --------------------------------------------------
  plot_title <- reactive({
    req(input$figura, effective_n(), effective_k())

    paste0(
      input$figura,
      " - n = ", effective_n(),
      ", k = ", effective_k()
    )
  })

  # --------------------------------------------------
  # Padroniza nomes das colunas para exibição em português
  # --------------------------------------------------
  normalize_art_result <- function(res) {
    req(res)
    req(res$pegs)
    req(res$connections)
    req(res$total_length)

    pegs <- res$pegs

    if (!"index" %in% names(pegs)) {
      pegs$index <- seq_len(nrow(pegs))
    }

    names(pegs)[names(pegs) == "index"] <- "indice"
    names(pegs)[names(pegs) == "module"] <- "modulo"
    names(pegs)[names(pegs) == "group"] <- "grupo"
    names(pegs)[names(pegs) == "layer"] <- "camada"
    names(pegs)[names(pegs) == "local_index"] <- "indice_local"
    names(pegs)[names(pegs) == "axis"] <- "eixo"
    names(pegs)[names(pegs) == "ray"] <- "semirreta"
    names(pegs)[names(pegs) == "side"] <- "lado"
    names(pegs)[names(pegs) == "digit"] <- "digito"

    con <- res$connections

    if (!"connection_index" %in% names(con)) {
      con$connection_index <- seq_len(nrow(con))
    }

    names(con)[names(con) == "connection_index"] <- "indice_conexao"
    names(con)[names(con) == "from"] <- "prego_inicial"
    names(con)[names(con) == "to"] <- "prego_final"
    names(con)[names(con) == "x_from"] <- "x_inicial"
    names(con)[names(con) == "y_from"] <- "y_inicial"
    names(con)[names(con) == "x_to"] <- "x_final"
    names(con)[names(con) == "y_to"] <- "y_final"
    names(con)[names(con) == "length"] <- "comprimento"

    names(con)[names(con) == "module"] <- "modulo"
    names(con)[names(con) == "group"] <- "grupo"
    names(con)[names(con) == "block"] <- "bloco"
    names(con)[names(con) == "sector"] <- "setor"
    names(con)[names(con) == "layer"] <- "camada"
    names(con)[names(con) == "sweep"] <- "varredura"
    names(con)[names(con) == "offset"] <- "deslocamento"
    names(con)[names(con) == "local_from"] <- "indice_local_inicial"
    names(con)[names(con) == "local_to"] <- "indice_local_final"
    names(con)[names(con) == "local_index"] <- "indice_local"
    names(con)[names(con) == "digit_from"] <- "digito_inicial"
    names(con)[names(con) == "digit_to"] <- "digito_final"
    names(con)[names(con) == "position"] <- "posicao"
    names(con)[names(con) == "color"] <- "cor"

    canonical_cols <- c(
      "indice_conexao",
      "prego_inicial", "prego_final",
      "x_inicial", "y_inicial",
      "x_final", "y_final",
      "comprimento"
    )
    extra_cols <- setdiff(names(con), canonical_cols)

    con <- con[, c(
      canonical_cols[canonical_cols %in% names(con)],
      extra_cols
    ), drop = FALSE]

    res$pregos <- pegs
    res$conexoes <- con
    res$comprimento_total <- res$total_length

    res
  }

  # --------------------------------------------------
  # Regra matemática e descrição didática de cada figura
  # --------------------------------------------------
  rule_label <- reactive({
    req(input$figura)

    switch(
      input$figura,
      "Círculo" = "j = (i + k - 1) %% n + 1",
      "Cardioide" = "j = ((k * (i - 1)) %% n) + 1",
      "Elipse" = "j = (i + k - 1) %% n + 1",
      "Triângulo" = "j = (i + k - 1) %% n + 1",
      "Polígono regular" = "j = (i + k - 1) %% n + 1",
      "Estrela" = "{n/k}: j = (i + k - 1) %% n + 1",
      "Parábola" = "Prego i no eixo horizontal -> prego i deslocado no eixo vertical",
      "Rede" = "Prego i na primeira semirreta -> prego i deslocado na segunda semirreta",
      "Hexaflower" = paste(
        "Bloco 1: contorno externo;",
        "Blocos 2 e 3: j = (i + k - 1) %% n + 1;",
        "Bloco 4: vértices externos -> centro."
      ),
      "Radial" = "Em cada módulo: j = (i + k - 1) %% n + 1",
      "Lótus" = "Em cada módulo circular: j = (i + k - 1) %% n + 1",
      "Rosa" = "Pontos sobre curva polar; j = (i + k - 1) %% n + 1",
      "Espiral" = "Pontos sobre espiral de Arquimedes; j = (i + k - 1) %% n + 1",
      "Lissajous" = "Pontos sobre curva paramétrica; j = (i + k - 1) %% n + 1",
      "Região" = "j = (i + floor(n/2) + deslocamento) %% n",
      "Grade retangular" = "j = (i + k - 1) %% n + 1",
      "Decimal" = "Conecta dígitos consecutivos da expansão decimal da fração"
    )
  })

  rule_description <- reactive({
    req(input$figura)

    switch(
      input$figura,
      "Círculo" = "Os pregos são distribuídos uniformemente sobre uma circunferência e cada prego é conectado ao prego `k` posições à frente.",
      "Cardioide" = "Os pregos são distribuídos uniformemente sobre uma circunferência e cada prego é conectado por uma regra multiplicativa modular. Para `k = 2`, surge a figura clássica associada ao efeito de cardioide.",
      "Elipse" = "Os pregos são distribuídos uniformemente sobre o contorno de uma elipse e cada prego é conectado ao prego `k` posições à frente.",
      "Triângulo" = "Os pregos são distribuídos uniformemente ao longo do contorno de um triângulo equilátero e cada prego é conectado ao prego `k` posições à frente.",
      "Polígono regular" = "Os pregos são distribuídos ao longo do contorno de um polígono regular. A construção permite explorar ângulo central, ângulo interno, simetria e aritmética modular.",
      "Estrela" = "Os pregos são distribuídos sobre uma circunferência e conectados pelo salto `k`, formando polígonos estrelados. A auditoria permite observar ciclos, período e máximo divisor comum.",
      "Parábola" = "Os pregos são distribuídos em dois eixos perpendiculares. A família de segmentos gera uma envoltória visual associada à parábola clássica dos hilogramas.",
      "Rede" = "Os pregos são distribuídos em duas semirretas com origem comum. A figura generaliza a construção parabólica para ângulos diferentes.",
      "Hexaflower" = "Os pregos são distribuídos em três circuitos hexagonais concêntricos e um centro. As conexões combinam contorno externo, saltos entre circuitos e ligações dos vértices externos ao centro.",
      "Radial" = "A figura é composta por módulos triangulares rotacionados em torno do centro. Em cada módulo, os pregos são distribuídos ao longo do contorno triangular e conectados localmente com salto `k`.",
      "Lótus" = "A figura é formada pela sobreposição de módulos circulares, incluindo círculo externo, pétalas e núcleo central.",
      "Rosa" = "Os pregos são posicionados sobre uma curva polar do tipo rosácea. A figura permite explorar simetria radial, trigonometria e periodicidade.",
      "Espiral" = "Os pregos são posicionados sobre uma espiral de Arquimedes. A figura permite explorar coordenadas polares, crescimento e parametrização.",
      "Lissajous" = "Os pregos são posicionados sobre uma curva de Lissajous. A figura permite explorar frequência, fase, razão entre frequências e curvas paramétricas.",
      "Região" = "Os pregos são distribuídos ao longo de um contorno fechado e conectados a pontos aproximadamente opostos, preenchendo visualmente a região.",
      "Grade retangular" = "Os pregos são distribuídos ao longo da borda de um retângulo e conectados por uma regra modular. A figura permite explorar coordenadas, inclinação e simetria.",
      "Decimal" = "A circunferência é dividida em dígitos e a figura conecta dígitos consecutivos da expansão decimal de uma fração racional."
    )
  })

  # --------------------------------------------------
  # Texto com os parâmetros geométricos fixos
  # --------------------------------------------------
  geometry_parameters_md <- reactive({
    req(input$figura)

    pars <- fixed_params()
    n_eff <- effective_n()

    switch(
      input$figura,
      "Círculo" = paste0("- **Raio utilizado:** ", pars$r, "\n"),
      "Cardioide" = paste0(
        "- **Raio utilizado:** ", pars$r, "\n",
        "- **Rotação aplicada:** ", sprintf("%.2f", pars$rotate), " rad\n"
      ),
      "Elipse" = paste0(
        "- **Semi-eixo maior (a):** ", pars$a, "\n",
        "- **Semi-eixo menor (b):** ", pars$b, "\n"
      ),
      "Triângulo" = paste0("- **Comprimento do lado do triângulo:** ", pars$side, "\n"),
      "Polígono regular" = paste0(
        "- **Número de lados:** ", pars$sides, "\n",
        "- **Raio circunscrito:** ", pars$radius, "\n"
      ),
      "Estrela" = paste0(
        "- **Notação do polígono estrelado:** {", n_eff, "/", effective_k(), "}\n",
        "- **Raio utilizado:** ", pars$radius, "\n"
      ),
      "Parábola" = paste0(
        "- **Largura:** ", pars$width, "\n",
        "- **Altura:** ", pars$height, "\n"
      ),
      "Rede" = paste0(
        "- **Comprimento da primeira semirreta:** ", pars$length1, "\n",
        "- **Comprimento da segunda semirreta:** ", pars$length2, "\n",
        "- **Ângulo entre as semirretas:** ", sprintf("%.2f", pars$angle), " rad\n"
      ),
      "Hexaflower" = paste0(
        "- **Raio externo:** ", pars$r, "\n",
        "- **Escala intermediária:** ", pars$scale_mid, "\n",
        "- **Escala interna:** ", pars$scale_inner, "\n",
        "- **Deslocamento intermediário:** ", pars$offset_mid, "\n",
        "- **Deslocamento interno:** ", pars$offset_inner, "\n",
        "- **Número efetivo de pregos por circuito:** ", n_eff, "\n"
      ),
      "Radial" = paste0(
        "- **Número de módulos (m):** ", pars$m, "\n",
        "- **Raio externo do módulo:** ", pars$r, "\n",
        "- **Abertura angular:** ", sprintf("%.2f", pars$spread), " rad\n"
      ),
      "Lótus" = paste0(
        "- **Número de pétalas:** ", pars$petals, "\n",
        "- **Raio externo:** ", pars$outer_radius, "\n",
        "- **Raio das pétalas:** ", pars$petal_radius, "\n",
        "- **Raio do núcleo central:** ", pars$inner_radius, "\n"
      ),
      "Rosa" = paste0(
        "- **Número de pétalas:** ", pars$petals, "\n",
        "- **Amplitude:** ", pars$amplitude, "\n"
      ),
      "Espiral" = paste0(
        "- **Número de voltas:** ", pars$turns, "\n",
        "- **Espaçamento radial:** ", pars$spacing, "\n",
        "- **Raio inicial:** ", pars$inner_radius, "\n"
      ),
      "Lissajous" = paste0(
        "- **Frequência em x (a):** ", pars$a, "\n",
        "- **Frequência em y (b):** ", pars$b, "\n",
        "- **Fase:** ", sprintf("%.2f", pars$phase), " rad\n"
      ),
      "Região" = "- **Contorno utilizado:** contorno orgânico fechado interno do HilogramaR\n",
      "Grade retangular" = paste0(
        "- **Largura:** ", pars$width, "\n",
        "- **Altura:** ", pars$height, "\n"
      ),
      "Decimal" = paste0(
        "- **Fração utilizada:** ", pars$numerator, "/", pars$denominator, "\n",
        "- **Base / número de dígitos:** ", n_eff, "\n",
        "- **Repetições exibidas:** ", effective_k(), "\n"
      )
    )
  })

  # --------------------------------------------------
  # Despachante: chama a função interna correspondente
  # --------------------------------------------------
  build_art <- function(plot_value = FALSE) {
    n_eff <- effective_n()
    k_eff <- effective_k()
    pars <- fixed_params()
    template_value <- isTRUE(input$template)

    common <- list(
      n = n_eff,
      k = k_eff,
      col = input$col,
      lwd = input$lwd,
      plot = plot_value,
      show_points = input$show_points,
      show_labels = input$show_labels,
      verbose = FALSE,
      template = template_value,
      main = plot_title()
    )

    fn <- switch(
      input$figura,
      "Círculo" = stcircle,
      "Cardioide" = stcardioid,
      "Elipse" = stellipse,
      "Triângulo" = sttriangle,
      "Polígono regular" = stpolygon,
      "Estrela" = ststar,
      "Parábola" = stparabola,
      "Rede" = stnet,
      "Hexaflower" = sthexaflower,
      "Radial" = stradial,
      "Lótus" = stlotus,
      "Rosa" = strose,
      "Espiral" = stspiral,
      "Lissajous" = stlissajous,
      "Região" = stregion,
      "Grade retangular" = stgrid,
      "Decimal" = stdecimal,
      stop("Figura não reconhecida.", call. = FALSE)
    )

    do.call(fn, c(common, pars))
  }

  art_data <- reactive({
    normalize_art_result(build_art(plot_value = FALSE))
  })

  draw_hilogramar <- function() {
    invisible(build_art(plot_value = TRUE))
  }

  # --------------------------------------------------
  # Renderização do gráfico
  # --------------------------------------------------
  output$grafico <- renderPlot({
    draw_hilogramar()
  }, res = 96)

  # --------------------------------------------------
  # Auditoria textual reativa (aba Auditoria + console)
  # --------------------------------------------------
  auditoria_texto <- reactive({
    res <- art_data()
    req(res$conexoes)

    con <- res$conexoes

    conexoes_txt <- if (nrow(con) == 0L) {
      "Nenhuma transição gerada para os parâmetros selecionados."
    } else if ("modulo" %in% names(con) &&
               all(c("indice_local_inicial", "indice_local_final") %in% names(con))) {
      paste0(
        "Módulo ", con$modulo,
        ": Prego ", con$indice_local_inicial,
        " -> Prego ", con$indice_local_final
      )
    } else if ("bloco" %in% names(con)) {
      paste0(
        "[", con$bloco, "] ",
        "Prego ", con$prego_inicial,
        " -> Prego ", con$prego_final
      )
    } else if (all(c("digito_inicial", "digito_final") %in% names(con))) {
      paste0(
        "Dígito ", con$digito_inicial,
        " -> Dígito ", con$digito_final
      )
    } else if (all(c("varredura", "indice_local_inicial", "indice_local_final") %in% names(con))) {
      paste0(
        "Varredura ", con$varredura,
        ": Prego ", con$indice_local_inicial,
        " -> Prego ", con$indice_local_final
      )
    } else {
      paste0(
        "Prego ", con$prego_inicial,
        " -> Prego ", con$prego_final
      )
    }

    max_show <- 250L
    conexoes_txt_show <- if (length(conexoes_txt) > max_show) {
      c(
        conexoes_txt[1:max_show],
        sprintf("... (%d conexões adicionais omitidas nesta visualização)", length(conexoes_txt) - max_show)
      )
    } else {
      conexoes_txt
    }

    audit_internal <- if (!is.null(res$audit)) {
      paste(res$audit, collapse = "\n")
    } else {
      "Resumo matemático não disponível."
    }

    paste(
      "Auditoria da Construção - HilogramaR",
      "",
      paste0("Figura: ", input$figura),
      paste0("Número de pregos efetivo (n): ", effective_n()),
      paste0("Parâmetro k: ", effective_k()),
      paste0("Comprimento total de barbante: ", sprintf("%.2f", res$comprimento_total), " unidades"),
      "",
      "Regra de ligação:",
      rule_label(),
      "",
      "Resumo matemático:",
      audit_internal,
      "",
      "Ligações realizadas:",
      paste(conexoes_txt_show, collapse = "\n"),
      sep = "\n"
    )
  })

  output$auditoria_texto <- renderText({
    auditoria_texto()
  })

  observeEvent(
    list(
      input$figura, n_deb(), k_deb(), input$col, input$lwd,
      input$show_points, input$show_labels, input$template, input$verbose
    ),
    {
      if (isTRUE(input$verbose)) {
        cat("\n============================\n")
        cat(auditoria_texto())
        cat("\n============================\n")
      }
    },
    ignoreInit = TRUE
  )

  # --------------------------------------------------
  # Tabela interativa de conexões (pacote DT)
  # --------------------------------------------------
  output$tabela_conexoes <- DT::renderDataTable({
    res <- art_data()
    req(res$conexoes)

    tabela <- res$conexoes

    DT::datatable(
      tabela,
      rownames = FALSE,
      options = list(
        pageLength = 10,
        scrollX = TRUE,
        scrollY = "420px",
        searching = FALSE,
        lengthChange = FALSE,
        language = list(
          info = "Mostrando _START_ a _END_ de _TOTAL_ conexões",
          infoEmpty = "Nenhuma conexão disponível",
          emptyTable = "Sem dados para exibir",
          zeroRecords = "Nenhum registro encontrado",
          paginate = list(
            previous = "Anterior",
            `next` = "Próxima"
          )
        )
      )
    )
  })

  # --------------------------------------------------
  # Downloads (PNG, PNG Alta Resolução e PDF) e Impressão
  # --------------------------------------------------
  output$download_png <- downloadHandler(
    filename = function() {
      paste0("hilogramar_", Sys.Date(), ".png")
    },
    content = function(file) {
      grDevices::png(file, width = 1200, height = 1200, res = 150)
      on.exit(grDevices::dev.off(), add = TRUE)
      draw_hilogramar()
    }
  )

  output$download_hd <- downloadHandler(
    filename = function() {
      paste0("hilogramar_HD_", Sys.Date(), ".png")
    },
    content = function(file) {
      grDevices::png(file, width = 3000, height = 3000, res = 300)
      on.exit(grDevices::dev.off(), add = TRUE)
      draw_hilogramar()
    }
  )

  output$download_pdf <- downloadHandler(
    filename = function() {
      paste0("hilogramar_", Sys.Date(), ".pdf")
    },
    content = function(file) {
      grDevices::pdf(file, width = 8, height = 8)
      on.exit(grDevices::dev.off(), add = TRUE)
      draw_hilogramar()
    }
  )

  observeEvent(input$print_plot, {
    session$sendCustomMessage("printPlot", list())
  })

  # --------------------------------------------------
  # Resumo Técnico em HTML (via markdown)
  # --------------------------------------------------
  output$resumo_md <- renderUI({
    res <- art_data()
    req(res)

    n_eff <- effective_n()

    ideal_n <- switch(
      input$figura,
      "Círculo" = if (n_eff < 30) {
        "Para melhor definição visual recomenda-se utilizar pelo menos 40 pregos."
      } else if (n_eff >= 40 && n_eff <= 120) {
        "O número de pregos utilizado encontra-se em uma faixa adequada para boa definição geométrica."
      } else {
        "Número elevado de pregos gera alta densidade visual e maior complexidade estrutural."
      },
      "Cardioide" = if (n_eff < 60) {
        "Para padrões tipo cardioide recomenda-se utilizar pelo menos 80 pregos para uma envoltória visual mais suave."
      } else {
        "O número de pregos está adequado para boa percepção da envoltória produzida pela regra multiplicativa."
      },
      "Elipse" = "Para elipses recomenda-se utilizar entre 60 e 120 pregos para melhor percepção da curvatura.",
      "Triângulo" = if (n_eff < 24) {
        "Para triângulos recomenda-se utilizar ao menos 24 pregos para melhor distribuição ao longo do contorno."
      } else if (n_eff >= 24 && n_eff <= 90) {
        "O número de pregos está adequado para uma construção triangular equilibrada."
      } else {
        "Número elevado de pregos produz alta densidade de segmentos e uma malha triangular mais complexa."
      },
      "Polígono regular" = "Para polígonos regulares, recomenda-se equilibrar o número de pregos com o número de lados para preservar a legibilidade do contorno.",
      "Estrela" = "Para estrelas, a relação entre `n` e `k` é fundamental: se o máximo divisor comum for 1, a figura forma um ciclo único.",
      "Parábola" = "Para a parábola, valores entre 30 e 80 pregos costumam produzir boa visualização da envoltória (experimente `k = 1` para a curva clássica).",
      "Rede" = "Para redes de hilogramas, valores moderados de `n` preservam a leitura dos segmentos e da envoltória (experimente `k = 1` para a curva clássica).",
      "Hexaflower" = "Para Hexaflower, recomenda-se usar valores de `n` múltiplos de 6 com pelo menos 18 ou 24 pregos por circuito para melhor simetria.",
      "Radial" = "Para figuras radiais, a escolha de `n` deve equilibrar densidade visual e legibilidade dos módulos.",
      "Lótus" = "Para a Lótus, valores entre 30 e 80 pregos por módulo produzem bom equilíbrio entre suavidade e legibilidade.",
      "Rosa" = "Para rosáceas, recomenda-se usar valores maiores de `n` quando se deseja suavizar a curva trigonométrica.",
      "Espiral" = "Para espirais, valores maiores de `n` tornam a parametrização mais suave e a estrutura mais contínua.",
      "Lissajous" = "Para curvas de Lissajous, valores maiores de `n` ajudam a representar melhor a periodicidade da curva.",
      "Região" = "Para regiões, valores entre 80 e 150 pregos tendem a produzir preenchimento mais uniforme do contorno.",
      "Grade retangular" = "Para grades retangulares, o número de pregos deve permitir boa distribuição nas quatro bordas.",
      "Decimal" = "Na figura decimal, `n` representa a base e o número de dígitos. Para representação decimal usual, utiliza-se `n = 10`."
    )

    ideal_lwd <- if (input$lwd < 1) {
      "Espessuras menores produzem traçados mais delicados."
    } else if (input$lwd >= 1 && input$lwd <= 2) {
      "Espessura adequada para visualização equilibrada."
    } else {
      "Espessuras maiores produzem efeito visual mais intenso."
    }

    n_val_dig <- n_deb()
    k_val_dig <- k_deb()
    k_eff <- effective_k()

    ajustes_itens <- character(0)
    if (is.finite(n_val_dig) && as.integer(round(n_val_dig)) != n_eff) {
      motivo_n <- if (input$figura == "Hexaflower") {
        paste0(" (limite ", min_n_by_figure(), " a ", max_n_by_figure(), " e múltiplo de 6)")
      } else {
        paste0(" (intervalo permitido: ", min_n_by_figure(), " a ", max_n_by_figure(), ")")
      }
      ajustes_itens <- c(
        ajustes_itens,
        paste0(
          "- O valor digitado em `n` (**", as.integer(round(n_val_dig)),
          "**) foi aplicado no desenho como **", n_eff, "**", motivo_n,
          ". O campo não é sobrescrito automaticamente para evitar pulos durante a digitação."
        )
      )
    }
    if (is.finite(k_val_dig) && as.integer(round(k_val_dig)) != k_eff) {
      lim_k <- k_limits()
      ajustes_itens <- c(
        ajustes_itens,
        paste0(
          "- O valor digitado em `k` (**", as.integer(round(k_val_dig)),
          "**) foi aplicado no desenho como **", k_eff,
          "** (intervalo permitido para esta figura e `n`: ", lim_k$min, " a ", lim_k$max,
          "). O campo não é sobrescrito automaticamente."
        )
      )
    }

    nota_hex <- if (length(ajustes_itens) > 0L) {
      paste0(
        "\n### Ajuste automático aplicado ao desenho\n\n",
        paste(ajustes_itens, collapse = "\n"),
        "\n\n"
      )
    } else {
      ""
    }

    nota_decimal <- if (input$figura == "Decimal") {
      paste0(
        "\n### Observação sobre a figura decimal\n\n",
        "- Nesta versão do HilogramaR, a fração padrão é **1/7** e `k` controla o número de repetições do período exibidas.\n\n"
      )
    } else {
      ""
    }

    nota_template <- if (isTRUE(input$template)) {
      paste0(
        "\n### Modo gabarito\n\n",
        "- O modo **gabarito sem barbante** está ativado. Assim, o app mostra os pregos sem desenhar as conexões.\n\n"
      )
    } else {
      ""
    }

    md_texto <- paste0(
      "### Especificação da Figura Gerada\n\n",
      "- **Figura construída:** ", input$figura, "\n",
      "- **Número de pregos efetivo (n):** ", n_eff, "\n",
      "- **Parâmetro k:** ", effective_k(), "\n",
      geometry_parameters_md(),
      "- **Espessura da linha (lwd):** ", input$lwd, "\n",
      "- **Comprimento total de barbante:** ", sprintf("%.2f", res$comprimento_total), " unidades\n\n",

      "### Lógica de Construção\n\n",
      rule_description(), "\n\n",
      "A regra de ligação utilizada é dada por:\n\n",
      "`", rule_label(), "`\n\n",

      "### Recomendações Técnicas\n\n",
      "- ", ideal_n, "\n",
      "- ", ideal_lwd, "\n\n",

      nota_hex,
      nota_decimal,
      nota_template,

      "### Créditos\n\n",
      "Este aplicativo Shiny (**HilogramaR**) foi desenvolvido por **Ivo Moreira Barbosa**.\n\n",
      "Ano: **2026**."
    )

    HTML(suppressWarnings(markdown::markdownToHTML(
      text = md_texto,
      fragment.only = TRUE
    )))
  })

  # --------------------------------------------------
  # Recursos v2.2: Navegação rápida, KPIs reativos e
  # download da Declaração de Uso de IAG e IAP (.md)
  # --------------------------------------------------
  observeEvent(input$btn_ir_estudio, {
    shinydashboard::updateTabItems(session, "menu_principal", selected = "hilogramar")
  })

  observeEvent(input$btn_ir_declaracao, {
    shinydashboard::updateTabItems(session, "menu_principal", selected = "declaracao_ia")
  })

  observeEvent(input$btn_ir_declaracao_banner, {
    shinydashboard::updateTabItems(session, "menu_principal", selected = "declaracao_ia")
  })

  output$kpi_strip <- renderUI({
    res <- art_data()
    req(res)

    tags$div(
      class = "kpi-grid",
      tags$div(
        class = "kpi-tile",
        tags$div(class = "kpi-label", "Figura Ativa"),
        tags$div(class = "kpi-value", input$figura)
      ),
      tags$div(
        class = "kpi-tile",
        tags$div(class = "kpi-label", "Pregos Efetivos (n)"),
        tags$div(class = "kpi-value", effective_n())
      ),
      tags$div(
        class = "kpi-tile",
        tags$div(class = "kpi-label", "Parâmetro (k)"),
        tags$div(class = "kpi-value", effective_k())
      ),
      tags$div(
        class = "kpi-tile",
        tags$div(class = "kpi-label", "Barbante Total"),
        tags$div(class = "kpi-value", paste0(sprintf("%.2f", res$comprimento_total), " u"))
      )
    )
  })

  output$download_declaracao <- downloadHandler(
    filename = function() {
      paste0("declaracao_uso_iag_hilogramar_", Sys.Date(), ".md")
    },
    content = function(file) {
      # Fonte única: copia diretamente o arquivo DECLARACAO_IAG.md do pacote
      if (file.exists("DECLARACAO_IAG.md")) {
        ok <- file.copy("DECLARACAO_IAG.md", file, overwrite = TRUE)
        if (isTRUE(ok)) {
          return(invisible(NULL))
        }
      }

      # Texto reserva em UTF-8 caso DECLARACAO_IAG.md não esteja presente
      texto_decl <- paste(
        "# Declaração de Uso de IAG e IAP — HilogramaR",
        "",
        "Base normativa: Portaria CNPq nº 3.004, de 16 de novembro de 2026",
        "(DOU Edição Extra, Ano CLXIV, Nº 217-A, 18/11/2026, Seção 1, pág. 1;",
        "Processo nº 01300.006311/2026-16; autenticidade 06002026111800001).",
        "",
        "Autor responsável: Ivo Moreira Barbosa (2026).",
        "Ferramenta de IAG 1 (Art. 4º, I): Google Gemini — versão institucional oferecida pela Secretaria de Educação do Estado [UF/modelo, se disponível].",
        "Fases (Art. 4º, II): código-fonte, interface visual (UI/UX), documentação e depuração.",
        "Finalidade (Art. 4º, III): scripts auxiliares, ajustes em global.R/ui.R/server.R, CSS responsivo, síntese textual e verificação estática.",
        "Ferramenta de IAG 2 (Art. 4º, I): Nano Banana — versão atual [confirmar identificador/plano].",
        "Fase e finalidade: criação da logomarca oficial (www/logo.jpeg) a partir de imagens geradas pelo aplicativo StringArtR.",
        "IAP (Art. 9º): Não utilizada (17 algoritmos matemáticos determinísticos em R).",
        "LGPD e sigilo (Arts. 5º e 7º): Não há coleta de dados pessoais nem envio de conteúdo sigiloso.",
        "Validação humana (Art. 6º, § 1º): Realizada integralmente pelo autor humano.",
        sep = "\n"
      )
      con <- file(file, open = "wt", encoding = "UTF-8")
      on.exit(close(con), add = TRUE)
      writeLines(texto_decl, con = con)
    }
  )
})

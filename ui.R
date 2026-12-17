############################################################
# HilogramaR - Interface do Usuário (ui.R)
# Autor: Ivo Moreira Barbosa (2026)
#
# Versão 2.2 — Layout futurístico inspirado em estúdios de
# IA generativa (glassmorphism, CSS customizado em
# www/hilogramar-futuristic.css), sem novos pacotes CRAN.
#
# Inclui:
#   - Aba Início com descrição preservada + referências
#     históricas de Mary Everest Boole e Edith L. Somervell
#   - Aba Estúdio HilogramaR com KPIs dinâmicos e controles
#     agrupados por categoria
#   - Aba Declaração de IA (conformidade com a Portaria
#     CNPq nº 3.004, de 16 de novembro de 2026)
############################################################

library(shiny)
library(shinydashboard)
library(colourpicker)

shinyUI(
  dashboardPage(
    skin = "black",
    title = "HilogramaR — Estúdio de Arte com Fios",

    # ------------------------------------------------------
    # Cabeçalho superior
    # ------------------------------------------------------
    dashboardHeader(
      title = tags$span(
        class = "brand-title",
        tags$span(class = "brand-dot"),
        "HilogramaR"
      ),
      titleWidth = 280,
      tags$li(
        class = "dropdown header-status-wrap no-print",
        tags$span(class = "header-pill", "R • Shiny • Motor Procedural"),
        tags$span(class = "header-pill header-pill-muted", "17 Figuras Geométricas")
      )
    ),

    # ------------------------------------------------------
    # Menu lateral
    # ------------------------------------------------------
    dashboardSidebar(
      width = 280,

      sidebarMenu(
        id = "menu_principal",

        tags$div(
          class = "sidebar-logo-wrap",
          tags$div(
            class = "sidebar-logo-frame",
            img(
              src = "logo.jpeg",
              alt = "Logo HilogramaR",
              width = 176
            )
          ),
          tags$div(
            class = "sidebar-tagline",
            "Arte Geométrica • IAG & Matemática"
          )
        ),

        menuItem("Início", tabName = "home", icon = icon("home")),
        menuItem("Estúdio HilogramaR", tabName = "hilogramar", icon = icon("circle-nodes")),
        menuItem("Declaração de IA", tabName = "declaracao_ia", icon = icon("shield-halved")),

        tags$div(
          class = "sidebar-footer-note",
          tags$strong("HilogramaR v2.2"),
          tags$br(),
          "Autor: Ivo Moreira Barbosa",
          tags$br(),
          "Ano: 2026"
        )
      )
    ),

    # ------------------------------------------------------
    # Corpo principal
    # ------------------------------------------------------
    dashboardBody(
      # Carrega tipografia moderna (com fallback offline automático) e tema CSS
      tags$head(
        tags$link(
          rel = "stylesheet",
          href = "https://fonts.googleapis.com/css2?family=Inter:wght@400;500;600&family=JetBrains+Mono:wght@400;500&family=Space+Grotesk:wght@500;600;700&display=swap"
        ),
        tags$link(
          rel = "stylesheet",
          type = "text/css",
          href = "hilogramar-futuristic.css"
        ),
        # Comando JavaScript usado pelo botão "Imprimir"
        tags$script(HTML("
          Shiny.addCustomMessageHandler('printPlot', function(message) {
            window.print();
          });
        "))
      ),

      tabItems(
        # ==================================================
        # ABA 1: INÍCIO (Apresentação + História + Acesso rápido)
        # ==================================================
        tabItem(
          tabName = "home",

          # Hero card com a descrição original preservada
          tags$div(
            class = "hero-card",
            tags$span(class = "hero-badge", "✦ Geometria Computacional • R & Shiny"),
            tags$h1(
              class = "hero-title",
              "Bem-vindo ao ",
              tags$span(class = "hero-gradient-text", "HilogramaR")
            ),
            tags$p(
              class = "hero-lead",
              "Aplicação interativa desenvolvida em R e Shiny para geração de figuras em arte com fios (hilogramas)."
            ),
            tags$p(
              class = "hero-lead",
              "Estão disponíveis 17 construções geométricas: Círculo, Cardioide, Elipse, Triângulo, Polígono regular, Estrela, Parábola, Rede, Hexaflower, Radial, Lótus, Rosa, Espiral, Lissajous, Região, Grade retangular e Decimal."
            ),
            tags$p(
              class = "hero-lead",
              "Acesse a aba Estúdio HilogramaR no menu lateral, escolha a figura desejada e ajuste os parâmetros principais para visualizar, auditar, imprimir ou exportar em PNG, Alta Resolução e PDF."
            ),

            tags$div(
              class = "chip-grid",
              lapply(
                c(
                  "Círculo", "Cardioide", "Elipse", "Triângulo",
                  "Polígono regular", "Estrela", "Parábola", "Rede",
                  "Hexaflower", "Radial", "Lótus", "Rosa",
                  "Espiral", "Lissajous", "Região", "Grade retangular", "Decimal"
                ),
                function(nome) tags$span(class = "fig-chip", nome)
              )
            ),

            tags$div(
              class = "hero-actions",
              actionButton(
                "btn_ir_estudio",
                label = "Abrir Estúdio HilogramaR →",
                class = "btn-cyber"
              ),
              actionButton(
                "btn_ir_declaracao",
                label = "Ver Declaração de IAG",
                class = "btn-ghost"
              )
            )
          ),

          # Destaques rápidos do aplicativo
          tags$div(
            class = "kpi-grid",
            tags$div(
              class = "kpi-tile",
              tags$div(class = "kpi-label", "Acervo Geométrico"),
              tags$div(class = "kpi-value", "17 Figuras")
            ),
            tags$div(
              class = "kpi-tile",
              tags$div(class = "kpi-label", "Exportação"),
              tags$div(class = "kpi-value", "PNG • HD • PDF")
            ),
            tags$div(
              class = "kpi-tile",
              tags$div(class = "kpi-label", "Rigor Técnico"),
              tags$div(class = "kpi-value", "Auditoria & DT")
            ),
            tags$div(
              class = "kpi-tile",
              tags$div(class = "kpi-label", "Autoria"),
              tags$div(class = "kpi-value", "Ivo M. Barbosa")
            )
          ),

          fluidRow(
            # Origens históricas (Mary Everest Boole & Edith L. Somervell)
            box(
              width = 12,
              class = "history-card",
              title = tagList(icon("feather-pointed"), " Origens Históricas: Costura de Curvas (String Art)"),
              solidHeader = FALSE,

              tags$div(
                class = "history-text",
                tags$p(
                  "A técnica de ",
                  tags$em("costura de curvas"),
                  " que deu origem à moderna ",
                  tags$em("string art"),
                  " (e aos hilogramas digitais) reconhece como precursoras e responsáveis fundamentais duas autoras pioneiras: ",
                  tags$strong("Mary Everest Boole"),
                  ", idealizadora do método baseado em sequências rítmicas de fios retos para despertar o instinto geométrico e revelar curvas harmoniosas — como parábolas e curvas de perseguição —, e ",
                  tags$strong("Edith L. Somervell"),
                  ", autora da obra ",
                  tags$em("Uma Abordagem Rítmica para a Matemática"),
                  " (Londres, 1906), prefaciada pela própria Mary Everest Boole."
                ),
                tags$p(
                  "Na obra, Edith L. Somervell sistematizou e difundiu o trabalho com cartões costurados em experiências educativas com crianças, demonstrando que o traçado preciso de segmentos retilíneos faz emergir formas curvas e padrões de notável beleza — exatamente o mesmo princípio matemático que o ",
                  tags$strong("HilogramaR"),
                  " traz hoje para a experimentação computacional."
                )
              ),

              tags$div(
                class = "history-ref",
                tags$strong("Referência histórica: "),
                "SOMERVELL, Edith L. ",
                tags$em("Uma Abordagem Rítmica para a Matemática"),
                ". Prefácio de Mary Everest Boole. Londres, 1906. ",
                tags$strong("Autor do aplicativo: "),
                "Ivo Moreira Barbosa (2026)."
              )
            )
          ),

          fluidRow(
            box(
              width = 12,
              title = tagList(icon("compass"), " Guia Rápido de Uso"),
              solidHeader = FALSE,

              tags$div(
                class = "step-list",
                tags$div(
                  class = "step-item",
                  tags$span(class = "step-num", "PASSO 01"),
                  tags$h4("Escolha a construção"),
                  tags$p("Selecione uma das 17 figuras no Estúdio HilogramaR e ajuste o número de pregos (n) e o salto (k).")
                ),
                tags$div(
                  class = "step-item",
                  tags$span(class = "step-num", "PASSO 02"),
                  tags$h4("Personalize a estética"),
                  tags$p("Defina cor, espessura da linha, visualização dos pregos, rótulos ou o modo gabarito sem barbante.")
                ),
                tags$div(
                  class = "step-item",
                  tags$span(class = "step-num", "PASSO 03"),
                  tags$h4("Audite e exporte"),
                  tags$p("Inspecione o comprimento total do fio, a tabela interativa de conexões e exporte em PNG, HD ou PDF.")
                )
              )
            )
          ),

          # Banner resumido de transparência em IAG e IAP
          tags$div(
            class = "ai-banner",
            tags$div(
              tags$h4(tagList(icon("shield-halved"), " Transparência e Uso de IAG e IAP")),
              tags$p(
                "Este aplicativo conta com uma Declaração de Uso de Inteligência Artificial Generativa (IAG) e Preditiva (IAP) elaborada conforme a Portaria CNPq nº 3.004, de 16 de novembro de 2026."
              )
            ),
            actionButton(
              "btn_ir_declaracao_banner",
              label = "Abrir Declaração →",
              class = "btn-ghost"
            )
          )
        ),

        # ==================================================
        # ABA 2: ESTÚDIO HILOGRAMAR (Geração, Auditoria e Exportação)
        # ==================================================
        tabItem(
          tabName = "hilogramar",

          # Faixa de KPIs reativos (atualiza automaticamente com a figura!)
          uiOutput("kpi_strip"),

          fluidRow(
            box(
              width = 3,
              class = "equal-box",
              title = tagList(icon("sliders"), " Parâmetros"),
              solidHeader = FALSE,

              tags$div(class = "control-group-label", "01 • Geometria"),

              selectInput(
                "figura",
                "Escolha a figura:",
                choices = c(
                  "Círculo",
                  "Cardioide",
                  "Elipse",
                  "Triângulo",
                  "Polígono regular",
                  "Estrela",
                  "Parábola",
                  "Rede",
                  "Hexaflower",
                  "Radial",
                  "Lótus",
                  "Rosa",
                  "Espiral",
                  "Lissajous",
                  "Região",
                  "Grade retangular",
                  "Decimal"
                ),
                selected = "Círculo"
              ),

              numericInput(
                "n",
                "Número de pregos (n):",
                value = 30,
                min = 3,
                max = 300,
                step = 1
              ),

              numericInput(
                "k",
                "Salto / fator (k):",
                value = 5,
                min = 1,
                max = 100,
                step = 1
              ),

              tags$div(class = "control-group-label", "02 • Estilo Visual"),

              colourInput(
                "col",
                "Cor da linha:",
                value = "#4f46e5"
              ),

              sliderInput(
                "lwd",
                "Espessura da linha:",
                min = 0.5, max = 5, value = 1.2, step = 0.1
              ),

              tags$div(class = "control-group-label", "03 • Camadas & Auditoria"),

              checkboxInput(
                "show_points",
                "Mostrar pregos",
                value = FALSE
              ),

              checkboxInput(
                "show_labels",
                "Mostrar rótulos",
                value = FALSE
              ),

              checkboxInput(
                "template",
                "Mostrar gabarito sem barbante",
                value = FALSE
              ),

              checkboxInput(
                "verbose",
                "Exibir auditoria detalhada no console",
                value = FALSE
              )
            ),

            box(
              width = 9,
              class = "equal-box",
              title = tagList(icon("wand-magic-sparkles"), " Visualização e Auditoria"),
              solidHeader = FALSE,

              fluidRow(
                column(
                  12,
                  align = "right",
                  class = "no-print action-bar",
                  downloadButton("download_png", "PNG"),
                  downloadButton("download_hd", "PNG HD (3000px)"),
                  downloadButton("download_pdf", "PDF"),
                  actionButton("print_plot", "Imprimir", icon = icon("print"))
                )
              ),

              tabsetPanel(
                id = "abas_saida",

                tabPanel(
                  "Figura",
                  br(),
                  div(
                    id = "print-area",
                    class = "canvas-stage",
                    plotOutput("grafico", height = "485px")
                  )
                ),

                tabPanel(
                  "Auditoria",
                  br(),
                  div(
                    class = "audit-box",
                    verbatimTextOutput("auditoria_texto")
                  )
                ),

                tabPanel(
                  "Tabela de conexões",
                  br(),
                  div(
                    class = "table-box",
                    DT::dataTableOutput("tabela_conexoes")
                  )
                )
              )
            )
          ),

          fluidRow(
            box(
              width = 12,
              title = tagList(icon("microchip"), " Resumo Técnico da Construção"),
              solidHeader = FALSE,
              tags$div(
                class = "resumo-md-body",
                htmlOutput("resumo_md")
              )
            )
          )
        ),

        # ==================================================
        # ABA 3: DECLARAÇÃO DE USO DE IAG E IAP
        # Adequada à Portaria CNPq nº 3.004, de 16/11/2026
        # ==================================================
        tabItem(
          tabName = "declaracao_ia",

          fluidRow(
            box(
              width = 12,
              title = tagList(icon("shield-halved"), " Declaração de Uso de IAG e IAP — Portaria CNPq nº 3.004/2026"),
              solidHeader = FALSE,

              tags$div(
                class = "decl-note",
                tags$strong("Base normativa oficial: "),
                "Estruturada em conformidade com a ",
                tags$strong("Portaria CNPq nº 3.004, de 16 de novembro de 2026"),
                " (DOU — Edição Extra, Ano CLXIV, Nº 217-A, 18/11/2026, Seção 1, pág. 1; Processo nº ",
                tags$code("01300.006311/2026-16"),
                "; código de verificação ",
                tags$code("06002026111800001"),
                " em ",
                tags$a(
                  href = "http://www.in.gov.br/autenticidade.html",
                  target = "_blank",
                  rel = "noopener noreferrer",
                  "in.gov.br/autenticidade.html"
                ),
                "). Os trechos opcionais entre colchetes ",
                tags$code("[ ... ]"),
                " podem ser complementados antes de submissões formais."
              ),

              tags$div(
                class = "decl-section",
                tags$h4("1. Identificação do Aplicativo e da Norma"),
                tags$p(tags$strong("Aplicativo: "), "HilogramaR v2.2 (Aplicação interativa em R e Shiny para geração de hilogramas / arte com fios)."),
                tags$p(tags$strong("Autor responsável: "), "Ivo Moreira Barbosa (2026)."),
                tags$p(tags$strong("Instrumento normativo: "), "Portaria CNPq nº 3.004, de 16 de novembro de 2026 (MCTI / CNPq) — vigente desde 18/11/2026 (Art. 12)."),
                tags$p(tags$strong("Normas correlatas: "), "Lei nº 13.709/2018 (LGPD), Portaria CNPq nº 2.664/2026 (Política de Integridade) e Instrução Normativa nº 16/2026."),
                tags$p(tags$strong("Publicação prevista: "), "GitHub e Shiny (shinyapps.io) [inserir links públicos após o deploy]."),
                tags$p(tags$strong("Data desta declaração: "), "17 de dezembro de 2026 [atualizar a cada nova versão relevante].")
              ),

              tags$div(
                class = "decl-section",
                tags$h4("2. Registro Estruturado de Uso de IAG (Art. 4º, I, II e III)"),
                tags$p(
                  "Em atendimento ao Art. 4º e § 1º da Portaria CNPq nº 3.004/2026, detalham-se ferramenta/versão, fase e finalidade específica:"
                ),
                tags$div(
                  class = "iag-table-wrap",
                  tags$table(
                    class = "iag-table",
                    tags$thead(
                      tags$tr(
                        tags$th("I — Ferramenta e versão"),
                        tags$th("II — Fase"),
                        tags$th("III — Finalidade específica")
                      )
                    ),
                    tags$tbody(
                      tags$tr(
                        tags$td("Google Gemini — versão institucional oferecida pela Secretaria de Educação do Estado [UF/modelo, se disponível]"),
                        tags$td("Desenvolvimento e refatoração de código"),
                        tags$td("Criação de iniciar_app.R e publicar_online.R; ajustes em global.R, ui.R e server.R (correção do loop reativo em n e k com debounce de 250 ms e updateNumericInput sem sobrescrever value); tradução de rótulos da tabela DT.")
                      ),
                      tags$tr(
                        tags$td("Google Gemini — versão institucional oferecida pela Secretaria de Educação do Estado [UF/modelo, se disponível]"),
                        tags$td("Interface visual (UI/UX)"),
                        tags$td("Geração e refinamento de www/hilogramar-futuristic.css, cartões, KPIs e tabela normativa.")
                      ),
                      tags$tr(
                        tags$td("Google Gemini — versão institucional oferecida pela Secretaria de Educação do Estado [UF/modelo, se disponível]"),
                        tags$td("Documentação e redação textual"),
                        tags$td("Síntese da apresentação inicial, organização da nota histórica a partir do PDF fornecido (SOMERVELL, 1906), README.md, publicar_online.R e estruturação desta declaração.")
                      ),
                      tags$tr(
                        tags$td("Google Gemini — versão institucional oferecida pela Secretaria de Educação do Estado [UF/modelo, se disponível]"),
                        tags$td("Depuração e análise de consistência"),
                        tags$td("Diagnóstico de diretório de trabalho no RGui, diagnóstico do loop reativo e verificação estática de sintaxe e identificadores.")
                      ),
                      tags$tr(
                        tags$td("Nano Banana — versão atual [confirmar identificador/plano]"),
                        tags$td("Identidade visual e mídia gráfica"),
                        tags$td("Criação e composição da logomarca oficial (www/logo.jpeg) a partir de imagens geradas pelo aplicativo StringArtR.")
                      )
                    )
                  )
                )
              ),

              tags$div(
                class = "decl-section",
                tags$h4("3. Proteção de Dados (LGPD), Sigilo e Avaliação Humana (Arts. 5º, 7º e 8º)"),
                tags$ul(
                  tags$li(tags$strong("LGPD (Art. 5º, §§ 1º e 2º): "), "O HilogramaR não coleta, armazena ou processa dados pessoais ou sensíveis. Em eventual uso futuro (inclusive local/on premise), serão adotadas anonimização e salvaguardas da Lei nº 13.709/2018."),
                  tags$li(tags$strong("Sigilo (Art. 7º): "), "Nenhum conteúdo sigiloso, confidencial ou restrito (como projetos, propostas ou documentos em avaliação no CNPq) foi submetido às ferramentas de IAG."),
                  tags$li(tags$strong("Avaliação humana e por pares (Art. 8º): "), "O aplicativo não substitui avaliação humana nem avaliação por pares, e nenhum documento de terceiros em avaliação foi enviado à IAG.")
                )
              ),

              tags$div(
                class = "decl-section",
                tags$h4("4. Responsabilidade Integral, Validação Humana e Contas de Uso (Art. 6º)"),
                tags$p(
                  "Todas as sugestões geradas com auxílio de IAG foram revisadas, editadas e validadas pelo autor humano ",
                  tags$strong("Ivo Moreira Barbosa"),
                  ", que assume responsabilidade integral pelo código, identidade visual, afirmações factuais, referências e resultados. Conforme o Art. 6º, § 1º, a validação final ",
                  tags$strong("não foi delegada a ferramentas de IAG"),
                  "."
                ),
                tags$p(
                  tags$strong("Segurança e planos (Art. 6º, § 2º): "),
                  "O apoio à programação e documentação utilizou a ",
                  tags$strong("versão institucional do Google Gemini oferecida pela Secretaria de Educação do Estado"),
                  ". A logomarca (www/logo.jpeg) foi gerada com o ",
                  tags$strong("Nano Banana (versão atual)"),
                  " a partir de imagens do aplicativo StringArtR [confirmar tipo de conta/termos de treinamento do Nano Banana]."
                )
              ),

              tags$div(
                class = "decl-section",
                tags$h4("5. Inteligência Artificial Preditiva — IAP (Art. 9º)"),
                tags$p(
                  "O HilogramaR ",
                  tags$strong("NÃO utiliza modelos de Inteligência Artificial Preditiva (IAP)"),
                  " (como classificação, agrupamento, árvores de decisão, redes neurais ou análise Bayesiana) nem realiza treinamento de modelos. Todas as 17 figuras são geradas por algoritmos matemáticos determinísticos em R."
                )
              ),

              tags$div(
                class = "decl-section",
                tags$h4("6. Integridade das Fontes e Instância Normativa (Arts. 4º, § 2º e 11)"),
                tags$p(
                  "Nenhuma referência bibliográfica, figura histórica ou resultado numérico foi inventado por IAG; as informações históricas baseiam-se exclusivamente na obra fornecida pelo autor (SOMERVELL, 1906, prefácio de Mary Everest Boole), e a logomarca deriva de imagens geradas no StringArtR. A omissão injustificada da declaração sujeita-se à apuração prevista na Portaria CNPq nº 2.664/2026 (Art. 4º, § 2º), e dúvidas, incidentes ou casos omissos são encaminhados ao CIAC/CNPq (Art. 11)."
                )
              ),

              tags$div(
                class = "no-print",
                style = "margin-top: 16px;",
                downloadButton(
                  "download_declaracao",
                  "Baixar Declaração (.md)",
                  class = "btn-cyber"
                )
              )
            )
          )
        )
      )
    )
  )
)

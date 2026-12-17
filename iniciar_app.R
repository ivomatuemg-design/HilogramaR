############################################################
# HilogramaR - Inicializador rápido para RGui e RStudio
# Autor: Ivo Moreira Barbosa (2026)
#
# Como usar no RGui (Windows):
#   1. Menu Arquivo -> Abrir script... -> escolha este ficheiro
#   2. Selecione tudo (Ctrl+A) e execute (Ctrl+R)
#
# Se a pasta de trabalho ainda não for a pasta HilogramaR,
# será aberta uma janela para escolher o ficheiro 'server.R'.
############################################################

# 1. Garante que o R está dentro da pasta correta do projeto
if (!file.exists("server.R")) {
  message("O diretório atual (", getwd(), ") não contém 'server.R'.")
  message("Selecione o ficheiro 'server.R' dentro da pasta 'HilogramaR'...")
  ficheiro_server <- file.choose()
  setwd(dirname(ficheiro_server))
  message("Pasta de trabalho alterada para: ", getwd())
}

# 2. Confere e instala apenas os pacotes CRAN em falta
if (file.exists("instalar_pacotes.R")) {
  source("instalar_pacotes.R", encoding = "UTF-8")
}

# 3. Inicia o aplicativo HilogramaR no navegador padrão
shiny::runApp(launch.browser = TRUE)

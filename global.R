############################################################
# HilogramaR - Arquivo global.R
# Autor: Ivo Moreira Barbosa (2026)
#
# Este arquivo é executado automaticamente pelo Shiny antes
# do ui.R e do server.R. Ele carrega as bibliotecas usadas
# pelo aplicativo e as 17 funções geométricas internas.
############################################################

library(shiny)
library(shinydashboard)
library(colourpicker)
library(markdown)
library(DT)

# Carrega as 17 funções geométricas internas do HilogramaR.
# A verificação evita recarregar o arquivo em versões recentes
# do Shiny, que já leem automaticamente a pasta R/.
if (!exists("stcircle", mode = "function")) {
  source(file.path("R", "hilogramar_functions.R"), encoding = "UTF-8", local = FALSE)
}

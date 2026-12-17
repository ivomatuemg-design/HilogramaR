############################################################
# HilogramaR - Script de instalação de dependências
# Autor: Ivo Moreira Barbosa (2026)
#
# Como usar:
# Abra este arquivo no RStudio e clique em "Source" (ou execute
# linha por linha com Ctrl+Enter).
#
# Não é necessário instalar pacotes do GitHub (nem remotes).
# Todos os pacotes abaixo são oficiais do CRAN.
############################################################

pacotes_necessarios <- c(
  "shiny",
  "shinydashboard",
  "colourpicker",
  "markdown",
  "DT"
)

pacotes_faltantes <- pacotes_necessarios[
  !(pacotes_necessarios %in% rownames(installed.packages()))
]

if (length(pacotes_faltantes) > 0) {
  message("Instalando pacotes: ", paste(pacotes_faltantes, collapse = ", "))
  install.packages(pacotes_faltantes, dependencies = TRUE)
} else {
  message("Todos os pacotes necessários já estão instalados!")
}

# Opcional: descomente as linhas abaixo apenas se desejar publicar
# o aplicativo online no shinyapps.io usando o RStudio.
# if (!requireNamespace("rsconnect", quietly = TRUE)) {
#   install.packages("rsconnect")
# }

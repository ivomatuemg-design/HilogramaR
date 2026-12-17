############################################################
# HilogramaR - Script de publicação online no shinyapps.io
# Autor: Ivo Moreira Barbosa (2026)
#
# Como usar (uma única vez no seu computador):
#   1. Crie uma conta em https://www.shinyapps.io/
#   2. No painel do shinyapps.io, acesse Tokens -> Show -> Show Secret
#      e copie o comando rsconnect::setAccountInfo(...).
#   3. Cole e execute esse comando SOMENTE no Console do RStudio.
#      (Nunca salve seu token ou secret dentro deste arquivo,
#       principalmente ao publicar o código no GitHub!)
#   4. Abra este script e execute tudo (Ctrl+Shift+Enter ou Source).
############################################################

# 1. Garante que o pacote rsconnect está instalado localmente
if (!requireNamespace("rsconnect", quietly = TRUE)) {
  install.packages("rsconnect")
}

# 2. Garante que o R está dentro da pasta correta do projeto
if (!file.exists("server.R")) {
  message("O diretório atual (", getwd(), ") não contém 'server.R'.")
  message("Selecione o ficheiro 'server.R' dentro da pasta 'HilogramaR'...")
  ficheiro_server <- file.choose()
  setwd(dirname(ficheiro_server))
  message("Pasta de trabalho alterada para: ", getwd())
}

# 3. Confere se a conta do shinyapps.io já foi conectada
if (nrow(rsconnect::accounts()) == 0L) {
  stop(
    paste(
      "Nenhuma conta configurada ainda!",
      "Execute no Console o comando rsconnect::setAccountInfo(",
      "name = 'SEU_USUARIO', token = 'SEU_TOKEN', secret = 'SEU_SECRET')",
      "copiado do painel do shinyapps.io e rode este script novamente."
    ),
    call. = FALSE
  )
}

# 4. Lista exata de arquivos que serão enviados ao servidor Linux
#    (exclui iniciar_app.R, instalar_pacotes.R e este script)
arquivos_para_deploy <- c(
  "global.R",
  "ui.R",
  "server.R",
  "DECLARACAO_IAG.md",
  "R/hilogramar_functions.R",
  "www/hilogramar-futuristic.css",
  "www/logo.jpeg"
)

# 5. Verifica se todos os arquivos obrigatórios existem antes de enviar
faltando <- arquivos_para_deploy[!file.exists(arquivos_para_deploy)]
if (length(faltando) > 0L) {
  stop(
    paste("Arquivos não encontrados na pasta atual:", paste(faltando, collapse = ", ")),
    call. = FALSE
  )
}

# 6. Parâmetros personalizáveis da publicação online
nome_do_app <- "hilogramar" # Altere se o nome já existir na sua conta
titulo_do_app <- "HilogramaR — Estúdio de Arte com Fios"

# 7. Publica o aplicativo no shinyapps.io e abre no navegador
rsconnect::deployApp(
  appDir = ".",
  appFiles = arquivos_para_deploy,
  appName = nome_do_app,
  appTitle = titulo_do_app,
  forceUpdate = TRUE,
  launch.browser = TRUE
)

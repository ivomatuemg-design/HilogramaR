# HilogramaR (v2.2 — Estúdio Futurístico)

Aplicativo interativo desenvolvido em **R** e **Shiny** para geração, visualização, auditoria e exportação de figuras geométricas em arte com fios (hilogramas).

**Autor:** Ivo Moreira Barbosa (2026)  
**Acesso online (preencher após publicar):** `https://SEU_USUARIO.shinyapps.io/hilogramar/`  
**Repositório GitHub (preencher após publicar):** `https://github.com/SEU_USUARIO/HilogramaR`

---

## Novidades da versão 2.2 (Portaria CNPq nº 3.004/2026)

- **Adequação integral à Portaria CNPq nº 3.004, de 16 de novembro de 2026** (DOU Edição Extra, Ano CLXIV, Nº 217-A, 18/11/2026, Seção 1, pág. 1):
  - Uso das siglas oficiais **IAG** e **IAP** em toda a interface e documentação.
  - Novo arquivo **`DECLARACAO_IAG.md`** (substitui o antigo `DECLARACAO_IAGEN.md`) e aba **Declaração de IA** atualizada com tabela estruturada do **Art. 4º (I, II e III)** registrando **Google Gemini (versão institucional — Secretaria de Educação do Estado)** e **Nano Banana (versão atual, logomarca `www/logo.jpeg` a partir de imagens geradas pelo aplicativo StringArtR)**.
  - Cláusulas específicas para **LGPD (Art. 5º)**, **responsabilidade e contas de uso (Art. 6º)**, **sigilo (Art. 7º)**, **avaliação humana/por pares (Art. 8º)**, **não utilização de IAP (Art. 9º)** e **CIAC/CNPq (Art. 11)**.
  - Botão **Baixar Declaração (.md)** configurado com *fonte única* (lê diretamente `DECLARACAO_IAG.md` em UTF-8).
- **Novo script opcional `publicar_online.R`:** facilita a publicação no **shinyapps.io** enviando apenas os 7 arquivos necessários ao servidor Linux.
- **`.gitignore` atualizado:** inclui `rsconnect/` para evitar envio acidental de metadados locais de deploy ao GitHub.

## Correção mantida da versão 2.1

- **Correção do bug de `n` e `k` alterando sozinhos (`server.R`):** removidos os `observe()` que chamavam `updateNumericInput(..., value = ...)` durante a digitação; agora apenas `min`/`max` de `k` são atualizados sem sobrescrever o campo, com `shiny::debounce(250)` e avisos claros no *Resumo Técnico* quando o valor efetivo difere do digitado.

## Recursos mantidos da versão 2.0

- **Página inicial atualizada:** descrição original preservada + nota histórica sobre **Mary Everest Boole** e **Edith L. Somervell** (*Uma Abordagem Rítmica para a Matemática*, Londres, 1906).
- **Visual futurístico:** tema escuro *glassmorphism*, faixa de **KPIs reativos**, tabela `DT` em português e canvas em branco para impressão/exportação limpa.
- **Zero novas dependências CRAN:** usa apenas `shiny`, `shinydashboard`, `colourpicker`, `markdown` e `DT`.

---

## Estrutura de pastas

```text
HilogramaR/
├── HilogramaR.Rproj              # Projeto do RStudio (UTF-8)
├── .gitignore                    # Ignora temporários e rsconnect/
├── global.R                      # Carrega pacotes CRAN e funções internas
├── ui.R                          # Interface v2.2 (Início, Estúdio, Declaração de IA)
├── server.R                      # Reatividade estável, KPIs, auditoria, DT e downloads
├── iniciar_app.R                 # Inicializador automático (RGui e RStudio)
├── instalar_pacotes.R            # Instala apenas pacotes CRAN em falta
├── publicar_online.R             # Script opcional para publicar no shinyapps.io
├── DECLARACAO_IAG.md             # Declaração de IAG e IAP (Portaria CNPq nº 3.004/2026)
├── R/
│   └── hilogramar_functions.R    # Motor geométrico completo (17 funções)
├── www/
│   ├── logo.jpeg                 # Logo oficial do HilogramaR (Nano Banana + StringArtR)
│   └── hilogramar-futuristic.css # Folha de estilo futurística (variáveis em :root)
└── README.md                     # Este guia
```

---

## Como executar localmente (RStudio ou RGui)

1. Extraia `HilogramaR_v2.2_portaria3004.zip` em uma pasta do seu computador.
2. **No RStudio:** abra `HilogramaR.Rproj`, abra `ui.R` ou `server.R` e clique em **Run App**.
3. **No RGui (Windows):** abra `iniciar_app.R` pelo menu *Arquivo*, selecione tudo (`Ctrl+A`) e execute (`Ctrl+R`).

---

## Como disponibilizar no GitHub e executar via Shiny

### 1. Publicar o pacote no GitHub (código-fonte + download `.zip`)
1. Crie um repositório público chamado `HilogramaR` em `https://github.com/`.
2. Envie os arquivos da pasta `HilogramaR/` (nunca inclua tokens ou chaves do `shinyapps.io`).
3. Em **Releases → Create a new release**, crie a tag `v2.2` e anexe `HilogramaR_v2.2_portaria3004.zip` para oferecer download direto.
4. *(Qualquer usuário com R pode rodar direto do GitHub com:)*
   ```r
   shiny::runGitHub("HilogramaR", "SEU_USUARIO")
   ```

### 2. Publicar online no shinyapps.io (acesso pelo navegador sem instalar R)
1. Crie uma conta em `https://www.shinyapps.io/`.
2. No painel (**Tokens → Show → Show Secret**), copie o comando `rsconnect::setAccountInfo(...)` e execute-o **uma única vez no Console do RStudio**.
3. Execute `publicar_online.R` (`Ctrl+Shift+Enter`). O script envia somente os 7 arquivos de execução (`global.R`, `ui.R`, `server.R`, `DECLARACAO_IAG.md`, `R/hilogramar_functions.R`, `www/hilogramar-futuristic.css` e `www/logo.jpeg`).
4. Ao terminar, copie o link gerado (`https://SEU_USUARIO.shinyapps.io/hilogramar/`) e atualize o topo deste `README.md`.

---

## Referências e créditos

- SOMERVELL, Edith L. *Uma Abordagem Rítmica para a Matemática*. Prefácio de Mary Everest Boole. Londres, 1906.
- CNPq / MCTI. *Portaria CNPq nº 3.004, de 16 de novembro de 2026*. Diário Oficial da União — Edição Extra, Ano CLXIV, Nº 217-A, 18 nov. 2026, Seção 1, p. 1.
- Logomarca (`www/logo.jpeg`) criada com **Nano Banana (versão atual)** a partir de imagens geradas pelo aplicativo **StringArtR**.
- Desenvolvido por **Ivo Moreira Barbosa** — **2026**.

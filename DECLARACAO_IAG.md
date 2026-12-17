# Declaração de Uso de Inteligência Artificial Generativa (IAG) e Preditiva (IAP) — HilogramaR

> **Base normativa:** Declaração elaborada em conformidade com a **Portaria CNPq nº 3.004, de 16 de novembro de 2026** (*Diário Oficial da União* — Edição Extra, Ano CLXIV, Nº 217-A, Brasília - DF, 18 de novembro de 2026, Seção 1, pág. 1; ISSN 1677-7042; Processo nº `01300.006311/2026-16`; código de verificação `06002026111800001` em http://www.in.gov.br/autenticidade.html).
> **Nota de revisão do autor:** Os campos entre colchetes `[ ... ]` são opcionais para detalhamento complementar (como unidade federativa, modelo exato exibido na interface ou termos contratuais do plano).

---

## 1. Identificação do Aplicativo e da Norma

- **Software / Obra:** HilogramaR (v2.2 — Aplicação interativa em R e Shiny para geração, visualização, auditoria e exportação de hilogramas / arte com fios).
- **Autor responsável:** Ivo Moreira Barbosa (2026).
- **Instrumento normativo:** Portaria CNPq nº 3.004, de 16 de novembro de 2026 (Ministério da Ciência, Tecnologia e Inovação — Conselho Nacional de Desenvolvimento Científico e Tecnológico / CNPq), *"Institui diretrizes para o uso de modelos de Inteligência Artificial Generativa - IAG e Inteligência Preditiva - IAP na pesquisa científica apoiada pelo CNPq."*
- **Vigência da Portaria:** 18 de novembro de 2026 (Art. 12).
- **Normas correlatas citadas na Portaria:** Lei nº 13.709, de 14 de agosto de 2018 (LGPD); Portaria CNPq nº 2.664, de 6 de março de 2026 (Política de Integridade na Atividade Científica do CNPq); Instrução Normativa nº 16, de 17 de abril de 2026.
- **Repositório / Publicação online:** GitHub e Shiny (shinyapps.io) `[inserir URL do repositório GitHub e URL pública no shinyapps.io após a publicação]`.
- **Data desta declaração:** 17 de dezembro de 2026 `[atualizar a cada nova versão relevante]`.

---

## 2. Registro Estruturado de Uso de IAG (Art. 4º, I, II e III)

Nos termos do Art. 4º e § 1º da Portaria CNPq nº 3.004/2026, registra-se abaixo o uso de ferramentas de Inteligência Artificial Generativa (IAG) com ferramenta/versão, fase e finalidade específica:

| I — Ferramenta e versão (quando disponível) | II — Fase do desenvolvimento / pesquisa | III — Finalidade específica de uso |
| :--- | :--- | :--- |
| **Google Gemini** — versão institucional oferecida pela Secretaria de Educação do Estado `[inserir UF/órgão e versão/modelo exibido, se disponível]` | Desenvolvimento e refatoração de código-fonte | Geração de scripts auxiliares (`iniciar_app.R` e `publicar_online.R`), ajustes em `global.R`, `ui.R` e `server.R` (incluindo correção do loop reativo em `n` e `k` com `shiny::debounce(250)` e `updateNumericInput()` sem sobrescrever `value`) e tradução dos rótulos da tabela `DT` para português. |
| **Google Gemini** — versão institucional oferecida pela Secretaria de Educação do Estado `[inserir UF/órgão e versão/modelo exibido, se disponível]` | Concepção de interface visual (UI/UX) | Geração e refinamento da folha de estilos CSS responsiva (`www/hilogramar-futuristic.css`) e estruturação visual de cartões, indicadores (KPIs) e tabela normativa. |
| **Google Gemini** — versão institucional oferecida pela Secretaria de Educação do Estado `[inserir UF/órgão e versão/modelo exibido, se disponível]` | Documentação, redação e revisão textual | Síntese e revisão do texto de apresentação inicial, organização da nota histórica fundamentada exclusivamente no PDF fornecido pelo autor (`Edith somervell.pdf`, Londres, 1906, prefácio de Mary Everest Boole), redação de `README.md`, `publicar_online.R` e estruturação desta declaração. |
| **Google Gemini** — versão institucional oferecida pela Secretaria de Educação do Estado `[inserir UF/órgão e versão/modelo exibido, se disponível]` | Depuração e análise de consistência | Diagnóstico de erro de diretório de trabalho no RGui, diagnóstico do loop reativo nos campos numéricos `n` e `k` e validação estática de sintaxe, parênteses e identificadores nos arquivos R e CSS. |
| **Nano Banana** — versão atual `[confirmar identificador/versão e tipo de conta/plano, se disponível]` | Identidade visual e geração de mídia gráfica | Criação e composição da logomarca oficial do aplicativo (`www/logo.jpeg`) a partir de imagens geradas pelo aplicativo **StringArtR**. |

---

## 3. Proteção de Dados Pessoais, LGPD e Sigilo (Arts. 5º e 7º)

- **Observância à LGPD (Art. 5º):** O aplicativo **HilogramaR** possui finalidade puramente geométrica e educacional e **não coleta, armazena, processa ou compartilha dados pessoais ou dados pessoais sensíveis** de usuários. Caso versões futuras venham a tratar dados pessoais (inclusive em ferramentas executadas localmente ou em ambiente *on premise*, nos termos do Art. 5º, § 2º), será avaliada previamente a necessidade de anonimização e de outras salvaguardas previstas na Lei nº 13.709/2018 (Art. 5º, § 1º).
- **Sigilo e confidencialidade (Art. 7º):** Declara-se que nenhum conteúdo sujeito a sigilo, confidencialidade ou restrição de acesso — especialmente projetos, propostas, documentos ou quaisquer outros materiais submetidos à avaliação ou análise no âmbito do CNPq — foi inserido em ferramentas de IAG.

---

## 4. Responsabilidade Integral, Validação Humana e Condições de Uso (Art. 6º)

- **Responsabilidade autoral e verificação (Art. 6º, *caput* e § 1º):** Todas as sugestões de código, layout, imagem, tabelas e textos produzidas com auxílio de IAG foram analisadas criticamente, editadas e validadas pelo autor humano **Ivo Moreira Barbosa**, incluindo verificação de exatidão factual, referências históricas, ausência de vieses e testes locais no R/RStudio. A validação final e a responsabilização pelo conteúdo **não foram delegadas a ferramentas de IAG**.
- **Segurança da informação e tipo de conta (Art. 6º, § 2º):** Para o apoio à programação, documentação e interface, utilizou-se a **versão institucional do Google Gemini oferecida pela Secretaria de Educação do Estado**. Para a criação da logomarca (`www/logo.jpeg`), utilizou-se o **Nano Banana (versão atual)** sobre imagens geradas pelo aplicativo **StringArtR** `[confirmar se o Nano Banana foi acessado via conta institucional, paga ou gratuita e registrar observação quanto à política de uso de dados para treinamento]`. O autor declara ciência das diretrizes do Art. 6º, § 2º quanto à cautela com planos gratuitos e à proteção de informações sensíveis ou sigilosas.

---

## 5. Avaliação Humana e por Pares (Art. 8º)

Declara-se que o **HilogramaR** não realiza nem substitui avaliação humana ou avaliação por pares. Nenhum projeto, proposta ou documento não publicado de terceiros em avaliação foi submetido, total ou parcialmente, a ferramentas de IAG (inclusive para fins de verificação de plágio ou similaridade textual).

---

## 6. Declaração sobre Inteligência Artificial Preditiva — IAP (Art. 9º)

Declara-se expressamente que o aplicativo **HilogramaR NÃO utiliza modelos de Inteligência Artificial Preditiva (IAP)** — tais como classificação, agrupamento, árvores de decisão, redes neurais ou análise Bayesiana — e **não realiza treinamento de modelos de aprendizado de máquina**. Todas as 17 construções geométricas disponíveis são geradas por algoritmos matemáticos determinísticos implementados em R (`R/hilogramar_functions.R`).

---

## 7. Integridade das Fontes e Instância Normativa (Arts. 4º, § 2º e 11)

- **Integridade bibliográfica e gráfica:** Nenhuma citação, referência histórica ou resultado numérico foi inventado por IAG. As menções a **Mary Everest Boole** e **Edith L. Somervell** fundamentam-se exclusivamente na obra fornecida pelo autor (SOMERVELL, Edith L. *Uma Abordagem Rítmica para a Matemática*, prefácio de Mary Everest Boole, Londres, 1906). A logomarca (`www/logo.jpeg`) deriva de imagens geradas pelo aplicativo **StringArtR**.
- **Conformidade e encaminhamentos:** O autor declara ciência de que a omissão injustificada da declaração de uso de IAG é submetida aos procedimentos de apuração previstos na Portaria CNPq nº 2.664/2026 (Art. 4º, § 2º), e de que dúvidas, sugestões, incidentes e casos omissos relacionados à Portaria CNPq nº 3.004/2026 são encaminhados ao **Comitê de Integridade na Atividade Científica (CIAC)** do CNPq, que poderá submetê-los à Diretoria-Executiva (DEX) (Art. 11).

---

**Responsável pela declaração:** Ivo Moreira Barbosa  
**Ano:** 2026

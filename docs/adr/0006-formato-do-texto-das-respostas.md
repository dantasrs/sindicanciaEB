# ADR 0006 — Formato do texto das respostas com editor

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 11/12/2026
- **Status:** aceito
- **Issue:** #63 (ticket #69)

## Contexto

Os campos de texto longo do assistente ganham um editor com negrito, itálico, sublinhado e listas. A resposta continua sendo uma única sequência de texto no rascunho, e o rascunho antigo precisa seguir válido sem mudar de versão.

## Decisão

1. A resposta é um Markdown mínimo: `**negrito**`, `*itálico*`, `__sublinhado__`, `- ` (marcadores) e `1. ` (numeração) no início da linha, parágrafos separados por linha em branco. Barra invertida antes de `\`, `*`, `_`, `-` ou `.` vale o próprio caractere.
2. O motor (`markdownParaLatex`, sem DOM) converte para LaTeX e escapa todos os caracteres especiais. O editor e o LaTeX saem da mesma árvore (`markdownParaArvore`), para o texto da tela corresponder ao documento.
3. Cada campo com editor é marcado `editor: "bloco"` (parágrafos e listas) ou `editor: "linha"` (entra no meio de uma frase: só negrito, itálico e sublinhado, sem lista). Campos sem a marca seguem como antes.
4. Nos campos com editor, LaTeX digitado à mão deixa de valer: aparece como texto comum. Em rascunhos antigos, o texto sem formatação gera o mesmo arquivo de antes; asteriscos e sublinhados duplos pareados passam a ser formatação.
5. A classe carrega `ulem` (`\uline`), para o sublinhado quebrar linha.

## Consequências

- Marca sem par (um `**` sozinho) vira texto comum.
- Cada campo "bloco" novo precisa ser conferido por compilação, pois nem todo ponto dos modelos aceita lista.
- Todo campo `longo` tem a marca (ticket #77). A classificação sai de onde o campo entra nos modelos: parágrafo(s) próprio(s) é bloco; meio de frase, célula de quadro, argumento de macro ou dúvida é linha. O cenário `tests/cenario-editor-todos.tex` compila negrito e listas em cada campo bloco; campo que o modelo não aceitar em lista vira linha.
- Cada campo linha leva `contexto: [antes, depois]` em `roteiro.js`, texto fixo escrito à mão (derivar do modelo seria frágil); mudou o modelo, confira o trecho.

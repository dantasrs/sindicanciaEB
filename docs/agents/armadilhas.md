# Armadilhas do projeto

O que não aparece olhando os arquivos e já custou retrabalho. Leia antes de mexer em `sindicancia.cls`,
`modelos/`, `dados/`, no manual ou no CI.

## LaTeX e Lua

- **`\directlua` em `.tex` ou `.cls`:** o `%` e o `"` (atalho do babel `brazilian`) quebram o código Lua.
  Ponha a lógica num arquivo `.lua` e carregue-o (veja `sindicancia-postos.lua`, `doc/manual-dados.lua`,
  `ferramentas/separar-pecas.lua`).
- **Data de cada peça:** todo `\GerarDocumento` exige `\dataDocumento{d}{mês}{aaaa}{cidade}` e
  `\chaveCronologica{AAAAMMDD}` em ordem não decrescente. Um `main` de teste sem isso falha na cronologia.
  Os mains de teste usam a opção `permitir-placeholders`.
- **Mensagens de `\ClassError`/`\ClassWarning`:** sem acentos. O LuaLaTeX quebra a linha das mensagens
  longas, então o trecho esperado em `tests/rodar.sh` precisa ser curto.
- **Separação de peças:** o título de cada PDF em `pecas/` vem do primeiro `\pdfbookmark` da peça; modelo
  sem marcador gera aviso e não sai separado. Peças repetíveis estão numa lista `\csdef{sind@numeropeca@...}`
  em `sindicancia.cls`: modelo repetível novo entra nela.

## Arquivos gerados

- **`dados/` mudou:** rode `node ferramentas/gerar-modelos.js` para atualizar `ferramentas/modelos-dados.js`.
  O teste do assistente falha se os dois divergirem.
- **Peça nova no assistente:** o título da etapa em `ferramentas/roteiro.js` precisa aparecer na seção
  "Assistente passo a passo" do manual (o teste confere).

## Imagens das telas (`doc/imagens/`)

- Qualquer mudança nos arquivos do assistente (a página e os `<script src>` dela), mesmo sem efeito visual,
  muda a impressão digital em `doc/imagens/assistente.sha256` e quebra `tests/documentacao.test.js`.
  Rode `bash ferramentas/capturar-telas.sh` (precisa de Chromium; sem janela, sem rede) e commite as imagens.
  Entra como critério de aceitação em todo ticket que toque o assistente.
- Toda imagem citada com `\includegraphics` no manual precisa existir em `doc/` ou `doc/imagens/`
  (use `\includegraphics{imagens/nome.png}`). O caso das capturas é fictício; não ponha dado real.

## Manual (`doc/sindicanciaEB-manual.tex`)

- Classe `ltxdoc`; o índice depende do `.latexmkrc` (`makeindex -s gind.ist`). Mantenha `hyperindex=false`
  e use `\IndexPrologue{...}`, nunca `\renewcommand{\IndexPrologue}`.

## CI e release

- O container do `xu-cheng/latex-action` (Debian) não tem `pdfinfo`. Para ler páginas ou título de um PDF,
  use `texlua` com a biblioteca `pdfe`, como em `tests/pecas.test.lua`.
- Uma tag `v*` cria o release com `build/sindicanciaEB-demo.pdf` e `build/sindicanciaEB-manual.pdf`.

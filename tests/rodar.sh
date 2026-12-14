#!/usr/bin/env bash
# Roda todos os testes do projeto, na raiz do repositório. O CI chama este mesmo script.
#   bash tests/rodar.sh          tudo (Node e LaTeX)
#   bash tests/rodar.sh node     só os autotestes em Node
#   bash tests/rodar.sh latex    só a compilação, as regras e a separação de peças
set -euo pipefail
cd "$(dirname "$0")/.."
etapa="${1:-tudo}"

testes_node() {
  node tests/formulario-dados.test.js
  node tests/assistente.test.js
  node tests/seletor.test.js
  node tests/posto.test.js
  node tests/nome-guerra.test.js
  node tests/marcos.test.js
  node tests/armazenamento.test.js
  node tests/numeracao.test.js
  node tests/anexos.test.js
  node tests/conferencia.test.js
  node tests/gravacao.test.js
  node tests/acumulado.test.js
  node tests/documentacao.test.js
  node tests/changelog.test.js
}

# Modelos não podem usar \@campo: lá o @ não é letra e o comando vira outro texto, sem erro.
checar_arroba() {
  if grep -n '\\@' modelos/*.tex; then
    echo "::error ::Use comandos públicos (\\ValorCampo{campo}, \\Se...) em vez de \\@ nos modelos."
    return 1
  fi
}

compilar() {
  mkdir -p build
  for f in \
    tests/all-models.tex \
    tests/cenario-sem-sindicado.tex tests/cenario-conversao-sindicado.tex tests/cenario-notificacao-oficio.tex \
    tests/cenario-sumario.tex tests/cenario-sumario-ordinario.tex \
    tests/cenario-sigiloso.tex tests/cenario-inquiricao-especial.tex \
    tests/cenario-flexibilidade.tex tests/cenario-editor-rico.tex tests/cenario-editor-todos.tex tests/cenario-foliacao-manual.tex \
    tests/cenario-postos-novos.tex tests/cenario-certidoes.tex tests/cenario-dano-erario.tex tests/cenario-cabecalho.tex \
    examples/demo.tex doc/sindicanciaEB-manual.tex; do
    latexmk -lualatex -file-line-error -halt-on-error -interaction=nonstopmode -outdir=build "$f" >/dev/null \
      || { echo "::error ::Falha ao compilar $f (veja build/$(basename "${f%.tex}").log)"; return 1; }
    echo "Compilado: $f"
  done
}

# Teste negativo: a compilação tem de falhar, e pela razão esperada.
# O LuaLaTeX quebra mensagens longas na linha: use um trecho curto em "esperado".
rejeitado() {
  local arquivo="$1" esperado="$2" extra="${3:-}"
  local log="build/$(basename "${arquivo%.tex}")-console.txt"
  if lualatex --file-line-error --halt-on-error --interaction=nonstopmode --output-directory=build "$arquivo" >"$log" 2>&1; then
    cat "$log"; echo "::error ::O teste negativo $arquivo foi aceito indevidamente."; return 1
  fi
  if ! grep -Fq "$esperado" "$log" || { [ -n "$extra" ] && ! grep -Fq "$extra" "$log"; }; then
    cat "$log"; echo "::error ::O teste $arquivo falhou por uma razão inesperada."; return 1
  fi
  echo "Rejeição confirmada: $arquivo"
}

testes_latex() {
  checar_arroba
  compilar
  rejeitado tests/placeholder-validation.tex "cidade" "Class sindicancia Error: Placeholder"
  rejeitado tests/medical-consent-validation.tex "finalidade" "Class sindicancia Error: Placeholder"
  rejeitado tests/falha-sem-sindicado-documento-processual.tex "notificacao-previa exige natureza processual"
  rejeitado tests/falha-regime-anterior.tex "Portaria anterior"
  rejeitado tests/falha-cronologia.tex "cronologica: despacho"
  rejeitado tests/falha-prorrogacao-48h.tex "antecedencia inferior a 48 horas"
  rejeitado tests/falha-inquiricao-duracao.tex "superior a quatro horas"
  rejeitado tests/falha-sumario-prioridade.tex "Error: Prioridade normal"
  rejeitado tests/falha-prorrogacao-prazo.tex "Error: Prorrogacao"
  rejeitado tests/falha-notificacao-outra-om.tex "Error: Notificacao direta"
  rejeitado tests/falha-alegacoes-prazo.tex "Error: Prazo de alega"
  rejeitado tests/falha-precedencia-sindicante.tex "Error: Sindicante"
  rejeitado tests/falha-precedencia-posto-novo.tex "Error: Sindicante" "grau minimo"
  rejeitado tests/falha-ordem-oitiva.tex "Error: Denuncian"
  rejeitado tests/falha-dano-sem-matriz.tex "sem Matriz de Respons"
  rejeitado tests/falha-dano-solucao-comum.tex "Error: Solucao comum"
  rejeitado tests/falha-canal-ar-sem-dano.tex "so vale para dano"
  rejeitado tests/falha-parcelamento-60.tex "a sessenta parcelas"
  texlua tests/pecas.test.lua
  texlua tests/resumo-erro.test.lua
  bash tests/atalho-erro.sh
  bash tests/abrir-assistente.sh
  bash tests/baixar-navegador.sh
  bash tests/atualizar-navegador.sh
  bash tests/assinatura-caixa-alta.sh
  bash tests/nomes-caixa-alta.sh
  bash tests/nome-guerra.sh
  # Civil (sem posto): a assinatura não deixa " –" solto. Só confere onde há pdftotext (o contêiner de CI não tem).
  if command -v pdftotext >/dev/null; then
    pdftotext -layout build/cenario-postos-novos.pdf - | grep -Fq "ANA CIVIL" || { echo "::error ::Assinatura civil ausente"; return 1; }
    ! pdftotext -layout build/cenario-postos-novos.pdf - | grep -E "ANA CIVIL *[–-]" || { echo "::error ::Assinatura civil com traço solto"; return 1; }
  fi
  bash tests/reparar-atalhos.sh
  testar_pacote
}

# Pacote do usuário: montado como no release (sem o TeX portátil, que o CI testa em tests/pacote-portatil.sh),
# com capa e termo de abertura ativados, compila pelo compilar.sh com o TeX do PATH.
testar_pacote() {
  bash ferramentas/empacotar.sh >/dev/null
  local teste=build/pacote-teste
  rm -rf "$teste" build/lado && cp -r dist/sindicanciaEB "$teste"
  bash tests/ativar-capa-termo.sh "$teste/main.tex"
  # Motor e caso lado a lado: o motor ainda sem compilar, numa pasta-mãe com o nome que o atalho do caso espera.
  mkdir build/lado && cp -r "$teste" build/lado/sindicanciaEB
  SEM_ABRIR=1 USAR_TEX_DO_SISTEMA=1 bash tests/caso-lado-a-lado.sh build/lado/sindicanciaEB || return 1
  SEM_ABRIR=1 USAR_TEX_DO_SISTEMA=1 bash tests/caso-juntada-sem-pdf.sh build/lado/sindicanciaEB || return 1
  SEM_ABRIR=1 USAR_TEX_DO_SISTEMA=1 bash tests/acumulado.sh build/lado/sindicanciaEB || return 1
  SEM_ABRIR=1 USAR_TEX_DO_SISTEMA=1 bash "$teste/compilar.sh" >"build/pacote-teste-console.txt" 2>&1 \
    || { cat build/pacote-teste-console.txt; echo "::error ::O pacote do usuário não compilou."; return 1; }
  for f in main.pdf pecas/01-capa.pdf pecas/02-termo-abertura.pdf sindicanciaEB-manual.pdf LEIA-ME.txt LICENSE compilar.bat compilar.command; do
    [ -f "$teste/$f" ] || { echo "::error ::Falta $f no pacote do usuário."; return 1; }
  done
  [ ! -e "$teste/tests" ] || { echo "::error ::O pacote do usuário não deve levar tests/."; return 1; }
  echo "Pacote do usuário confirmado: dist/sindicanciaEB"
}

case "$etapa" in
  node) testes_node ;;
  latex) testes_latex ;;
  tudo) testes_node; testes_latex ;;
  *) echo "Uso: bash tests/rodar.sh [tudo|node|latex]" >&2; exit 2 ;;
esac
echo "Testes ($etapa): ok"

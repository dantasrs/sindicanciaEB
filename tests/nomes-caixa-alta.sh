#!/usr/bin/env bash
# Nomes de pessoa: todo nome impresso a partir dos campos sai em caixa alta, mesmo digitado em minúsculas e com acento.
# Prova sem ferramenta externa: o cenário escreve no log do LuaTeX a expansão de cada nome (o contêiner de CI não tem pdftotext).
set -euo pipefail
mkdir -p build
for c in cenario-nomes-caixa-alta cenario-nomes-caixa-alta-dano; do
  max_print_line=2000 latexmk -lualatex -halt-on-error -interaction=nonstopmode -outdir=build tests/$c.tex >/dev/null \
    || { echo "::error ::Falha ao compilar tests/$c.tex"; exit 1; }
done
cat build/cenario-nomes-caixa-alta.log build/cenario-nomes-caixa-alta-dano.log > build/nomes-caixa-alta.log
log=build/nomes-caixa-alta.log
ok=0
# Sem intervalos de letras: no locale C (CI) [a-zà-ÿ] viraria intervalo de bytes. Minúscula só pela propriedade Unicode do perl.
if perl -CSD -ne 's/\\textbf//; print "$_" if /^(NOME|ASSINATURA)\[.*\p{Ll}/' "$log" | grep .; then
  echo "::error ::Nome com letra minúscula no log (linhas acima)."; ok=1
fi
# Nas assinaturas o nome inteiro está em negrito: toda assinatura do log é \textbf{nome} e nada mais.
if grep -a '^ASSINATURA\[' "$log" | grep -v '^ASSINATURA\[\\textbf {[^{}]*}\]$' | grep .; then
  echo "::error ::Assinatura sem o nome inteiro em negrito (linhas acima)."; ok=1
fi
grep -aq '^ASSINATURA\[' "$log" || { echo "::error ::Nenhuma assinatura no log."; ok=1; }
# Cada nome digitado no cenário tem de aparecer em caixa alta, e nos modelos que o imprimem.
modelo() { # modelo nome... : o trecho do log do modelo (até o próximo marcador) tem de conter cada nome
  local m="$1"; shift
  local trecho; trecho=$(awk -v m="MODELO[$m]" '$0==m{f=1;next} /^MODELO\[/{f=0} f' "$log")
  for n in "$@"; do
    printf '%s\n' "$trecho" | grep -Fq -- "[$n]" || printf '%s\n' "$trecho" | grep -Fq -- "{$n}" \
      || { echo "::error ::Modelo '$m' sem o nome em caixa alta: '$n'"; ok=1; }
  done
}
SIND="JOÃO ÂNTUNES LOPES"; SDO="ÉRICA MÜLLER SOUZA"; AUT="ANA ÇELINA D'ÁVILA"; ESC="ZULEICA ÃLVES PINTO"; RESP="ÚRSULA ÇOSTA RAMOS"
modelo capa "$SIND" "$SDO"
modelo portaria-instauracao "$AUT" "$SIND"
modelo designacao-escrivao "$ESC" "$AUT"
modelo compromisso-escrivao "$ESC" "$AUT" "$SIND"
modelo diex-remessa "$SIND" "$SDO"
modelo termo-inquiricao-sindicado "$SDO" "$SIND" "ÁLVARO ÇAMPOS NETO" "BÉATRIZ ÔLIVEIRA" "CÉSAR ÍNÁCIO" "ÁGATA RÓGER" "ÛRBANO MENDES" "ZÉLIA ÔRTIZ" "ÏSMAEL PIRES"
modelo termo-inquiricao-testemunha "ÍSIS ÔRTEGA" "$SIND" "ÁLVARO ÇAMPOS NETO"
modelo vista-alegacoes-finais "$SDO" "$SIND"
modelo certidao "$SIND"
modelo ficha-qualificacao-responsavel "$RESP"
modelo demonstrativo-debito "$RESP"
modelo notificacao-debito "$RESP"
modelo termo-reconhecimento-divida "$RESP" "ÍTALO ËLIAS" "ÔTÁVIA ÑUNES"
modelo oficio "PÂMELA ÔLIVEIRA"
modelo requerimento-parcelamento "$RESP"
modelo decisao-parcelamento "$RESP"
modelo solucao-dano-erario "$RESP"
modelo termo-consentimento-prontuario "$SDO" "$SIND"
exit $ok

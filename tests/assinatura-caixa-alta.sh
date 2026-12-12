#!/usr/bin/env bash
# Assinaturas: o nome de quem assina sai em caixa alta, mesmo digitado em minúsculas; posto fica como digitado.
set -euo pipefail
mkdir -p build
latexmk -lualatex -halt-on-error -interaction=nonstopmode -outdir=build tests/cenario-assinatura-caixa-alta.tex >/dev/null \
  || { echo "::error ::Falha ao compilar tests/cenario-assinatura-caixa-alta.tex"; exit 1; }
log=build/cenario-assinatura-caixa-alta.log
ok=0
# Prova sem ferramenta externa: o cenário escreve no log a expansão final de cada \nomeAssinatura (em negrito).
# Sem intervalos de letras nem sort: no locale C (CI) [a-zà-ÿ] viraria intervalo de bytes e casaria maiúsculas acentuadas.
esperados=("ANA ÇELINA D'ÁVILA" "JOÃO ÂNTUNES LOPES" "ÉRICA MÜLLER SOUZA" "ZULEICA ÃLVES PINTO"
           "ÁLVARO ÇAMPOS NETO" "BÉATRIZ ÔLIVEIRA" "CÉSAR ÍNÁCIO" "ÚRSULA ÇOSTA RAMOS" "ÍTALO ËLIAS" "ÔTÁVIA ÑUNES"
           "ÁGATA RÓGER" "ÛRBANO MENDES" "ZÉLIA ÔRTIZ" "ÏSMAEL PIRES")
for n in "${esperados[@]}"; do
  grep -Fq -- "ASSINATURA[\\textbf {$n}]" "$log" || { echo "::error ::Assinatura sem caixa alta no log: falta '$n'"; ok=1; }
done
# Toda assinatura não vazia do log tem de ser exatamente uma das esperadas (comparação exata, sem depender de locale).
while IFS= read -r e; do
  e=${e#ASSINATURA[\\textbf \{}; e=${e%\}]}
  [ -z "$e" ] && continue
  achou=0; for n in "${esperados[@]}"; do [ "$e" = "$n" ] && achou=1; done
  [ $achou = 1 ] || { echo "::error ::Nome de assinante fora da caixa alta esperada no log: '$e'"; ok=1; }
done < <(grep -o 'ASSINATURA\[[^]]*\]' "$log")
# shortcut: posto e posição do nome na linha só se conferem no PDF; o contêiner TeX do CI não tem pdftotext, então lá vale só o log.
if ! command -v pdftotext >/dev/null; then echo "Aviso: sem pdftotext, conferência do PDF pulada (log conferido)."; exit $ok; fi
pdftotext -layout build/cenario-assinatura-caixa-alta.pdf build/cenario-assinatura-caixa-alta.txt
t=build/cenario-assinatura-caixa-alta.txt
conferir() { grep -Fq -- "$1" "$t" || { echo "::error ::Assinatura sem caixa alta: falta '$1'"; ok=1; }; }
for n in "ANA ÇELINA D’ÁVILA" "JOÃO ÂNTUNES LOPES" "ÉRICA MÜLLER SOUZA" "ZULEICA ÃLVES PINTO" \
         "ÁLVARO ÇAMPOS NETO" "BÉATRIZ ÔLIVEIRA" "CÉSAR ÍNÁCIO" "ÚRSULA ÇOSTA RAMOS" "ÍTALO ËLIAS" "ÔTÁVIA ÑUNES" \
         "ÁGATA RÓGER" "ÛRBANO MENDES" "ZÉLIA ÔRTIZ" "ÏSMAEL PIRES"; do
  conferir "$n"
done
conferir "JOÃO ÂNTUNES LOPES – Cap Cav"   # posto como digitado
conferir "Cap Cav JOÃO ÂNTUNES LOPES"      # blocos "posto nome"
conferir "2º Sgt ÉRICA MÜLLER SOUZA"        # ciência do sindicado na vista para alegações finais
# Nenhuma linha de assinatura pode ter o nome em minúsculas.
if grep -En "^ *(ana çelina|joão ântunes|érica müller|zuleica ãlves|álvaro çampos|béatriz ôliveira|césar ínácio|úrsula çosta|ítalo ëlias|ôtávia ñunes|ágata róger|ûrbano mendes|zélia ôrtiz|ïsmael pires|2º sgt érica)" "$t" | grep -v Encarregado; then
  echo "::error ::Nome de assinante em minúsculas."; ok=1
fi
exit $ok

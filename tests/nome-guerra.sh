#!/usr/bin/env bash
# Nome de guerra: fora das assinaturas a palavra do nome de guerra sai em \textbf dentro do nome em caixa alta;
# nas assinaturas o nome inteiro em \textbf, sem \textbf interno. Prova pelo log do LuaTeX (o contêiner de CI não tem pdftotext).
set -euo pipefail
mkdir -p build
for c in cenario-nome-guerra cenario-nome-guerra-dano cenario-nome-guerra-borda; do
  max_print_line=2000 latexmk -lualatex -halt-on-error -interaction=nonstopmode -outdir=build tests/$c.tex >/dev/null \
    || { echo "::error ::Falha ao compilar tests/$c.tex"; exit 1; }
done
log=build/nome-guerra.log
cat build/cenario-nome-guerra.log build/cenario-nome-guerra-dano.log > "$log"
ok=0
tem() { grep -aFxq -- "$1" "$log" || { echo "::error ::Faltou no log: $1"; ok=1; }; }
# Fora das assinaturas: negrito só na palavra do nome de guerra (acento e caixa não diferenciam: MULLER casa com MÜLLER).
tem 'NOME[JOÃO \textbf {ÂNTUNES} LOPES]'
tem 'NOME[ÉRICA \textbf {MÜLLER} SOUZA]'
tem "NOME[ANA ÇELINA \\textbf {D'ÁVILA}]"
tem 'NOME[ZULEICA \textbf {ÃLVES} PINTO]'
tem 'NOME[ÚRSULA \textbf {ÇOSTA} \textbf {RAMOS}]'
# Nome de guerra ausente do nome ou vazio: sem negrito.
tem 'NOME[ÍSIS ÔRTEGA]'
tem 'NOME[BÉATRIZ ÔLIVEIRA]'
# Nas assinaturas o nome inteiro em negrito e nada mais, mesmo havendo nome de guerra.
if grep -a '^ASSINATURA\[' "$log" | grep -v '^ASSINATURA\[\\textbf {[^{}]*}\]$' | grep .; then
  echo "::error ::Assinatura com destaque interno ou sem o nome inteiro em negrito (linhas acima)."; ok=1
fi
for n in 'JOÃO ÂNTUNES LOPES' 'ÉRICA MÜLLER SOUZA' "ANA ÇELINA D'ÁVILA" 'ÚRSULA ÇOSTA RAMOS'; do
  grep -aFxq -- "ASSINATURA[\\textbf {$n}]" "$log" || { echo "::error ::Assinatura sem o nome inteiro em negrito: $n"; ok=1; }
done
# Termo de prontuário (titular = sindicado, com nome de guerra): o corpo destaca só o nome de guerra e a assinatura traz o nome inteiro em um \textbf.
# O negrito externo no modelo apagaria o destaque, então o fonte também não pode ter \textbf em volta de \nomeGuerra.
trecho=$(awk -v m='MODELO[termo-consentimento-prontuario]' '$0==m{f=1;next} /^MODELO\[/{f=0} f' build/cenario-nome-guerra.log)
echo "$trecho" | grep -aFxq -- 'NOME[ÉRICA \textbf {MÜLLER} SOUZA]' || { echo "::error ::Termo de prontuário sem o destaque só no nome de guerra no corpo"; ok=1; }
echo "$trecho" | grep -aFxq -- 'ASSINATURA[\textbf {ÉRICA MÜLLER SOUZA}]' || { echo "::error ::Termo de prontuário sem o nome inteiro em um \\textbf na assinatura"; ok=1; }
if grep -n 'textbf{[^}]*nomeGuerra' modelos/termo-consentimento-prontuario.tex; then
  echo "::error ::Negrito externo em volta de \\nomeGuerra no termo de prontuário (linha acima)."; ok=1
fi
# Casos de borda: \nomeGuerra{nome}{guerra}.
b=build/cenario-nome-guerra-borda.log
borda() { grep -aFxq -- "BORDA[$1][$2]" "$b" || { echo "::error ::Borda '$1' diferente do esperado: $2"; grep -a "^BORDA\[$1\]" "$b"; ok=1; }; }
borda acento 'ANA \textbf {ÇAMPOS} NETO'
borda acento-diferente 'ANA \textbf {ÇAMPOS} NETO'
borda caixa 'JOÃO DA \textbf {SILVA}'
borda caixa-baixa 'JOÃO DA \textbf {SILVA}'
borda ausente 'JOÃO DA SILVA'
borda vazio 'JOÃO DA SILVA'
borda parte-de-palavra 'JOÃO DA SILVA'
borda duas-palavras '\textbf {JOÃO} DA \textbf {SILVA}'
borda sem-acento '\textbf {JOÃO} DA SILVA'
borda apostrofo 'MARIA \textbf {D'"'"'ÁVILA}'
borda hifen-parte 'JOÃO SOUZA-\textbf {LIMA}'
borda hifen-inteiro 'JOÃO \textbf {SOUZA}-\textbf {LIMA}'
borda hifen-outra-parte 'JOÃO \textbf {SOUZA}-LIMA'
borda nome-vazio ''
borda comando-tex 'JOÃO \& SILVA'
exit $ok

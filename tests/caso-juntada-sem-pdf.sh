#!/usr/bin/env bash
# Juntada em caso em pasta: só vale o PDF de entrada/documentos/. Sem ele, a compilação para com mensagem clara
# e nunca usa o documento de demonstração que fica na pasta do motor; com ele, a juntada usa o do caso.
# Uso: bash tests/caso-juntada-sem-pdf.sh <pasta-do-motor>   (motor com documentos/docjuntada1.pdf de demonstração)
set -euo pipefail
motor=$(cd "$1" && pwd)
caso=$(dirname "$motor")/sd-juntada
rm -rf "$caso"; mkdir -p "$caso"/{entrada,geradas,assinadas}
cp -r "$motor/main.tex" "$motor/dados" "$caso/entrada/"
cp "$motor"/caso/compilar.* "$caso/"; chmod +x "$caso"/compilar.sh
[ -f "$motor/documentos/docjuntada1.pdf" ] || { echo "::error ::O motor do teste não traz o PDF de demonstração."; exit 1; }
bash "$(dirname "$0")/ativar-capa-termo.sh" "$caso/entrada/main.tex"
sed -E -i.orig -e '/JUNTADA 1$/,/GerarDocumento/{s/^% (\\input\{dados\/dados-anexo-e-l-juntada1\.tex\})/\1/;s/^% (\\GerarDocumento\{juntada\})/\1/}' "$caso/entrada/main.tex"
rm -f "$caso/entrada/main.tex.orig"
grep -q '^\\GerarDocumento{juntada}' "$caso/entrada/main.tex" || { echo "::error ::Não ativei a juntada no main.tex do teste."; exit 1; }

# 1. Sem o PDF do caso: a compilação falha com mensagem clara (o do motor não pode entrar no lugar).
if SEM_ABRIR=1 bash "$caso/compilar.sh" >"$caso/console.txt" 2>&1; then
  echo "::error ::A compilação passou sem o PDF da juntada: o documento de demonstração entrou no lugar."; exit 1
fi
grep -q "Falta o PDF da juntada 1" "$caso/console.txt" \
  || { cat "$caso/console.txt"; echo "::error ::Faltou a mensagem clara de juntada sem PDF."; exit 1; }

grep -q "com o nome docjuntada1.pdf" "$caso/console.txt" && grep -q "e monte de novo" "$caso/console.txt" || { cat "$caso/console.txt"; echo "::error ::A mensagem na janela do atalho não diz o que fazer."; exit 1; }

grep -q "Peça: juntada" "$caso/console.txt" && [ -f "$caso/geradas/ERRO-na-compilacao.txt" ] || { cat "$caso/console.txt"; echo "::error ::Faltou o resumo em português ou o arquivo de erro."; exit 1; }

# 2. Com o PDF no lugar certo: a juntada usa o do caso.
mkdir "$caso/entrada/documentos"; cp "$motor/documentos/docjuntada1.pdf" "$caso/entrada/documentos/"
SEM_ABRIR=1 bash "$caso/compilar.sh" >"$caso/console.txt" 2>&1 || { cat "$caso/console.txt"; echo "::error ::Não compilou com o PDF da juntada no lugar."; exit 1; }
[ -f "$caso/geradas/main.pdf" ] || { echo "::error ::Faltou geradas/main.pdf."; exit 1; }
if command -v pdftotext >/dev/null; then
  pdftotext "$caso/geradas/main.pdf" - | grep -q "DOCUMENTO FICT" || { echo "::error ::O PDF do caso não entrou na juntada."; exit 1; }
fi
rm -rf "$caso"
echo "Juntada sem PDF e com PDF confirmadas."

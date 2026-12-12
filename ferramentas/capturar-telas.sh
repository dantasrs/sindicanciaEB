#!/usr/bin/env bash
# Refaz as imagens das telas do assistente (doc/imagens/) e a impressão digital. Rode sempre que o assistente mudar.
# Precisa de Node e de Chromium (ou Chrome); sem janela, sem rede. Outro navegador: CHROMIUM=/caminho bash ferramentas/capturar-telas.sh
set -euo pipefail
cd "$(dirname "$0")/.."
nav="${CHROMIUM:-}"
if [ -z "$nav" ]; then
  for c in chromium-browser chromium google-chrome; do command -v "$c" >/dev/null && { nav="$c"; break; }; done
fi
[ -n "$nav" ] || { echo "Não achei o Chromium. Informe: CHROMIUM=/caminho/do/chromium bash ferramentas/capturar-telas.sh" >&2; exit 1; }
node ferramentas/capturar-telas.js "$nav"

#!/usr/bin/env bash
# Imprime só a seção de uma versão do CHANGELOG (usada pelo fluxo de publicação como texto do release).
#   bash ferramentas/notas-da-versao.sh <versão ou tag> [arquivo]     ex.: v3.1.0 ou 3.1.0
# A seção vai do título "## X.Y.Z - AAAA-MM-DD" até o título seguinte. Versão ausente ou seção vazia: erro, sem saída.
set -euo pipefail
versao="${1:?Uso: notas-da-versao.sh <versão> [arquivo]}"
versao="${versao#v}"
arquivo="${2:-$(dirname "$0")/../CHANGELOG.md}"
secao=$(awk -v v="$versao" '
  /^## / { dentro = (index($0, "## " v " - ") == 1); if (dentro) achou = 1; next }
  dentro { print }
  END { exit !achou }' "$arquivo") \
  || { echo "::error ::A versão $versao não tem seção no $(basename "$arquivo")." >&2; exit 1; }
[ -n "$(printf '%s' "$secao" | tr -d '[:space:]')" ] \
  || { echo "::error ::A seção da versão $versao está vazia." >&2; exit 1; }
printf '%s\n' "$secao"

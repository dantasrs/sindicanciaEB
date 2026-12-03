#!/usr/bin/env bash
# Compila o main.tex e abre a pasta pecas/ com um PDF por peça. Exige TeX Live com LuaLaTeX e latexmk.
cd "$(dirname "$0")" || exit 1
if ! latexmk -lualatex -interaction=nonstopmode -halt-on-error main.tex; then
  echo; echo "A compilação falhou. A causa está nas últimas linhas acima (procure por \"Error\")."
  read -r -p "Tecle Enter para fechar." _; exit 1
fi
echo; echo "Pronto: main.pdf com os autos completos e um PDF por peça em pecas/."
[ -z "${SEM_ABRIR:-}" ] && command -v xdg-open >/dev/null && xdg-open pecas >/dev/null 2>&1 &
exit 0

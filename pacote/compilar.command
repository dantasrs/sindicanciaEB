#!/usr/bin/env bash
# macOS: dois cliques abrem o Terminal e compilam. Tira a quarentena que o macOS põe nos arquivos
# baixados; sem isso ele bloqueia cada programa do TeX portátil, que não é assinado pela Apple.
cd "$(dirname "$0")" || exit 1
xattr -dr com.apple.quarantine . 2>/dev/null
bash ./compilar.sh
status=$?
# Deu certo: a janela do Terminal fecha sozinha (a pasta com os resultados já foi aberta).
# Deu erro: a janela fica aberta com o resumo, que o compilar.sh já mostrou até o Enter.
if [ "$status" -eq 0 ] && [ -z "${SEM_ABRIR:-}" ]; then
  ( sleep 1; osascript -e 'tell application "Terminal" to close (every window whose name contains "compilar.command")' ) >/dev/null 2>&1 &
fi
exit "$status"

#!/usr/bin/env bash
# macOS: dois cliques abrem o assistente. Tira a quarentena que o macOS põe nos arquivos baixados.
[ -n "${SIND_TESTE:-}" ] || unset SEM_ABRIR   # variáveis de teste só valem com SIND_TESTE=1
cd "$(dirname "$0")" || exit 1
xattr -dr com.apple.quarantine . 2>/dev/null
bash ./abrir-assistente.sh
status=$?
# Deu certo: a janela do Terminal fecha sozinha. Deu erro ou aviso: fica aberta (o .sh já esperou o Enter).
if [ "$status" -eq 0 ] && [ -z "${SEM_ABRIR:-}" ]; then
  ( sleep 1; osascript -e 'tell application "Terminal" to close (every window whose name contains "abrir-assistente.command")' ) >/dev/null 2>&1 &
fi
exit "$status"

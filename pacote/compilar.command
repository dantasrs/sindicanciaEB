#!/usr/bin/env bash
# macOS: dois cliques abrem o Terminal e compilam. Tira a quarentena que o macOS põe nos arquivos
# baixados; sem isso ele bloqueia cada programa do TeX portátil, que não é assinado pela Apple.
cd "$(dirname "$0")" || exit 1
xattr -dr com.apple.quarantine . 2>/dev/null
exec bash ./compilar.sh

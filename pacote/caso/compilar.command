#!/usr/bin/env bash
# macOS: dois cliques abrem o Terminal e compilam esta sindicância com o motor da pasta ao lado.
cd "$(dirname "$0")" || exit 1
xattr -dr com.apple.quarantine ../sindicanciaEB . 2>/dev/null
exec bash ./compilar.sh

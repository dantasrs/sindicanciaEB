#!/usr/bin/env bash
# Monta em dist/sindicanciaEB/ o pacote do usuário: só o que é preciso para preencher e compilar.
# O CI compacta essa pasta no release. Uso, na raiz: bash ferramentas/empacotar.sh
set -euo pipefail
cd "$(dirname "$0")/.."
destino=dist/sindicanciaEB
rm -rf "$destino"
mkdir -p "$destino/ferramentas"
cp -r main.tex .latexmkrc sindicancia.cls sindicancia-*.tex sindicancia-postos.lua \
  dados modelos figs documentos "$destino/"
cp ferramentas/assistente.html ferramentas/assistente-motor.js ferramentas/formulario-dados.js \
  ferramentas/modelos-dados.js ferramentas/roteiro.js ferramentas/zip.js ferramentas/separar-pecas.lua \
  "$destino/ferramentas/"
cp pacote/compilar.sh pacote/compilar.bat pacote/LEIA-ME.txt "$destino/"
chmod +x "$destino/compilar.sh"
if [ -f build/sindicanciaEB-manual.pdf ]; then cp build/sindicanciaEB-manual.pdf "$destino/"; fi
echo "Pacote montado em $destino"

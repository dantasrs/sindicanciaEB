#!/usr/bin/env bash
# Monta em dist/sindicanciaEB/ o pacote do usuário: só o que é preciso para preencher e compilar.
# O CI compacta essa pasta no release. Uso, na raiz: bash ferramentas/empacotar.sh [pasta-do-texlive]
# Com a pasta (montada por ferramentas/montar-texlive.sh), o TeX portátil entra em texlive/.
set -euo pipefail
cd "$(dirname "$0")/.."
destino=dist/sindicanciaEB
rm -rf "$destino"
mkdir -p "$destino/ferramentas"
cp -r main.tex .latexmkrc sindicancia.cls sindicancia-*.tex sindicancia-postos.lua \
  dados modelos figs documentos "$destino/"
cp ferramentas/assistente.html ferramentas/assistente-motor.js ferramentas/assistente-armazenamento.js ferramentas/formulario-dados.js \
  ferramentas/modelos-dados.js ferramentas/atalhos-caso.js ferramentas/roteiro.js ferramentas/zip.js ferramentas/anexos.js ferramentas/gravacao.js ferramentas/conferencia.js ferramentas/separar-pecas.lua ferramentas/resumo-erro.lua ferramentas/abrir-navegador.ps1 ferramentas/baixar-navegador.ps1 ferramentas/navegador-fixo.txt \
  "$destino/ferramentas/"
cp LICENSE PERMISSAO-ADICIONAL.md THIRD_PARTY_NOTICES.md "$destino/"
cp pacote/ABRIR-ASSISTENTE.html pacote/compilar.sh pacote/reparar-atalhos.sh pacote/compilar.command pacote/compilar.bat pacote/abrir-assistente.sh pacote/abrir-assistente.command pacote/abrir-assistente.bat pacote/LEIA-ME.txt "$destino/"
mkdir -p "$destino/caso"
cp pacote/caso/compilar.sh pacote/caso/compilar.command pacote/caso/compilar.bat "$destino/caso/"
# Versão do motor: o caso registra a que usou e o atalho avisa se for outra (VERSAO_MOTOR vem da tag no CI).
v=${VERSAO_MOTOR:-$(git describe --tags --always 2>/dev/null || echo desenvolvimento)}
echo "${v#v}" >"$destino/VERSAO.txt"
chmod +x "$destino/caso/compilar.sh" "$destino/caso/compilar.command" "$destino/compilar.sh" "$destino/compilar.command" "$destino/abrir-assistente.sh" "$destino/abrir-assistente.command"
if [ -n "${1:-}" ]; then
  cp -R "$1" "$destino/texlive"
  # Cache de fontes da máquina que montou: o compilar.sh do usuário refaz o dele na primeira compilação.
  rm -rf "$destino/texlive/texmf-var/luatex-cache"
fi
if [ -f build/sindicanciaEB-manual.pdf ]; then cp build/sindicanciaEB-manual.pdf "$destino/"; fi
echo "Pacote montado em $destino"

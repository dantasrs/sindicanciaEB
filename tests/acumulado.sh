#!/usr/bin/env bash
# main.pdf acumulado: duas peças feitas em momentos diferentes (dados fictícios), compiladas pelo atalho do caso.
# Depois do primeiro momento só a capa sai; depois do segundo, o main.pdf reúne capa e termo de abertura
# e cada peça sai separada em geradas/, sem tocar em assinadas/.
# Uso (da raiz do repositório): bash tests/acumulado.sh <pasta-do-motor>   (a pasta precisa se chamar sindicanciaEB)
set -euo pipefail
# shortcut: o contêiner do job de compilação não tem node; o job do pacote (runner com node) é quem roda este teste.
command -v node >/dev/null || { echo "Aviso: sem node, acumulado.sh pulado."; exit 0; }
raiz=$PWD
motor=$(cd "$1" && pwd)
caso=$(dirname "$motor")/sd-acumulado
rm -rf "$caso"; mkdir -p "$caso"/{entrada,geradas,assinadas}
cp -r "$motor/documentos" "$caso/entrada/"
printf 'sentinela\n' >"$caso/assinadas/01_capa.pdf"
cp "$motor"/caso/compilar.* "$caso/"; chmod +x "$caso/compilar.sh"
momento() { # $1 = 1 ou 2
  rm -rf "$caso/entrada/dados" "$caso/entrada/main.tex"
  node "$raiz/tests/acumulado.test.js" --escrever "$caso/entrada" "$1" >/dev/null
  bash "$caso/compilar.sh" >"$caso/console.txt" 2>&1 || { cat "$caso/console.txt"; echo "::error ::O momento $1 não compilou."; exit 1; }
}
# shortcut: sem pdfinfo (pacote portátil), compara o tamanho do arquivo; trocar por contagem de páginas se o poppler entrar no pacote.
paginas() { if command -v pdfinfo >/dev/null; then pdfinfo "$caso/geradas/main.pdf" | awk '/^Pages:/ {print $2}'; else wc -c <"$caso/geradas/main.pdf" | tr -d ' '; fi; }
momento 1
[ -f "$caso/geradas/01_capa.pdf" ] && [ ! -e "$caso/geradas/02_termo_abertura.pdf" ] || { echo "::error ::Primeiro momento: devia sair só a capa."; exit 1; }
p1=$(paginas)
momento 2
for f in main.pdf 01_capa.pdf 02_termo_abertura.pdf; do [ -f "$caso/geradas/$f" ] || { echo "::error ::Falta geradas/$f no segundo momento."; exit 1; }; done
[ "$(paginas)" -gt "$p1" ] || { echo "::error ::O main.pdf não reuniu a peça nova com a antiga."; exit 1; }
[ "$(cat "$caso/assinadas/01_capa.pdf")" = sentinela ] && [ "$(ls -A "$caso/assinadas" | wc -l | tr -d ' ')" = 1 ] || { echo "::error ::assinadas/ mudou."; exit 1; }
rm -rf "$caso"
echo "main.pdf acumulado confirmado."

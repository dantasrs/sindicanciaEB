#!/usr/bin/env bash
# Testa pacote/reparar-atalhos.sh numa árvore mínima fictícia (a do bin do TeX portátil): atalhos gravados
# como texto viram links, o que não é atalho fica intacto, usar de novo não muda nada e, se o link não puder
# ser criado, a mensagem sai em português com código diferente de zero. Uso, na raiz: bash tests/reparar-atalhos.sh
set -euo pipefail
cd "$(dirname "$0")/.."
source pacote/reparar-atalhos.sh
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
falha() { echo "::error ::reparar_atalhos: $1"; exit 1; }
monta() {
  rm -rf "$t/a"; mkdir -p "$t/a/bin/x" "$t/a/texmf-dist/scripts"
  printf 'binario\n' >"$t/a/bin/x/luahbtex"
  printf '#!/bin/sh\n' >"$t/a/texmf-dist/scripts/tlmgr.pl"
  printf 'luahbtex' >"$t/a/bin/x/lualatex"
  printf '../../texmf-dist/scripts/tlmgr.pl\n' >"$t/a/bin/x/tlmgr"
  printf 'nao existe aqui\n' >"$t/a/bin/x/nota"          # tem espaços
  printf 'nada-por-aqui' >"$t/a/bin/x/solto"             # destino inexistente
  printf 'uma\nduas\n' >"$t/a/bin/x/duas"                # duas linhas
  printf 'solto2' >"$t/a/bin/x/solto2"                   # destino inexistente
  printf 'luahbtex' >"$t/a/bin/x/pdflatex"
  ln -s luahbtex "$t/a/bin/x/ja-link"
  printf 'fora' >"$t/fora.txt"
  printf '../../../fora.txt' >"$t/a/bin/x/escapa"      # resolve fora da pasta do TeX
  printf '../../../../../../../../etc/hostname' >"$t/a/bin/x/escapa2"
  printf -- '-alvo' >"$t/a/bin/x/hifen"                # conteúdo começando com hífen
  printf 'x' >"$t/a/bin/x/-alvo"
  printf '../../texmf-dist' >"$t/a/bin/x/dir1"         # aponta para diretório
  printf '.' >"$t/a/bin/x/ponto"
  printf '..' >"$t/a/bin/x/ponto2"
}
monta
reparar_atalhos "$t/a/bin/x" || falha "devia ter reparado"
for a in lualatex pdflatex; do
  [ -L "$t/a/bin/x/$a" ] && [ "$(readlink "$t/a/bin/x/$a")" = luahbtex ] || falha "$a não virou link"
done
[ -L "$t/a/bin/x/tlmgr" ] && [ "$(readlink "$t/a/bin/x/tlmgr")" = ../../texmf-dist/scripts/tlmgr.pl ] || falha "atalho relativo"
[ -f "$t/a/bin/x/tlmgr" ] || falha "link de script quebrado"
[ "$(cat "$t/a/bin/x/luahbtex")" = binario ] && [ ! -L "$t/a/bin/x/luahbtex" ] || falha "arquivo real mudou"
[ -L "$t/a/bin/x/hifen" ] && [ "$(readlink "$t/a/bin/x/hifen")" = -alvo ] || falha "conteúdo com hífen não virou link"
for a in escapa escapa2 dir1 ponto ponto2; do [ -f "$t/a/bin/x/$a" ] && [ ! -L "$t/a/bin/x/$a" ] || falha "$a devia ficar intacto"; done
for a in nota solto duas solto2; do [ -f "$t/a/bin/x/$a" ] && [ ! -L "$t/a/bin/x/$a" ] || falha "$a devia ficar intacto"; done
[ "$(cat "$t/a/bin/x/duas")" = "$(printf 'uma\nduas')" ] || falha "conteúdo de duas mudou"
ls "$t/a/bin/x" | grep -q '\.novo' && falha "sobrou arquivo temporário"
antes=$(ls -l "$t/a/bin/x" | cksum)
reparar_atalhos "$t/a/bin/x" || falha "segundo uso falhou"
[ "$(ls -l "$t/a/bin/x" | cksum)" = "$antes" ] || falha "segundo uso mudou algo"

# Falha ao criar o link: o arquivo de texto continua lá, a mensagem sai em português e o código é 1.
monta
mkdir "$t/falso"; printf '#!/bin/sh\nexit 1\n' >"$t/falso/ln"; chmod +x "$t/falso/ln"
if saida=$(PATH="$t/falso:$PATH" reparar_atalhos "$t/a/bin/x"); then falha "devia sair com erro"; fi
echo "$saida" | grep -q "não aceita atalhos" && echo "$saida" | grep -q "Extraia o pacote de novo" || falha "mensagem fora do esperado"
[ "$(cat "$t/a/bin/x/lualatex")" = luahbtex ] && [ ! -L "$t/a/bin/x/lualatex" ] || falha "perdeu o arquivo na falha"
echo "Reparo dos atalhos confirmado."

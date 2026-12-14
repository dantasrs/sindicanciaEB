#!/usr/bin/env bash
# Atualizador do navegador fixo, offline: respostas de API e binários fictícios em pasta temporária.
# Casos: tag igual, tag nova, nome de arquivo diferente da tag (Linux), alvo ausente, digest que não bate.
# Só precisa de bash e perl (sem node, pdftotext, pdfinfo). Uso, na raiz: bash tests/atualizar-navegador.sh
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
command -v perl >/dev/null || { echo "shortcut: sem perl neste ambiente, teste do atualizador pulado."; exit 0; }
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail() { echo "::error ::$1"; exit 1; }
sha() { perl -MDigest::SHA=sha256_hex -0777 -ne 'print sha256_hex($_)' "$1"; }
U=https://github.com/ungoogled-software

# Estado "anterior" fictício (tags 1) e a pasta de binários fictícios.
mkdir "$t/bin"
for n in l-novo.tar.xz w-novo.zip m-novo.dmg; do echo "conteudo $n" >"$t/bin/$n"; done
antes() {
  cat >"$t/fixo.txt" <<EOF2
# comentário que tem de sobreviver
linux-x64 1.0-1 $(printf 'a%.0s' {1..64}) $U/portablelinux/1.0-1/l-velho.tar.xz
windows-x64 1.0-1.1 $(printf 'b%.0s' {1..64}) $U/windows/1.0-1.1/w-velho.zip
macos-x64 1.0-1.1 $(printf 'c%.0s' {1..64}) $U/macos/1.0-1.1/m-velho.dmg
EOF2
}
# release <alvo> <tag> <arquivo> [digest]  (arquivo vazio = release sem o arquivo do alvo)
release() {
  local a=$1 tag=$2 nome=$3 dig=${4-}
  [ -n "$dig" ] || dig=$( [ -f "$t/bin/$nome" ] && sha "$t/bin/$nome" || echo "" )
  if [ -z "$nome" ]; then
    printf '{"tag_name":"%s","assets":[{"name":"outro.txt","browser_download_url":"%s/outro.txt"}]}' "$tag" "$U" >"$t/api/$a.json"
  else
    printf '{"tag_name":"%s","assets":[{"name":"x_arm64.zip","browser_download_url":"%s/errado"},{"name":"%s","digest":"sha256:%s","browser_download_url":"%s/%s/%s/%s"}]}' \
      "$tag" "$tag" "$nome" "$dig" "$U" "$a" "$tag" "$nome" >"$t/api/$a.json"
  fi
}
rodar() { LC_ALL=C perl "$raiz/ferramentas/atualizar-navegador.pl" --arquivo "$t/fixo.txt" --api "$t/api" --arquivos "$t/bin" >"$t/saida.txt" 2>&1; }
# Os nomes dos arquivos fictícios têm de casar com o padrão de cada fonte.
cp "$t/bin/l-novo.tar.xz" "$t/bin/ug-2.0-1-x86_64_linux.tar.xz"
cp "$t/bin/w-novo.zip" "$t/bin/ug_2.0-1.1_windows_x64.zip"
cp "$t/bin/m-novo.dmg" "$t/bin/ug_2.0-1.1_x86_64-macos.dmg"
mkdir "$t/api"

# 1. Tag e URL iguais: nada muda e nada é baixado (a pasta de binários nem é consultada).
antes; cp "$t/fixo.txt" "$t/orig.txt"
release linux-x64 1.0-1 l-velho.tar.xz; release windows-x64 1.0-1.1 w-velho.zip; release macos-x64 1.0-1.1 m-velho.dmg
rodar || fail "tag igual: saída com erro"
grep -Fq "Sem mudanças" "$t/saida.txt" || fail "tag igual: faltou 'Sem mudanças'"
cmp -s "$t/fixo.txt" "$t/orig.txt" || fail "tag igual: o arquivo mudou"

# 2. Tag nova nos três; no Linux a tag (2.0-2) não bate com o nome do arquivo (2.0-1).
antes
release linux-x64 2.0-2 ug-2.0-1-x86_64_linux.tar.xz; release windows-x64 2.0-1.1 ug_2.0-1.1_windows_x64.zip; release macos-x64 2.0-1.1 ug_2.0-1.1_x86_64-macos.dmg
rodar || { cat "$t/saida.txt"; fail "tag nova: saída com erro"; }
grep -Fq "# comentário que tem de sobreviver" "$t/fixo.txt" || fail "tag nova: perdeu o comentário"
grep -Fq "linux-x64 2.0-2 $(sha "$t/bin/ug-2.0-1-x86_64_linux.tar.xz") $U/linux-x64/2.0-2/ug-2.0-1-x86_64_linux.tar.xz" "$t/fixo.txt" \
  || { cat "$t/fixo.txt"; fail "tag nova: linha do Linux errada (tag, hash e nome de arquivo diferentes)"; }
grep -Fq "windows-x64 2.0-1.1 $(sha "$t/bin/ug_2.0-1.1_windows_x64.zip")" "$t/fixo.txt" || fail "tag nova: linha do Windows errada"
grep -Fq "macos-x64 2.0-1.1 $(sha "$t/bin/ug_2.0-1.1_x86_64-macos.dmg")" "$t/fixo.txt" || fail "tag nova: linha do macOS errada"
[ "$(grep -c '^[a-z]' "$t/fixo.txt")" = 3 ] || fail "tag nova: o arquivo deve ter 3 alvos"

# 3. Alvo ausente (Windows): mantém a linha anterior, avisa, e os demais atualizam.
antes
release windows-x64 2.0-1.1 ""
rodar || fail "alvo ausente: não deve falhar"
grep -Fq "::warning ::" "$t/saida.txt" || fail "alvo ausente: faltou o aviso"
grep -Fq "windows-x64 1.0-1.1 $(printf 'b%.0s' {1..64}) $U/windows/1.0-1.1/w-velho.zip" "$t/fixo.txt" || fail "alvo ausente: a linha do Windows deveria ficar"
grep -Fq "linux-x64 2.0-2 " "$t/fixo.txt" || fail "alvo ausente: o Linux deveria atualizar"

# 4. Digest do GitHub diferente do hash calculado: mantém a anterior e sai com erro.
antes; cp "$t/fixo.txt" "$t/orig.txt"
release linux-x64 2.0-2 ug-2.0-1-x86_64_linux.tar.xz "$(printf 'f%.0s' {1..64})"
release windows-x64 1.0-1.1 w-velho.zip; release macos-x64 1.0-1.1 m-velho.dmg
if rodar; then fail "digest errado: deveria sair com erro"; fi
grep -Fq "difere do digest" "$t/saida.txt" || fail "digest errado: faltou a mensagem"
cmp -s "$t/fixo.txt" "$t/orig.txt" || fail "digest errado: o arquivo não podia mudar"

# 5. Dados suspeitos da API: tag com espaço, URL fora de github.com/ungoogled-software e nome com ../ (usa só o basename).
antes; cp "$t/fixo.txt" "$t/orig.txt"
release linux-x64 "2.0 2" ug-2.0-1-x86_64_linux.tar.xz
release windows-x64 1.0-1.1 w-velho.zip; release macos-x64 1.0-1.1 m-velho.dmg
if rodar; then fail "tag com espaço: deveria sair com erro"; fi
grep -Fq "fora do formato" "$t/saida.txt" || fail "tag com espaço: faltou a mensagem"
cmp -s "$t/fixo.txt" "$t/orig.txt" || fail "tag com espaço: o arquivo não podia mudar"
release linux-x64 2.0-2 ug-2.0-1-x86_64_linux.tar.xz
sed -i 's#https://github.com/ungoogled-software/linux-x64#https://exemplo.invalido/outro#' "$t/api/linux-x64.json"
if rodar; then fail "URL fora do prefixo: deveria sair com erro"; fi
grep -Fq "fora do formato" "$t/saida.txt" || fail "URL fora do prefixo: faltou a mensagem"
cmp -s "$t/fixo.txt" "$t/orig.txt" || fail "URL fora do prefixo: o arquivo não podia mudar"
release windows-x64 2.0-1.1 ug_2.0-1.1_windows_x64.zip
sed -i 's#"name":"ug_2.0-1.1_windows_x64.zip"#"name":"../../ug_2.0-1.1_windows_x64.zip"#' "$t/api/windows-x64.json"
release linux-x64 1.0-1 l-velho.tar.xz
rodar || { cat "$t/saida.txt"; fail "nome com ../: o basename devia bastar"; }
grep -Fq "windows-x64 2.0-1.1 $(sha "$t/bin/ug_2.0-1.1_windows_x64.zip")" "$t/fixo.txt" || fail "nome com ../: linha do Windows errada"
[ ! -e "$t/ug_2.0-1.1_windows_x64.zip" ] && [ ! -e "$t/../ug_2.0-1.1_windows_x64.zip" ] || fail "nome com ../: escreveu fora da pasta temporária"

# 6. O arquivo real do repositório está bem formado: 3 alvos, hash de 64 hex e URL https.
n=$(grep -Ec '^(linux-x64|windows-x64|macos-x64) [^ ]+ [0-9a-f]{64} https://github\.com/ungoogled-software/[^ ]+$' "$raiz/ferramentas/navegador-fixo.txt")
[ "$n" = 3 ] || fail "navegador-fixo.txt: esperava 3 alvos bem formados, achei $n"
echo "Atualizador do navegador confirmado."

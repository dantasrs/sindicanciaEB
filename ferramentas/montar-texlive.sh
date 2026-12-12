#!/usr/bin/env bash
# Instala em <destino> o TeX Live portátil mínimo do pacote do usuário, para o sistema em que roda
# (Linux, macOS ou Windows pelo Git Bash). Os pacotes vêm de pacote/texlive-pacotes.txt.
# Uso, na raiz: bash ferramentas/montar-texlive.sh <destino>
# Modo portátil: TEXMFHOME, TEXMFVAR e TEXMFCONFIG ficam dentro de <destino>, e o ~/texmf do usuário é ignorado.
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
[ $# -eq 1 ] || { echo "Uso: bash ferramentas/montar-texlive.sh <destino>" >&2; exit 2; }
mkdir -p "$1"; destino=$(cd "$1" && pwd)
[ -z "$(ls -A "$destino")" ] || { echo "O destino $destino precisa estar vazio." >&2; exit 1; }
trabalho=$(mktemp -d)
trap 'rm -rf "$trabalho"' EXIT

case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) windows=1 ;; *) windows=0 ;; esac
caminho() { if [ $windows = 1 ]; then cygpath -m "$1"; else echo "$1"; fi; }

# Ano do TeX Live do pacote. Trocar de ano só depois dos testes de compatibilidade com o novo.
ano_tl=2026
# Fixa um espelho só: o redirecionador do CTAN pode mandar instalador e tlmgr para espelhos em estados diferentes.
# shortcut: fixa o ano, não as revisões; até o congelamento do ano, pacotes do CTAN ainda mudam entre montagens.
# Sorteia de novo se o espelho sorteado não responder (já houve espelho fora do ar no CI).
espelho=${CTAN_ESPELHO:-}
for tentativa in 1 2 3 4 5; do
  [ -n "$espelho" ] && break
  candidato=$(curl -fsSIL --max-time 20 -o /dev/null -w '%{url_effective}' https://mirror.ctan.org/systems/texlive/tlnet/) || continue
  curl -fsS --max-time 20 -o /dev/null "${candidato%/}/tlpkg/texlive.tlpdb.sha512" && espelho=$candidato
done
[ -n "$espelho" ] || { echo "Nenhum espelho do CTAN respondeu." >&2; exit 1; }
espelho=${espelho%/}
# Quando o CTAN passar para o ano seguinte, o ano fixado só existe no arquivo histórico (versão final congelada).
ano=$( (curl -fsS --max-time 60 "$espelho/tlpkg/texlive.tlpdb.xz" | xz -dc | head -c 3000) 2>/dev/null |
  sed -n 's|^depend release/||p') || true
[ -n "$ano" ] || { echo "Não consegui ler o ano do TeX Live em $espelho." >&2; exit 1; }
[ "$ano" = $ano_tl ] || espelho=https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/$ano_tl/tlnet-final
echo "Espelho: $espelho"

dir=$(caminho "$destino")
cat >"$trabalho/perfil" <<EOF
selected_scheme scheme-infraonly
TEXDIR $dir
TEXMFLOCAL $dir/texmf-local
TEXMFSYSVAR $dir/texmf-var
TEXMFSYSCONFIG $dir/texmf-config
TEXMFHOME \$TEXMFLOCAL
TEXMFVAR \$TEXMFSYSVAR
TEXMFCONFIG \$TEXMFSYSCONFIG
instopt_portable 1
instopt_adjustpath 0
instopt_letter 0
tlpdbopt_install_docfiles 0
tlpdbopt_install_srcfiles 0
tlpdbopt_autobackup 0
tlpdbopt_desktop_integration 0
tlpdbopt_file_assocs 0
tlpdbopt_w32_multi_user 0
EOF

# Variáveis TEX* do ambiente da máquina de montagem não podem vazar para a instalação.
export TEXLIVE_INSTALL_ENV_NOCHECK=1
cd "$trabalho"
if [ $windows = 1 ]; then
  curl -fsSL -o install-tl.zip "$espelho/install-tl.zip"
  # O Git Bash do runner do Windows não traz unzip; o PowerShell sempre está lá.
  powershell -NoProfile -Command "Expand-Archive -Force -Path install-tl.zip -DestinationPath ."
  cmd //c "$(cygpath -w install-tl-*/install-tl-windows.bat)" -no-gui -no-interaction \
    -repository "$espelho" -profile "$(cygpath -w perfil)"
  tlmgr() { cmd //c "$(cygpath -w "$destino/bin/windows/tlmgr.bat")" "$@"; }
else
  curl -fsSL "$espelho/install-tl-unx.tar.gz" | tar xz --strip-components=1
  ./install-tl -no-interaction -repository "$espelho" -profile perfil
  tlmgr() { "$destino"/bin/*/tlmgr "$@"; }
fi

grep -q "version $ano_tl" <<<"$(tlmgr --version)" || { echo "O TeX Live instalado não é o $ano_tl." >&2; exit 1; }
# shellcheck disable=SC2046 # a lista é separada por espaços de propósito
tlmgr install $(grep -v '^#' "$raiz/pacote/texlive-pacotes.txt")
tlmgr info --list --only-installed --data name,localrev >"$destino/VERSAO.txt"
rm -f "$destino/install-tl.log"
echo "TeX Live portátil montado em $destino ($(du -sh "$destino" | cut -f1))"

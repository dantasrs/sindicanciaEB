#!/usr/bin/env bash
# Compila o main.tex com o TeX portátil da pasta texlive/ e abre a pasta pecas/ com um PDF por peça.
# Usa só esse TeX, mesmo que o computador tenha outro instalado: é o que foi testado com esta versão.
# USAR_TEX_DO_SISTEMA=1 usa o TeX do PATH (só para os testes do repositório, que não levam texlive/).
# Com "--caso <pasta-do-caso>" (chamado pelo atalho que fica na pasta do caso), lê de <caso>/entrada/
# e grava só em <caso>/geradas/, sem tocar em <caso>/assinadas/.
cd "$(dirname "$0")" || exit 1
motor=$PWD
dest_erro=$motor
# >>> falhar (igual em compilar.sh e caso/compilar.sh; tests/atalho-erro.sh confere)
# Mostra o aviso de erro em português. Em terminal (linha de comando ou .command), imprime e espera Enter.
# Sem terminal (clique duplo no gerenciador de arquivos), abre uma janela que fica aberta até o Enter:
# tenta os emuladores de terminal, depois zenity/kdialog e, por fim, abre o arquivo ERRO-na-compilacao.txt.
falhar() {
  local arq=${dest_erro:-$PWD}/ERRO-na-compilacao.txt t
  printf '%s\n' "$1" >"$arq" 2>/dev/null
  printf '\n%s\n' "$1"
  [ -n "${SEM_ABRIR:-}" ] && exit 1
  if [ -t 0 ]; then read -r -p "Tecle Enter para fechar." _; exit 1; fi
  # A janela marca que abriu (aberta e depois fechada no X, o terminal pode devolver erro: não abre outra).
  local ver=': >"$2"; cat "$1"; echo; read -r -p "Tecle Enter para fechar." _; exit 0' marca=${TMPDIR:-/tmp}/sind-erro-$$
  for t in x-terminal-emulator gnome-terminal konsole xfce4-terminal xterm; do
    command -v "$t" >/dev/null 2>&1 || continue
    case $t in
      gnome-terminal) "$t" -- bash -c "$ver" _ "$arq" "$marca" ;;
      xfce4-terminal) "$t" -x bash -c "$ver" _ "$arq" "$marca" ;;
      *) "$t" -e bash -c "$ver" _ "$arq" "$marca" ;;
    esac >/dev/null 2>&1
    if [ $? -eq 0 ] || [ -e "$marca" ]; then rm -f "$marca"; exit 1; fi
  done
  if command -v zenity >/dev/null 2>&1; then zenity --error --no-markup --title="Sindicância" --text="$1" >/dev/null 2>&1 && exit 1
  elif command -v kdialog >/dev/null 2>&1; then kdialog --error "$1" >/dev/null 2>&1 && exit 1; fi
  command -v xdg-open >/dev/null 2>&1 && xdg-open "$arq" >/dev/null 2>&1
  exit 1
}
# <<< falhar
trab=. saida=. pasta=pecas
if [ "${1:-}" = --caso ]; then
  [ -d "${2:-}/entrada" ] || falhar "Não achei a pasta entrada dentro de ${2:-(nenhuma pasta)}.
Confira se este atalho está dentro da pasta da sindicância, a que tem as pastas entrada, geradas e assinadas."
  caso=$(cd "$2" && pwd)
  trab=$caso/entrada saida=../geradas pasta=geradas
  mkdir -p "$caso/geradas"; dest_erro=$caso/geradas
fi
source "$motor/reparar-atalhos.sh"

if [ -n "${USAR_TEX_DO_SISTEMA:-}" ]; then
  bin=$(dirname "$(command -v lualatex)")
else
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) plataforma=x86_64-linux ;;
    Darwin-*) plataforma=universal-darwin ;;
    *) falhar "Este pacote não traz o programa para o seu sistema ($(uname -s) $(uname -m))." ;;
  esac
  bin="$PWD/texlive/bin/$plataforma"
  if [ -d "$bin" ]; then
    avisos=$(reparar_atalhos "$bin" "$PWD/texlive") || falhar "$avisos"
  fi
  if [ ! -x "$bin/lualatex" ]; then
    falhar "Faltam arquivos do programa (a pasta texlive/bin/$plataforma não está completa).
Baixe de novo o pacote do seu sistema e extraia-o por inteiro."
  fi
  # Nenhuma configuração de outro TeX do computador pode entrar.
  for v in $(compgen -e); do
    case "$v" in TEX* | KPSE* | KPATHSEA* | *INPUTS | *FONTS | *FONTMAPS) unset "$v" ;; esac
  done
  export PATH="$bin:$PATH"
fi
# O motor entra no caminho de busca depois do TeX: a classe e os modelos vêm dele, os dados vêm da entrada.
[ "$trab" = . ] || { export TEXINPUTS=".:$motor:" LUAINPUTS=".:$motor:"; }

cd "$trab" || exit 1
# Repete até as referências se estabilizarem, como o latexmk, mas sem depender de Perl.
for passada in 1 2 3 4; do
  echo "Compilando (passada $passada)..."
  if ! "$bin/lualatex" -interaction=nonstopmode -halt-on-error -file-line-error ${caso:+-output-directory="$saida"} main.tex >"$saida/compilacao.log" 2>&1; then
    resumo=$("$bin/texlua" "$motor/ferramentas/resumo-erro.lua" "$saida/compilacao.log" "$(cd "$saida" && pwd)/main.log" 2>/dev/null) \
      || resumo="A montagem dos documentos parou por um erro.
$(tail -n 8 "$saida/compilacao.log")
Registro completo: $(cd "$saida" && pwd)/main.log"
    falhar "$resumo"
  fi
  grep -qE 'Rerun to get|may have changed' "$saida/main.log" || break
done

if ! avisos=$("$bin/texlua" "$motor/ferramentas/separar-pecas.lua" "$saida/main.pdf" ${caso:+--geradas} 2>&1); then
  falhar "O PDF com os autos completos saiu, mas não consegui separar as peças.
$avisos"
fi
[ -z "$avisos" ] || echo "$avisos"
echo; echo "Pronto: main.pdf com os autos completos e um PDF por peça em $pasta/."
if [ "$(uname -s)" = Darwin ]; then abrir=open; else abrir=xdg-open; fi
[ -z "${SEM_ABRIR:-}" ] && command -v "$abrir" >/dev/null && "$abrir" "${caso:+$caso/}$pasta" >/dev/null 2>&1 &
exit 0

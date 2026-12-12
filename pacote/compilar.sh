#!/usr/bin/env bash
# Compila o main.tex com o TeX portátil da pasta texlive/ e abre a pasta pecas/ com um PDF por peça.
# Usa só esse TeX, mesmo que o computador tenha outro instalado: é o que foi testado com esta versão.
# USAR_TEX_DO_SISTEMA=1 usa o TeX do PATH (só para os testes do repositório, que não levam texlive/).
# Com "--caso <pasta-do-caso>" (chamado pelo atalho que fica na pasta do caso), lê de <caso>/entrada/
# e grava só em <caso>/geradas/, sem tocar em <caso>/assinadas/.
cd "$(dirname "$0")" || exit 1
motor=$PWD
trab=. saida=. pasta=pecas
if [ "${1:-}" = --caso ]; then
  [ -d "${2:-}/entrada" ] || { echo "Não achei a pasta entrada/ dentro de ${2:-(nenhuma pasta)}."; [ -n "${SEM_ABRIR:-}" ] || read -r -p "Tecle Enter para fechar." _; exit 1; }
  caso=$(cd "$2" && pwd)
  trab=$caso/entrada saida=../geradas pasta=geradas
  mkdir -p "$caso/geradas"
fi
source "$motor/reparar-atalhos.sh"
pausar() { [ -n "${SEM_ABRIR:-}" ] || read -r -p "Tecle Enter para fechar." _; }

if [ -n "${USAR_TEX_DO_SISTEMA:-}" ]; then
  bin=$(dirname "$(command -v lualatex)")
else
  case "$(uname -s)-$(uname -m)" in
    Linux-x86_64) plataforma=x86_64-linux ;;
    Darwin-*) plataforma=universal-darwin ;;
    *) echo "Sistema sem TeX portátil neste pacote: $(uname -s) $(uname -m)."; pausar; exit 1 ;;
  esac
  bin="$PWD/texlive/bin/$plataforma"
  if [ -d "$bin" ]; then
    reparar_atalhos "$bin" "$PWD/texlive" || { pausar; exit 1; }
  fi
  if [ ! -x "$bin/lualatex" ]; then
    echo "O TeX portátil não está em texlive/bin/$plataforma. Baixe de novo o pacote do seu sistema."
    pausar; exit 1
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
    tail -n 30 "$saida/compilacao.log"
    echo; echo "A compilação falhou. A causa está nas linhas acima (procure por \"Error\"); detalhes em $saida/main.log."
    pausar; exit 1
  fi
  grep -qE 'Rerun to get|may have changed' "$saida/main.log" || break
done

if ! "$bin/texlua" "$motor/ferramentas/separar-pecas.lua" "$saida/main.pdf" ${caso:+--geradas}; then
  echo; echo "O main.pdf saiu, mas a separação das peças falhou (mensagem acima)."; pausar; exit 1
fi
echo; echo "Pronto: main.pdf com os autos completos e um PDF por peça em $pasta/."
if [ "$(uname -s)" = Darwin ]; then abrir=open; else abrir=xdg-open; fi
[ -z "${SEM_ABRIR:-}" ] && command -v "$abrir" >/dev/null && "$abrir" "${caso:+$caso/}$pasta" >/dev/null 2>&1 &
exit 0

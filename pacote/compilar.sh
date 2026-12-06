#!/usr/bin/env bash
# Compila o main.tex com o TeX portátil da pasta texlive/ e abre a pasta pecas/ com um PDF por peça.
# Usa só esse TeX, mesmo que o computador tenha outro instalado: é o que foi testado com esta versão.
# USAR_TEX_DO_SISTEMA=1 usa o TeX do PATH (só para os testes do repositório, que não levam texlive/).
cd "$(dirname "$0")" || exit 1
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

# Repete até as referências se estabilizarem, como o latexmk, mas sem depender de Perl.
for passada in 1 2 3 4; do
  echo "Compilando (passada $passada)..."
  if ! "$bin/lualatex" -interaction=nonstopmode -halt-on-error -file-line-error main.tex >compilacao.log 2>&1; then
    tail -n 20 compilacao.log
    echo; echo "A compilação falhou. A causa está nas linhas acima (procure por \"Error\"); detalhes em main.log."
    pausar; exit 1
  fi
  grep -qE 'Rerun to get|may have changed' main.log || break
done

if ! "$bin/texlua" ferramentas/separar-pecas.lua main.pdf; then
  echo; echo "O main.pdf saiu, mas a separação das peças falhou (mensagem acima)."; pausar; exit 1
fi
echo; echo "Pronto: main.pdf com os autos completos e um PDF por peça em pecas/."
if [ "$(uname -s)" = Darwin ]; then abrir=open; else abrir=xdg-open; fi
[ -z "${SEM_ABRIR:-}" ] && command -v "$abrir" >/dev/null && "$abrir" pecas >/dev/null 2>&1 &
exit 0

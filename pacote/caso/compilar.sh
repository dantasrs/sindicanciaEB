#!/usr/bin/env bash
# Compila esta sindicância com o motor que está na pasta ao lado (sindicanciaEB).
# Lê de entrada/ e grava só em geradas/; a pasta assinadas/ nunca é tocada.
cd "$(dirname "$0")" || exit 1
dest_erro=$PWD; [ -d geradas ] && dest_erro=$PWD/geradas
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
motor=../sindicanciaEB
if [ ! -f "$motor/compilar.sh" ] || [ ! -f "$motor/sindicancia.cls" ]; then
  falhar "Não achei o motor (a pasta sindicanciaEB) ao lado desta pasta.
Extraia o pacote do programa na mesma pasta onde está esta sindicância e tente de novo."
fi
if [ -f caso.json ] && [ -f "$motor/VERSAO.txt" ]; then
  registrada=$(sed -n 's/.*"versaoMotor"[[:space:]]*:[[:space:]]*"\([^"]*\)".*/\1/p' caso.json | head -n 1)
  atual=$(head -n 1 "$motor/VERSAO.txt" | tr -d '\r')
  if [ -n "$registrada" ] && [ "$registrada" != "$atual" ]; then
    echo "Aviso: esta sindicância foi feita com a versão $registrada do programa e o motor ao lado é a $atual."
    echo "A compilação continua; confira o resultado."
  fi
fi
bash "$motor/compilar.sh" --caso "$PWD"

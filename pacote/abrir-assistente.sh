#!/usr/bin/env bash
# Abre o assistente (ferramentas/assistente.html) em modo aplicativo no Chrome, Chromium ou Edge já instalados
# (nesta ordem), com um perfil próprio fora do pacote. Sucesso: nenhuma janela de terminal fica aberta.
# Qualquer falha cai no navegador padrão (ABRIR-ASSISTENTE.html), com a explicação em português.
# Para os testes: SIND_DADOS (pasta de dados), SIND_APPS (pasta dos aplicativos do macOS),
# ASSISTENTE_ESPERA (segundos até considerar que o navegador abriu), SEM_ABRIR (só imprime os avisos).
cd "$(dirname "$0")" || exit 1
raiz=$PWD
html=$raiz/ferramentas/assistente.html
if [ "$(uname -s)" = Darwin ]; then
  dados=${SIND_DADOS:-$HOME/Library/Application Support/sindicanciaEB} apps=${SIND_APPS:-/Applications} abrir=open
else
  dados=${SIND_DADOS:-${XDG_DATA_HOME:-$HOME/.local/share}/sindicanciaEB} apps=${SIND_APPS:-/Applications} abrir=xdg-open
fi
espera=${ASSISTENTE_ESPERA:-4}
escolha=$dados/navegador

# Mostra um aviso em português. Em terminal (.command ou linha de comando), imprime e espera Enter.
# Sem terminal (clique duplo no gerenciador de arquivos), usa uma janela: emuladores de terminal,
# depois zenity/kdialog e, por fim, abre o arquivo AVISO.txt.
avisar() {
  local arq=$dados/AVISO.txt t ver=': >"$2"; cat "$1"; echo; read -r -p "Tecle Enter para fechar." _; exit 0' marca=${TMPDIR:-/tmp}/sind-aviso-$$
  mkdir -p "$dados"; printf '%s\n' "$1" >"$arq" 2>/dev/null
  printf '\n%s\n' "$1"
  [ -n "${SEM_ABRIR:-}" ] && return 0
  if [ -t 0 ]; then read -r -p "Tecle Enter para fechar." _; return 0; fi
  for t in x-terminal-emulator gnome-terminal konsole xfce4-terminal xterm; do
    command -v "$t" >/dev/null 2>&1 || continue
    case $t in
      gnome-terminal) "$t" -- bash -c "$ver" _ "$arq" "$marca" ;;
      xfce4-terminal) "$t" -x bash -c "$ver" _ "$arq" "$marca" ;;
      *) "$t" -e bash -c "$ver" _ "$arq" "$marca" ;;
    esac >/dev/null 2>&1
    if [ $? -eq 0 ] || [ -e "$marca" ]; then rm -f "$marca"; return 0; fi
  done
  if command -v zenity >/dev/null 2>&1; then zenity --info --no-markup --title="Sindicância" --text="$1" >/dev/null 2>&1 && return 0
  elif command -v kdialog >/dev/null 2>&1; then kdialog --msgbox "$1" >/dev/null 2>&1 && return 0; fi
  command -v "$abrir" >/dev/null 2>&1 && "$abrir" "$arq" >/dev/null 2>&1
  return 0
}

# Imprime o caminho do primeiro navegador utilizável de um tipo (chrome, chromium ou edge).
achar() {
  local c p
  case $1 in
    chrome) set -- google-chrome google-chrome-stable "$apps/Google Chrome.app/Contents/MacOS/Google Chrome" ;;
    chromium) set -- chromium chromium-browser "$apps/Chromium.app/Contents/MacOS/Chromium" ;;
    edge) set -- microsoft-edge microsoft-edge-stable "$apps/Microsoft Edge.app/Contents/MacOS/Microsoft Edge" ;;
  esac
  for c; do
    case $c in /*) p=$c ;; *) p=$(command -v "$c") || continue ;; esac
    [ -x "$p" ] || continue
    # shortcut: snap tratado como não instalado sem teste em máquina real (o confinamento não deixa
    # gravar o perfil em ~/.local/share); flatpak nem é procurado. Rever quando alguém testar.
    case $(readlink -f "$p" 2>/dev/null || echo "$p") in */snap/*) continue ;; esac
    printf '%s\n' "$p"; return 0
  done
  return 1
}
nome_legivel() { case $1 in chrome) echo "Google Chrome" ;; chromium) echo "Chromium" ;; edge) echo "Microsoft Edge" ;; esac; }

# Ponto de encaixe do download (ticket seguinte): defina sem_navegador para preparar um navegador,
# preenchendo "nome" e "nav" e devolvendo 0. Aqui não há o que fazer.
sem_navegador() { return 1; }

# Abre o navegador padrão no ABRIR-ASSISTENTE.html e explica por quê.
padrao() {
  [ -n "${SEM_ABRIR:-}" ] || { command -v "$abrir" >/dev/null 2>&1 && "$abrir" "$raiz/ABRIR-ASSISTENTE.html" >/dev/null 2>&1; }
  avisar "$1
Abri o assistente no navegador padrão do computador. Nele, o botão \"Gravar na pasta do caso\" pode não existir:
para tê-lo, instale o Google Chrome ou o Microsoft Edge e abra este atalho de novo."
  exit 0
}

# Abre o navegador em modo aplicativo; devolve 0 se ele ficou aberto (ou entregou a janela a outro processo).
lancar() {
  "$nav" --app="file://$html" --user-data-dir="$perfil" --no-first-run --no-default-browser-check "$@" >/dev/null 2>&1 </dev/null &
  local pid=$! i
  for ((i = 0; i < espera * 10; i++)); do
    kill -0 "$pid" 2>/dev/null || { wait "$pid"; return $?; }
    sleep 0.1
  done
  disown "$pid" 2>/dev/null
  return 0
}

[ -f "$html" ] || { avisar "Não achei o assistente em $html.
Baixe de novo o pacote e extraia-o por inteiro."; exit 1; }

# Escolha gravada: o navegador não muda sozinho, porque os rascunhos ficam no armazenamento dele.
nome= nav= perdeu=
if [ -f "$escolha" ]; then { read -r nome; read -r nav; } <"$escolha"; fi
if [ -n "$nav" ] && [ ! -x "$nav" ]; then perdeu=$nome nome= nav=; fi
if [ -z "$nav" ]; then
  for n in chrome chromium edge; do
    if nav=$(achar $n); then nome=$n; break; fi
    nav=
  done
fi
[ -n "$nav" ] || sem_navegador || padrao "Não encontrei o Google Chrome, o Chromium nem o Microsoft Edge neste computador."

perfil=$dados/perfil/$nome
mkdir -p "$perfil" || padrao "Não consegui criar a pasta de dados do assistente ($dados)."
sandbox=
if ! lancar; then
  lancar --no-sandbox || padrao "O $(nome_legivel "$nome") não abriu, nem sem a proteção extra (sandbox)."
  sandbox=1
fi
printf '%s\n%s\n' "$nome" "$nav" >"$escolha"

msg=
[ -z "$perdeu" ] || msg="O navegador usado antes ($(nome_legivel "$perdeu")) não está mais neste computador.
Abri o assistente no $(nome_legivel "$nome"). Os rascunhos guardados no navegador anterior não vão aparecer neste.
"
[ -z "$sandbox" ] || msg="${msg}O assistente abriu sem a proteção extra (sandbox) do navegador, que não conseguiu abrir com ela.
Isso é aceitável aqui: o navegador só abre o arquivo local do assistente, que não usa a internet.
"
[ -z "$msg" ] || avisar "$msg"
exit 0

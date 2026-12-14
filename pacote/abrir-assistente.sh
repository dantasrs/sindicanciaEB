#!/usr/bin/env bash
# Abre o assistente (ferramentas/assistente.html) em modo aplicativo no Chrome, Chromium ou Edge já instalados
# (nesta ordem), com um perfil próprio fora do pacote. Sucesso: nenhuma janela de terminal fica aberta.
# Qualquer falha cai no navegador padrão (ABRIR-ASSISTENTE.html), com a explicação em português.
# Para os testes: SIND_DADOS (pasta de dados), SIND_APPS (pasta dos aplicativos do macOS),
# ASSISTENTE_ESPERA (segundos até considerar que o navegador abriu), SEM_ABRIR (só imprime os avisos).
# Só para o teste de ponta a ponta do CI: SIND_SEM_INSTALADOS=1 ignora Chrome, Chromium e Edge instalados,
# SIND_ACEITAR=1 aceita o download sem perguntar e SIND_NAV_ARGS acrescenta opções ao navegador (ex.: --headless=new).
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
  [ -n "${SIND_SEM_INSTALADOS:-}" ] && return 1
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
nome_legivel() { case $1 in ungoogled) echo "ungoogled-chromium" ;; chrome) echo "Google Chrome" ;; chromium) echo "Chromium" ;; edge) echo "Microsoft Edge" ;; esac; }

# Pergunta sim/não em português: no terminal, lendo a resposta; sem terminal, numa janela (zenity, kdialog, macOS).
# Sem como perguntar, conta como recusa.
perguntar() {
  [ -n "${SIND_ACEITAR:-}" ] && return 0
  if [ -t 0 ]; then
    printf '\n%s\n' "$1"; local r; read -r -p "Baixar agora? [s/N] " r; case $r in [sSyY]*) return 0 ;; esac; return 1
  fi
  if command -v zenity >/dev/null 2>&1; then
    zenity --question --no-markup --title="Sindicância" --width=480 --ok-label="Baixar" --cancel-label="Não baixar" --text="$1" >/dev/null 2>&1
  elif command -v kdialog >/dev/null 2>&1; then
    kdialog --yesno "$1" --yes-label "Baixar" --no-label "Não baixar" >/dev/null 2>&1
  elif command -v osascript >/dev/null 2>&1; then
    osascript -e 'on run a' -e 'button returned of (display dialog (item 1 of a) buttons {"Não baixar", "Baixar"} default button "Baixar")' -e 'end run' "$1" 2>/dev/null | grep -q '^Baixar$'
  else return 1; fi
}
soma() { if command -v sha256sum >/dev/null 2>&1; then sha256sum "$1"; else shasum -a 256 "$1"; fi | sed 's/ .*//'; }
# Procura o executável do navegador dentro de uma pasta já extraída (chrome no Linux, o .app no macOS).
exe_baixado() {
  local a
  for a in "$1"/*/Chromium.app/Contents/MacOS/* "$1"/Chromium.app/Contents/MacOS/*; do [ -x "$a" ] && [ -f "$a" ] && { printf '%s\n' "$a"; return 0; }; done
  a=$(find "$1" -type f -name chrome 2>/dev/null | sed -n 1p); [ -x "$a" ] && printf '%s\n' "$a"
}

# Prepara um navegador para o caso de não haver Chrome, Chromium nem Edge: baixa o ungoogled-chromium da versão
# fixada em navegador-fixo.txt, com aviso e aceite, conferindo a soma. Preenche "nome" e "nav" e devolve 0.
# Qualquer falha limpa o que ficou pela metade, deixa a explicação em "motivo" e devolve 1.
# Para os testes: SIND_ALVO (alvo do arquivo) e SIND_NAVEGADOR_FIXO (a lista; a URL pode ser file://).
sem_navegador() {
  local alvo=${SIND_ALVO:-} lista=${SIND_NAVEGADOR_FIXO:-$raiz/ferramentas/navegador-fixo.txt} a tag= soma_ok= url= bytes mb= tmp=$dados/baixando fim=0
  if [ -z "$alvo" ]; then
    case "$(uname -s)-$(uname -m)" in
      Linux-x86_64) alvo=linux-x64 ;;
      Darwin-x86_64) alvo=macos-x64 ;;
      Darwin-arm64)
        # Apple Silicon usa o build Intel pelo Rosetta 2; sem ele, não há o que baixar.
        arch -x86_64 true >/dev/null 2>&1 || { motivo="Este Mac (chip Apple) não tem o Rosetta 2, que o navegador baixado exige."; return 1; }
        alvo=macos-x64 ;;
      *) motivo="Não há navegador portátil para $(uname -s) $(uname -m) (sem build para este sistema)."; return 1 ;;
    esac
  fi
  if [ -f "$lista" ]; then
    while read -r a tag soma_ok url; do [ "$a" = "$alvo" ] && break; tag= ; done < <(grep -v '^#' "$lista")
  fi
  [ -n "$tag" ] && [ -n "$url" ] || { motivo="Não há navegador portátil para este sistema ($alvo): sem build na lista do pacote."; return 1; }

  # Versão já baixada (a escolha gravada foi apagada): reaproveita, sem perguntar. Outra versão só por pedido.
  if nav=$(exe_baixado "$dados/navegador-baixado/$tag") && [ -n "$nav" ]; then nome=ungoogled; return 0; fi
  nav=

  bytes=$(curl -sIL "$url" 2>/dev/null | sed -n 's/^[Cc]ontent-[Ll]ength: *\([0-9]*\).*/\1/p' | tail -n 1)
  [ -n "$bytes" ] && mb=$((bytes / 1048576 + 1))
  perguntar "O assistente precisa de um navegador moderno e não encontrou Chrome, Chromium nem Edge neste computador.
Vou baixar o ungoogled-chromium (cerca de ${mb:-300} MB) direto do GitHub, do projeto ungoogled-software, e guardá-lo na sua pasta de usuário ($dados). Ele será usado só para o assistente.
Nada do seu caso é enviado: só o navegador é baixado." || { motivo="Você preferiu não baixar o navegador."; return 1; }

  rm -rf "$tmp"; mkdir -p "$tmp/x" || { motivo="Não consegui criar a pasta de dados do assistente ($dados)."; return 1; }
  # A pessoa vê o andamento: barra no terminal ou janela com barra animada, que fecha quando o download acaba.
  if [ -t 0 ]; then printf 'Baixando o navegador, aguarde...\n'; curl -fL -# "$url" -o "$tmp/arquivo" </dev/null || fim=1
  else
    if command -v zenity >/dev/null 2>&1; then
      exec 4> >(zenity --progress --pulsate --auto-close --no-cancel --title="Sindicância" --text="Baixando o navegador, aguarde..." >/dev/null 2>&1)
    fi
    curl -fsSL "$url" -o "$tmp/arquivo" </dev/null 2>/dev/null || fim=1
    exec 4>&- 2>/dev/null
  fi
  [ "$fim" = 0 ] || { rm -rf "$tmp"; motivo="Não consegui baixar o navegador (sem internet, ou o endereço mudou)."; return 1; }
  [ "$(soma "$tmp/arquivo")" = "$soma_ok" ] || { rm -rf "$tmp"; motivo="O arquivo baixado não passou na conferência da soma de verificação e foi apagado."; return 1; }

  case $alvo in
    macos-*)
      mkdir -p "$tmp/montagem"
      hdiutil attach -nobrowse -readonly -mountpoint "$tmp/montagem" "$tmp/arquivo" >/dev/null 2>&1 || fim=1
      for a in "$tmp"/montagem/*.app; do [ "$fim" = 0 ] && { cp -R "$a" "$tmp/x/" || fim=1; }; break; done
      hdiutil detach "$tmp/montagem" -quiet >/dev/null 2>&1
      xattr -dr com.apple.quarantine "$tmp/x" 2>/dev/null ;;
    *) tar -xf "$tmp/arquivo" -C "$tmp/x" >/dev/null 2>&1 || fim=1 ;;
  esac
  nav=$(exe_baixado "$tmp/x") || nav=
  if [ "$fim" != 0 ] || [ -z "$nav" ]; then rm -rf "$tmp"; nav=; motivo="Não consegui extrair o navegador baixado."; return 1; fi
  rm -rf "$dados/navegador-baixado"; mkdir -p "$dados/navegador-baixado"
  mv "$tmp/x" "$dados/navegador-baixado/$tag" || { rm -rf "$tmp" "$dados/navegador-baixado"; nav=; motivo="Não consegui instalar o navegador na pasta de usuário."; return 1; }
  rm -rf "$tmp"
  nav=$(exe_baixado "$dados/navegador-baixado/$tag") && nome=ungoogled
}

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
  "$nav" --app="file://$html" --user-data-dir="$perfil" --no-first-run --no-default-browser-check ${SIND_NAV_ARGS:-} "$@" >/dev/null 2>&1 </dev/null &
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
motivo=
[ -n "$nav" ] || sem_navegador || padrao "Não encontrei o Google Chrome, o Chromium nem o Microsoft Edge neste computador. $motivo"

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

#!/usr/bin/env bash
# Atalho abrir-assistente.sh com navegadores falsos: ordem de detecção, escolha gravada, navegador que sumiu,
# perfil fora do pacote, sandbox e fallback. Não precisa de texlua, node, pdftotext nem de locale especial.
# Uso, na raiz: bash tests/abrir-assistente.sh
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail() { echo "::error ::$1"; [ -f "$t/saida.txt" ] && cat "$t/saida.txt"; [ -f "$t/chamadas.txt" ] && cat "$t/chamadas.txt"; exit 1; }

base=$t/base; mkdir "$base"
for p in bash sh cat dirname basename uname grep sed mkdir env rm cp touch ls sleep readlink ln date; do
  ln -s "$(command -v $p)" "$base/$p"
done

# Pacote como o do usuário: só o que o atalho usa. A pasta-mãe tem espaço e acento, como as de verdade.
novo() {
  rm -rf "$t/pm" "$t/falsos" "$t/dados" "$t/chamadas.txt"; mkdir -p "$t/pm/sindicanciaEB/ferramentas" "$t/falsos" "$t/home"
  pac=$t/pm/sindicanciaEB
  cp "$raiz/pacote/abrir-assistente.sh" "$raiz/pacote/abrir-assistente.command" "$pac/"
  : >"$pac/ferramentas/assistente.html"; : >"$pac/ABRIR-ASSISTENTE.html"
  : >"$t/chamadas.txt"; : >"$t/saida.txt"
}
# Navegador falso: registra os argumentos; falha com sandbox se existir $t/sem-sandbox; modo "morre" sempre falha.
falso() { # nome [pasta]
  local d=${2:-$t/falsos}; mkdir -p "$d"
  cat >"$d/$1" <<EOS
#!/bin/sh
echo "$1 \$*" >>"$t/chamadas.txt"
[ -e "$t/morre" ] && exit 1
if [ -e "$t/sem-sandbox" ]; then case "\$*" in *--no-sandbox*) ;; *) exit 1 ;; esac; fi
exit 0
EOS
  chmod +x "$d/$1"
}
mudo() { # comandos que só registram (abridor do navegador padrão, janelas)
  printf '#!/bin/sh\necho "%s $*" >>"%s"\n' "$1" "$t/chamadas.txt" >"$t/falsos/$1"; chmod +x "$t/falsos/$1"
}
rm -f "$t/morre" "$t/sem-sandbox"
rodar() { env -i HOME="$t/home" PATH="$t/falsos:$base" SIND_TESTE="${SIND_TESTE-1}" SIND_DADOS="${SIND_DADOS-$t/dados}" ASSISTENTE_ESPERA=1 SEM_ABRIR="${SEM_ABRIR-}" SIND_APPS="${SIND_APPS-}" SIND_SEM_INSTALADOS="${SIND_SEM_INSTALADOS-}" SIND_NAV_ARGS="${SIND_NAV_ARGS-}" "$@" </dev/null >"$t/saida.txt" 2>&1; }
atalho() { rodar bash "$pac/abrir-assistente.sh"; }
usou() { grep -q "^$1 " "$t/chamadas.txt" || fail "Devia ter aberto o $1."; }

# 1. Ordem: Chrome antes de Chromium antes de Edge; só o primeiro abre.
novo; falso google-chrome; falso chromium; falso microsoft-edge
atalho || fail "O atalho devia dar certo."
usou google-chrome; ! grep -q '^chromium\|^microsoft-edge' "$t/chamadas.txt" || fail "Abriu mais de um navegador."
grep -q -- "--app=file://$pac/ferramentas/assistente.html" "$t/chamadas.txt" || fail "Não abriu o assistente em modo aplicativo."
[ ! -s "$t/saida.txt" ] || fail "Sucesso não devia mostrar aviso."
novo; falso chromium; falso microsoft-edge; atalho || fail "Falhou."; usou chromium
novo; falso microsoft-edge; atalho || fail "Falhou."; usou microsoft-edge
novo; falso chromium-browser; atalho || fail "Falhou."; usou chromium-browser

# 2. Perfil e escolha ficam na pasta de dados, fora do pacote; a escolha é gravada.
novo; falso google-chrome; atalho || fail "Falhou."
perfil=$(sed -n 's/.*--user-data-dir=\([^ ]*\).*/\1/p' "$t/chamadas.txt")
[ "$perfil" = "$t/dados/perfil/chrome" ] && [ -d "$perfil" ] || fail "Perfil inesperado: $perfil"
case $perfil in "$pac"/*) fail "O perfil ficou dentro do pacote." ;; esac
[ "$(sed -n 1p "$t/dados/navegador")" = chrome ] || fail "A escolha não foi gravada."
# Sem SIND_DADOS, a pasta é a de dados do usuário.
novo; falso google-chrome; SIND_DADOS= ; unset SIND_DADOS
env -i HOME="$t/home" PATH="$t/falsos:$base" ASSISTENTE_ESPERA=1 bash "$pac/abrir-assistente.sh" </dev/null >/dev/null 2>&1
if [ "$(uname -s)" = Darwin ]; then d="$t/home/Library/Application Support/sindicanciaEB"; else d=$t/home/.local/share/sindicanciaEB; fi
[ -f "$d/navegador" ] || fail "Não gravou em $d."
SIND_DADOS=$t/dados

# 3. Escolha mantida: com Chrome gravado, aparecer o Edge ou o Chromium não troca.
novo; falso google-chrome; atalho || fail "Falhou."
falso chromium; : >"$t/chamadas.txt"; atalho || fail "Falhou."
usou google-chrome; ! grep -q '^chromium' "$t/chamadas.txt" || fail "Trocou de navegador sozinho."
# Atualizar o programa (trocar a pasta do pacote) não apaga perfil nem escolha.
rm -rf "$pac"; mkdir -p "$pac/ferramentas"; cp "$raiz/pacote/abrir-assistente.sh" "$pac/"; : >"$pac/ferramentas/assistente.html"
[ -d "$t/dados/perfil/chrome" ] && [ -f "$t/dados/navegador" ] || fail "Atualizar o pacote apagou os dados."
: >"$t/chamadas.txt"; atalho || fail "Falhou."; usou google-chrome

# 4. Navegador gravado que sumiu: refaz a detecção e avisa sobre os rascunhos, com perfil novo.
novo; falso google-chrome; atalho || fail "Falhou."
rm "$t/falsos/google-chrome"; falso chromium; : >"$t/chamadas.txt"
SEM_ABRIR=1 atalho || fail "Falhou."
usou chromium
grep -q 'Google Chrome) não está mais' "$t/saida.txt" && grep -q 'rascunhos' "$t/saida.txt" || fail "Faltou o aviso dos rascunhos."
[ "$(sed -n 1p "$t/dados/navegador")" = chromium ] || fail "A nova escolha não foi gravada."
grep -q "user-data-dir=$t/dados/perfil/chromium" "$t/chamadas.txt" || fail "Devia usar um perfil próprio do novo navegador."

# 5. Sandbox: tenta com, depois sem (com aviso); se nenhum abre, navegador padrão.
novo; falso google-chrome; : >"$t/sem-sandbox"
SEM_ABRIR=1 atalho || fail "Falhou."
[ "$(grep -c '^google-chrome' "$t/chamadas.txt")" = 2 ] || fail "Devia tentar duas vezes."
sed -n 1p "$t/chamadas.txt" | grep -q -- --no-sandbox && fail "A primeira tentativa não pode ser sem sandbox."
sed -n 2p "$t/chamadas.txt" | grep -q -- --no-sandbox || fail "A segunda tentativa devia ser sem sandbox."
grep -q 'sem a proteção extra (sandbox)' "$t/saida.txt" || fail "Faltou o aviso do sandbox."
rm "$t/sem-sandbox"
novo; falso google-chrome; mudo xdg-open; mudo open; : >"$t/morre"
SEM_ABRIR= atalho || fail "O atalho devia abrir o navegador padrão e terminar bem."
rm "$t/morre"
grep -q "^xdg-open $pac/ABRIR-ASSISTENTE.html\|^open $pac/ABRIR-ASSISTENTE.html" "$t/chamadas.txt" || fail "Não abriu o navegador padrão."
[ ! -e "$t/dados/navegador" ] || fail "Gravou como escolha um navegador que não abriu."

# 6. Nenhum dos três (e snap não conta): navegador padrão com mensagem em português.
novo; mudo xdg-open; mudo open; mudo x-terminal-emulator
atalho || fail "Devia terminar bem."
grep -q 'Não encontrei o Google Chrome, o Chromium nem o Microsoft Edge' "$t/saida.txt" || fail "Faltou a mensagem."
grep -q 'x-terminal-emulator' "$t/chamadas.txt" && grep -q 'ABRIR-ASSISTENTE.html' "$t/chamadas.txt" || fail "Faltou abrir o navegador padrão ou a janela de aviso."
novo; mkdir -p "$t/snap/bin"; falso chromium "$t/snap/bin"; ln -s "$t/snap/bin/chromium" "$t/falsos/chromium"; mudo xdg-open; mudo open
SEM_ABRIR=1 atalho || fail "Devia terminar bem."
! grep -q '^chromium' "$t/chamadas.txt" || fail "Usou um Chromium de snap."

# 6b. Variáveis só do teste do CI: SIND_SEM_INSTALADOS oculta os instalados e SIND_NAV_ARGS vai ao navegador.
novo; falso google-chrome; mudo xdg-open; mudo open
SIND_SEM_INSTALADOS=1 SEM_ABRIR=1 atalho || fail "Devia terminar bem."
! grep -q '^google-chrome' "$t/chamadas.txt" || fail "SIND_SEM_INSTALADOS não ocultou o Chrome."
novo; falso google-chrome
SIND_NAV_ARGS="--headless=new --disable-gpu" atalho || fail "Falhou."
grep -q -- '--headless=new --disable-gpu' "$t/chamadas.txt" || fail "SIND_NAV_ARGS não chegou ao navegador."

# 6c. Sem SIND_TESTE=1 as variáveis de teste são ignoradas (produção): SIND_NAV_ARGS não chega ao navegador,
# SIND_SEM_INSTALADOS não oculta o Chrome e SIND_DADOS não troca a pasta de dados.
novo; falso google-chrome
SIND_TESTE= SIND_NAV_ARGS="--headless=new" SIND_SEM_INSTALADOS=1 SIND_DADOS="$t/outra" atalho || fail "Falhou."
usou google-chrome; ! grep -q -- '--headless=new' "$t/chamadas.txt" || fail "SIND_NAV_ARGS valeu sem SIND_TESTE."
[ ! -e "$t/outra" ] || fail "SIND_DADOS valeu sem SIND_TESTE."
grep -q "^google-chrome.*--user-data-dir=$t/home/" "$t/chamadas.txt" || fail "Sem SIND_TESTE o perfil devia ficar na pasta de dados do usuário."
rm -rf "$t/home/.local" "$t/home/Library"

# 6d. O aviso diz que o navegador de snap não é usado e por quê; o navegador que sumiu é avisado também quando cai no padrão.
novo; mkdir -p "$t/snap/bin"; falso chromium "$t/snap/bin"; ln -s "$t/snap/bin/chromium" "$t/falsos/chromium"; mudo xdg-open; mudo open
SEM_ABRIR=1 atalho || fail "Devia terminar bem."
grep -q 'instalado como snap' "$t/saida.txt" && grep -q 'isolamento do snap' "$t/saida.txt" || fail "Faltou explicar o snap."
novo; falso google-chrome; atalho || fail "Falhou."
rm "$t/falsos/google-chrome"; mudo xdg-open; mudo open
SEM_ABRIR=1 atalho || fail "Devia terminar bem."
grep -q 'Google Chrome) não está mais' "$t/saida.txt" && grep -q 'Não encontrei' "$t/saida.txt" || fail "Faltou o aviso do navegador que sumiu na queda para o padrão."

# 5b. O código de saída da primeira tentativa aparece no aviso, que diz que a falha pode não ser do sandbox.
novo; falso google-chrome; : >"$t/sem-sandbox"
SEM_ABRIR=1 atalho || fail "Falhou."
grep -q 'código de saída 1' "$t/saida.txt" && grep -q 'não só o sandbox' "$t/saida.txt" || fail "Faltou o código de saída no aviso do sandbox."
rm "$t/sem-sandbox"
novo; falso google-chrome; mudo xdg-open; mudo open; : >"$t/morre"
SEM_ABRIR=1 atalho || fail "Devia terminar bem."; rm "$t/morre"
grep -q 'código 1' "$t/saida.txt" && grep -q 'pode não ser o sandbox' "$t/saida.txt" || fail "Faltou o código no aviso de falha total."

# 7. Pacote sem o assistente: erro, sem abrir nada.
novo; falso google-chrome; rm "$pac/ferramentas/assistente.html"
SEM_ABRIR=1 atalho && fail "Devia falhar."
grep -q 'Não achei o assistente' "$t/saida.txt" || fail "Faltou o aviso."

# 8. macOS: Application Support e aplicativos em /Applications (aqui, SIND_APPS falso); .command fecha a janela no sucesso.
if [ "$(uname -s)" != Darwin ]; then
  novo; mkdir -p "$t/apps/Microsoft Edge.app/Contents/MacOS"; falso "Microsoft Edge" "$t/apps/Microsoft Edge.app/Contents/MacOS"
  SIND_APPS=$t/apps atalho || fail "Falhou."
  grep -q '^Microsoft Edge ' "$t/chamadas.txt" || fail "Não achou o Edge na pasta de aplicativos."
fi
novo; mudo osascript
printf '#!/bin/sh\nexit 0\n' >"$pac/abrir-assistente.sh"
rodar bash "$pac/abrir-assistente.command" || fail "O .command devia dar certo."
for i in 1 2 3 4 5 6 7 8; do grep -q '^osascript .*close' "$t/chamadas.txt" && break; sleep 1; done
grep -q '^osascript .*close' "$t/chamadas.txt" || fail "O .command não fechou a janela no sucesso."
printf '#!/bin/sh\nexit 1\n' >"$pac/abrir-assistente.sh"; : >"$t/chamadas.txt"
rodar bash "$pac/abrir-assistente.command" && fail "O .command devia falhar."
sleep 2; [ ! -s "$t/chamadas.txt" ] || fail "O .command fechou a janela no erro."

# 9. O empacotador leva os atalhos e o .ps1 do Windows.
for f in pacote/abrir-assistente.sh pacote/abrir-assistente.command pacote/abrir-assistente.bat ferramentas/abrir-navegador.ps1; do
  grep -q "$(basename "$f")" "$raiz/ferramentas/empacotar.sh" || fail "empacotar.sh não leva $f."
done
echo "Atalho abrir-assistente: ordem, escolha, perfil fora do pacote, sandbox e fallback: ok"

#!/usr/bin/env bash
# Teste de ponta a ponta do atalho abrir-assistente sobre o pacote montado (job "pacote" do CI, em Linux, macOS e Windows).
# Pasta do usuário vazia e navegadores instalados ocultados: o atalho baixa DE VERDADE o ungoogled-chromium da versão
# fixada em ferramentas/navegador-fixo.txt (com conferência do hash, feita pelo próprio atalho) e abre o assistente
# em modo sem janela. Depois confere, só com o navegador baixado (sem node): a página carrega, a primeira pergunta
# aparece e uma resposta fica guardada no perfil (lida de novo por outro processo do navegador).
# Funciona em locale C. Uso, na raiz: bash tests/abrir-assistente-ci.sh <zip do pacote | pasta sindicanciaEB>
# Variáveis: TENTATIVAS (download, padrão 3), PAUSA (segundos entre tentativas, padrão 20).
set -uo pipefail
alvo=${1:?Uso: bash tests/abrir-assistente-ci.sh <zip do pacote ou pasta sindicanciaEB>}
t=$(mktemp -d); trap 'matar; rm -rf "$t"' EXIT
sistema=$(uname -s); win=; case $sistema in MINGW* | MSYS* | CYGWIN*) win=1 ;; esac
tentativas=${TENTATIVAS:-3} pausa=${PAUSA:-20}
fail() { echo "::error ::$1"; exit 1; }
# Caminho no formato que o navegador entende (no Windows, C:\...; nos outros, o mesmo).
nativo() { if [ -n "$win" ]; then cygpath -w "$1"; else printf '%s\n' "$1"; fi; }
url() { if [ -n "$win" ]; then echo "file:///$(cygpath -m "$1")"; else echo "file://$1"; fi; }
# Encerra só o navegador deste teste (o que usa o perfil da pasta temporária).
matar() {
  if [ -n "$win" ]; then
    powershell -NoProfile -Command "Get-CimInstance Win32_Process | Where-Object { \$_.CommandLine -like '*sind-teste-dados*' } | ForEach-Object { Stop-Process -Id \$_.ProcessId -Force -ErrorAction SilentlyContinue }" >/dev/null 2>&1
  else pkill -f "sind-teste-dados" >/dev/null 2>&1; fi
  return 0
}

# 1. Pacote como o usuário o recebe.
if [ -d "$alvo" ]; then pac=$(cd "$alvo" && pwd)
else
  mkdir "$t/zip"; zip=$(cd "$(dirname "$alvo")" && pwd)/$(basename "$alvo")
  if command -v unzip >/dev/null; then unzip -q "$zip" -d "$t/zip"; else 7z x -bd -o"$t/zip" "$zip" >/dev/null; fi
  pac=$t/zip/sindicanciaEB
fi
[ -f "$pac/ferramentas/assistente.html" ] && [ -f "$pac/ferramentas/navegador-fixo.txt" ] || fail "O pacote não tem o assistente ou a lista de versões do navegador (ferramentas/)."
case $sistema in
  Darwin) atalho=("$pac/abrir-assistente.command"); fixo=macos-x64 ;;
  *) if [ -n "$win" ]; then fixo=windows-x64; else fixo=linux-x64; fi; atalho=("$pac/abrir-assistente.sh") ;;
esac
if [ -n "$win" ]; then atalho=(cmd //c "$(cygpath -w "$pac/abrir-assistente.bat")"); else atalho=(bash "${atalho[0]}"); fi
tag=$(grep -v '^#' "$pac/ferramentas/navegador-fixo.txt" | awk -v a="$fixo" '$1 == a { print $2 }')
[ -n "$tag" ] || fail "A lista ferramentas/navegador-fixo.txt não tem o alvo $fixo."

# 2. O atalho, com a pasta do usuário vazia e sem navegador "instalado". O aviso de download é aceito pela variável de teste.
dados=$t/sind-teste-dados; mkdir "$dados"
export SIND_TESTE=1 SIND_DADOS=$(nativo "$dados") SIND_SEM_INSTALADOS=1 SIND_ACEITAR=1 SEM_ABRIR=1 ASSISTENTE_ESPERA=6
export SIND_NAV_ARGS="--headless=new --disable-gpu --remote-debugging-port=0"
n=0; baixou=
while [ "$n" -lt "$tentativas" ]; do
  n=$((n + 1)); echo "Atalho abrir-assistente, tentativa $n de $tentativas (baixa o navegador da primeira vez; ~150 MB)..."
  "${atalho[@]}" </dev/null >"$t/atalho.txt" 2>&1; matar
  if [ -f "$dados/navegador" ]; then baixou=1; break; fi
  # Só repete falha de rede: erro de soma, de extração ou de abertura não melhora tentando de novo.
  if grep -aq 'onsegui baixar' "$t/atalho.txt"; then rm -rf "$dados"; mkdir "$dados"; [ "$n" -lt "$tentativas" ] && sleep "$pausa"; else break; fi
done
sed 's/\r$//' "$t/atalho.txt" | tail -n 30
nome=$(sed -n 1p "$dados/navegador" 2>/dev/null | tr -d '\r') nav=$(sed -n 2p "$dados/navegador" 2>/dev/null | tr -d '\r')

# Falha de abertura: mostra o log do próprio navegador, que o atalho descarta.
log_do_navegador() {
  [ -n "$nav" ] && [ -e "$nav" ] || nav=$(find "$dados/navegador-baixado" -type f \( -name chrome -o -name chrome.exe -o -name Chromium \) 2>/dev/null | sed -n 1p)
  [ -n "$nav" ] || return 0
  echo "--- Log do navegador ($nav) ---"
  "$nav" --headless=new --disable-gpu --user-data-dir="$(nativo "$t/log-perfil")" --enable-logging=stderr --v=0 --dump-dom about:blank 2>&1 </dev/null | tail -n 25
  "$nav" --headless=new --no-sandbox --disable-gpu --user-data-dir="$(nativo "$t/log-perfil2")" --enable-logging=stderr --v=0 --dump-dom about:blank 2>&1 </dev/null | tail -n 10
}
# macOS com chip Apple: o build x64 só roda com o Rosetta 2 (e o runner pode não ter). Nesse caso o teste cobre tudo menos a abertura.
sem_abertura=
if [ "$sistema" = Darwin ] && [ "$(uname -m)" = arm64 ]; then
  exe=$(find "$dados/navegador-baixado" -type f -path '*Contents/MacOS/*' 2>/dev/null | sed -n 1p)
  if [ -n "$exe" ] && ! "$exe" --version >/dev/null 2>&1; then sem_abertura=1; fi
fi
if [ -n "$sem_abertura" ]; then
  [ -d "$dados/navegador-baixado/$tag" ] || fail "macOS: o navegador não foi baixado e instalado em navegador-baixado/$tag (veja o log acima)."
  echo "::warning ::macOS (chip Apple): o build x64 do navegador não executa neste runner. Verificados: download, soma de verificação e instalação. NÃO verificados: abertura do assistente e gravação da resposta."
  echo "Teste de ponta a ponta do atalho (sem a abertura, no macOS arm64): ok"; exit 0
fi

[ -n "$baixou" ] || { log_do_navegador; fail "O atalho não deixou um navegador escolhido. Veja a mensagem dele acima (download, soma de verificação, extração ou abertura)."; }
[ "$nome" = ungoogled ] || fail "O atalho usou '$nome' em vez do navegador baixado (a ocultação dos instalados falhou)."
[ -e "$nav" ] && case $nav in *"/navegador-baixado/$tag/"* | *"\\navegador-baixado\\$tag\\"*) ;; *) false ;; esac || fail "O navegador escolhido não está em navegador-baixado/$tag: $nav"
[ -d "$dados/perfil/ungoogled" ] || fail "O atalho não criou o perfil do navegador em perfil/ungoogled."
case $dados in "$pac"/*) fail "A pasta de dados ficou dentro do pacote." ;; esac
[ ! -d "$dados/baixando" ] || fail "Sobrou a pasta temporária do download (baixando/)."
sandbox=com; grep -aqi 'sandbox' "$t/atalho.txt" && sandbox=sem
echo "Atalho: navegador baixado e aberto sem janela (sandbox: $sandbox)."

# 3. A página, só com o navegador baixado. Uma página de teste embute o assistente (só neste teste, com
# --allow-file-access-from-files), escolhe "Nova sindicância", lê a primeira pergunta e marca uma resposta.
html=$t/teste.html
cat >"$html" <<EOF
<!DOCTYPE html><meta charset="utf-8"><iframe id="f" src="$(url "$pac/ferramentas/assistente.html")" width="1100" height="800"></iframe><pre id="o"></pre>
<script>
const modo = location.hash.slice(1), o = document.getElementById("o"), CH = "sindicanciaEB.assistente.rascunho";
const log = (m) => { o.textContent += "\n@@" + m + "\n"; };
const espera = (ms) => new Promise((r) => setTimeout(r, ms));
document.getElementById("f").onload = async () => {
  try {
    const w = f.contentWindow, d = f.contentDocument;
    log("CARREGOU=" + d.title);
    log("PASTA=" + typeof w.showDirectoryPicker);
    if (modo === "gravar") {
      log("INICIO=" + (d.querySelector("#tela h2") || {}).textContent);
      [...d.querySelectorAll("button")].find((b) => b.textContent === "Nova sindicância").click();
      await espera(500);
      const q = d.getElementById("q"), r = d.querySelectorAll("input[type=radio]");
      log("PERGUNTA=" + (q && q.textContent));
      log("OPCOES=" + r.length);
      r[r.length - 1].click(); await espera(500);
      log("ESCOLHA=" + r[r.length - 1].value);
      log("GUARDADO=" + w.localStorage.getItem(CH));
    } else {
      log("LIDO=" + w.localStorage.getItem(CH));
      const c = [...d.querySelectorAll("button")].find((b) => b.textContent === "Continuar o último caso");
      log("CONTINUAR=" + (c ? (c.disabled ? "desabilitado" : "habilitado") : "ausente"));
    }
  } catch (e) { log("ERRO=" + e.message); }
  log("FIM");
};
</script>
EOF
rodar() { # modo, perfil, opção extra de sandbox
  "$nav" --headless=new --disable-gpu --allow-file-access-from-files $3 --user-data-dir="$(nativo "$2")" \
    --virtual-time-budget=20000 --dump-dom "$(url "$html")#$1" 2>"$t/nav-$1.err" </dev/null | tr -d '\r' >"$t/dom-$1.txt"
}
perfil=$dados/perfil/ungoogled
sb=; [ "$sandbox" = sem ] && sb=--no-sandbox
rodar gravar "$perfil" "$sb"
sed -n 's/^@@//p' "$t/dom-gravar.txt" | cut -c1-200
grep -aq '^@@FIM' "$t/dom-gravar.txt" || { cat "$t/nav-gravar.err" | tail -n 20; log_do_navegador; fail "A página de teste não terminou: o navegador baixado não carregou o assistente."; }
grep -aq '^@@ERRO=' "$t/dom-gravar.txt" && fail "Erro ao percorrer o assistente (linha ERRO acima)."
grep -aq '^@@CARREGOU=sindicanciaEB' "$t/dom-gravar.txt" || fail "O assistente não carregou no navegador baixado (título ausente)."
grep -aq '^@@PASTA=function' "$t/dom-gravar.txt" || fail "O navegador baixado não tem 'Gravar na pasta do caso' (showDirectoryPicker): o objetivo da v3.3.0 não foi cumprido."
grep -aq '^@@PERGUNTA=.\{5,\}' "$t/dom-gravar.txt" || fail "A primeira pergunta não apareceu."
grep -aq '^@@OPCOES=[2-9]' "$t/dom-gravar.txt" || fail "A primeira pergunta não mostrou as opções."
escolha=$(sed -n 's/^@@ESCOLHA=//p' "$t/dom-gravar.txt")
grep -aq "^@@GUARDADO=.*\"$escolha\"" "$t/dom-gravar.txt" || fail "A resposta não foi guardada no armazenamento do navegador."

# 4. A resposta sobrevive: outro processo do navegador, com o mesmo perfil, a encontra e oferece "Continuar o último caso".
matar; sleep 2
rodar ler "$perfil" "$sb"
grep -aq "^@@LIDO=.*\"$escolha\"" "$t/dom-ler.txt" || { sed -n 's/^@@//p' "$t/dom-ler.txt" | cut -c1-200; fail "A resposta não ficou guardada no perfil (outro processo do navegador não a achou)."; }
grep -aq '^@@CONTINUAR=habilitado' "$t/dom-ler.txt" || fail "O assistente não ofereceu continuar o caso guardado no perfil."
echo "Teste de ponta a ponta do atalho (download, hash, abertura, página, resposta no perfil): ok"

#!/usr/bin/env bash
# Download do navegador pelo atalho abrir-assistente.sh quando não há Chrome, Chromium nem Edge: aviso com opção de
# recusar, soma de verificação, instalação portátil, escolha gravada, macOS (dmg falso) e fallback. Usa arquivos
# locais (file://) no lugar da internet. Não precisa de texlua, node, pdftotext nem de locale especial.
# Uso, na raiz: bash tests/baixar-navegador.sh
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail() { echo "::error ::$1"; [ -f "$t/saida.txt" ] && cat "$t/saida.txt"; [ -f "$t/chamadas.txt" ] && cat "$t/chamadas.txt"; exit 1; }

base=$t/base; mkdir "$base"
for p in bash sh cat dirname basename uname grep sed mkdir env rm cp touch ls sleep readlink ln date tar gzip curl find mv tail sha256sum shasum chmod; do
  command -v $p >/dev/null && ln -s "$(command -v $p)" "$base/$p"
done

# Navegador falso que vai dentro do "arquivo baixado": registra os argumentos como "chrome ...".
mkdir -p "$t/fx/ungoogled-1"
printf '#!/bin/sh\necho "chrome $*" >>"%s"\nexit 0\n' "$t/chamadas.txt" >"$t/fx/ungoogled-1/chrome"; chmod +x "$t/fx/ungoogled-1/chrome"
tar -czf "$t/bom.tar.gz" -C "$t/fx" ungoogled-1
head -c 100 "$t/bom.tar.gz" >"$t/cortado.tar.gz" 2>/dev/null || dd if="$t/bom.tar.gz" of="$t/cortado.tar.gz" bs=100 count=1 2>/dev/null
soma() { sha256sum "$1" | sed 's/ .*//'; }
lista() { # arquivo hash [alvo] -> navegador-fixo.txt de teste
  printf '# teste\n%s 9.9-1 %s file://%s\n' "${3:-linux-x64}" "$2" "$1" >"$t/fixo.txt"
}

novo() {
  rm -rf "$t/pm" "$t/falsos" "$t/dados" "$t/chamadas.txt" "$t/recusa" "$t/morre"; mkdir -p "$t/pm/sindicanciaEB/ferramentas" "$t/falsos" "$t/home"
  pac=$t/pm/sindicanciaEB
  cp "$raiz/pacote/abrir-assistente.sh" "$pac/"
  : >"$pac/ferramentas/assistente.html"; : >"$pac/ABRIR-ASSISTENTE.html"; : >"$t/chamadas.txt"; : >"$t/saida.txt"
  # Janela falsa: recusa se existir $t/recusa; a barra de progresso lê a entrada até o fim.
  cat >"$t/falsos/zenity" <<EOS
#!/bin/sh
echo "zenity \$*" >>"$t/chamadas.txt"
case "\$*" in
  *--question*) echo "TEXTO \$*" >>"$t/janelas.txt"; [ -e "$t/recusa" ] && exit 1; exit 0 ;;
  *--progress*) cat >/dev/null ;;
esac
exit 0
EOS
  chmod +x "$t/falsos/zenity"
  for c in xdg-open open; do printf '#!/bin/sh\necho "%s $*" >>"%s"\n' "$c" "$t/chamadas.txt" >"$t/falsos/$c"; chmod +x "$t/falsos/$c"; done
  : >"$t/janelas.txt"
}
atalho() { env -i HOME="$t/home" PATH="$t/falsos:$base" SIND_TESTE=1 SIND_DADOS="$t/dados" ASSISTENTE_ESPERA=1 SIND_ALVO="${ALVO-linux-x64}" SIND_NAVEGADOR_FIXO="$t/fixo.txt" bash "$pac/abrir-assistente.sh" </dev/null >"$t/saida.txt" 2>&1; }
padrao() { grep -q "^xdg-open\|^open" "$t/chamadas.txt"; }
sem_lixo() { [ ! -e "$t/dados/baixando" ] || fail "Ficou arquivo pela metade em $t/dados/baixando."; }

# 1. Aceite: aviso com tamanho e origem, soma certa, instala, abre e grava a escolha.
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"
atalho || fail "Devia dar certo."
grep -q 'ungoogled-chromium' "$t/janelas.txt" && grep -q 'ungoogled-software' "$t/janelas.txt" && grep -q 'Nada do seu caso é enviado' "$t/janelas.txt" || fail "Faltou o aviso."
grep -q 'cerca de [0-9]* MB' "$t/janelas.txt" || fail "Faltou o tamanho no aviso."
grep -q 'zenity.*--progress' "$t/chamadas.txt" || fail "A pessoa não viu o download em andamento."
grep -q "^chrome --app=file://$pac/ferramentas/assistente.html --user-data-dir=$t/dados/perfil/ungoogled" "$t/chamadas.txt" || fail "Não abriu o navegador baixado."
[ "$(sed -n 1p "$t/dados/navegador")" = ungoogled ] && [ -x "$(sed -n 2p "$t/dados/navegador")" ] || fail "Escolha não gravada."
case $(sed -n 2p "$t/dados/navegador") in "$t/dados/"*) ;; *) fail "O navegador não ficou na pasta do usuário." ;; esac
sem_lixo; ! padrao || fail "Não devia abrir o navegador padrão."
# Segunda abertura: usa o baixado, sem perguntar nem baixar de novo.
: >"$t/chamadas.txt"; atalho || fail "Falhou."
! grep -q '^zenity --question' "$t/chamadas.txt" || fail "Perguntou de novo."
grep -q '^chrome ' "$t/chamadas.txt" || fail "Não reusou o navegador baixado."
# Escolha apagada, mas a mesma versão já baixada: reaproveita sem baixar.
rm "$t/dados/navegador"; rm "$t/bom.tar.gz.bak" 2>/dev/null || true; lista "/nao/existe" "$(soma "$t/bom.tar.gz")"; : >"$t/chamadas.txt"
atalho || fail "Falhou."; ! grep -q '^zenity --question' "$t/chamadas.txt" || fail "Baixou de novo a mesma versão."

# 2. Recusa: navegador padrão com mensagem, nada baixado nem gravado.
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"; : >"$t/recusa"
atalho || fail "Devia terminar bem."
padrao || fail "Devia abrir o navegador padrão."
! grep -q '^chrome' "$t/chamadas.txt" || fail "Abriu o navegador baixado."
[ ! -e "$t/dados/navegador" ] && [ ! -e "$t/dados/navegador-baixado" ] || fail "Gravou algo na recusa."
grep -q 'preferiu não baixar' "$t/saida.txt" || fail "Faltou a explicação."
sem_lixo

# 3. Soma errada: aborta, limpa e cai no navegador padrão.
novo; lista "$t/bom.tar.gz" "0000000000000000000000000000000000000000000000000000000000000000"
atalho || fail "Devia terminar bem."
padrao && grep -q 'soma de verificação' "$t/saida.txt" || fail "Faltou cair no padrão com explicação."
! grep -q '^chrome' "$t/chamadas.txt" && [ ! -e "$t/dados/navegador" ] && [ ! -e "$t/dados/navegador-baixado" ] || fail "Instalou com a soma errada."
sem_lixo

# 4. Sem rede (arquivo inexistente): padrão, com mensagem.
novo; lista "$t/nao-existe.tar.gz" "$(soma "$t/bom.tar.gz")"
atalho || fail "Devia terminar bem."
padrao && grep -q 'internet' "$t/saida.txt" || fail "Faltou a mensagem de sem internet."
sem_lixo

# 5. Extração incompleta (arquivo cortado com soma certa): limpa e cai no padrão.
novo; lista "$t/cortado.tar.gz" "$(soma "$t/cortado.tar.gz")"
atalho || fail "Devia terminar bem."
padrao && grep -q 'extrair' "$t/saida.txt" || fail "Faltou a mensagem de extração."
[ ! -e "$t/dados/navegador-baixado" ] || fail "Ficou instalação pela metade."
sem_lixo

# 6. Sistema sem build (alvo ausente da lista, ou arm64): padrão, sem perguntar nem baixar.
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")" windows-x64
atalho || fail "Devia terminar bem."
padrao && grep -q 'sem' "$t/saida.txt" && ! grep -q '^zenity --question' "$t/chamadas.txt" || fail "Devia cair no padrão sem perguntar."
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"
printf '#!/bin/sh\ncase "$1" in -s) echo Linux ;; -m) echo aarch64 ;; esac\n' >"$t/falsos/uname"; chmod +x "$t/falsos/uname"
ALVO= atalho || fail "Devia terminar bem."
padrao && ! grep -q '^zenity --question' "$t/chamadas.txt" || fail "Linux arm64 devia cair no padrão."

# 7. macOS: monta o dmg, copia o .app, desmonta e tira a quarentena; Apple Silicon sem Rosetta cai no padrão.
dmg() { # hdiutil, xattr e arch falsos
  cat >"$t/falsos/hdiutil" <<EOS
#!/bin/sh
echo "hdiutil \$*" >>"$t/chamadas.txt"
if [ "\$1" = attach ]; then
  while [ \$# -gt 1 ]; do [ "\$1" = -mountpoint ] && m=\$2; shift; done
  mkdir -p "\$m/Chromium.app/Contents/MacOS"; cp "$t/fx/ungoogled-1/chrome" "\$m/Chromium.app/Contents/MacOS/Chromium"
fi
exit 0
EOS
  printf '#!/bin/sh\necho "xattr $*" >>"%s"\n' "$t/chamadas.txt" >"$t/falsos/xattr"
  printf '#!/bin/sh\n[ -e "%s" ] && exit 1\nexit 0\n' "$t/sem-rosetta" >"$t/falsos/arch"
  chmod +x "$t/falsos/hdiutil" "$t/falsos/xattr" "$t/falsos/arch"
}
novo; dmg; rm -f "$t/sem-rosetta"; : >"$t/fake.dmg"; lista "$t/fake.dmg" "$(soma "$t/fake.dmg")" macos-x64
ALVO=macos-x64 atalho || fail "Devia dar certo no macOS."
grep -q '^hdiutil attach' "$t/chamadas.txt" && grep -q '^hdiutil detach' "$t/chamadas.txt" || fail "Não montou e desmontou o dmg."
grep -q '^xattr -dr com.apple.quarantine' "$t/chamadas.txt" || fail "Não tirou a quarentena."
grep -q '^chrome --app=' "$t/chamadas.txt" && [ -d "$t/dados/navegador-baixado/9.9-1" ] || fail "Não instalou o .app."
sem_lixo
printf '#!/bin/sh\ncase "$1" in -s) echo Darwin ;; -m) echo arm64 ;; esac\n' >"$t/falsos/uname"; chmod +x "$t/falsos/uname"
novo; dmg; printf '#!/bin/sh\ncase "$1" in -s) echo Darwin ;; -m) echo arm64 ;; esac\n' >"$t/falsos/uname"; chmod +x "$t/falsos/uname"
lista "$t/fake.dmg" "$(soma "$t/fake.dmg")" macos-x64
ALVO= atalho || fail "Devia dar certo com Rosetta."; grep -q '^chrome ' "$t/chamadas.txt" || fail "Apple Silicon devia usar o build x64."
novo; dmg; : >"$t/sem-rosetta"; printf '#!/bin/sh\ncase "$1" in -s) echo Darwin ;; -m) echo arm64 ;; esac\n' >"$t/falsos/uname"; chmod +x "$t/falsos/uname"
lista "$t/fake.dmg" "$(soma "$t/fake.dmg")" macos-x64
ALVO= atalho || fail "Devia terminar bem."; rm -f "$t/sem-rosetta"
padrao && grep -q 'Rosetta' "$t/saida.txt" && ! grep -q '^zenity --question' "$t/chamadas.txt" || fail "Sem Rosetta devia cair no padrão."

# 9. Versão nova: a antiga só é apagada depois da nova instalada e da escolha gravada.
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"; atalho || fail "Devia dar certo."
[ -d "$t/dados/navegador-baixado/9.9-1" ] || fail "Faltou a versão 9.9-1."
rm "$t/dados/navegador"; sed 's/9.9-1/9.9-2/' "$t/fixo.txt" >"$t/fixo2.txt"; mv "$t/fixo2.txt" "$t/fixo.txt"
atalho || fail "Devia dar certo com a versão nova."
[ -d "$t/dados/navegador-baixado/9.9-2" ] && [ ! -e "$t/dados/navegador-baixado/9.9-1" ] || fail "A versão antiga devia sair só depois da nova gravada."
sed -n 2p "$t/dados/navegador" | grep -q '/9.9-2/' || fail "A escolha devia apontar para a versão nova."
# Versão nova que não abre: a antiga continua no disco, e nada aponta para algo apagado.
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"; atalho || fail "Devia dar certo."
rm "$t/dados/navegador"; sed 's/9.9-1/9.9-2/' "$t/fixo.txt" >"$t/fixo2.txt"; mv "$t/fixo2.txt" "$t/fixo.txt"
: >"$t/morre"; printf '#!/bin/sh\nexit 1\n' >"$t/fx/ungoogled-1/chrome"
tar -czf "$t/ruim.tar.gz" -C "$t/fx" ungoogled-1; lista "$t/ruim.tar.gz" "$(soma "$t/ruim.tar.gz")"; sed -i 's/9.9-1/9.9-2/' "$t/fixo.txt"
atalho || fail "Devia terminar bem."; rm -f "$t/morre"
[ -d "$t/dados/navegador-baixado/9.9-1" ] || fail "A versão antiga foi apagada antes de a nova abrir."
printf '#!/bin/sh\necho "chrome $*" >>"%s"\nexit 0\n' "$t/chamadas.txt" >"$t/fx/ungoogled-1/chrome"

# 10. Tamanho desconhecido: o aviso não inventa número. Versão inválida na lista: recusada sem apagar nada.
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"
real=$(command -v curl)
cat >"$t/falsos/curl" <<EOS
#!/bin/sh
case "\$1" in -sIL) exit 1 ;; esac
exec "$real" "\$@"
EOS
chmod +x "$t/falsos/curl"
atalho || fail "Devia dar certo."
grep -q 'algumas centenas de MB' "$t/janelas.txt" && ! grep -q 'cerca de' "$t/janelas.txt" || fail "Sem o tamanho, o aviso devia dizer 'algumas centenas de MB'."
novo; printf '# t\nlinux-x64 ../../x %s file://%s\n' "$(soma "$t/bom.tar.gz")" "$t/bom.tar.gz" >"$t/fixo.txt"; mkdir -p "$t/dados"; : >"$t/dados/guarda.txt"
atalho || fail "Devia terminar bem."
padrao && grep -q 'versão inválida' "$t/saida.txt" && [ -f "$t/dados/guarda.txt" ] || fail "Versão com ../ devia ser recusada."

# 11. Sem zenity nem kdialog: pergunta num emulador de terminal; sem nenhum, cai no padrão com a mensagem correta.
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"; rm "$t/falsos/zenity"
cat >"$t/falsos/x-terminal-emulator" <<EOS
#!/bin/sh
shift
echo "terminal" >>"$t/chamadas.txt"
echo s | "\$@"
EOS
chmod +x "$t/falsos/x-terminal-emulator"
atalho || fail "Devia dar certo com a pergunta no terminal."
grep -q '^terminal' "$t/chamadas.txt" && grep -q '^chrome --app=' "$t/chamadas.txt" || fail "A resposta do terminal não foi usada."
novo; lista "$t/bom.tar.gz" "$(soma "$t/bom.tar.gz")"; rm "$t/falsos/zenity"
atalho || fail "Devia terminar bem."
padrao && grep -q 'Não consegui abrir uma janela para perguntar' "$t/saida.txt" && ! grep -q 'preferiu não' "$t/saida.txt" || fail "Sem como perguntar, a mensagem não pode dizer que a pessoa recusou."
sem_lixo

# 8. Empacotador leva o arquivo da versão fixa e o baixador do Windows.
for f in navegador-fixo.txt baixar-navegador.ps1; do
  grep -q "$f" "$raiz/ferramentas/empacotar.sh" || fail "empacotar.sh não leva $f."
done
echo "Download do navegador: aceite, recusa, soma, sem rede, extração, sem build e macOS: ok"

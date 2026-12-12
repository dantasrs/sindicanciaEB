#!/usr/bin/env bash
# Comportamento do atalho de compilação ao falhar e ao dar certo (sem TeX de verdade: lualatex falso).
# Terminal falso no PATH registra a chamada e o conteúdo; confere a cadeia de alternativas, o arquivo
# de erro e o .command do macOS (osascript falso). Uso, na raiz: bash tests/atalho-erro.sh
# shortcut: só roda onde há texlua (o resumo é lido por ele); sem ele, avisa e pula (o job do pacote cobre).
set -euo pipefail
raiz=$(cd "$(dirname "$0")/.." && pwd)
texlua_real=$(command -v texlua || true)
[ -n "$texlua_real" ] || { echo "shortcut: sem texlua neste ambiente, teste do atalho pulado."; exit 0; }
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
fail() { echo "::error ::$1"; [ -f "$t/console.txt" ] && cat "$t/console.txt"; exit 1; }

# PATH mínimo: só as ferramentas de que o atalho precisa, sem emuladores de terminal de verdade.
base=$t/base; mkdir "$base"
for p in bash sh cat dirname basename uname tail head grep sed tr mkdir wc env rm cp touch ls cksum sleep; do
  ln -s "$(command -v $p)" "$base/$p"
done
stubs=$t/stubs; mkdir "$stubs"
ln -s "$texlua_real" "$stubs/texlua-real"
cat >"$stubs/texlua" <<EOS
#!/bin/sh
case "\$1" in *separar-pecas.lua) exit 0 ;; *) exec "$stubs/texlua-real" "\$@" ;; esac
EOS
cat >"$stubs/lualatex" <<'EOS'
#!/bin/sh
# Falha como a classe falha quando falta o PDF da juntada; com FALSO_OK=1 compila "sem erro".
d=.; [ -d ../geradas ] && d=../geradas
if [ -n "$FALSO_OK" ]; then : >"$d/main.pdf"; echo "(ok)" >"$d/main.log"; exit 0; fi
cat <<'EOL'
./modelos/juntada.tex:46: Class sindicancia Error: 
(sindicancia)              Falta o PDF da juntada 1.
(sindicancia)              Coloque o arquivo na pasta documentos
(sindicancia)              com o nome docjuntada1.pdf
(sindicancia)              e monte de novo.
(sindicancia)              (Detalhe: arquivo de juntada nao encontrado:
(sindicancia)              documentos/docjuntada1.pdf).

See the sindicancia class documentation for explanation.
EOL
: >"$d/main.log"
exit 1
EOS
chmod +x "$stubs"/texlua "$stubs"/lualatex

# Terminal falso: registra nome e argumentos e executa o comando recebido com entrada vazia.
falso() { # nome
  cat >"$t/falsos/$1" <<EOS
#!/bin/sh
echo "$1 \$*" >>"$t/chamadas.txt"
case "$1" in zenity|kdialog) printf '%s\n' "\$@" >>"$t/exibido.txt"; exit 0 ;; xdg-open) exit 0 ;; esac
while [ \$# -gt 0 ]; do case "\$1" in -e|--|-x) shift; break ;; esac; shift; done
"\$@" </dev/null >>"$t/exibido.txt" 2>&1
exit 0
EOS
  chmod +x "$t/falsos/$1"
}
rodar() { # rodar <comando...>: sem terminal, só com os falsos pedidos; sai com o status do atalho
  : >"$t/chamadas.txt"; : >"$t/exibido.txt"
  env -u SEM_ABRIR PATH="$stubs:$t/falsos:$base" USAR_TEX_DO_SISTEMA=1 "$@" </dev/null >"$t/console.txt" 2>&1
}
novo() { # monta motor e caso fictícios
  rm -rf "$t/m" "$t/falsos"; mkdir -p "$t/m/sindicanciaEB/ferramentas" "$t/m/sd/entrada" "$t/m/sd/geradas" "$t/falsos"
  cp "$raiz"/pacote/compilar.sh "$raiz"/pacote/reparar-atalhos.sh "$t/m/sindicanciaEB/"
  cp "$raiz"/ferramentas/resumo-erro.lua "$raiz"/ferramentas/separar-pecas.lua "$t/m/sindicanciaEB/ferramentas/"
  : >"$t/m/sindicanciaEB/sindicancia.cls"; : >"$t/m/sindicanciaEB/main.tex"; : >"$t/m/sd/entrada/main.tex"
  cp "$raiz"/pacote/caso/compilar.sh "$raiz"/pacote/caso/compilar.command "$t/m/sd/"
  cp "$raiz"/pacote/compilar.command "$t/m/sindicanciaEB/"
  : >"$t/m/sindicanciaEB/compilar.bat"
  falso xdg-open
}
atalho() { rodar bash "$t/m/sd/compilar.sh"; }

# 1. Falha sem terminal: o primeiro emulador da cadeia recebe o resumo em português.
novo; for e in x-terminal-emulator gnome-terminal xterm; do falso $e; done
atalho && fail "O atalho devia falhar."
grep -q '^x-terminal-emulator -e ' "$t/chamadas.txt" || fail "x-terminal-emulator não foi chamado primeiro."
! grep -q '^gnome-terminal\|^xterm' "$t/chamadas.txt" || fail "Chamou outro emulador além do primeiro."
grep -q 'Falta o PDF da juntada 1' "$t/exibido.txt" || { cat "$t/exibido.txt"; fail "O terminal não recebeu o resumo."; }
grep -q 'Tecle Enter' "$t/chamadas.txt" || fail "O terminal não pede Enter."
! grep -qi 'luatex\|tex live' <(sed '/^Detalhe/,$d' "$t/exibido.txt") || fail "Jargão no texto principal."
[ -f "$t/m/sd/geradas/ERRO-na-compilacao.txt" ] || fail "Faltou geradas/ERRO-na-compilacao.txt."

# 2. Cadeia: cada emulador assume quando os anteriores faltam, com a sintaxe própria.
for par in "gnome-terminal:^gnome-terminal -- " "konsole:^konsole -e " "xfce4-terminal:^xfce4-terminal -x " "xterm:^xterm -e "; do
  novo; falso "${par%%:*}"
  atalho && fail "O atalho devia falhar."
  grep -q "${par#*:}" "$t/chamadas.txt" || { cat "$t/chamadas.txt"; fail "${par%%:*} não foi chamado como esperado."; }
done

# 3. Sem emulador: zenity, depois kdialog; sem nenhum, o arquivo é aberto com xdg-open.
novo; falso zenity; falso kdialog
atalho && fail "O atalho devia falhar."
grep -q '^zenity ' "$t/chamadas.txt" && ! grep -q '^kdialog' "$t/chamadas.txt" || fail "zenity devia vir antes do kdialog."
grep -q 'Falta o PDF da juntada 1' "$t/exibido.txt" || fail "zenity não recebeu o resumo."
novo; falso kdialog
atalho && fail "O atalho devia falhar."
grep -q '^kdialog ' "$t/chamadas.txt" || fail "kdialog não foi chamado."
novo
atalho && fail "O atalho devia falhar."
grep -q "^xdg-open .*geradas/ERRO-na-compilacao.txt" "$t/chamadas.txt" || { cat "$t/chamadas.txt"; fail "O arquivo de erro não foi aberto."; }
grep -q 'Falta o PDF da juntada 1' "$t/m/sd/geradas/ERRO-na-compilacao.txt" || fail "O arquivo de erro não tem o resumo."

# 4. Pasta entrada/ ausente: mensagem própria, na mesma janela.
novo; falso xterm; rm -r "$t/m/sd/entrada"
atalho && fail "O atalho devia falhar."
grep -q 'Não achei a pasta entrada' "$t/exibido.txt" || { cat "$t/exibido.txt"; fail "Faltou o aviso de entrada/ ausente."; }

# 5. Motor ausente (atalho do caso): mesma janela.
novo; falso xterm; rm -r "$t/m/sindicanciaEB"
atalho && fail "O atalho devia falhar."
grep -q 'Não achei o motor' "$t/exibido.txt" || { cat "$t/exibido.txt"; fail "Faltou o aviso de motor ausente."; }

# 6. Sucesso: nenhum terminal; a pasta geradas/ abre.
novo; falso xterm; falso x-terminal-emulator
FALSO_OK=1 atalho || fail "O atalho devia dar certo."
sleep 1
! grep -q 'terminal\|^xterm' "$t/chamadas.txt" || fail "Abriu terminal no sucesso."
grep -q "^xdg-open .*geradas" "$t/chamadas.txt" || { cat "$t/chamadas.txt"; fail "A pasta geradas/ não abriu."; }
[ ! -e "$t/m/sd/geradas/ERRO-na-compilacao.txt" ] || fail "Sobrou ERRO-na-compilacao.txt depois do sucesso."

# 7. SEM_ABRIR desliga janelas e abertura, mas o resumo sai no console.
novo; falso xterm; : >"$t/chamadas.txt"
env PATH="$stubs:$t/falsos:$base" USAR_TEX_DO_SISTEMA=1 SEM_ABRIR=1 bash "$t/m/sd/compilar.sh" </dev/null >"$t/console.txt" 2>&1 && fail "Devia falhar."
[ ! -s "$t/chamadas.txt" ] || fail "SEM_ABRIR não evitou a janela."
grep -q 'Falta o PDF da juntada 1' "$t/console.txt" || fail "O console não mostrou o resumo."

# 8. O bloco de aviso é o mesmo nos dois atalhos (o do caso precisa dele sem o motor).
bloco() { sed -n '/^# >>> falhar/,/^# <<< falhar/p' "$1"; }
[ -n "$(bloco "$raiz/pacote/compilar.sh")" ] && [ "$(bloco "$raiz/pacote/compilar.sh")" = "$(bloco "$raiz/pacote/caso/compilar.sh")" ] \
  || fail "O bloco falhar difere entre pacote/compilar.sh e pacote/caso/compilar.sh."

# 9. macOS: no sucesso o .command manda fechar a janela do Terminal (osascript falso); no erro, não.
for cmd in "$raiz/pacote/compilar.command" "$raiz/pacote/caso/compilar.command"; do
  d=$t/mac; rm -rf "$d" "$t/falsos"; mkdir "$d" "$t/falsos"; cp "$cmd" "$d/compilar.command"
  falso osascript
  printf '#!/bin/sh\nexit 0\n' >"$d/compilar.sh"
  rodar bash "$d/compilar.command" || fail "O .command devia dar certo."
  for i in 1 2 3 4 5 6 7 8; do grep -q '^osascript .*close' "$t/chamadas.txt" && break; sleep 1; done
  grep -q '^osascript .*close' "$t/chamadas.txt" || fail "O .command não mandou fechar a janela no sucesso."
  printf '#!/bin/sh\nexit 1\n' >"$d/compilar.sh"
  rodar bash "$d/compilar.command" && fail "O .command devia falhar."
  sleep 2
  [ ! -s "$t/chamadas.txt" ] || fail "O .command fechou a janela no erro."
done
echo "Atalho de compilação: sucesso sem janela, erro com resumo em janela que fica aberta: ok"

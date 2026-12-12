#!/usr/bin/env bash
# Testa o zip do pacote do usuário com TeX portátil como o usuário o usa: extrai numa pasta nova,
# ativa a capa e o termo de abertura e compila pelo atalho do sistema (compilar.bat no Windows), primeiro pelo atalho de um caso ao lado do motor.
# Um "TeX do sistema" falso no PATH e variáveis TEX* apontando para lugar nenhum provam que o
# atalho só usa o TeX da pasta texlive/. Uso, na raiz: bash tests/pacote-portatil.sh <zip>
set -euo pipefail
zip=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
cd "$(dirname "$0")/.."
teste=$(mktemp -d)
if command -v unzip >/dev/null; then unzip -q "$zip" -d "$teste"; else 7z x -bd -o"$teste" "$zip" >/dev/null; fi
pacote="$teste/sindicanciaEB"
bash tests/ativar-capa-termo.sh "$pacote/main.tex"

falso="$teste/tex-do-sistema"
mkdir -p "$falso"
for p in lualatex texlua latexmk; do
  printf '#!/bin/sh\ntouch "%s/usado"\nexit 1\n' "$falso" >"$falso/$p"
  printf '@echo off\r\necho.>"%s\\usado"\r\nexit /b 1\r\n' "$(cygpath -w "$falso" 2>/dev/null || echo "$falso")" >"$falso/$p.bat"
  chmod +x "$falso/$p"
done
export PATH="$falso:$PATH" TEXINPUTS="$falso//" TEXMFHOME="$falso" TEXMFCNF="$falso" SEM_ABRIR=1

# Simula a extração que perde os links: cada link de texlive/bin vira um arquivo de texto com o destino.
# O atalho de compilação tem de refazê-los sozinho (o caso lado a lado abaixo já compila assim).
n=0
for l in "$pacote"/texlive/bin/*/*; do
  [ -L "$l" ] || continue
  alvo=$(readlink "$l"); rm "$l"; printf '%s' "$alvo" >"$l"; n=$((n + 1))
done
case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*) ;; *) [ "$n" -gt 0 ]; esac || { echo "::error ::O pacote não tem links em texlive/bin para simular a extração."; exit 1; }

# Motor e caso lado a lado, antes do fluxo antigo (o teste exige o motor ainda sem compilar).
bash tests/caso-lado-a-lado.sh "$pacote"

# Windows: em erro o .bat pausa (entrada vazia termina a pausa) e mostra o resumo; em sucesso não pausa (SEM_ABRIR).
case "$(uname -s)" in MINGW* | MSYS* | CYGWIN*)
  mkdir -p "$teste/sd-vazio"
  if (unset SEM_ABRIR; cd "$pacote" && cmd //c "$(cygpath -w "$pacote/compilar.bat")" --caso "$(cygpath -w "$teste/sd-vazio")" </dev/null >"$teste/erro-bat.txt" 2>&1); then
    echo "::error ::O .bat devia falhar sem a pasta entrada."; exit 1
  fi
  grep -q "Nao achei a pasta entrada" "$teste/erro-bat.txt" && grep -q "Tecle Enter para fechar" "$teste/erro-bat.txt" \
    || { cat "$teste/erro-bat.txt"; echo "::error ::O .bat em erro devia mostrar o aviso e esperar Enter."; exit 1; } ;;
esac

case "$(uname -s)" in
  MINGW* | MSYS* | CYGWIN*) cmd //c "$(cygpath -w "$pacote/compilar.bat")" ;;
  Darwin) bash "$pacote/compilar.command" ;;
  *) bash "$pacote/compilar.sh" ;;
esac

for f in main.pdf pecas/01-capa.pdf pecas/02-termo-abertura.pdf texlive/VERSAO.txt; do
  [ -f "$pacote/$f" ] || { echo "::error ::Falta $f depois de compilar o pacote portátil."; exit 1; }
done
[ -L "$pacote/texlive/bin/x86_64-linux/lualatex" ] || [ "$(uname -s)" != Linux ] || { echo "::error ::Os links do TeX não foram refeitos."; exit 1; }
[ ! -e "$falso/usado" ] || { echo "::error ::O atalho chamou o TeX do sistema."; exit 1; }
echo "Pacote portátil confirmado: $(basename "$zip") ($(du -sh "$zip" | cut -f1) compactado)"
rm -rf "$teste"

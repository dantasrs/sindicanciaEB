# Usado pelo compilar.sh (com "source"). Certos programas de extração gravam os links do TeX portátil
# (lualatex, pdflatex, texlua...) como arquivos de texto com o nome do destino; aqui eles voltam a ser links.
# Só mexe em arquivo comum de até 200 bytes, de uma linha, sem espaços, cujo conteúdo é um caminho relativo que
# aponta para um arquivo (ou link para arquivo) dentro da pasta do TeX portátil, a pasta dois níveis acima de $1 (ou $2).
reparar_atalhos() {
  local f alvo raiz dir
  raiz=$(cd "${2:-$1/../..}" 2>/dev/null && pwd -P) || return 0
  for f in "$1"/*; do
    [ -f "$f" ] && [ ! -L "$f" ] && [ "$(wc -c <"$f")" -le 200 ] && [ "$(wc -l <"$f")" -le 1 ] || continue
    alvo=$(cat "$f")
    case "$alvo" in "" | /* | *[[:space:]]*) continue ;; esac
    dir=$(cd "$(dirname -- "$f")/$(dirname -- "$alvo")" 2>/dev/null && pwd -P) || continue
    case "$dir/" in "$raiz"/*) ;; *) continue ;; esac
    case "$(basename -- "$alvo")" in . | ..) continue ;; esac
    [ -f "$dir/$(basename -- "$alvo")" ] && [ ! "$dir/$(basename -- "$alvo")" -ef "$f" ] || continue
    # O link nasce com outro nome e só então troca o arquivo: se a criação falhar, nada se perde.
    if ! { ln -s -- "$alvo" "$f.novo" && mv -f "$f.novo" "$f"; } 2>/dev/null; then
      rm -f "$f.novo"
      echo "Esta pasta está num lugar que não aceita atalhos, e o TeX portátil precisa deles."
      echo "Extraia o pacote de novo no disco do computador (por exemplo, na pasta Documentos) ou com outro programa de extração."
      return 1
    fi
  done
}

#!/usr/bin/env bash
# Motor e caso lado a lado: monta uma pasta de caso fictícia ao lado do motor (pasta do pacote) e compila
# pelo atalho do caso. Confere que só geradas/ recebe arquivos (NN_tipo_numero.pdf, sem nomes de pessoas),
# que um sentinela em assinadas/ fica intacto, os avisos de motor ausente e de versão diferente, e que o
# fluxo antigo (dentro da pasta do motor) continua valendo.
# Uso: bash tests/caso-lado-a-lado.sh <pasta-do-motor>   (a pasta do motor precisa se chamar sindicanciaEB)
set -euo pipefail
motor=$(cd "$1" && pwd)
mae=$(dirname "$motor")
caso="$mae/sd-teste"
rm -rf "$caso" "$mae/sd-sem-motor"
mkdir -p "$caso"/{entrada,geradas,assinadas}
cp -r "$motor/main.tex" "$motor/dados" "$motor/documentos" "$caso/entrada/"
printf '{ "versaoMotor": "0.0.0-outra" }\n' >"$caso/caso.json"
printf 'sentinela\n' >"$caso/assinadas/01_capa.pdf"
sentinela=$(cksum <"$caso/assinadas/01_capa.pdf")
cp "$caso/assinadas/01_capa.pdf" "$caso/assinadas/.guardado"
atalho() { # roda o atalho do caso conforme o sistema
  case "$(uname -s)" in
    MINGW* | MSYS* | CYGWIN*) (cd "$1" && cmd //c "$(cygpath -w "$1/compilar.bat")") ;;
    Darwin) bash "$1/compilar.command" ;;
    *) bash "$1/compilar.sh" ;;
  esac
}
cp "$motor"/caso/compilar.* "$caso/"
chmod +x "$caso/compilar.sh" "$caso/compilar.command"

atalho "$caso" >"$mae/caso-console.txt" 2>&1 || { cat "$mae/caso-console.txt"; echo "::error ::O atalho do caso não compilou."; exit 1; }
grep -qi "vers" "$mae/caso-console.txt" || { echo "::error ::Faltou o aviso de versão diferente do motor."; exit 1; }
for f in main.pdf 01_capa.pdf 02_termo_abertura.pdf; do
  [ -f "$caso/geradas/$f" ] || { echo "::error ::Falta geradas/$f."; exit 1; }
done
[ "$(cksum <"$caso/assinadas/01_capa.pdf")" = "$sentinela" ] && cmp -s "$caso/assinadas/01_capa.pdf" "$caso/assinadas/.guardado" \
  || { echo "::error ::O sentinela de assinadas/ mudou."; exit 1; }
[ "$(ls -A "$caso/assinadas" | wc -l | tr -d ' ')" = 2 ] || { echo "::error ::Apareceu algo em assinadas/."; exit 1; }
[ ! -e "$caso/entrada/main.pdf" ] && [ ! -e "$caso/pecas" ] && [ ! -e "$caso/entrada/pecas" ] \
  || { echo "::error ::A compilação gravou fora de geradas/."; exit 1; }
[ ! -e "$motor/main.pdf" ] && [ ! -e "$motor/pecas" ] || { echo "::error ::A compilação gravou na pasta do motor."; exit 1; }

# Motor ausente: avisa e não cria nada.
mkdir -p "$mae/sd-sem-motor"; cp "$motor"/caso/compilar.* "$mae/sd-sem-motor/"
mv "$motor" "$motor.fora"
if atalho "$mae/sd-sem-motor" >"$mae/caso-console.txt" 2>&1; then mv "$motor.fora" "$motor"; echo "::error ::O atalho aceitou a falta do motor."; exit 1; fi
mv "$motor.fora" "$motor"
grep -qi "motor" "$mae/caso-console.txt" || { cat "$mae/caso-console.txt"; echo "::error ::Faltou o aviso de motor ausente."; exit 1; }
[ ! -e "$mae/sd-sem-motor/geradas" ] || { echo "::error ::Criou geradas/ sem motor."; exit 1; }
rm -rf "$caso" "$mae/sd-sem-motor" "$mae/caso-console.txt"
echo "Motor e caso lado a lado confirmados."

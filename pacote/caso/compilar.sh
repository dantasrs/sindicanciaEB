#!/usr/bin/env bash
# Compila esta sindicância com o motor que está na pasta ao lado (sindicanciaEB).
# Lê de entrada/ e grava só em geradas/; a pasta assinadas/ nunca é tocada.
cd "$(dirname "$0")" || exit 1
pausar() { [ -n "${SEM_ABRIR:-}" ] || read -r -p "Tecle Enter para fechar." _; }
motor=../sindicanciaEB
if [ ! -f "$motor/compilar.sh" ] || [ ! -f "$motor/sindicancia.cls" ]; then
  echo "Não achei o motor (a pasta sindicanciaEB) ao lado desta pasta."
  echo "Extraia o pacote do programa na mesma pasta onde está esta sindicância e tente de novo."
  pausar; exit 1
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

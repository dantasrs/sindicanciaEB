#!/usr/bin/env bash
# Ativa a capa e o termo de abertura no main.tex de um pacote do usuário, com placeholders permitidos.
# Uso: bash tests/ativar-capa-termo.sh <pasta-do-pacote>/main.tex   (sed -E e -i.orig: roda no GNU e no macOS)
sed -E -i.orig -e 's/^\\documentclass\{sindicancia\}/\\documentclass[permitir-placeholders]{sindicancia}/' \
  -e 's/^% (\\input\{dados\/dados-anexo-[cd]-(capa|termo-abertura)\.tex\})/\1/' \
  -e 's/^% (\\GerarDocumento\{(capa|termo-abertura)\})/\1/' "$1" && rm -f "$1.orig"

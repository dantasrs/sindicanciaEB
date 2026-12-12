# ADR 0010 — Separação motor/caso e intocabilidade das assinadas

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 12/12/2026
- **Status:** aceito
- **Issue:** #93 (spec #86)

## Contexto

Motor (classe, modelos, TeX portátil, assistente) e sindicância (dados, juntadas, PDFs) viviam na mesma pasta, e cada compilação regravava `main.pdf` e `pecas/` ali. Quem já imprimiu e assinou peças corria o risco de misturá-las com as geradas.

## Decisão

1. **Duas pastas irmãs.** O motor é o pacote da release (pasta `sindicanciaEB`, trocada a cada versão). Cada sindicância é uma pasta ao lado, com `entrada/` (`main.tex`, `dados/`, `documentos/` com as juntadas), `geradas/` e `assinadas/`.
2. **Atalho dentro do caso.** `compilar.bat`, `compilar.command` e `compilar.sh` (modelos em `caso/` do pacote) procuram o motor em `../sindicanciaEB` e chamam o `compilar` dele com `--caso <pasta>`. O motor compila em `entrada/` com a classe e os modelos dele no caminho de busca (`TEXINPUTS`, `LUAINPUTS`) e grava só em `geradas/`.
3. **Assinadas intocáveis.** Nem a compilação nem a separação de peças criam, alteram ou apagam nada em `assinadas/`; `separar-pecas.lua` recusa uma pasta de saída com esse nome. Em `geradas/` o script só apaga os PDFs que ele mesmo registrou (`.registro`).
4. **Nome das peças.** Em `geradas/`, `NN_tipo[_numero].pdf` (ordem no `main.pdf`, modelo com `_`, número do DIEx/ofício quando existir). Nunca nome de pessoas.
5. **Versão.** O pacote leva `VERSAO.txt` (da tag; `VERSAO_MOTOR` no CI). O atalho compara com `versaoMotor` do `caso.json` e, se diferir, avisa e continua. Motor ausente: avisa e não cria nada.
6. **Compatibilidade.** Sem `--caso`, o fluxo antigo (tudo na pasta do motor, saída em `pecas/`) não muda.

## Consequências

Trocar o motor é trocar a pasta, sem mexer nos casos. O motor continua sem conhecer nomes de pessoas do caso.

Nota (revisão v3.1.0): o aviso de peça assinada vale por tipo de peça, não por repetição: o nome em `assinadas/` traz o número do DIEx/ofício, não o da testemunha 1 ou 2, e não permite distingui-las.

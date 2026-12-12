# ADR 0011 — Arquivo do caso, e não planilha nem programa com interface gráfica

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 12/12/2026
- **Status:** aceito
- **Issue:** #94 (spec #86)

## Contexto

O salvamento automático (ADR 0007) guarda o caso só no navegador e só neste computador. Para guardar um caso por semanas, levá-lo a outro computador ou passá-lo a outra pessoa, o usuário precisa de um arquivo que o assistente baixe e abra em qualquer navegador, sem instalar nada.

## Decisão

O **arquivo do caso** é um arquivo de texto estruturado, com o mesmo formato do salvamento automático, mais a versão do assistente que o gravou. Leva o estado inteiro: dados do caso, marcos, respostas, peças feitas, peça escolhida e a tela em que o usuário parou. A numeração por série não é gravada à parte: é derivada das respostas, e por isso continua de onde parou. Abrir o arquivo devolve exatamente o mesmo estado. O arquivo se chama `caso-sindicancia.caso`; arquivos antigos de cópia de segurança (sem versão do assistente) continuam abrindo. A tela nunca mostra o formato interno.

## Alternativas rejeitadas

- **Planilha (Excel, LibreOffice).** O usuário poderia editar à mão e quebrar o estado sem perceber (células fora do lugar, números convertidos em datas, zeros à esquerda perdidos, como em "007/2026"). O texto livre das respostas, com parágrafos e listas, não cabe bem em células. Exigiria um programa instalado e uma biblioteca para ler e gravar o formato, o que contraria o pacote portátil e a política de segurança que impede qualquer biblioteca de rede.
- **Programa com interface gráfica próprio.** Exigiria instalar e assinar um executável por sistema, o que costuma ser bloqueado nas OM, e reescrever o assistente que já roda em qualquer navegador. Também ampliaria a superfície de manutenção e de segurança.

## Consequências

- Nada sai do computador: o arquivo é baixado e aberto pelo próprio usuário, sem rede.
- O arquivo do caso é dado pessoal em repouso e não é criptografado; o usuário deve guardá-lo e descartá-lo conforme a política da OM.
- Os PDFs anexados às juntadas não vão no arquivo; devem ser anexados de novo.
- A versão do assistente gravada no arquivo permite, em versão futura, migrar ou avisar sobre arquivos de versões diferentes. Hoje ela é só registrada.

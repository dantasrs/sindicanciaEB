# ADR 0008 — Reaproveitamento de respostas entre peças

- **Data:** 11/12/2026
- **Status:** aceito
- **Issue:** #74 (spec #63)

## Decisão

1. `AssistenteMotor.reaproveitar(campo, respostas, caso)` (sem DOM, testado em `tests/assistente.test.js`) devolve `{ valor, origem }` ou `null`. Vale só para campos curtos (texto, escolha, hora) ainda sem resposta; a origem é a resposta do mesmo comando na peça mais adiante no rito (ordem das telas do caso, como na numeração) que já tenha resposta. A ordem de gravação das chaves em `respostas` não conta: corrigir uma resposta não a move.
2. Nunca reaproveita datas, campos `*Numero`, textos longos, listas, perguntas, campos de vários argumentos nem dados da pessoa ouvida (`testemunha*`, `inquiricaoTestemunha*`, `comparecimentoTestemunha*`). Os dados da pessoa ouvida nunca são reaproveitados, por decisão do mantenedor.
3. Peça repetida (testemunha, juntada, despacho, comparecimento) nunca é origem: a testemunha 2 não herda da 1. Ela pode receber de peça única (ex.: local da inquirição).
4. **Sugerido x respondido:** a sugestão nunca entra em `respostas` por conta do motor. A tela a mostra preenchida, com o aviso da peça de origem, e só a grava se o usuário avançar (botão ou Enter) ou editar o campo. Voltar, pular ou gerar sem avançar não grava. Por isso `gerar()` e o rascunho (versão 1) não mudam, e mudar um valor depois não altera peças já respondidas (a sugestão só existe para campo sem resposta).

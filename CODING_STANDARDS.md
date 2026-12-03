# Padrões de código

Lido na revisão. As regras mecânicas já são checadas por `tests/rodar.sh`; aqui ficam as que pedem
julgamento.

1. **Só dados fictícios no repositório.** Exemplos, testes, placeholders e textos de ajuda usam nomes,
   OMs, documentos e números inventados (`Batalhão de Exemplo`, `FULANO DE TAL`). Nome de OM real,
   militar real ou dado pessoal é bloqueante (`docs/REVISAO-JURIDICA-LGPD.md`).
2. **Português correto.** Textos, comentários, manual e mensagens ao usuário em português com acentos.
   Exceção: mensagens de `\ClassError`/`\ClassWarning` sem acentos.
3. **Fidelidade à norma.** Regra nova cita o artigo da EB10-IG-09.001 ou da EB10-IG-13.002; decisão que
   interpreta a norma vira ADR em `docs/adr/` e usa o vocabulário de `docs/GLOSSARIO.md`.
4. **Recurso novo tem teste no `tests/rodar.sh`:** cenário que compila, teste negativo que confirma a
   rejeição, ou autoteste em Node/texlua.
5. **Lógica Lua em arquivo `.lua`**, não dentro de `.tex`/`.cls` (`docs/agents/armadilhas.md`).
6. **Documentação acompanha a mudança.** Comando ou peça nova aparece no manual e, se mudar o uso, no
   README e no CHANGELOG ("Não lançado").

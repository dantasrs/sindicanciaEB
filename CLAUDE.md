# sindicanciaEB

- **Testes:** `bash tests/rodar.sh` (ou `node` / `latex`), na raiz. É o mesmo script do CI; teste novo entra nele.
- **Armadilhas:** antes de mexer em `.cls`, `modelos/`, `dados/`, manual ou CI, leia `docs/agents/armadilhas.md`.
- **Imagens das telas:** mexeu em qualquer arquivo do assistente (`ferramentas/assistente.html` ou um `<script src>` dele)? Rode `bash ferramentas/capturar-telas.sh` e commite `doc/imagens/`. É critério de aceitação de todo ticket que toque o assistente; `tests/documentacao.test.js` falha sem isso.
- **PRs:** o mantenedor pode mesclar a qualquer momento; o agente só mescla com o CI verde e depois de pedir e receber aprovação na conversa, PR a PR. Antes de rebasear ou enviar uma branch, rode `git fetch` e `gh pr view <n>`.

## Agent skills

### Issue tracker

Issues no GitHub (dantasrs/sindicanciaEB), via `gh`. Ver `docs/agents/issue-tracker.md`.

### Triage labels

Os cinco rótulos padrão (needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix). Ver `docs/agents/triage-labels.md`.

### Domain docs

Contexto único: `docs/GLOSSARIO.md` e `docs/adr/`. Ver `docs/agents/domain.md`.

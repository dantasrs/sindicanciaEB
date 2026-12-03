# sindicanciaEB

- **Testes:** `bash tests/rodar.sh` (ou `node` / `latex`), na raiz. É o mesmo script do CI; teste novo entra nele.
- **Armadilhas:** antes de mexer em `.cls`, `modelos/`, `dados/`, manual ou CI, leia `docs/agents/armadilhas.md`.
- **PRs:** o mantenedor mescla a qualquer momento. Antes de rebasear ou enviar uma branch, rode `git fetch` e `gh pr view <n>`.

## Agent skills

### Issue tracker

Issues no GitHub (dantasrs/sindicanciaEB), via `gh`. Ver `docs/agents/issue-tracker.md`.

### Triage labels

Os cinco rótulos padrão (needs-triage, needs-info, ready-for-agent, ready-for-human, wontfix). Ver `docs/agents/triage-labels.md`.

### Domain docs

Contexto único: `docs/GLOSSARIO.md` e `docs/adr/`. Ver `docs/agents/domain.md`.

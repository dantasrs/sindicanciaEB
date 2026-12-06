# Issue tracker: GitHub

As issues e especificações deste repositório ficam no GitHub Issues (`dantasrs/sindicanciaEB`). Use o `gh` em todas as operações.

## Convenções

- **Criar uma issue:** `gh issue create --title "..." --body "..."`. Use heredoc para corpo com várias linhas.
- **Ler uma issue:** `gh issue view <número> --json number,title,body,labels,comments`.
- **Listar issues:** `gh issue list --state open --json number,title,body,labels,comments --jq '[.[] | {number, title, body, labels: [.labels[].name], comments: [.comments[].body]}]'`, com os filtros `--label` e `--state` adequados.
- **Sub-issue de uma issue-mãe:** `gh issue create --parent <mãe> ...` ou, depois, `gh issue edit <mãe> --add-sub-issue <filha>` (`gh` 2.94+). Com `gh` mais antigo: `gh api --method POST repos/<dono>/<repo>/issues/<mãe>/sub_issues -F sub_issue_id=<id-numérico-da-filha>` (id do banco, como em **Bloqueio** abaixo). Sem sub-issues, ponha `Part of #<mãe>` no início do corpo da filha.
- **Comentar:** `gh issue comment <número> --body "..."`
- **Aplicar ou remover rótulos:** `gh issue edit <número> --add-label "..."` / `--remove-label "..."`
- **Fechar:** `gh issue close <número> --comment "..."`

O `gh` descobre o repositório pelo `git remote -v` quando roda dentro do clone.

## Convenções do projeto

- Uma issue por achado de conformidade, com rótulo de tema (`conformidade` ou `lgpd`) e de severidade (`crítico`, `médio` ou `menor`). O que fica para depois recebe `backlog`.
- Os PRs citam a issue com `Closes #<n>`. O agente pode mesclar, mas só com o CI verde e depois de perguntar ao mantenedor na conversa e ele aprovar aquele PR.
- Nunca ponha dados reais (nomes, CPF, depoimentos) em issues: o repositório é público.

## PRs como fonte de pedidos

**PRs como fonte de pedidos: não.** _(Mude para `sim` se este repositório tratar PRs externos como pedidos de funcionalidade; o `/triage` lê esta marcação.)_

Com `sim`, os PRs passam pelos mesmos rótulos e estados das issues, com os equivalentes `gh pr`:

- **Ler um PR:** `gh pr view <número> --comments` e `gh pr diff <número>`.
- **Listar PRs externos para triagem:** `gh api --paginate 'repos/{owner}/{repo}/pulls?state=open' --jq '.[] | select(.author_association | IN("OWNER","MEMBER","COLLABORATOR") | not) | {number, title, author: .user.login, author_association, labels: [.labels[].name]}'`.
- **Comentar, rotular e fechar:** `gh pr comment`, `gh pr edit --add-label`/`--remove-label`, `gh pr close`.

Issues e PRs compartilham a numeração, então `#42` pode ser qualquer um dos dois: tente `gh pr view 42` e, se falhar, `gh issue view 42`.

## Quando uma skill disser "publicar no issue tracker"

Crie uma issue no GitHub.

## Quando uma skill disser "buscar o ticket"

Leia como em **Ler uma issue**.

## Operações de wayfinding

Usadas pelo `/wayfinder`. O **mapa** é uma issue única, e os tickets são issues **filhas**.

- **Mapa:** uma issue com o rótulo `wayfinder:map`, com o corpo Notes / Decisions-so-far / Fog. `gh issue create --label wayfinder:map`.
- **Ticket filho:** issue ligada ao mapa como sub-issue (ver **Sub-issue** acima). Sem sub-issues, liste a filha numa task list no corpo do mapa e ponha `Part of #<mapa>` no início do corpo da filha. Rótulos: `wayfinder:<tipo>` (`research`/`prototype`/`grilling`/`task`). Ao ser assumido, o ticket recebe como responsável quem conduz o trabalho.
- **Bloqueio:** use as **dependências nativas** do GitHub. Para criar: `gh api --method POST repos/<dono>/<repo>/issues/<filha>/dependencies/blocked_by -F issue_id=<id-numérico-do-bloqueador>`, em que o id é o do banco (`gh api repos/<dono>/<repo>/issues/<n> --jq .id`), não o `#número` nem o `node_id`. O GitHub informa `issue_dependencies_summary.blocked_by` (só bloqueadores abertos). Sem dependências, use a linha `Blocked by: #<n>, #<n>` no início do corpo da filha. O ticket fica desbloqueado quando todos os bloqueadores estão fechados.
- **Fronteira:** liste as filhas abertas do mapa e descarte as que têm bloqueador aberto ou responsável; vale a primeira na ordem do mapa.
- **Assumir:** `gh issue edit <n> --add-assignee @me`, a primeira gravação da sessão.
- **Resolver:** `gh issue comment <n> --body "<resposta>"`, depois `gh issue close <n>`, e acrescente um ponteiro (resumo e link) em Decisions-so-far do mapa.

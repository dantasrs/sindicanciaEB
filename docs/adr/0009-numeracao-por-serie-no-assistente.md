# ADR 0009 — Numeração por série no assistente

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 11/12/2026
- **Status:** aceito
- **Issue:** #76 (spec #63)

## Contexto

A classe já tem um contador manual de "próximo número": `\proximoDiex` e `\proximoOficio`, definidos em `dados/controle-expedientes.tex`. Quando o campo de número de um DIEx ou ofício fica em branco, `\getDiexNumero` e afins (e a validação `\CampoObrigatorioRawOuProximoDiex`) usam esse valor. `\registroDiex` e `\registroOficio` são só histórico, sem efeito. Nada avança o contador sozinho, e carta precatória, portaria e as demais séries não têm contador.

Modelos que já saem como DIEx: comparecimento (sindicado e testemunha), remessa, substituição de sindicante, prorrogação, vista para alegações, notificações e carta precatória (série própria, por decisão do spec). Saem como ofício: `oficio`. A certidão não tem número próprio: cita o do DIEx ou ofício que abriu o prazo, e por isso fica fora das séries.

## Decisão

1. **Nenhum segundo mecanismo na classe.** O assistente sugere o número como valor inicial do campo; em branco, a classe continua usando o contador manual.
2. **Registro derivado das respostas.** Em `ferramentas/assistente-motor.js`, `numeracao()` percorre as telas na ordem e guarda o último número respondido de cada série. Como as respostas já vão no rascunho (versão 1, sem mudança de formato), na cópia de segurança e no salvamento automático, o registro é por sindicância e rascunhos antigos continuam abrindo e ganham sugestões.
3. **Formato do anterior:** soma 1 ao primeiro grupo de dígitos, mantendo zeros à esquerda, prefixo e sufixo. Sem reinício na virada do ano. Texto sem dígitos não gera sugestão.
4. **Séries:** DIEx, Ofício, Carta precatória, Portaria e Documento (Notificação do Débito e informação do parcelamento). O mapa campo → série é `SERIE_DO_CAMPO`; a série das notificações (DIEx ou Ofício) vem da resposta de cada notificação (#79), por isso `serieDoCampo(nome, respostas, chave)` recebe as respostas e a chave da peça.
5. **Certidão fora das séries:** por decisão do mantenedor, a certidão não entra nas séries. Ela não tem número próprio; só cita o do DIEx/ofício que abriu o prazo.
5. O campo continua texto livre; o usuário pode digitar outro número, e a série segue o digitado.

Nota (v3.1.0): a "cópia de segurança" passou a se chamar "arquivo do caso" (ADR 0011).

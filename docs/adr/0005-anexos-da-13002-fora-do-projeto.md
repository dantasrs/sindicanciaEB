# ADR 0005 — Anexos da EB10-IG-13.002 fora do projeto

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 03/12/2026
- **Status:** aceito
- **Issue:** #7 (complemento)

## Contexto

O ADR 0004 implementou os Anexos B a H da EB10-IG-13.002. Faltavam os Anexos A e I a M, e era preciso decidir quais deles são peças da sindicância.

| Anexo | Documento | Quem elabora | Momento |
|---|---|---|---|
| A | Termo Circunstanciado Administrativo (TCAdm) | encarregado do TCAdm (arts. 16 a 23) | substitui a sindicância nos danos simples |
| I | Requerimento de parcelamento da dívida | responsável | depois da solução (art. 13, III; art. 35, § 4º) |
| J | Informação e decisão sobre o parcelamento | Cmt, Ch ou Dir OM | depois do requerimento (art. 13, IV; art. 35, § 5º) |
| K | Ficha Simplificada de Análise | CGCFEx | controle posterior (art. 29) |
| L | Análise de Justificativas | CGCFEx | controle posterior (art. 33) |
| M | Autorização para arquivamento de processos prescritos | OM | anos depois da notificação (art. 61, § 5º) |

## Decisão

1. **I e J entram** como modelos `requerimento-parcelamento` e `decisao-parcelamento`, aceitos só com `\danoErario{sim}`. São juntadas obrigatórias aos autos da sindicância (art. 13). A classe valida o limite de sessenta parcelas (art. 35, § 5º, III).
2. **A fica fora.** O TCAdm é outro procedimento, com encarregado, prazos (cinco dias úteis) e parecer próprios. Só cabe quando não há dúvida sobre a conduta do responsável e, se faltar algum requisito, o dano passa a ser apurado por sindicância (art. 16, parágrafo único). Suportá-lo exigiria um segundo estado de procedimento na classe. Se houver demanda, merece uma fase própria.
3. **K e L ficam fora.** São documentos do órgão de controle (CGCFEx), não da OM que conduz a sindicância.
4. **M fica fora.** É um ato de gestão da dívida, praticado depois de esgotada a cobrança, fora dos autos da sindicância.

## Consequências

- O ciclo da sindicância de dano ao erário fica completo: apuração, solução, notificação, reconhecimento da dívida e parcelamento.
- Os arts. 9º e 10 (boa-fé, prazo de cinco anos, responsabilidade subsidiária) dependem de prova e de juízo do caso. Viram uma lista de conferência humana no manual e no mapa de conformidade, sem validação automática.

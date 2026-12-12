# ADR 0001 — Termo inicial do prazo da sindicância

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 02/12/2026
- **Status:** aceito
- **Issues:** #8, #9

## Contexto

As EB10-IG-09.001 (2ª ed., 2024) se contradizem sobre o início do prazo de trinta dias corridos:

- **Art. 30, parágrafo único:** "O dia do início da sindicância será a data de recebimento da portaria pelo sindicante."
- **Anexos A e B (portarias):** "devendo os trabalhos ser concluídos no prazo de trinta dias corridos a contar do primeiro dia útil do recebimento desta."

Até a versão 2.0.0 o modelo usava um texto neutro ("observado o termo inicial aplicável à data de recebimento desta portaria"), que não dizia ao sindicante quando o prazo começa.

## Decisão

As portarias dos Anexos A e B reproduzem o texto dos anexos: o prazo conta **a partir do primeiro dia útil do recebimento**.

## Consequências

- A portaria impressa fica idêntica ao modelo oficial que a autoridade instauradora assina.
- A classe não calcula o vencimento a partir da data de recebimento (`\dataRecebimentoPortariaISO` serve para cronologia, não para contar o prazo). Os prazos continuam registrados manualmente com `\registrarPrazo`. Quem registrar o vencimento deve usar o mesmo termo inicial da portaria.
- Se uma nova edição da norma ou uma orientação da Seção de Apoio Jurídico resolver a divergência em favor do art. 30, este ADR deve ser revisto junto com os dois modelos.

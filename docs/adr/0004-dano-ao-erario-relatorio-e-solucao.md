# ADR 0004 — Relatório e solução em sindicância de dano ao erário

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 02/12/2026
- **Status:** aceito
- **Issue:** #7

## Contexto

A EB10-IG-13.002 (Portaria C Ex nº 2.730/2026) torna a sindicância das EB10-IG-09.001 o processo padrão para apurar e ressarcir dano ao erário (art. 5º, § 1º). Ela traz modelos próprios de relatório (Anexo C) e de solução (Anexo G), que se sobrepõem aos Anexos W e Z da 09.001.

Comparação dos textos:

- **Anexo C × Anexo W:** as mesmas quatro partes (introdução, diligências, parte expositiva e parte conclusiva). O Anexo C só acrescenta as manifestações que o art. 8º exige, conforme o tipo de dano: viatura, prejuízo imputado à União, material ou instalações, pagamento indevido de pessoal e itens comuns a todos os casos.
- **Anexo G × Anexo Z:** a estrutura "resolvo... / determino..." é a mesma. O Anexo G imputa o dano a um responsável com enquadramento legal e determina as medidas de ressarcimento: Termo de Reconhecimento de Dívida, Demonstrativo do Débito, Notificação do Débito com prazos de quinze e dez dias, elisão do dano e registro no sistema de acompanhamento.

## Decisão

1. **Relatório:** continua no modelo `relatorio` (Anexo W). Com `\danoErario{sim}`, ele acrescenta o quadro "Manifestações obrigatórias (EB10-IG-13.002, art. 8º)". A classe exige o campo de cada manifestação aplicável ao `\tipoDano` e confere se a Matriz, a Ficha, o Demonstrativo e a referência ao SIAFI foram juntados (art. 7º).
2. **Solução:** com `\danoErario{sim}`, a classe recusa `solucao-sindicancia` (Anexo Z) e exige `solucao-dano-erario` (Anexo G). Os textos dos dois anexos divergem nas medidas, e só o Anexo G cumpre o rito de ressarcimento.
3. Os Anexos B, D, E, F e H da 13.002 viram modelos próprios, aceitos somente com `\danoErario{sim}`.

## Consequências

- Não existe um segundo modelo de relatório para manter. A regra do art. 8º fica verificável na compilação.
- A redação das manifestações é livre (ADR 0002). Só a presença de cada uma é validada.
- Um responsável por vez: na responsabilidade solidária, os Anexos B, D, E, F e H são gerados uma vez para cada agente.
- Os Anexos A e I a M da 13.002 (TCAdm, IPM, parcelamento e outros) ficam no backlog.

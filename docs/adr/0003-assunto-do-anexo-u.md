# ADR 0003 — Assunto do Anexo U (vista para alegações finais)

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 02/12/2026
- **Status:** aceito
- **Issue:** #13

## Contexto

O Anexo U das EB10-IG-09.001 traz:

```
Assunto: inquirição de testemunha (OU OFENDIDO OU SINDICADO)
Anexo: vista e apresentação de defesa.
```

O documento notifica o sindicado para vista dos autos e alegações finais (art. 33, § 2º). "Inquirição de testemunha" é o assunto do Anexo O (carta precatória), e "vista e apresentação de defesa" descreve o próprio ato, não um anexo.

## Decisão

O modelo usa `Assunto: vista e apresentação de defesa` e não imprime a linha `Anexo:`. A redação do Anexo U é tratada como erro de cópia da norma.

## Consequências

- O documento impresso descreve corretamente o ato.
- Se uma nova edição da norma corrigir o anexo de outra forma, o modelo deve acompanhar.

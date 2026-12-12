# ADR 0002 — Texto exemplificativo e conteúdo obrigatório

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 02/12/2026
- **Status:** aceito

## Contexto

O art. 43 das EB10-IG-09.001 diz que integram as IG "os modelos exemplificativos anexos, que deverão ser adaptados conforme cada caso". Os anexos misturam dois tipos de texto:

- **redação exemplificativa:** as alternativas "ou" do Anexo H (despachos), as conclusões possíveis do Anexo W (relatório), os fundamentos e as medidas do Anexo Z (solução);
- **conteúdo que a norma exige no ato:** o rol de direitos e o prazo de defesa prévia na notificação (art. 33, § 1º), o alerta do art. 346 do CPM à testemunha compromissada, o prazo de alegações finais (art. 33, § 2º).

Na revisão de 02/12/2026, a pergunta "o modelo LaTeX segue o anexo?" precisou de um critério para não tratar como erro toda diferença de redação.

## Decisão

1. A redação exemplificativa dos anexos **não é taxativa**. O projeto a cobre com os modos `adaptado` e `personalizado` e com seções livres nos arquivos de `dados/`.
2. O **conteúdo obrigatório** tem de estar no modo `padrao` e, quando for objetivo (prazo, número, ordem), deve ser validado pela classe.
3. Uma diferença entre o modelo e o anexo só é achado de conformidade quando:
   - falta conteúdo obrigatório no modo `padrao`; ou
   - um trecho exemplificativo ficou preso no modelo, sem alternativa.

## Consequências

- O modo `personalizado` pode omitir conteúdo obrigatório. A responsabilidade passa a ser de quem escreve o texto integral, e a documentação deve dizer isso.
- Frases que dependem do caso ("Dada a palavra ao sindicado...") continuam condicionais ao preenchimento do campo (#12).
- Cada nova regra objetiva da norma ganha um teste negativo em `tests/falha-*.tex`.

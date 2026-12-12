# Conformidade com a EB10-IG-09.001

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

Este documento descreve como o projeto representa as situações identificadas na Portaria C Ex nº 2.394/2024 e nas EB10-IG-09.001 (2ª edição, 2024). Ele é um mapa técnico de aplicabilidade, não um parecer jurídico.

## Regime atendido

A versão atual aceita portarias publicadas a partir de 1º de janeiro de 2025. A classe rejeita datas anteriores para impedir o uso involuntário do novo conjunto de regras em procedimentos submetidos ao regime precedente.

## Estado formal da sindicância

O estado possui seis dimensões:

| Dimensão | Valores ou registro |
|---|---|
| Rito | `sumario` ou `ordinario` |
| Natureza | `investigatoria` ou `processual` |
| Parte principal | `nenhuma`, `interessado` ou `sindicado` |
| Classificação | `ostensiva` ou `sigilosa` |
| Regime temporal | publicação e recebimento da portaria |
| Histórico | data, tipo, estado anterior, estado novo e fundamento |

Uma apuração pode começar sem sindicado. Nessa fase, use natureza investigatória e parte principal `nenhuma` ou `interessado`. Os documentos de contraditório ficam bloqueados.

Se surgirem elementos de responsabilidade individual, preencha o sindicado e execute `\converterParaProcessual{data}{fundamento}`. A transição fica registrada e libera as peças processuais.

No rito sumário, a mudança para o ordinário pode ser registrada tecnicamente com `\converterRitoParaOrdinario{data}{fundamento}`. O Anexo AA correspondente é de competência da Seção de Apoio Jurídico e permanece no projeto apenas como referência.

## Aplicabilidade das peças

| Grupo | Condição principal |
|---|---|
| Anexos A, B, Z e AA | Referência da Seção de Apoio Jurídico; não são elaborados pelo sindicante |
| Capa, abertura, juntada, despacho, testemunhas, acareação, relatório, encerramento e remessa | Podem ser usados sem sindicado, conforme os fatos e o rito |
| Notificações I, J e K | Natureza processual e sindicado identificado |
| Comparecimento e inquirição de sindicado | Natureza processual e sindicado identificado |
| Vista para alegações finais | Natureza processual e sindicado identificado |
| Consentimento médico do sindicado | Natureza processual e titular identificado; conferir a base legal concreta |
| Anexo B | Somente quando a instauração decorrer de denúncia anônima nas condições normativas |
| Anexo AA | Somente após mudança registrada do rito sumário para o ordinário |
| Relatório complementar | Somente quando houver determinação de diligências complementares |

## Foliação

A caixa `Fl. ____` é sempre manual. Ela não aparece na capa, inicia no termo de abertura e deixa de aparecer a partir do DIEx de remessa. Os anexos de competência da Seção de Apoio Jurídico também ficam fora dessa numeração do sindicante.

## Regras automatizadas

O projeto verifica:

- data específica e chave cronológica de cada ato;
- compatibilidade do documento com o estado processual;
- fundamento e autoridade da classificação sigilosa;
- limite declarado de testemunhas por parte;
- modalidade presencial, videoconferência, telepresencial ou carta precatória;
- referência à regulamentação do ato remoto;
- horário, duração, pausa ou continuação da inquirição;
- responsável legal de sindicado menor;
- duas testemunhas para assinatura a rogo;
- fatos específicos, forma de ciência e antecedência declarada das notificações;
- finalidade e prioridade dos expedientes;
- quesitos da defesa e notificação na carta precatória processual;
- antecedência mínima declarada de 48 horas para prorrogação;
- prorrogação de até vinte dias corridos (arts. 30 e 31);
- prioridade urgente ou urgentíssima no rito sumário (art. 28, VI);
- notificação por intermédio do comandante quando o sindicado é de outra OM (art. 32, § 2º);
- prazo de alegações finais de cinco dias corridos (art. 33, § 2º);
- grau e precedência do sindicante sobre o sindicado (art. 7º);
- ordem de oitiva: denunciante primeiro e testemunhas do denunciante antes das do sindicado (arts. 8º e 18);
- total real de folhas informado na remessa, sem numeração automática pelo LaTeX;
- publicação, notificados e prazo recursal na solução.

## Controles que dependem de conferência humana

O LaTeX não consegue confirmar sozinho:

- veracidade, suficiência e pertinência das provas;
- dias de expediente, feriados e suspensões de prazo;
- prazos da autoridade instauradora: solução em dez dias úteis após o recebimento dos autos e diligências complementares de até vinte dias corridos, prorrogáveis por decisão fundamentada (art. 34). Registre-os com `\registrarPrazo`;
- entrega real, identidade de quem recebeu e validade da ciência;
- fundamento jurídico concreto do sigilo ou do tratamento de dados;
- vigência e redação atual de normas externas;
- competência da autoridade e regularidade material da decisão;
- correspondência entre o número de folhas informado e os autos físicos ou digitais.

## Participantes, recursos e normas externas

Registre pessoas com `\registrarParticipante{id}{papel}{nome}{qualificacao}{vinculo}{observacoes}`. O identificador permite que um futuro formulário reutilize a mesma pessoa em diferentes atos sem confundir seu papel processual.

Recursos efetivamente interpostos podem ser anotados com `\registrarRecurso{tipo}{data}{recorrente}{situacao}`. Não registre recurso apenas porque ele é cabível; o cadastro representa ocorrências reais.

Prazos concretos são cadastrados com `\registrarPrazo{ato}{inicio}{vencimento}{criterio}{situacao}`. O registro não calcula feriados nem substitui a conferência dos marcos.

Use `\registrarDependenciaNormativa{norma}{tema}{observacao}` para manter explícitas as regras externas incidentes. O arquivo geral traz lembretes sobre processo penal militar, acesso à informação, proteção de dados e atos remotos. Substitua descrições genéricas pela identificação exata do ato vigente no caso concreto.

## Revisão de conformidade de 02/12/2026

A revisão comparou cada anexo de `bases/` com o modelo LaTeX correspondente e depois as regras do corpo da norma com as validações. Os critérios estão no [ADR 0002](adr/0002-texto-exemplificativo-e-conteudo-obrigatorio.md). As interpretações de pontos ambíguos da norma estão em [`docs/adr/`](adr/), e os termos, no [glossário](GLOSSARIO.md).

| Situação | Issues |
|---|---|
| Corrigidas | #5, #6, #8 a #11, #13, #14, #18, #19, #24 a #27, #29 |
| Encerradas sem alteração | #12, #15, #16 |
| Abertas | nenhuma |
| Backlog | formulário de preenchimento; Anexos A e I a M da EB10-IG-13.002 |

Rótulos no GitHub: `conformidade` ou `lgpd`, mais a severidade `crítico`, `médio` ou `menor`.

## Norma correlata: EB10-IG-13.002

A Portaria C Ex nº 2.730, de 14/09/2026, aprovou as Instruções Gerais para a Apuração de Irregularidades Administrativas (EB10-IG-13.002), em `bases/`. Pelo art. 5º, § 1º, a sindicância das EB10-IG-09.001 é o processo padrão para apuração e ressarcimento de dano ao erário. Nesses casos, a 13.002 acrescenta juntadas obrigatórias (art. 7º: Anexos D, E e F e tela do SIAFI), manifestações obrigatórias no relatório (art. 8º) e modelos próprios de relatório, solução e notificação do débito. Suporte (#7, ADR 0004), ativado por `\danoErario{sim}` e `\tipoDano{...}`:

| Exigência da 13.002 | Como o projeto cumpre |
|---|---|
| Art. 7º, II a V: Matriz, Ficha, Demonstrativo e tela do SIAFI | Modelos `matriz-responsabilizacao`, `ficha-qualificacao-responsavel` e `demonstrativo-debito`; `\danoErarioSiafi`. O relatório não compila sem eles (a Matriz é dispensada quando o prejuízo é imputado à União). |
| Art. 8º, I a V: manifestações no relatório (Anexo C) | Quadro no `relatorio`; campos `\manifestacao...` exigidos conforme o `\tipoDano`. |
| Art. 8º, §§ 2º e 3º: AR, e-mail ou edital no DOU | `\notificacaoCanal{ar\|email\|edital-dou}`, aceitos só em dano ao erário. |
| Anexos B, G e H | Modelos `termo-reconhecimento-divida`, `solucao-dano-erario` (substitui o Anexo Z) e `notificacao-debito`. |
| Art. 13, III e IV; art. 35, §§ 3º a 5º: parcelamento (Anexos I e J) | Modelos `requerimento-parcelamento` e `decisao-parcelamento`; até sessenta parcelas, validado. |
| Anexos A (TCAdm), K, L e M | Fora do projeto (ADR 0005): outro procedimento, documentos do CGCFEx ou ato posterior aos autos. |
| Arts. 9º e 10: pagamento indevido de pessoal | Conferência humana (lista abaixo). O relatório já exige as manifestações do art. 8º, IV. |

**Conferência humana dos arts. 9º e 10 (pagamento indevido de pessoal):**

1. Houve má-fé comprovada do beneficiado? Se sim, a solução determina anular o benefício e ressarcir integralmente (art. 9º, *caput*).
2. Com boa-fé presumida, o benefício é recebido há mais de cinco anos? Então não se exige devolução nem se anula o benefício, salvo nas hipóteses dos incisos I a III do § 1º do art. 9º.
3. Com boa-fé e menos de cinco anos, havia dúvida plausível sobre a norma e interpretação razoável da Administração? Então o beneficiado fica dispensado da devolução (art. 9º, § 3º). Se o pagamento decorreu de erro operacional ou de cálculo, ele deve devolver, salvo se comprovar boa-fé objetiva (§§ 4º e 5º).
4. Não sendo possível alcançar o beneficiado, cabe apurar, em nova sindicância na OM que implantou o benefício, a responsabilidade subsidiária de quem o implantou (art. 10, §§ 1º a 5º). A equipe de exame de pagamento não responde, salvo má-fé (§ 9º).
5. Passaram mais de dez anos entre o primeiro pagamento indevido e a primeira notificação dos agentes, sem má-fé? Então o processo de responsabilidade subsidiária é extinto (art. 10, § 7º). O ressarcimento subsidiário alcança só os cinco anos anteriores à ciência do fato (§ 8º).

## Flexibilidade dos modelos

Os modos `padrao`, `adaptado` e `personalizado` alteram o corpo do documento pelo arquivo de dados. Eles evitam cópias divergentes em `modelos/`, mas não dispensam a conferência de que o texto adaptado preserva os elementos obrigatórios do ato.

## Evidência de teste

A matriz em `tests/` compila cenários positivos com e sem sindicado, conversões, ambos os ritos, sigilo, modalidades especiais de inquirição e flexibilidade textual. Testes negativos devem falhar quando uma regra objetiva é violada. O fluxo de integração contínua executa essa matriz a cada alteração publicada.

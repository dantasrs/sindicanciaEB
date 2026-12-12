# Glossário

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

Termos da EB10-IG-09.001 (2ª ed., 2024) e como o projeto os representa. Os artigos são das EB10-IG-09.001, salvo indicação. Para a regra completa, leia a norma em `bases/`.

## Participantes

| Termo | Definição (norma) | No projeto |
|---|---|---|
| **Autoridade nomeante** (ou instauradora) | Militar competente que instaura a sindicância (art. 6º, I; competência no art. 4º). | `\autoridadeNome`, `\autoridadePosto`, `\autoridadeFuncao`; assina portarias (Anexos A e B) e solução (Anexo Z). |
| **Sindicante** | Encarregado da sindicância (art. 6º, II). Oficial, aspirante a oficial, subtenente ou sargento aperfeiçoado, de maior precedência que o sindicado (art. 7º). | `\sindicanteNome`, `\sindicantePosto`; `\sindicanteAperfeicoamento` (sargento) e `\sindicanteAntiguidade` (mesmo posto). Precedência em `sindicancia-postos.lua`. |
| **Sindicado** | Pessoa envolvida no fato, cujo desfecho pode afetar seus direitos (art. 6º, III). Sua existência torna a sindicância processual (art. 2º, § 1º). | `\sindicadoNome`, `\sindicadoPosto`, `\sindicadoOM`; parte principal `sindicado`. |
| **Nome de guerra** | Parte do nome pela qual o militar é conhecido; campo opcional por papel. | `<papel>NomeGuerra`; `\nomeGuerra{nome}{guerra}` põe a(s) palavra(s) em negrito dentro do nome em caixa alta (palavra inteira, sem diferenciar maiúsculas nem acentos). As assinaturas usam `\get...NomeSimples` (nome inteiro em negrito, sem destaque do nome de guerra). Todo nome de pessoa passa por `\nomePessoa` (caixa alta). |
| **Posto ou graduação em lista** | O assistente oferece o posto como lista (`OPCOES_POSTO`, em `roteiro.js`): o texto gravado é o impresso ("Soldado" grava `Sd EP`, "Recruta" grava `Sd EV`); "Civil (sem posto)" não imprime nada; "Outro (digitar)" aceita texto livre, e posto digitado em caso antigo abre como "Outro". | `sindicancia-postos.lua` reconhece `Sd EP`, `Sd EV`, `Cb EP` e `Cb EV` na precedência (art. 7º). |
| **Interessado** | No rito sumário, pessoa física ou jurídica envolvida diretamente no processo (art. 28, § 1º). | `\interessadoNome`; parte principal `interessado`. |
| **Testemunha** | Quem relata o que sabe sobre o fato (art. 6º, IV). Qualificação no art. 11; compromisso no art. 11, §§ 1º e 2º. | `\testemunhaNome`, `\testemunhaProfissao` etc.; termo do Anexo P. Quem indicou: `\inquiricaoTestemunhaIndicadaPor`. |
| **Denunciante ou ofendido** | Quem provoca a ação da administração militar (art. 6º, VI). É ouvido em primeiro lugar e alertado sobre as consequências de denúncia improcedente (art. 8º). | Modelo `termo-inquiricao-denunciante` (papel `denunciante`). |
| **Escrivão** | Auxiliar do sindicante em casos complexos, designado na portaria ou em ato próprio, com termo de compromisso (art. 6º, parágrafo único). | `\escrivaoNome`; Anexos F e G. |
| **Testemunha da inquirição** (instrumentária) | Duas pessoas que assistem à inquirição sob compromisso de sigilo (art. 17, parágrafo único). | `\testemunhaInquiricaoNome`, `\testemunhaInquiricaoBNome`. |

## Estado da sindicância

| Termo | Definição (norma) | No projeto |
|---|---|---|
| **Natureza investigatória / processual** | Sem sindicado identificado, a sindicância é meramente investigatória; com sindicado, é processual e exige contraditório (art. 2º, § 1º). | `\naturezaSindicancia{investigatoria\|processual}`. |
| **Conversão processual** | Surgindo indícios contra alguém, o sindicante certifica e notifica o interessado já como sindicado (art. 36, § 4º). | `\converterParaProcessual{data}{fundamento}`; Anexo J. |
| **Rito ordinário / sumário** | O sumário cabe para provas emprestadas e matéria exclusivamente de direito (art. 2º, §§ 2º e 3º; arts. 27 e 28). | `\ritoSindicancia{ordinario\|sumario}`. |
| **Modificação de rito** | Passagem do sumário para o ordinário, registrada em certidão (art. 28, § 3º). | `\converterRitoParaOrdinario{data}{fundamento}`; Anexo AA. |
| **Sigilo** | A sindicância é ostensiva, em regra; pode ser classificada como sigilosa, sem restringir o acesso do sindicado e do advogado (art. 23). | `\classificacaoSindicancia{ostensiva\|sigilosa}`, `\sigiloAutoridade`, `\sigiloFundamento`, `\sigiloData`. |

## Atos e peças

| Termo | Definição (norma) | No projeto |
|---|---|---|
| **NUP** | Número Único de Protocolo, indicado na capa (art. 24, III). | `\nup`; Anexo C. |
| **Foliação** | Numeração e rubrica das folhas no canto superior direito, a partir do termo de abertura (art. 24, II). | Caixa `Fl. ____`, preenchida à mão. |
| **Despacho** | Ato que regula as ações da sindicância, ainda que sem escrivão (art. 24, IV). | Anexo H. |
| **Juntada** | Incorporação de documentos aos autos por termo, despacho ou carimbo "JUNTE-SE" (art. 24, VII). | Anexos E e L; `\juntadaForma{termo\|carimbo}` (o carimbo sai no canto superior esquerdo do documento juntado). |
| **Notificação prévia** | Comunica ao sindicado o fato, a data da inquirição e os direitos de defesa (arts. 24, V, 32 e 33, § 1º). | Anexos I, J e K; `\TextoDireitosDefesaSindicado`; `\notificacaoCanal{direta\|comandante}` (art. 32, § 2º); em dano ao erário, também `ar`, `email` e `edital-dou` (13.002, art. 8º, §§ 2º e 3º). |
| **Defesa prévia** | Faculdade do sindicado, em três dias úteis contados da inquirição, de se defender, arrolar testemunhas, juntar documentos e requerer (art. 33). | Texto das notificações e do termo do Anexo Q. |
| **Alegações finais** | Manifestação do sindicado após o encerramento da instrução, em cinco dias corridos contados do recebimento da notificação (art. 33, § 2º; art. 34, § 2º). | Anexo U; prazo fixo validado. |
| **Carta precatória** | Pedido de inquirição de pessoa em outra localidade (arts. 13 e 14). | Anexo O. |
| **Videoconferência / telepresencial** | Inquirição a distância a partir de ambiente de OM (videoconferência) ou externo a ela (telepresencial) (art. 13, § 1º). | `\modalidadeInquiricao`. |
| **Acareação** | Confronto entre depoentes com declarações divergentes (arts. 19 e 20). | Anexo S. |
| **Relatório** | Peça final do sindicante, em quatro partes: introdução, diligências, parte expositiva e parte conclusiva (art. 24, X). | Anexo W. |
| **Solução** | Decisão da autoridade nomeante, explícita, clara, coerente e motivada (art. 25), em dez dias úteis (art. 34). | Anexo Z. |
| **Diligências complementares** | Determinadas pela autoridade antes da solução, com prazo de até vinte dias corridos (art. 34). | Anexo K e relatório complementar. |
| **Prorrogação** | Extensão do prazo por até vinte dias corridos cada, pedida com 48 horas de antecedência e publicada em BI (arts. 30 e 31). | Solicitação de prorrogação; `\prorrogacaoPrazo` começa pelo número de dias. |
| **Termo inicial do prazo** | Dia em que começa a contagem dos trinta dias corridos. A norma diverge entre o art. 30, parágrafo único, e os Anexos A e B. | Os modelos seguem os anexos ("primeiro dia útil do recebimento"); ver ADR 0001. |
| **Denúncia anônima / medidas sumárias de verificação** | A denúncia sem provas não enseja sindicância; a autoridade pode verificar a plausibilidade e instaurar com base nos elementos verificados, sem juntar a denúncia (art. 41). | Anexo B. |

## Texto dos modelos

| Termo | Definição (norma) | No projeto |
|---|---|---|
| **Modelo exemplificativo** | Os anexos "deverão ser adaptados conforme cada caso" (art. 43). | Ver ADR 0002. |
| **Conteúdo obrigatório** | Elementos que a norma exige no ato, independentemente da redação: direitos, prazos, advertências legais. | Sempre presente no modo `padrao`. |
| **Modo padrão / adaptado / personalizado** | — | `\modoDocumento{padrao\|adaptado\|personalizado}`; `\textoComplementarDocumento` (adaptado) e `\textoDocumentoPersonalizado` (personalizado). |

## Assistente

| Termo | Definição | No projeto |
|---|---|---|
| **Caso** | A sindicância em andamento, com os dados, as respostas e as peças dela. Cada caso tem a sua pasta, ao lado do motor. | Pasta com `entrada/` (`main.tex`, `dados/`, `documentos/`), `geradas/`, `assinadas/` (nunca alterada), atalhos `compilar.*` e `caso.json` (ADR 0010). |
| **Motor** | O programa: classe, modelos, TeX portátil e assistente. É a pasta `sindicanciaEB` do pacote, trocada a cada versão, e não guarda dados de sindicância. | `VERSAO.txt` no pacote; `versaoMotor` no `caso.json`; o atalho avisa se diferirem (ADR 0010). |
| **Peça assinada** | Peça já impressa e assinada, guardada em `assinadas/`. O programa nunca cria, altera nem apaga nada ali; ao reabrir a peça, o assistente avisa e o que se fizer é outra versão. | Reconhecida pelo nome do arquivo (`pecasAssinadas`). |
| **Dados do caso** | Ficha única com autoridade, sindicante, sindicado, OM, NUP, portaria e objeto. Preenchida uma só vez e corrigível a qualquer momento; cada peça pergunta só o que usa e ainda está em branco. | Substitui a sugestão por reaproveitamento (ADR 0008) para esses dados. Os dados da pessoa ouvida ficam fora. |
| **Marco do caso** | Data que marca o andamento da sindicância: portaria, publicação em BI, ciência do sindicado, inquirição, encerramento da instrução. Guardada e reaproveitada nas peças seguintes. | A data da própria peça não é marco e é perguntada a cada vez. |
| **Seletor de peças** | Tela do caso que lista as peças por fase do rito, cada uma feita ou não; qualquer uma pode ser escolhida, e as incompatíveis com o rito e a natureza ficam em "Outras peças". | `AssistenteMotor.seletor` / `escolher`. |
| **Peça feita** | Peça cujos arquivos foram gerados. Fica marcada como feita, nunca é oferecida como pendente e conserva as respostas, podendo ser reaberta para correção. | `AssistenteMotor.marcarFeitas`; gerar marca só a peça escolhida, o percurso completo marca todas. |
| **Peça repetida** | Peça que se repete no mesmo caso (inquirição, juntada, despacho, comparecimento). Cada ocorrência é uma peça nova, que não herda da anterior. | Botão "nova peça deste tipo". |

## Norma correlata

| Termo | Definição (norma) | No projeto |
|---|---|---|
| **Dano ao erário** | A sindicância é o processo padrão para apuração e ressarcimento de dano ao erário (EB10-IG-13.002, art. 5º, § 1º; Portaria C Ex nº 2.730/2026). | `\danoErario{sim}`; `\tipoDano{viatura\|uniao\|material\|pagamento-indevido\|outro}` (art. 8º). Ver ADR 0004. |
| **Responsável** | Agente a quem se imputa o dano, qualificado na Ficha (13.002, Anexo E). | `\responsavelNome`, `\responsavelCPF` etc. |
| **Matriz de Responsabilização** | Evidencia irregularidade, conduta, nexo causal e considerações (13.002, art. 7º, II; Anexo D). Dispensada quando o prejuízo é imputado à União. | Modelo `matriz-responsabilizacao`. |
| **Demonstrativo Financeiro do Débito** | Valor original e atualizado do débito, responsabilidade individual ou solidária (13.002, Anexo F). | Modelo `demonstrativo-debito`; `\debitoValorOriginal`, `\debitoTipoResponsabilidade{individual\|solidaria}`. |
| **Manifestações do art. 8º** | Pontos que o relatório deve enfrentar conforme o tipo de dano (13.002, art. 8º). | `\manifestacao...`; quadro no relatório. |
| **Parcelamento** | O responsável pode pedir, em dez dias, o parcelamento em até sessenta parcelas; o comandante decide (13.002, art. 35, §§ 3º a 5º; Anexos I e J). | Modelos `requerimento-parcelamento` e `decisao-parcelamento`; `\parcelamentoDecisao{deferido\|indeferido}`, `\parcelamentoParcelas`. |
| **Notificação do débito / Termo de Reconhecimento de Dívida** | Comunicação do débito com prazos de quinze e dez dias (13.002, Anexo H) e reconhecimento voluntário da dívida (Anexo B). | Modelos `notificacao-debito` e `termo-reconhecimento-divida`; solução `solucao-dano-erario` (Anexo G). |
| **Campo em bloco / campo em linha** | No assistente, campo de texto longo com editor: em bloco ocupa parágrafos próprios e aceita listas; em linha entra no meio de uma frase e só aceita negrito, itálico e sublinhado (ADR 0006). Todo campo longo é um ou outro; os de linha mostram o trecho do documento em volta (`contexto` em `roteiro.js`). | `editor: "bloco"` ou `"linha"` em `ferramentas/roteiro.js`; `markdownParaLatex`. |
| **Série de numeração** | Sequência própria de números de documento. O assistente sugere o próximo número de cada série, no formato do anterior; a série segue o número digitado (ADR 0009). | `SERIES` em `ferramentas/assistente-motor.js`: DIEx, Ofício, Carta precatória, Portaria e Documento. A certidão não tem série (cita o número do DIEx ou ofício que abriu o prazo). Número em branco usa `\proximoDiex` / `\proximoOficio`. |
| **Notificação como DIEx ou Ofício** | A notificação a militar sai como DIEx; a pessoa ou órgão externo, como Ofício. | `\notificacaoTipo{diex\|oficio}` (e `\notificacaoDebitoTipo`); no assistente, a pergunta "Para quem vai esta notificação?" sugerida pela forma de entrega (ADR 0009). Cabeçalho: `\diex` ("DIEx nº") ou `\oficio` ("Ofício nº"), ambos com o NUP em "EB:". |
| **Reaproveitamento** | — | Sugestão, num campo curto ainda sem resposta, da resposta mais recente do mesmo dado em outra peça; só vira resposta se o usuário avançar com ela (ADR 0008). |
| **Arquivo do caso / salvamento automático** | O arquivo do caso é o que o usuário baixa e abre para guardar o caso ou levá-lo a outro computador; o salvamento automático guarda o caso no navegador. Antes da 3.1.0, o arquivo se chamava cópia de segurança. | `caso-sindicancia.caso` (texto estruturado, mesmo formato do salvamento, mais a versão do assistente: caso, marcos, respostas, peças feitas, peça escolhida, tela) e `localStorage`; arquivos antigos abrem. Nenhum guarda os PDFs anexados às juntadas, que ficam só na memória da página (ADR 0007, ADR 0011). |
| **Conferência** | — | Tela antes de gerar os arquivos: campos obrigatórios vazios, datas fora da ordem do rito, números repetidos na série, textos com `[colchetes]` de dado geral ainda sem resposta e juntadas sem PDF. Só avisa; as regras do rito são verificadas na compilação (`ferramentas/conferencia.js`). |

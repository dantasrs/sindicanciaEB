# sindicanciaEB

[![Licença AGPL-3.0](https://img.shields.io/badge/licen%C3%A7a-AGPL--3.0-blue.svg)](LICENSE)
[![Última versão](https://img.shields.io/github/v/release/dantasrs/sindicanciaEB)](https://github.com/dantasrs/sindicanciaEB/releases/latest)

Programa para preparar as peças de uma sindicância do Exército Brasileiro (anexos A a AA da EB10-IG-09.001, 2ª edição, 2024, e a EB10-IG-13.002). Você responde a perguntas, uma por vez, e ele monta os documentos prontos para conferir, imprimir e assinar. Funciona sem internet, e nada do que você digita sai do seu computador.

> [!IMPORTANT]
> Este é um projeto independente e não oficial. Ele auxilia na preparação material dos documentos, mas não substitui a norma vigente, a orientação da autoridade competente nem a revisão jurídica e administrativa de cada caso.

![Tela do assistente com a escolha da próxima peça](doc/imagens/tela-seletor.png)

## Para quem vai usar

### Onde baixar

Na página de [versões](https://github.com/dantasrs/sindicanciaEB/releases/latest), baixe o arquivo do seu sistema: `sindicanciaEB-windows.zip`, `sindicanciaEB-macos.zip` ou `sindicanciaEB-linux.zip`. Não é preciso instalar nada. Nessa mesma página há um PDF de exemplo, só com dados fictícios, e o manual.

### Três passos para começar

1. Extraia o arquivo numa pasta sua, fora de pastas compartilhadas: ela vai guardar os dados do caso.
2. Dê dois cliques no atalho `abrir-assistente` do seu sistema (`abrir-assistente.bat`, `abrir-assistente.command` ou `abrir-assistente.sh`) e responda às perguntas. Ele abre o assistente numa janela só dele, no Chrome, no Chromium ou no Edge, o primeiro que achar. Se o computador não tiver nenhum deles, o atalho avisa o que vai baixar e por quê e só baixa se você aceitar (veja abaixo). No fim, o assistente cria a pasta do caso ao lado da pasta do programa e grava os arquivos nela. Se o atalho não abrir, dê dois cliques em `ABRIR-ASSISTENTE.html`: abre no navegador padrão, e, em navegadores que não gravam na pasta, baixa um arquivo .zip para você extrair ao lado da pasta do programa.
3. Dê dois cliques no atalho do seu sistema (`compilar.bat`, `compilar.command` ou `compilar.sh`), dentro da pasta do caso. O PDF dos autos aparece na pasta `geradas` do caso, com um PDF para cada peça.

Os detalhes, tarefa por tarefa, estão no manual (`sindicanciaEB-manual.pdf`). O `LEIA-ME.txt`, dentro do pacote, resume o começo.

### O navegador do assistente

O atalho procura, nesta ordem, o Chrome, o Chromium e o Edge. Se não houver nenhum, ele pergunta antes de baixar o ungoogled-chromium (o aviso mostra o tamanho) direto do GitHub, do projeto ungoogled-software, e o guarda na sua pasta de usuário. Nada do seu caso é enviado. Se você recusar ou o download falhar, o assistente abre no navegador padrão, com uma mensagem em português. O ungoogled-chromium é software de terceiros (licença BSD de 3 cláusulas), mantido por voluntários, com arquivos que não são reproduzíveis; este projeto não o redistribui.

Os dados do assistente (o caso salvo e o navegador baixado) ficam na pasta `sindicanciaEB` da sua pasta de usuário, fora do pacote: `%LOCALAPPDATA%\sindicanciaEB` no Windows, `~/Library/Application Support/sindicanciaEB` no macOS e `~/.local/share/sindicanciaEB` no Linux. A escolha do navegador fica no arquivo `navegador` dessa pasta; para trocar de navegador, ou para pedir a versão nova do navegador baixado depois de atualizar o programa, feche o assistente, apague só esse arquivo (não a pasta `perfil`, onde estão os rascunhos) e abra o atalho de novo. Para apagar tudo, apague a pasta. O manual explica cada passo.

Atenção, se você já usava o assistente pelo `ABRIR-ASSISTENTE.html`: os rascunhos daquele uso ficaram no navegador padrão, e o atalho abre um perfil novo, então eles não aparecem na primeira abertura pelo atalho. Para recuperá-los, abra o arquivo do caso salvo (`Abrir caso`) ou a pasta do caso, ou abra `ABRIR-ASSISTENTE.html` no navegador de antes e use `Baixar arquivo do caso`.

No Linux, um Chromium instalado como snap não é usado (o isolamento do snap impede de guardar os rascunhos); o atalho avisa isso e oferece baixar o navegador portátil.

### Cuidado com os dados

Use dados reais só numa cópia sua e privada. Não publique nomes, documentos, depoimentos nem PDFs do caso, e confira o PDF final antes de imprimir, assinar ou encaminhar. A responsabilidade pela conferência é sua.

## Parte técnica

Daqui em diante o texto é para quem mantém ou adapta o projeto: estrutura, testes, integração contínua e licença. Quem só vai usar o programa pode parar aqui.

[![Testes automáticos](https://github.com/dantasrs/sindicanciaEB/actions/workflows/latex.yml/badge.svg)](https://github.com/dantasrs/sindicanciaEB/actions/workflows/latex.yml)

O projeto separa o conteúdo da formatação: arquivos simples em `dados/`, peças escolhidas em `main.tex` e um PDF compilado com LuaLaTeX. O **manual** (`sindicanciaEB-manual.pdf`, anexado a cada [release](https://github.com/dantasrs/sindicanciaEB/releases/latest); fonte em `doc/sindicanciaEB-manual.tex`) tem a Parte I, para o usuário, e a Parte II, técnica: cada comando, os valores aceitos, o artigo da norma e as mensagens de erro. O [PDF demonstrativo completo](https://github.com/dantasrs/sindicanciaEB/releases/latest/download/sindicanciaEB-demo.pdf) traz um exemplo de cada anexo, do A ao AA.

Consulte também o [mapa de conformidade e aplicabilidade](docs/CONFORMIDADE-EB10-IG-09.001.md), o [glossário](docs/GLOSSARIO.md) e as [decisões de interpretação da norma](docs/adr/).
As incompatibilidades e orientações de migração de cada versão estão no [histórico de versões](CHANGELOG.md).

## O que o projeto oferece

- modelos aplicáveis dos anexos A a AA da EB10-IG-09.001, com a juntada compartilhada pelos anexos E e L;
- modelos auxiliares de DIEx, Ofício, relatório complementar, notificação da solução, prorrogação e consentimento para acesso a prontuário;
- dados separados da apresentação visual;
- estado formal de rito, natureza, parte principal, sigilo e transições;
- suporte a apuração sem sindicado e à posterior conversão para natureza processual;
- modos de texto padrão, adaptado e personalizado sem editar `modelos/*.tex`;
- validação de datas, cronologia, prazos, aplicabilidade e placeholders;
- inclusão de PDFs digitalizados nas juntadas;
- caixa `Fl. ____` para preenchimento manual pelo sindicante, no intervalo correto dos autos;
- matriz de testes com cenários normativos positivos e negativos.

## Antes de começar: proteja os dados

O repositório público contém somente dados fictícios. Para uma sindicância real:

1. trabalhe em uma cópia **privada** do projeto;
2. não publique nomes, CPF, identidade, endereço, telefone, depoimentos, documentos médicos ou PDFs dos autos;
3. confira o PDF completo antes de imprimir, assinar ou encaminhar;
4. mantenha cópias de segurança conforme as regras da sua organização militar.

O `.gitignore` reduz o risco de publicar arquivos gerados e PDFs reais em `documentos/`, mas ele não protege dados pessoais digitados nos arquivos `.tex`. A responsabilidade pela conferência continua sendo do usuário.

## Início rápido

### 1. Instale o LaTeX

Você precisa de uma distribuição LaTeX recente, como **TeX Live** ou **MiKTeX**, com LuaLaTeX.

Depois da instalação, abra o PowerShell, Terminal ou Prompt de Comando e confirme:

```bash
lualatex --version
```

A classe usa `fontspec` e, por isso, **não funciona com pdfLaTeX**. A fonte é sempre a TeX Gyre Termes, equivalente à Times, que vem no TeX Live: o PDF sai igual em qualquer computador.

### 2. Baixe o projeto

**Só quer usar os modelos?** Não precisa instalar o LaTeX: baixe o pacote do seu sistema (`sindicanciaEB-windows.zip`, `sindicanciaEB-macos.zip` ou `sindicanciaEB-linux.zip`) da [versão mais recente](https://github.com/dantasrs/sindicanciaEB/releases/latest). Ele traz só o necessário para preencher e compilar: modelos, dados, assistente, manual em PDF, um TeX Live mínimo e portátil na pasta `texlive/` e os atalhos `compilar.bat` (Windows), `compilar.command` (macOS) e `compilar.sh` (Linux). Os atalhos usam sempre esse TeX, mesmo que o computador tenha outro instalado, porque é ele que o CI testa em cada sistema. Siga o `LEIA-ME.txt` que vem dentro dele; o restante deste guia é para quem trabalha com o repositório completo.

Se você usa Git:

```bash
git clone https://github.com/dantasrs/sindicanciaEB.git
cd sindicanciaEB
```

Se não usa Git, escolha **Code > Download ZIP** na página do repositório e extraia o arquivo. Os comandos seguintes devem ser executados dentro da pasta extraída.

### 3. Preencha os dados gerais

Abra `dados/dados-sindicancia.tex` em um editor de texto, como Visual Studio Code, TeXstudio ou TeXworks. Substitua os textos em maiúsculas e os números fictícios pelos dados do caso.

Nesse arquivo ficam os dados reutilizados por várias peças:

- regime normativo, rito, natureza, parte principal e sigilo;
- data e local de abertura dos trabalhos;
- organização militar;
- NUP, portaria e objeto;
- autoridade instauradora;
- sindicante, sindicado e escrivão.

Se a apuração ainda não tiver sindicado, use `\naturezaSindicancia{investigatoria}`, `\partePrincipalSindicancia{nenhuma}` e deixe os campos do sindicado vazios. Não use documentos reservados ao contraditório até que a condição seja alterada formalmente.

### 4. Escolha e preencha uma peça

Para gerar a capa, por exemplo, abra:

```text
dados/dados-anexo-c-capa.tex
```

Cada peça possui um arquivo equivalente na pasta `dados/`. O [mapa de documentos](#mapa-de-documentos) mostra as correspondências.

Se preferir não editar o LaTeX à mão, use o **assistente passo a passo**: abra `ferramentas/assistente.html` no navegador (ou, no pacote, o atalho `abrir-assistente`). Primeiro ele pergunta se você é o sindicante (começa pela capa) ou da Seção de Apoio Jurídico (todos os anexos, da portaria à solução). Depois faz uma pergunta por vez, com explicação e artigo, na ordem do rito, e no fim grava a pasta do caso (Chrome e Edge) ou, nos outros navegadores, gera um `.zip` com o `main.tex` e a pasta `dados/` preenchidos. Funciona sem internet e não envia nada; o caso é salvo sozinho no navegador (com botão para apagar) e pode ser levado a outro computador no arquivo do caso (`caso-sindicancia.caso`, sem os PDFs anexados). A primeira tela oferece continuar o último caso, abrir um caso ou começar uma sindicância; o seletor de peças deixa escolher qualquer peça por fase do rito, marcando as feitas, e os dados e marcos do caso (autoridade, OM, NUP, datas da portaria, da ciência e da inquirição...) são preenchidos uma vez e reaproveitados. No Chrome e no Edge, cada sindicância pode ficar numa pasta própria ao lado do motor (a pasta `sindicanciaEB`), com `entrada/`, `geradas/` e `assinadas/`: os atalhos de compilação dentro dela acham o motor, compilam `entrada/` e gravam só em `geradas/`; `assinadas/` nunca é alterada. Veja a seção "Assistente passo a passo" do manual.

### 5. Ative a peça no `main.tex`

No `main.tex`, encontre o bloco desejado e retire o `%` do início destas duas linhas:

```latex
\input{dados/dados-anexo-c-capa.tex}
\GerarDocumento{capa}
```

Sempre ative o par completo: a primeira linha carrega os dados e a segunda gera o documento. Você pode ativar várias peças; elas serão reunidas no mesmo PDF, na ordem em que aparecem no `main.tex`.

### 6. Gere o PDF

Na raiz do projeto, execute duas vezes:

```bash
lualatex main.tex
lualatex main.tex
```

O resultado será `main.pdf`.

Também é possível usar:

```bash
latexmk -lualatex -halt-on-error -interaction=nonstopmode main.tex
```

Com `latexmk`, cada peça ativada sai também num PDF próprio na pasta `pecas/` (por exemplo, `01-capa.pdf`, `02-termo-abertura.pdf`, `03-juntada-1.pdf`), pronto para assinar ou anexar no SPED. A pasta fica fora do Git, e arquivos seus colocados nela nunca são apagados. Quem compila sem `latexmk` separa as peças com `texlua ferramentas/separar-pecas.lua`; no Overleaf só sai o `main.pdf`. Veja a seção "Peças em PDFs separados" do [manual](https://github.com/dantasrs/sindicanciaEB/releases/latest) (fonte em `doc/sindicanciaEB-manual.tex`).

### 7. Faça a conferência final

Confira nomes, números, datas, paginação, anexos, campos em branco e assinaturas. O sistema formata o conteúdo informado, mas não verifica se os fatos, prazos ou fundamentos jurídicos estão corretos.

## Como o projeto funciona

```mermaid
flowchart LR
    A["dados/dados-sindicancia.tex<br/>dados comuns"] --> C["main.tex<br/>seleciona e ordena as peças"]
    B["dados/dados-*.tex<br/>dados de cada peça"] --> C
    D["sindicancia.cls<br/>campos, validações e formatação"] --> C
    E["modelos/*.tex<br/>texto e estrutura das peças"] --> C
    C --> F["main.pdf"]
```

- `dados/`: conteúdo editável pelo usuário;
- `modelos/`: texto e estrutura visual de cada documento;
- `sindicancia.cls`: comandos, validações e regras comuns de formatação;
- `main.tex`: painel que escolhe a ordem e as peças a gerar;
- `tests/all-models.tex`: compilação de regressão com todos os modelos.

No uso cotidiano, altere principalmente `dados/` e `main.tex`.

## Estrutura do repositório

```text
sindicanciaEB/
├── main.tex                 # painel de uso
├── sindicancia.cls          # classe e API do projeto
├── sindicancia-procedimento.tex # estado e regras procedimentais
├── dados/                   # campos gerais e dados de cada peça
├── modelos/                 # modelos LaTeX dos documentos
├── documentos/              # PDFs inseridos em juntadas
├── bases/                   # referências normativas e modelos de origem
├── figs/                    # elementos gráficos
└── tests/all-models.tex     # teste de todos os modelos
```

## Mapa de documentos

| Anexo | Documento | Dados | Modelo |
|---|---|---|---|
| A | Portaria de instauração | `dados/dados-anexo-a-portaria-instauracao.tex` | `modelos/portaria-instauracao.tex` |
| B | Portaria decorrente de denúncia anônima | `dados/dados-anexo-b-portaria-denuncia-anonima.tex` | `modelos/portaria-denuncia-anonima.tex` |
| C | Capa dos autos | `dados/dados-anexo-c-capa.tex` | `modelos/capa.tex` |
| D | Termo de abertura | `dados/dados-anexo-d-termo-abertura.tex` | `modelos/termo-abertura.tex` |
| E/L | Juntada | `dados/dados-anexo-e-l-juntada1.tex` | `modelos/juntada.tex` |
| F | Designação de escrivão | `dados/dados-anexo-f-designacao-escrivao.tex` | `modelos/designacao-escrivao.tex` |
| G | Compromisso de escrivão | `dados/dados-anexo-g-compromisso-escrivao.tex` | `modelos/compromisso-escrivao.tex` |
| H | Despacho | `dados/dados-anexo-h-despacho1.tex` | `modelos/despacho.tex` |
| I | Notificação prévia | `dados/dados-anexo-i-notificacao-previa1.tex` | `modelos/notificacao-previa.tex` |
| J | Notificação de novo sindicado | `dados/dados-anexo-j-notificacao-novo-sindicado.tex` | `modelos/notificacao-novo-sindicado.tex` |
| K | Notificação de diligências complementares | `dados/dados-anexo-k-notificacao-diligencias-complementares.tex` | `modelos/notificacao-diligencias-complementares.tex` |
| M | Comparecimento de sindicado | `dados/dados-anexo-m-comparecimento-sindicado.tex` | `modelos/comparecimento-sindicado.tex` |
| N | Comparecimento de testemunha | `dados/dados-anexo-n-comparecimento-testemunha.tex` | `modelos/comparecimento-testemunha.tex` |
| O | Carta precatória | `dados/dados-anexo-o-carta-precatoria1.tex` | `modelos/carta-precatoria.tex` |
| P | Inquirição de testemunha | `dados/dados-anexo-p-inquiricao-testemunha1.tex` | `modelos/termo-inquiricao-testemunha.tex` |
| P (art. 8º) | Inquirição de denunciante ou ofendido | `dados/dados-anexo-p-inquiricao-testemunha1.tex` | `modelos/termo-inquiricao-denunciante.tex` |
| Q | Inquirição de sindicado | `dados/dados-anexo-q-inquiricao-sindicado1.tex` | `modelos/termo-inquiricao-sindicado.tex` |
| R | Substituição de sindicante | `dados/dados-anexo-r-substituicao-sindicante.tex` | `modelos/substituicao-sindicante.tex` |
| S | Acareação | `dados/dados-anexo-s-acareacao.tex` | `modelos/acareacao.tex` |
| T | Encerramento de instrução | `dados/dados-anexo-t-encerramento-instrucao.tex` | `modelos/termo-encerramento-instrucao.tex` |
| U | Vista para alegações finais | `dados/dados-anexo-u-vista-alegacoes-finais.tex` | `modelos/vista-alegacoes-finais.tex` |
| V | Certidão | `dados/dados-anexo-v-certidao.tex` | `modelos/certidao.tex` |
| W | Relatório | `dados/dados-anexo-w-relatorio.tex` | `modelos/relatorio.tex` |
| X | Termo de encerramento | `dados/dados-anexo-x-termo-encerramento.tex` | `modelos/termo-encerramento.tex` |
| Y | DIEx de remessa | `dados/dados-anexo-y-diex-remessa.tex` | `modelos/diex-remessa.tex` |
| Z | Solução | `dados/dados-anexo-z-solucao.tex` | `modelos/solucao-sindicancia.tex` |
| AA | Certidão de modificação do rito | `dados/dados-anexo-aa-certidao-modificacao-rito.tex` | `modelos/certidao-modificacao-rito.tex` |

Os anexos **A, B, Z e AA são de competência da Seção de Apoio Jurídico**. Eles permanecem no repositório somente como referência e para validação técnica; não devem ser produzidos pelo sindicante.

### Dano ao erário (EB10-IG-13.002)

Declare `\danoErario{sim}` e `\tipoDano{...}` (veja `dados/dados-dano-erario.tex`). O relatório passa a exigir as manifestações do art. 8º e as juntadas do art. 7º, e a solução comum (Anexo Z) é substituída pela do Anexo G (ADR 0004).

| Anexo (13.002) | Documento | Modelo |
|---|---|---|
| B | Termo de Reconhecimento de Dívida | `modelos/termo-reconhecimento-divida.tex` |
| D | Matriz de Responsabilização | `modelos/matriz-responsabilizacao.tex` |
| E | Ficha de Qualificação do Responsável | `modelos/ficha-qualificacao-responsavel.tex` |
| F | Demonstrativo Financeiro do Débito | `modelos/demonstrativo-debito.tex` |
| G | Solução de sindicância de dano ao erário | `modelos/solucao-dano-erario.tex` |
| H | Notificação do Débito | `modelos/notificacao-debito.tex` |
| I | Requerimento de parcelamento da dívida | `modelos/requerimento-parcelamento.tex` |
| J | Informação e decisão sobre o parcelamento | `modelos/decisao-parcelamento.tex` |

Os Anexos A (TCAdm), K, L e M da 13.002 ficam fora do projeto (ADR 0005).

### Modelos auxiliares

| Documento | Dados | Modelo |
|---|---|---|
| DIEx genérico | `dados/dados-diex1.tex` | `modelos/diex.tex` |
| Ofício genérico | `dados/dados-oficio1.tex` | `modelos/oficio.tex` |
| Relatório complementar | `dados/dados-relatorio-complementar.tex` | `modelos/relatorio-complementar.tex` |
| Notificação da solução | `dados/dados-notificacao-solucao.tex` | `modelos/notificacao-solucao.tex` |
| Consentimento para acesso a prontuário | `dados/dados-termo-consentimento-prontuario.tex` | `modelos/termo-consentimento-prontuario.tex` |
| Solicitação de prorrogação | `dados/dados-solicitacao-prorrogacao.tex` | `modelos/solicitacao-prorrogacao.tex` |

Use um modelo auxiliar somente quando não houver anexo específico aplicável.

## Estado processual e transições

O estado inicial é definido em `dados/dados-sindicancia.tex`:

```latex
\dataPublicacaoPortariaISO{20260501}
\dataRecebimentoPortariaISO{20260502}
\ritoSindicancia{ordinario}             % ordinario ou sumario
\naturezaSindicancia{investigatoria}    % investigatoria ou processual
\partePrincipalSindicancia{nenhuma}     % nenhuma, interessado ou sindicado
\classificacaoSindicancia{ostensiva}    % ostensiva ou sigilosa
```

Quando surgir um sindicado, preencha sua qualificação e registre a conversão antes da primeira peça processual:

```latex
\converterParaProcessual{10 de maio de 2026}{fundamento objetivo da conversão}
```

No rito sumário, a mudança para o ordinário deve preceder o Anexo AA:

```latex
\converterRitoParaOrdinario{10 de maio de 2026}{novas provas necessárias}
```

## Texto padrão, adaptado ou personalizado

Os arquivos em `dados/` podem controlar o texto sem alterar o modelo:

```latex
\modoDocumento{padrao}
```

```latex
\modoDocumento{adaptado}
\textoComplementarDocumento{Parágrafo adicional exigido pelo caso concreto.}
```

```latex
\modoDocumento{personalizado}
\textoDocumentoPersonalizado{Texto integral adequado à peça concreta.}
```

A identificação, os cabeçalhos, as datas, as assinaturas e as validações permanecem sob controle do projeto. A certidão também aceita `\certidaoTexto{...}` para ocorrências diferentes do decurso de prazo.

## Datas dos documentos

A data em `dados/dados-sindicancia.tex` representa a abertura ou o início dos trabalhos e serve como padrão para as peças:

```latex
\dia{00}
\mes{mês}
\ano{2026}
\cidade{CIDADE/UF}
```

Cada documento deve informar sua data própria e uma chave cronológica:

```latex
\dataDocumento{05}{junho}{2026}{CIDADE/UF}
\chaveCronologica{20260605}
```

O projeto rejeita peças sem data específica ou colocadas antes de outra com chave anterior. A capa é a exceção, pois não representa um ato cronológico.

## Foliação manual

A numeração é preenchida manualmente pelo sindicante no quadro `Fl. ____`:

- a capa não recebe quadro nem número de folha;
- o quadro começa no termo de abertura;
- permanece nas peças e nos documentos juntados durante a instrução;
- termina antes do DIEx de remessa, que não recebe o quadro;
- os anexos A, B, Z e AA também não recebem o quadro, pois pertencem à Seção de Apoio Jurídico.

O LaTeX não numera nem incrementa as folhas automaticamente.

Nos termos em formato de ata, alguns campos aceitam a data por extenso. Se o campo textual ficar vazio, o modelo tenta montá-la a partir de `\dataDocumento` ou da data geral.

## Documentos que se repetem

Para uma segunda testemunha, novo despacho, nova juntada ou outro documento repetido:

1. copie o arquivo de dados correspondente;
2. altere o número no nome, por exemplo de `dados/dados-diex1.tex` para `dados/dados-diex2.tex`;
3. preencha os novos dados;
4. adicione ou duplique o par `\input` + `\GerarDocumento` no `main.tex`.

Arquivos de dados repetíveis começam com um comando de limpeza, como `\novoDiex`, `\novoDespacho` ou `\novaJuntada`. Mantenha esse comando para impedir que dados opcionais da peça anterior sejam reutilizados.

Use os comandos públicos apresentados nos arquivos de exemplo. Não redefina comandos internos iniciados por `\get`.

## Juntadas de documentos

Salve os documentos digitalizados em um único PDF, dentro de `documentos/`. Por padrão:

```latex
\juntadaNumero{1}
```

procura o arquivo:

```text
documentos/docjuntada1.pdf
```

Para a segunda juntada, use `\juntadaNumero{2}` e `documentos/docjuntada2.pdf`. Para outro nome:

```latex
\juntadaArquivo{documentos/nome-do-arquivo.pdf}
```

`documentos/docjuntada1.pdf` é apenas um exemplo fictício. PDFs reais dessa pasta são ignorados pelo Git, com exceção desse arquivo de demonstração.

O art. 24, VII, admite duas formas de juntada. Por padrão, o projeto lavra o termo (Anexos E e L). Para juntar pelo carimbo "Junte-se aos autos", sem termo, use:

```latex
\juntadaForma{carimbo}
```

O carimbo, com a data do documento e a assinatura do sindicante, é impresso no canto superior esquerdo da primeira página do PDF juntado. Confira se ele não cobre informação importante do documento.

## Numeração de DIEx e Ofícios

O controle fica em `dados/controle-expedientes.tex`:

```latex
\proximoDiex{005}
\proximoOficio{002}
```

Se o número da peça ficar vazio, o modelo usa o próximo número configurado:

```latex
\diexNumero{}
\oficioNumero{}
```

Após a emissão, registre manualmente o histórico e avance a numeração:

```latex
\registroDiex{005}{05 de junho de 2026}{assunto do DIEx expedido}
\proximoDiex{006}
```

O LaTeX não incrementa números automaticamente. Assim, recompilar o mesmo PDF não consome um novo número.

## Perguntas e respostas nas inquirições

Use:

```latex
\PergResp{tinha conhecimento dos fatos}{sim, tomou conhecimento após ser notificado}
```

ou:

```latex
\PergRespAberta{como os fatos ocorreram}{relatou que...}
```

## Validar todos os modelos

Antes de enviar uma alteração ao projeto, compile a suíte de regressão a partir da raiz:

```bash
latexmk -lualatex -halt-on-error -interaction=nonstopmode -outdir=build tests/all-models.tex
```

O PDF de teste será criado em `build/all-models.pdf`. O teste confirma que os modelos compilam em conjunto com os dados fictícios; ele não valida juridicamente o conteúdo.

O GitHub Actions executa também cenários sem sindicado, de conversão, dos dois ritos, de sigilo, de inquirição especial, dos três modos de texto e do intervalo da foliação manual. Testes negativos confirmam que o projeto rejeita uso processual sem sindicado, regime anterior a 2025, cronologia invertida, prorrogação intempestiva ou acima de vinte dias, inquirição excessiva sem pausa ou continuação, prioridade normal no rito sumário, notificação direta a sindicado de outra OM, prazo de alegações finais diferente do art. 33, sindicante sem precedência sobre o sindicado e denunciante ouvido depois de testemunha.

A opção de classe `permitir-placeholders` existe exclusivamente para a suíte de regressão e para demonstrações públicas. Não a use em documentos reais.

## Termo médico e LGPD

O termo de consentimento para acesso a prontuário é um modelo auxiliar sujeito à aprovação local. Ele exige finalidade específica, escopo dos documentos, período, destinatários, retenção, controlador e canal para exercício de direitos.

Consulte a [revisão técnica sob a perspectiva da LGPD](docs/REVISAO-JURIDICA-LGPD.md). Essa análise não substitui a manifestação do setor jurídico nem do encarregado de dados da organização militar.

## Problemas comuns

### Nenhum PDF foi criado

O `main.tex` começa com todas as peças comentadas. Ative pelo menos um par `\input` + `\GerarDocumento`.

### Erro relacionado a `fontspec`

O arquivo foi compilado com pdfLaTeX. Selecione LuaLaTeX ou XeLaTeX.

### `lualatex` não é reconhecido

A distribuição LaTeX não está instalada ou não foi adicionada ao `PATH`. Reinicie o terminal depois da instalação e tente `lualatex --version`.

### Modelo não encontrado

Confira a grafia em `\GerarDocumento{nome-do-modelo}` e verifique se existe `modelos/nome-do-modelo.tex`.

### Arquivo da juntada não encontrado

Confira `\juntadaNumero`, o nome do PDF e a pasta `documentos/`. Compile sempre a partir da raiz do repositório.

### Campo obrigatório ausente

Leia a mensagem de erro, localize o comando correspondente em `dados/dados-sindicancia.tex` ou no arquivo específico da peça e preencha seu valor.

### Caracteres especiais causam erro

Em texto LaTeX, alguns caracteres têm função especial. Quando necessários como texto, use `\%`, `\&`, `\_`, `\#` e `\$`.

## Base normativa e prazos

A pasta `bases/` contém os anexos de referência em DOCX e uma cópia da EB10-IG-09.001 usada no desenvolvimento.

Esta versão do projeto aplica a EB10-IG-09.001 (2ª edição, 2024) às portarias publicadas a partir de 1º de janeiro de 2025. Casos anteriores devem seguir o regime normativo anterior. A solicitação de prorrogação exige fundamentação, relação dos atos realizados e registro de antecedência mínima de 48 horas.

Antes de usar essas informações em um caso real, confirme:

- se a norma disponível no repositório continua vigente;
- a data de recebimento ou ciência da portaria;
- a data efetiva de abertura;
- o calendário de expediente da OM;
- publicações e decisões sobre prorrogação.

O projeto registra e valida algumas condições objetivas, mas não substitui a conferência do calendário, dos marcos de contagem nem das normas especiais aplicáveis.

## Contribuições

Correções e novos modelos são bem-vindos. Ao propor uma mudança:

1. mantenha apenas dados fictícios;
2. preserve a separação entre `dados/`, `modelos/` e `sindicancia.cls`;
3. compile `tests/all-models.tex`;
4. descreva a referência normativa ou o problema corrigido no pull request.

Para relatar um erro, abra uma issue informando o modelo, o compilador usado e o trecho relevante do log — sempre removendo dados pessoais e conteúdo sigiloso.

## Licença e conteúdo de terceiros

Copyright (C) 2026 Rafael dos Santos Dantas.

O código, a classe LaTeX, os modelos, o assistente e a documentação original são software livre, licenciado sob a GNU Affero General Public License, versão 3 (veja [LICENSE](LICENSE)). Você pode usar, estudar, modificar e redistribuir o programa, desde que mantenha a mesma licença e, ao distribuir ou oferecer uma versão modificada como serviço em rede, disponibilize o código-fonte dela.

**Os documentos que você produz com o programa são seus**, sem condição alguma da AGPL: veja a [permissão adicional](PERMISSAO-ADICIONAL.md). As versões até a 2.4.0, inclusive, continuam sob a licença MIT com que foram publicadas.

Os materiais de `bases/` e o elemento gráfico de `figs/` **não são abrangidos** pela licença do projeto. Consulte [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) antes de copiar, redistribuir ou adaptar esses itens.

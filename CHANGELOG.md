# Histórico de versões

## 3.3.0 - 2026-12-14

### O que mudou para você

- O pacote agora traz o atalho abrir-assistente (um para Windows, um para macOS e um para Linux). Com dois cliques, ele abre o assistente numa janela só dele, no Chrome, no Chromium ou no Edge, o primeiro que achar. Assim o botão "Gravar na pasta do caso" aparece sempre que o atalho é usado.
- Se o computador não tiver nenhum desses navegadores, o atalho explica o que vai baixar (o ungoogled-chromium, um navegador de terceiros, direto do GitHub), o tamanho e o motivo, e só baixa se você aceitar. A primeira escolha fica guardada e não muda sozinha, para os seus rascunhos continuarem aparecendo. O download acontece uma vez só.
- Se você recusar, se faltar internet ou se algo falhar, o atalho explica em português e abre o assistente no navegador padrão. Se o navegador não abrir com a proteção extra (sandbox), o atalho tenta sem ela e avisa.
- Os dados do assistente e o navegador baixado ficam numa pasta chamada sindicanciaEB, na sua pasta de usuário, fora do pacote. Trocar a pasta do programa por uma versão nova não apaga os rascunhos nem o navegador baixado.
- O arquivo ABRIR-ASSISTENTE.html continua funcionando, como alternativa. Quem usava o assistente por ele não verá os rascunhos na primeira abertura pelo atalho (o perfil é novo): abra o arquivo do caso salvo, ou abra ABRIR-ASSISTENTE.html no navegador de antes.
- Para pedir a versão nova do navegador baixado: feche o assistente, apague o arquivo "navegador" da pasta sindicanciaEB e abra o atalho de novo. O Chromium instalado como snap (Linux) não é usado, e o aviso diz por quê.
- O manual, o LEIA-ME e o README explicam onde ficam esses dados, como trocar de navegador, como apagar tudo e o que fazer se o atalho não abrir. O ungoogled-chromium é software de terceiros, com licença BSD de 3 cláusulas, mantido por voluntários.

### Detalhe técnico

Spec #129, tickets #130 a #134.

- #130: `ferramentas/navegador-fixo.txt` (alvo, tag, sha256 e URL de `linux-x64`, `windows-x64` e `macos-x64`, do ungoogled-software) e `ferramentas/atualizar-navegador.pl` com `.github/workflows/atualizar-navegador.yml`, que propõe a versão nova por pull request semanal, aprovada pelo mantenedor; cobertura em `tests/atualizar-navegador.sh`;
- #131: `pacote/abrir-assistente.sh`, `.command` e `.bat` (com `ferramentas/abrir-navegador.ps1`): busca Chrome, Chromium e Edge, perfil em `sindicanciaEB/perfil/<nome>` na pasta de dados do usuário (`~/.local/share`, `~/Library/Application Support`, `%LOCALAPPDATA%`), escolha fixa no arquivo `navegador`, nova tentativa com `--no-sandbox` (com aviso) e queda no `ABRIR-ASSISTENTE.html`; snap tratado como não instalado; cobertura em `tests/abrir-assistente.sh`;
- #132: sem os três navegadores, o atalho avisa, baixa o arquivo da lista fixada para `navegador-baixado/<tag>`, confere o sha256 (soma errada apaga e cai no navegador padrão) e extrai (`tar.xz`, `.dmg` com a quarentena removida, zip; Mac com Apple Silicon usa o build x64 pelo Rosetta 2; sem build arm64); `ferramentas/baixar-navegador.ps1` faz o mesmo no Windows; cobertura em `tests/baixar-navegador.sh`;
- #134: `tests/abrir-assistente-ci.sh` no job `pacote` do CI, em cada sistema: baixa o navegador de verdade, confere o hash e abre o assistente sem janela;
- #133: manual (Parte I, seção "O navegador do assistente"; Parte II, "Atalho abrir-assistente e o navegador"), README, `pacote/LEIA-ME.txt` e `THIRD_PARTY_NOTICES.md` (origem e licença do ungoogled-chromium); `AssistenteMotor.VERSAO` e `\ProvidesClass` sobem para 3.3.0; o assistente em si não mudou, então as imagens não foram regeradas; o comentário do `latex.yml` deixa de dizer que o repositório é privado.

## 3.2.1 - 2026-12-12

### O que mudou para você

- A lista de peças agora mostra quantas juntadas, despachos e testemunhas já existem no caso e tem o botão "Adicionar outra" ao lado de cada uma, que cria a seguinte e abre as perguntas dela. Antes, só o caminho completo perguntava a quantidade.
- Um texto na lista avisa que essas peças podem se repetir. Clicar no nome da peça continua reabrindo a última.
- Na conferência antes de gerar os arquivos, a última juntada, despacho ou testemunha que sobrou sem preencher ganha o botão "Cancelar esta peça", e um botão geral cancela de uma vez todas as sobras do fim, depois de pedir confirmação na tela.
- O manual explica como repetir uma peça e como cancelar as que sobraram, com imagens novas.

### Detalhe técnico

Spec #124, tickets #125, #126 e #128.

- #125: `seletor()` (`assistente-motor.js`) devolve `repete` e `quantas` nas peças repetíveis (mesma conta de `instancias`); `assistente.html` mostra "Feita · N no caso" e "Adicionar outra" (`escolher` + `novaPeca`); cobertura em `tests/seletor.test.js`;
- #126: `ferramentas/capturar-telas.js` ganha `tela-adicionar-outra.png`; Parte I do manual (seção "Repetir uma peça") e Parte II; `AssistenteMotor.VERSAO` e `\ProvidesClass` sobem para 3.2.1; imagens e `assistente.sha256` regerados.
- #128: `vaziasDoFim` e `cancelarPeca` (`assistente-motor.js`, exportadas); botões na conferência de `assistente.html`, com confirmação na tela; `tela-cancelar-pecas.png` em `capturar-telas.js`; cobertura em `tests/seletor.test.js`.

## 3.2.0 - 2026-12-12

### O que mudou para você

- O posto ou a graduação agora é escolhido numa lista, em vez de digitado. A lista vai de Gen Ex a 3º Sgt e inclui Cb EP, Cb EV, "Soldado" (que sai como Sd EP) e "Recruta" (que sai como Sd EV). Há também "Civil (sem posto)", que não imprime posto, e "Outro (digitar)", para o que a lista não prevê.
- Um caso já feito continua abrindo: o posto que você tinha digitado aparece como "Outro", com o mesmo texto.
- Todo nome de pessoa sai sempre em letras maiúsculas, em qualquer peça (assinaturas, remetente e destinatário, capa, tabelas e textos dos modelos), mesmo que você o digite em minúsculas. O que você escreve nos textos livres fica como digitou.
- Cada pessoa ganha o campo opcional "Nome de guerra". Quando preenchido, essa parte sai em negrito dentro do nome completo; nas assinaturas, o nome inteiro sai em negrito. Em branco, o nome sai em maiúsculas, sem negrito.
- Os postos Sd EP, Sd EV, Cb EP e Cb EV passam a valer na conferência de quem é mais antigo entre sindicante e sindicado.
- O atalho que gera os PDFs, quando algo dá errado, mostra o erro em português numa janela que fica aberta; quando dá certo, não deixa janela aberta e abre a pasta dos PDFs.
- O manual explica o posto em lista e o nome de guerra, com imagens novas.

### Detalhe técnico

Spec #117, tickets #118 a #122.

- #118: campos de posto do roteiro viram `tipo: "escolha"` com `posto: true` e `OPCOES_POSTO` (`roteiro.js`); o texto gravado é o impresso; `M.postoParaTela`/`M.postoDaTela` (`assistente-motor.js`) abrem texto antigo como "Outro". `sindicancia-postos.lua` reconhece `sd ep`, `sd ev`, `cb ep`, `cb ev` com a força de `sd` e `cb`, com autoteste ampliado;
- #119: `\nomePessoa` (`\MakeUppercase`) é o ponto único da caixa alta, usado por todo `\get...Nome` e `\ValorCampo` de campo de nome; texto livre do editor rico não passa por ele; assinaturas com o nome inteiro em negrito (`\assinaturaPessoa` e derivados, `\assinaturaCentral`); cobertura em `tests/assinatura-caixa-alta.sh`;
- #120: dado opcional `<papel>NomeGuerra` e campo "Nome de guerra" no assistente; `\nomeGuerra{nome}{guerra}` (Lua, expansível) põe em negrito a palavra inteira, sem diferenciar maiúsculas nem acentos; `\get...Nome` com destaque e `\get...NomeSimples` sem, usado nas assinaturas;
- #119: o nome do destinatário do ofício (`oficioDestinatario`) passa por `\nomePessoa` em `\getOficioDestinatario`; `#118`: as listas de posto do sindicado e do titular do termo não têm "Civil" (a classe exige posto); `#120`: nome de guerra também separa palavras no hífen (`SOUZA-\textbf{LIMA}`);
- #122: os atalhos de compilação passam o registro a `ferramentas/resumo-erro.lua` (resumo em português; janela fica aberta até o Enter; sem janela, caixa de mensagem ou `geradas/ERRO-na-compilacao.txt`); sucesso fecha a janela e abre `geradas`; `tests/atalho-erro.sh` com `lualatex` falso;
- #121: `ferramentas/capturar-telas.js` ganha `tela-seletor-posto.png` e `tela-nome-de-guerra.png` (caso fictício); Parte I do manual (seção "Posto, nome e nome de guerra") e Parte II (`\nomePessoa`, `\nomeGuerra`, `resumo-erro.lua`), `docs/GLOSSARIO.md`; `AssistenteMotor.VERSAO` e `\ProvidesClass` sobem para 3.2.0; imagens e `assistente.sha256` regerados.

## 3.1.2 - 2026-12-12

### O que mudou para você

- Se, depois de extrair o pacote, o atalho que gera os PDFs falhava logo de cara com "A compilação falhou", agora ele se conserta sozinho e segue em frente. Isso acontecia quando o programa usado para extrair o arquivo estragava alguns arquivos internos do pacote.
- Se o lugar onde a pasta está não permitir esse conserto (por exemplo, um pen drive de certos tipos), o atalho explica o que fazer: extrair o pacote de novo no disco do computador ou com outro programa de extração.
- O PDF que você anexa a uma juntada agora é sempre gravado na pasta do caso, mesmo quando você escolheu a peça pela lista, e o aviso de juntada sem PDF mostra as juntadas certas.
- O programa nunca mais usa o documento de exemplo no lugar do seu: se faltar o PDF de uma juntada, a montagem para e avisa qual arquivo falta.
- O nome de quem assina agora sai sempre em letras maiúsculas, como no modelo, mesmo que você o digite em minúsculas. O posto, a graduação e a função continuam como você digitou.
- O assistente e as peças funcionam como na versão 3.1.1. No Windows nada muda.

### Detalhe técnico

Correção do pacote de Linux e macOS: certos extratores gravam cada link simbólico de `texlive/bin/<plataforma>/` (29 no zip: `lualatex`, `pdflatex`, `texlua` e os scripts de `texmf-dist/scripts`) como arquivo de texto de poucos bytes com o destino dentro. O `lualatex` virava um script que executava `luahbtex` sem formato e parava com `End of file on the terminal`.

- `pacote/reparar-atalhos.sh` (lido pelo `compilar.sh` do motor, que o atalho do caso e o `compilar.command` herdam) troca por link todo arquivo comum de até 200 bytes, de uma linha, sem espaços, cujo conteúdo é um caminho relativo existente a partir da pasta; qualquer outro arquivo fica como está. O link nasce com nome temporário e só então substitui o arquivo; se a criação falhar, a mensagem em português pede para extrair de novo em outro lugar e o atalho sai com código 1. Não roda com `USAR_TEX_DO_SISTEMA`;
- `ferramentas/empacotar.sh` leva o novo arquivo ao pacote;
- `tests/reparar-atalhos.sh` (em `tests/rodar.sh latex`) cobre atalho de texto, atalho relativo, arquivo pequeno que não é atalho, idempotência e falha do link; `tests/pacote-portatil.sh` troca os links do `bin` por texto e compila o caso fictício;
- `Anexos.incluir` grava todo PDF anexado (antes só 1..`caso.juntadas`, indefinido com a peça escolhida pelo seletor) e `Anexos.semPdf` calcula o aviso pelas juntadas que entram nas peças geradas; `tests/anexos.test.js` cobre;
- `\juntadaNumero` aponta para `./documentos/docjuntadaN.pdf`: caminho explícito, sem busca em `TEXINPUTS`, então o `docjuntada1.pdf` de demonstração do motor não substitui o do caso; sem o PDF, `modelos/juntada.tex` dá erro claro. `tests/caso-juntada-sem-pdf.sh` (em `tests/rodar.sh latex`) cobre com e sem PDF;
- Assinaturas em caixa alta: a macro `\nomeAssinatura{...}` (`\MakeUppercase`, como `\sind@cabLinha`) cobre só o nome em `\assinaturaPessoa`, `\assinaturaAdvogado*`, `\assinaturaCentral` (aplicada ao nome nos modelos, sem tocar no posto), `\reciboCienciaSindicado`, `\CarimboJunteSe`, rogo, responsável do menor e acareação dinâmica, e às linhas de assinatura próprias de `certidao`, `notificacao-previa`, `solicitacao-prorrogacao` e `termo-consentimento-prontuario`; `tests/assinatura-caixa-alta.sh` (em `rodar.sh latex`) compila nomes fictícios em minúsculas e acentuados e confere o PDF (#116);
- `AssistenteMotor.VERSAO` e `\ProvidesClass` sobem para 3.1.2; imagens e `assistente.sha256` regerados.

## 3.1.1 - 2026-12-12

### O que mudou para você

- O manual agora tem duas partes. A Parte I é para quem só vai usar o programa: passo a passo, com imagens das telas do assistente, para começar uma sindicância, fazer cada peça, continuar no dia seguinte, imprimir e assinar, atualizar o programa e saber o que fazer se der erro.
- A Parte II reúne a referência técnica, só para quem for adaptar o programa ou investigar um problema.
- O README e o LEIA-ME ficaram mais simples e descrevem o mesmo caminho da Parte I do manual.
- O texto que acompanha cada versão publicada passa a trazer só as novidades daquela versão.
- Os documentos técnicos (glossário, conformidade com a norma, revisão de proteção de dados e decisões de projeto) agora avisam, logo na abertura, que são para quem conhece o projeto.
- O programa em si não mudou: o assistente e as peças funcionam como na versão 3.1.0.

### Detalhe técnico

Versão só de documentação, imagens e testes de documentação; o comportamento do assistente e da classe não muda (`AssistenteMotor.VERSAO` e `\ProvidesClass` sobem para 3.1.1).

- `ferramentas/capturar-telas.sh` refaz as imagens das telas do assistente em `doc/imagens/` com o Chromium, sem janela, e grava a impressão digital dos arquivos do assistente; `tests/documentacao.test.js` falha se o assistente mudou sem regerar as imagens ou se o manual ou o README citam imagem inexistente (#103, #104);
- manual em duas partes (Parte I do usuário, Parte II técnica) e README e `LEIA-ME.txt` em duas camadas, com teste de jargão na parte do usuário do README, do `LEIA-ME.txt` e da Parte I do manual (#105 a #108);
- `ferramentas/notas-da-versao.sh` extrai do `CHANGELOG.md` só a seção da versão da tag, e o fluxo de publicação a usa como texto do release; `tests/changelog.test.js` confere o formato em duas camadas (#109);
- `pacote/LEIA-ME.txt` passa a descrever o caso em pasta (PDFs em `geradas/`, nomes `01_capa.pdf`...) e menciona o fluxo antigo em uma frase;
- frase de abertura nos documentos técnicos de `docs/` e em cada ADR (#110).

## 3.1.0 - 2026-12-12

### O que mudou para você

- O assistente agora trabalha peça por peça: você escolhe a peça que quer fazer, ele pergunta só o que ela precisa e marca como feita.
- Os dados do caso (autoridade, sindicante, sindicado, OM, NUP, portaria e objeto) são preenchidos uma vez e reaproveitados nas outras peças.
- Datas importantes, como a da portaria e a do comparecimento, ficam guardadas e já aparecem nas peças seguintes.
- A sindicância fica numa pasta própria, ao lado do programa, com três subpastas: entrada, geradas e assinadas. Os PDFs prontos saem em geradas, e a pasta assinadas nunca é alterada.
- Quem usava a versão 3.0.0 não perde o trabalho: o assistente reconhece o caso que ficou só no navegador e oferece gravá-lo na pasta, sem digitar nada de novo.
- Ao reabrir uma peça já assinada, o assistente avisa que a versão assinada continua intacta.
- Cada peça pode ser refeita ou repetida (por exemplo, mais de uma inquirição), e o arquivo do caso guarda tudo o que você fez.
- O cabeçalho do documento sai sempre em letras maiúsculas, e o pacote do Windows voltou a ser montado.
- Atenção: o caso agora vive numa pasta própria. Quem preferir o jeito antigo (tudo na pasta do programa) pode continuar assim.

### Detalhe técnico

Versão do assistente por peça e do caso em pasta. **Incompatibilidade de pastas:** o caso agora vive numa pasta própria, ao lado do motor, com `entrada/`, `geradas/` e `assinadas/`; o `main.tex`, o `dados/` e o `documentos/` passam a ficar em `entrada/`, e os PDFs saem em `geradas/` (no fluxo novo, não mais em `pecas/` nem na raiz). O fluxo antigo (tudo na pasta do pacote, saída em `pecas/`) continua valendo sem mudança, e os arquivos de dados da 3.0.0 compilam sem alteração. Um caso salvo só no navegador pela 3.0.0 é detectado e oferecido para ser gravado numa pasta.

### Assistente: peça por peça

- a primeira tela oferece "Continuar o último caso", "Abrir caso", "Abrir pasta do caso" e "Nova sindicância"; o assistente abre com rito, natureza e sigilo e passa a um seletor de peças por fase do rito, que marca cada peça como feita ou não feita e leva as incompatíveis com o rito e a natureza para "Outras peças", ainda escolhíveis (#87);
- pergunta só o que a peça escolhida pede, com aviso das peças anteriores ainda não feitas (#88);
- ficha "Dados do caso" (autoridade, sindicante, sindicado, OM, NUP, portaria e objeto), aberta a qualquer momento: preenchida uma vez, corrigível, e cada peça pergunta só o que está em branco; dado do caso não vira sugestão de outra peça (#89);
- marcos do caso (portaria, publicação em BI, ciência do sindicado, inquirição, encerramento da instrução) guardados e reaproveitados nas peças seguintes, como a data do comparecimento do sindicado e o fim do prazo atual na prorrogação; emenda ao ADR 0008 (#90);
- peça feita ao gerar os arquivos: fica marcada, conserva as respostas, pode ser reaberta para corrigir, e as peças feitas com valor antigo de um dado do caso são apontadas; gerar marca só a peça escolhida, o percurso completo marca todas (#91);
- "Nova peça deste tipo" para inquirição, juntada, despacho e comparecimento, cada ocorrência em branco; a pergunta de quantas testemunhas deixa de existir;
- peças assinadas reconhecidas pelo nome na pasta `assinadas/`: ao reabrir uma peça já assinada, a tela avisa que a versão assinada continua intacta e que o que for feito é outra versão;
- o arquivo do caso baixado (`caso-sindicancia.caso`) leva o estado inteiro (dados e marcos, respostas, peças feitas, peça escolhida, tela em que parou, numeração por série) e a versão do assistente; arquivos de cópia de segurança antigos continuam abrindo; a cópia de segurança passa a se chamar arquivo do caso (#94, ADR 0011);
- `main.pdf` acumulado: com uma peça escolhida, o `main.tex` leva as peças já feitas mais a escolhida, na ordem do rito, a partir das respostas guardadas, e a Conferência olha só essas; também sai um PDF por peça.

### Motor e caso lado a lado

- a sindicância fica numa pasta ao lado do motor (a pasta `sindicanciaEB` do pacote, trocada a cada versão), com `entrada/` (`main.tex`, `dados/`, `documentos/`), `geradas/` e `assinadas/`; os atalhos de compilação do caso (modelos em `caso/` do pacote) acham o motor sozinhos, compilam `entrada/` e gravam só em `geradas/`, com PDFs `NN_tipo_numero.pdf` sem nome de pessoas; `assinadas/` nunca é tocada (nem a separação de peças aceita essa pasta como saída); o atalho avisa, sem parar, se o motor for de outra versão que a registrada no caso, e, sem motor, avisa e não cria nada; o pacote passa a levar `VERSAO.txt` (ADR 0010, #93);
- no Chrome e no Edge, o assistente confere o motor ao lado, cria `entrada/`, `geradas/` e `assinadas/` (com `assinadas/antigos/`), grava só o que cria ou substitui, nunca apaga, e reabre a pasta do caso;
- nos demais navegadores, o `.zip` traz a pasta do caso pronta, com a mesma estrutura, os atalhos e permissão de execução nos `.sh` e `.command` (#96);
- migração: o caso que a 3.0.0 deixou só no navegador é detectado e o assistente oferece gravá-lo numa pasta, sem redigitar nada (#97).

### Documentação

- manual, `LEIA-ME.txt` e README descrevem o seletor de peças, o caso em pasta, o arquivo do caso, os dados e marcos do caso, a peça feita e repetida e as peças assinadas; glossário com os termos novos; ADRs 0010 e 0011 e emenda ao 0008 (#100).

### Correções

- o arquivo do caso gravado na pasta e no `.zip` passa a trazer a peça da geração atual como feita (e os valores usados), pois a marca agora vem antes de montar o arquivo, e é desfeita se a gravação falhar; o botão "Criar a pasta do caso e gravar" deixa de tratar o clique como migração;
- peças que usam o NUP (capa, comparecimentos, precatória, DIEx e outras) perguntam o NUP quando está em branco;
- o percurso completo parte de ao menos uma testemunha;
- o aviso de peça assinada é recalculado ao usar "Nova peça" e vale por tipo de peça;
- o nome da pasta do caso é pedido num campo próprio (Criar/Cancelar), não mais numa caixa do navegador; texto da tela final corrigido (`geradas/`); "Abrir caso" aparece uma só vez na primeira tela.

- o cabeçalho institucional sai sempre em caixa alta, também as linhas acima e abaixo do nome da OM, qualquer que seja a forma como foram escritas: o nome da OM pode ficar em caixa baixa nos dados e no assistente, para ser reaproveitado no corpo dos textos;
- o pacote do Windows voltou a montar: a extração do instalador do TeX Live usa o PowerShell, porque o `unzip` deixou de existir no runner.

## 3.0.0 - 2026-12-11

### O que mudou para você

- A licença mudou: o programa agora é software livre (AGPL), e os documentos que você produz com ele continuam livres de qualquer condição.
- Todos os campos de texto longo do assistente ganharam um editor com negrito, itálico, sublinhado e listas, além de desfazer e refazer.
- O assistente sugere o número do próximo documento (DIEx, ofício, carta precatória, portaria) a partir do anterior; o campo continua livre.
- Cada notificação pergunta se vai para um militar (DIEx) ou para uma pessoa ou órgão de fora (ofício), e o documento já sai com o cabeçalho certo.
- O cabeçalho da OM aceita quantas linhas forem necessárias.
- A Conferência aponta os textos que ainda têm partes por preencher e as juntadas sem PDF anexado.
- Foi feita uma revisão completa do assistente: telas sem termos técnicos, modo escuro legível, textos sem pontuação duplicada e vários pequenos erros corrigidos.
- Atenção: nos campos com editor, o que for digitado aparece como texto comum.
- No Chrome e no Edge, o assistente grava os arquivos direto na pasta do programa; nos outros navegadores, baixa um arquivo compactado.

### Detalhe técnico

### Licença

- as versões posteriores à 2.4.0 deixam de ser MIT e passam a ser software livre sob a GNU Affero General Public License, versão 3 (arquivo `LICENSE`); os documentos produzidos com o programa ficam fora das condições da AGPL, pela permissão adicional em `PERMISSAO-ADICIONAL.md`; as versões até a 2.4.0, inclusive, continuam MIT;
- o pacote do usuário passa a levar o `LICENSE`, a `PERMISSAO-ADICIONAL.md` e o `THIRD_PARTY_NOTICES.md`.

### Editor de texto em todos os campos longos

- os 60 campos de texto longo do assistente ganham o editor: 27 em bloco (parágrafos e listas: despacho, DIEx, ofício, relatórios, manifestações do art. 8º e complemento do reconhecimento de dívida) e 33 em linha (entram no meio de uma frase: só negrito, itálico e sublinhado, com os botões de parágrafo e lista desativados e o trecho do documento em volta); rascunhos antigos geram os mesmos arquivos de antes (#77).

### Cabeçalho institucional

- novos comandos repetíveis `\linhaCabecalhoAcima` e `\linhaCabecalhoAbaixo` para quantas linhas a OM precisar; os quatro comandos antigos continuam valendo; o assistente ganha duas listas editáveis com prévia (#70).

### Assistente

- editor de texto no campo do despacho: negrito, itálico, sublinhado, listas com marcadores e numeradas, desfazer, refazer, colar como texto limpo e atalhos de teclado; o texto é guardado em Markdown mínimo e convertido em LaTeX pelo motor, com escape de todos os caracteres especiais (#69, ADR 0006);
- atenção: nos campos com editor, LaTeX digitado à mão passa a aparecer como texto comum; a classe passa a usar o pacote `ulem`.
- os números de documento (DIEx, ofício, carta precatória, portaria e outros documentos) já vêm sugeridos: o próximo da série, no formato do anterior (001 depois 002; 012/2026 depois 013/2026). O campo continua livre e a série segue o número digitado (#76, ADR 0009).

- cada notificação (prévia, novo sindicado, diligências complementares, vista para alegações, solução e débito) ganha a pergunta "Para quem vai esta notificação?": militar (DIEx) ou pessoa ou órgão externo (Ofício). A resposta já vem sugerida pela forma de entrega (postal, e-mail e edital sugerem Ofício), define o cabeçalho do documento e a série do número sugerido; a Conferência aponta números repetidos na série certa. Novo comando `\notificacaoTipo{diex|oficio}` (e `\notificacaoDebitoTipo`); sem ele, tudo sai como antes (DIEx).
- a Conferência passa a apontar os textos que ainda trazem partes por preencher entre colchetes (por exemplo `[autoridade posto]` ou `[objeto]`, que aparecem quando os dados gerais ainda não foram respondidos e a pessoa só avançou), com o botão "Ir para este campo"; só conta o marcador exato que o assistente gera, então colchetes escritos de propósito (`[sic]`, `[1]`, `[Sindicante]`) não são apontados (#82).

### Revisão final do assistente (#80)

Percurso completo no navegador, com dados fictícios, do atalho ao PDF. Corrigido:

- telas com jargão: ajudas, exemplos e valores iniciais vindos dos arquivos de dados mostravam comandos LaTeX (`\dataDocumento{...}`, `\PergResp`, `\item`, `\noindent`), nomes de arquivo `.tex` e a palavra "LaTeX" em 22 campos; agora não aparece nada disso, e um teste acusa se voltar;
- a introdução do relatório vinha com `%` e `\SeCampoPreenchido` no editor;
- modo escuro: botões e passo atual do roteiro saíam com texto branco sobre azul claro (contraste insuficiente) e a barra de rolagem ficava clara;
- a tela final perdia o foco do teclado;
- o trecho em volta dos campos em linha tinha espaço antes da vírgula;
- na portaria de denúncia anônima (Anexo B), o assistente perguntava uma "síntese dos fatos" que esse modelo não usa, com o trecho do modelo do Anexo A; a pergunta saiu dessa rota;
- o cabeçalho de Ofício da notificação prévia saía "OFÍCIO Nº" e "NUP:"; passa a sair "Ofício nº" e "EB:", como `modelos/oficio.tex` e o DIEx;
- ao baixar ou abrir a cópia de segurança, a tela avisa que os PDFs anexados às juntadas não entram nela (e a etapa de cada juntada e a Conferência repetem o aviso); "Abrir cópia" com arquivo inválido deixa de usar janela do navegador;
- a Conferência lista as juntadas ainda sem PDF anexado;
- "Apagar dados salvos" e "Abrir cópia de segurança" descartam os PDFs anexados ao caso anterior (antes eles iam para o .zip ou para a pasta do caso novo); ao abrir uma cópia, a tela diz que os PDFs precisam ser anexados de novo;
- o aviso ao fechar a página também aparece quando só há PDFs anexados ainda não entregues (o salvamento automático não o apaga); some depois que o .zip é gerado ou a pasta é gravada;
- texto que termina em negrito, itálico ou sublinhado não ganha mais ponto duplo: o ponto final entra dentro da marca;
- enquanto a pergunta "Para quem vai esta notificação?" não é respondida, o número já segue a série do tipo sugerido (Ofício para AR, e-mail e edital), também no registro e na Conferência;
- "Gravar na pasta do pacote" grava o `main.tex` por último e, se falhar no meio, diz quais arquivos já foram gravados e que a pasta deve ser refeita;
- a sugestão de resposta vinda de outra peça passa a vir da peça mais adiante no rito que já tenha resposta, e não da última chave escrita (ADR 0008);
- novos testes: nenhum texto de tela com jargão e o trecho fixo dos campos em linha precisa aparecer nos modelos.

Incompatibilidades desta série de mudanças do assistente (#69 a #80):

- nos campos com editor, LaTeX digitado à mão deixa de valer e sai como texto comum; a classe passa a usar o pacote `ulem`;
- o caso é salvo sozinho no armazenamento do navegador (localStorage); a cópia de segurança `.json` não inclui os PDFs anexados;
- números de documento vêm sugeridos por série (DIEx, Ofício, Carta precatória, Portaria, Documento); número em branco continua usando `\proximoDiex` e `\proximoOficio`;
- notificações saem como DIEx ou Ofício conforme a resposta; sem resposta, como DIEx.

### Pacote do usuário

- o assistente grava os arquivos e os PDFs das juntadas direto na pasta do pacote no Chrome e no Edge, avisando antes de substituir arquivos existentes; nos demais navegadores continua baixando o `.zip`;
- o TeX portátil fica fixo no TeX Live 2026: quando o CTAN passar para o 2027, a montagem usa a versão final congelada do 2026 no arquivo histórico, e falha se o TeX instalado for de outro ano.

## 2.4.0 - 2026-12-06

Versão do pacote do usuário com TeX portátil: um zip por sistema, que compila sem instalar nada e sempre com o TeX testado, e fonte fixa. Não há incompatibilidades: o `main.tex` e os arquivos de dados da 2.3.0 compilam sem mudança.

### Novidades

- pacote do usuário com TeX portátil: o release passa a ter um zip por sistema (`sindicanciaEB-windows.zip`, `sindicanciaEB-macos.zip` e `sindicanciaEB-linux.zip`), cada um com um TeX Live mínimo na pasta `texlive/`; não é preciso instalar o LaTeX (#57);
- os atalhos de compilação usam sempre o TeX da pasta `texlive/`, mesmo que o computador tenha outro instalado, e ignoram as variáveis `TEX*` do ambiente; compilam sem `latexmk` e sem Perl, repetindo o LuaLaTeX até as referências se estabilizarem;
- atalho `compilar.command` para o macOS, que tira a quarentena dos arquivos baixados;
- CI monta o TeX portátil e testa o pacote como o usuário o usa no Linux, no Windows e no macOS; no Linux, a suíte LaTeX inteira roda também com o TeX portátil;
- `ferramentas/montar-texlive.sh` e `pacote/texlive-pacotes.txt`;
- fonte fixa: a classe usa sempre a TeX Gyre Termes, equivalente à Times, e o PDF sai igual em qualquer computador;
- manual: seção "Compilar pelo pacote do usuário", com o passo a passo no Windows, no macOS e no Linux.

### Atenção ao atualizar

- o `sindicanciaEB.zip` sem TeX deixa de existir;
- o pacote do usuário não deve mais ser compilado pelo TeXstudio ou outro editor, que usariam outro TeX;
- quem tinha Times New Roman ou Liberation Serif instalada passa a ver a TeX Gyre Termes: o desenho das letras é quase igual, mas a quebra de linhas e de páginas pode mudar um pouco.

## 2.3.0 - 2026-12-03

Versão do assistente passo a passo, do parcelamento da dívida em dano ao erário, da separação das peças em PDFs próprios e do pacote do usuário. Não há incompatibilidades: o `main.tex` e os arquivos de dados da 2.2.0 compilam sem mudança, e o `main.pdf` continua saindo com os autos completos.

### Novidades

- assistente passo a passo, `ferramentas/assistente.html`: pergunta quem preenche (o sindicante começa pela capa; a Seção de Apoio Jurídico tem todos os anexos, da portaria à solução), faz perguntas sobre o caso e segue as peças na ordem do rito, uma pergunta por tela, com explicação e artigo; gera um `.zip` com o `main.tex` e a pasta `dados/` preenchidos, funciona sem internet e salva rascunho `.json`. Substitui o formulário de dados do #45 (#47);
- separação das peças: a cada compilação do `main.tex` com `latexmk`, cada peça ativada sai também num PDF próprio na pasta `pecas/`, com nome `<ordem>-<modelo>[-<número>].pdf` (por exemplo, `01-capa.pdf`, `03-juntada-1.pdf`, `12-carta-precatoria-001.pdf`) e título interno vindo do marcador da peça; a juntada leva as páginas do documento juntado; comando avulso `texlua ferramentas/separar-pecas.lua` para quem compila sem `latexmk`; a limpeza apaga só os PDFs registrados em `pecas/.registro`, nunca arquivos do usuário; `pecas/` fica fora do Git; no Overleaf só sai o `main.pdf` (#48; #49 a #52);
- parcelamento da dívida em sindicância de dano ao erário: modelos `requerimento-parcelamento` (Anexo I) e `decisao-parcelamento` (Anexo J) das EB10-IG-13.002, com `\parcelamentoDecisao{deferido|indeferido}` (art. 13, III e IV; art. 35) (#44);
- lista de conferência humana dos arts. 9º e 10 das EB10-IG-13.002 (pagamento indevido de pessoal) no manual e no mapa de conformidade (#44);
- ADR 0005: os Anexos A, K, L e M das EB10-IG-13.002 ficam fora do projeto (#44);
- pacote do usuário: `sindicanciaEB.zip`, anexado ao release, com só o necessário para preencher e compilar (modelos, dados, assistente, manual em PDF, `LEIA-ME.txt` e os atalhos `compilar.bat` e `compilar.sh`, que compilam com `latexmk` e LuaLaTeX e abrem a pasta `pecas/`) (#55);
- manual: seções "Assistente passo a passo" e "Peças em PDFs separados".

### Validações novas

- parcelamento acima de sessenta parcelas (art. 35, § 5º, III) (#44).

## 2.2.0 - 2026-12-03

Versão de suporte à sindicância de dano ao erário (EB10-IG-13.002) e de lançamento do manual do usuário. Não há incompatibilidades: sem `\danoErario{sim}` e sem `\juntadaForma{carimbo}`, os documentos saem como na 2.1.0.

### Novidades

- juntada pelo carimbo "Junte-se aos autos" no próprio documento, com `\juntadaForma{carimbo}` (art. 24, VII; Anexo L) (#17);
- sindicância de dano ao erário segundo as EB10-IG-13.002 (Portaria C Ex nº 2.730/2026): `\danoErario{sim}` e `\tipoDano{...}` (#7; ADR 0004);
- modelos `matriz-responsabilizacao` (Anexo D), `ficha-qualificacao-responsavel` (Anexo E), `demonstrativo-debito` (Anexo F), `solucao-dano-erario` (Anexo G), `notificacao-debito` (Anexo H) e `termo-reconhecimento-divida` (Anexo B);
- o relatório imprime e exige as manifestações do art. 8º conforme o tipo de dano;
- `\notificacaoCanal` aceita `ar`, `email` e `edital-dou` em dano ao erário (art. 8º, §§ 2º e 3º);
- dados de exemplo em `dados/dados-dano-erario.tex` e cenário `tests/cenario-dano-erario.tex`;
- manual do usuário em LaTeX, no estilo dos manuais do CTAN (`doc/sindicanciaEB-manual.tex`), compilado no CI e anexado aos releases.

### Validações novas

- relatório de dano ao erário sem Matriz, Ficha, Demonstrativo ou referência ao SIAFI (art. 7º);
- solução do Anexo Z em sindicância de dano ao erário (ADR 0004);
- canais `ar`, `email` e `edital-dou` fora de dano ao erário.

## 2.1.0 - 2026-12-02

Versão de revisão de conformidade com as EB10-IG-09.001 (2ª edição, 2024). Cada anexo e cada regra do corpo da norma foi conferido contra os modelos e as validações; os achados estão nas issues #5 a #33 e o resultado em `docs/CONFORMIDADE-EB10-IG-09.001.md`.

### Correções

- notificações dos Anexos I e J voltam a informar o prazo de três dias úteis e o rol de direitos de defesa do sindicado, exigidos pelo art. 33, § 1º (#5, #6);
- notificações I, J e K voltam a citar a portaria instauradora; a K recupera a cláusula dos demais atos de defesa (#10);
- portarias dos Anexos A e B: prazo "a contar do primeiro dia útil do recebimento" (ADR 0001) e texto completo do Anexo B (#8, #9, #18);
- termo de testemunha: alerta do art. 346 do CPM à testemunha compromissada e impressão da profissão (art. 11) (#12, #26);
- fecho dos termos de inquirição registra o compromisso de sigilo das testemunhas da inquirição (#14);
- carta precatória pede inquiridor oficial, aspirante a oficial, subtenente ou sargento aperfeiçoado (#11);
- alegações finais: prazo "contados do recebimento desta notificação" (#13);
- notificações não imprimem mais "pelo canal direta" (#29).

### Novidades

- modelo `termo-inquiricao-denunciante`, com o alerta do art. 8º, § 1º (#25);
- certidões `nao-comparecimento-sindicado`, `inercia-sindicado`, `testemunha-ausente` e `publicacao-prorrogacao` (arts. 9º, 10, § 2º, e 31, § 2º) (#28, #31);
- comandos `\sindicanteAntiguidade`, `\sindicanteAperfeicoamento`, `\inquiricaoTestemunhaPapel`, `\inquiricaoTestemunhaIndicadaPor`, `\inquiricaoJustificativaOrdem`, `\certidaoDataAto`, `\certidaoAto`, `\certidaoPessoa`, `\certidaoProrrogacaoDias` e `\certidaoBoletim`;
- `\notificacaoCanal` aceita `direta` ou `comandante`;
- documentação: `docs/GLOSSARIO.md`, ADRs em `docs/adr/` e seção de dados pessoais em `docs/REVISAO-JURIDICA-LGPD.md` (#33);
- referência normativa da EB10-IG-13.002 (Portaria C Ex nº 2.730/2026) e modelos `.docx` em `bases/`.

### Validações novas

Estas regras passam a impedir a compilação de dados que contrariam a norma:

- grau e precedência do sindicante sobre o sindicado (art. 7º; tabela em `sindicancia-postos.lua`) (#24);
- denunciante ouvido em primeiro lugar e testemunhas do denunciante antes das do sindicado (arts. 8º e 18) (#25);
- prioridade urgente ou urgentíssima no rito sumário (art. 28, VI) (#27);
- prorrogação de até vinte dias corridos (arts. 30 e 31) (#28);
- notificação por intermédio do comandante quando o sindicado é de outra OM (art. 32, § 2º) (#29);
- prazo de alegações finais de cinco dias corridos (art. 33, § 2º) (#13).

### Atenção ao atualizar

- sindicante de mesmo posto do sindicado precisa de `\sindicanteAntiguidade{...}`; sargento sindicante precisa de `\sindicanteAperfeicoamento{...}`;
- `\prorrogacaoPrazo` deve começar pelo número de dias (por exemplo, `20 (vinte) dias corridos`);
- `\vistaAlegacoesPrazo`, se usado, deve ser `5 (cinco) dias corridos`;
- `\notificacaoCanal` só aceita `direta` ou `comandante`;
- os termos de inquirição não imprimem mais CPF nem celular (LGPD, art. 6º, III) (#32).

## 2.0.0 - 2026-06-28

Versão principal de adequação à Portaria C Ex nº 2.394/2024 e às EB10-IG-09.001 (2ª edição, 2024).

### Principais alterações

- estado formal de rito, natureza, parte principal, sigilo e transições;
- suporte a sindicância sem sindicado e posterior conversão processual;
- implementação dos anexos A, B, Z e AA;
- cabeçalhos das portarias A e B organizados em linhas próprias, no padrão visual de DIEx;
- PDF demonstrativo público com exemplos de todos os anexos, do A ao AA;
- certidões genéricas e variantes normativas;
- modos de documento padrão, adaptado e personalizado;
- participantes, prazos, recursos e dependências normativas estruturados;
- inquirições, acareações, notificações e cartas precatórias revisadas;
- controle de cronologia e do intervalo da foliação manual, além de sigilo e prorrogação;
- relatório complementar, solução, publicação e notificação;
- matriz automatizada de cenários positivos e testes de rejeição normativa.

### Incompatibilidades com a versão 1.0.0

- os dados gerais devem informar a data de publicação e de recebimento da portaria;
- cada ato, exceto a capa, deve possuir data específica e chave cronológica;
- documentos processuais exigem natureza processual e sindicado identificado;
- expedientes, notificações, inquirições e prorrogações possuem novos campos obrigatórios;
- portarias anteriores a 1º de janeiro de 2025 não são aceitas por esta versão.

Os anexos A, B, Z e AA são mantidos apenas como referência da Seção de Apoio Jurídico e não integram o fluxo de elaboração do sindicante.

Consulte `README.md` e `docs/CONFORMIDADE-EB10-IG-09.001.md` antes de migrar uma sindicância criada na versão 1.0.0.

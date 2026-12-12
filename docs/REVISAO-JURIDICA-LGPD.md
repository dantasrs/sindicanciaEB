# Revisão técnica do termo médico sob a perspectiva da LGPD

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

## Status da revisão

Esta é uma revisão técnica e documental. **Não constitui parecer jurídico nem aprovação institucional.** Antes do uso real, o texto deve ser validado pelo setor jurídico, pelo encarregado de dados e, quando aplicável, pela autoridade de saúde competente da organização militar.

## Referências oficiais consultadas

- [Lei nº 13.709/2018 - LGPD, texto atualizado](https://www2.camara.leg.br/legin/fed/lei/2018/lei-13709-14-agosto-2018-787077-normaatualizada-pl.html)
- [Guia da ANPD sobre tratamento de dados pessoais pelo Poder Público](https://www.gov.br/anpd/pt-br/centrais-de-conteudo/materiais-educativos-e-publicacoes/guia-poder-publico-anpd-versao-final.pdf)
- [Lei nº 13.787/2018 - digitalização e manuseio de prontuário](https://www.planalto.gov.br/ccivil_03/_ato2015-2018/2018/lei/L13787.htm)

## Principais conclusões

1. Informações de saúde são dados pessoais sensíveis. O consentimento, quando utilizado, deve ser específico, destacado e vinculado a finalidades específicas.
2. O consentimento não é a única hipótese possível. A LGPD também prevê tratamento sem consentimento em situações determinadas, inclusive quando indispensável ao exercício regular de direitos em processo administrativo. A escolha da hipótese legal deve ser feita pelo controlador com análise do caso concreto.
3. Órgãos públicos devem informar finalidade, procedimentos, identificação do controlador, compartilhamentos, duração do tratamento e canal para exercício de direitos.
4. O acesso ao prontuário não deve ser genérico. É necessário delimitar documentos, período, finalidade, destinatários e retenção, observando necessidade e minimização.
5. A guarda e o manuseio de prontuários exigem integridade, autenticidade, confidencialidade e controle de acesso.

## Alterações incorporadas ao modelo

O modelo passou a exigir:

- identificação do controlador;
- finalidade específica;
- escopo dos documentos e informações;
- período dos registros;
- pessoas ou unidades autorizadas;
- prazo ou critério de retenção;
- canal para exercício de direitos;
- manifestação específica e destacada;
- informação sobre revogação;
- separação entre consentimento e eventual hipótese legal independente.

## Pontos que exigem decisão institucional

Antes de aprovar o modelo, o jurídico e o encarregado de dados devem definir:

- quem é formalmente o controlador no contexto da sindicância;
- qual hipótese do art. 11 da LGPD sustenta cada operação de tratamento;
- se o consentimento é apropriado diante da relação hierárquica e do contexto funcional;
- quais documentos médicos são estritamente necessários;
- quem poderá acessar os dados e como os acessos serão registrados;
- prazo de retenção e destinação após o encerramento;
- procedimento para revogação e exercício dos direitos do titular;
- forma segura de requisição, recebimento, armazenamento e juntada;
- necessidade de relatório de impacto ou consulta ao encarregado.

## Critério de liberação

O arquivo `modelos/termo-consentimento-prontuario.tex` deve ser tratado como **modelo sujeito a aprovação local**. A validação automática evita campos vazios e placeholders, mas não comprova a adequação jurídica do tratamento.

## Dados pessoais nos autos e no repositório

Revisão de 02/12/2026 (#32 e #33). Além do prontuário, os autos tratam dados pessoais de sindicados, testemunhas, denunciantes e escrivães.

### O que o modelo coleta

| Dado | Onde | Base na norma |
|---|---|---|
| Nome, posto ou graduação, OM | Todas as peças | Arts. 6º e 24, III |
| Data de nascimento, naturalidade, estado civil, filiação, residência, profissão, local de trabalho, parentesco, identidade | Termos de inquirição (Anexos P e Q) | Art. 11 |
| CPF do sindicado | Somente no termo de consentimento para acesso a prontuário | Identificação do titular no consentimento |
| Depoimentos, provas e documentos juntados | Termos, juntadas e PDFs em `documentos/` | Arts. 24 e 33 |

### Minimização

Desde a revisão, os termos de inquirição **não imprimem CPF nem celular**. Nenhum dos dois consta da qualificação do art. 11, e a LGPD manda limitar o tratamento ao mínimo necessário (art. 6º, III). Os comandos `\testemunhaCPF`, `\testemunhaCelular` e `\sindicadoCelular` continuam aceitos, mas não aparecem nos termos. Os demais campos de qualificação são opcionais: preencha só o que for necessário ao caso.

### Risco no repositório

O `.gitignore` impede a publicação de PDFs reais em `documentos/`, mas **não protege os arquivos `dados/*.tex`**, que são modelos versionados. Quem preencher esses arquivos com dados reais e fizer commit vai publicá-los. Para um caso real:

1. trabalhe numa cópia **privada** do projeto, nunca num fork público;
2. não faça push de `dados/` preenchidos para repositórios públicos;
3. confira `git status` e `git diff` antes de cada commit;
4. siga a política de retenção e descarte da OM para os arquivos locais e os PDFs gerados.

## Salvamento automático no assistente

Revisão de 11/12/2026 (#73, ADR 0007). O assistente (`ferramentas/assistente.html`) passou a guardar o caso no armazenamento do navegador (`localStorage`), e **não vale mais** a afirmação de que ele "não guarda nada". Continua valendo que **nada sai do computador**: a página não faz conexões de rede (política de segurança de conteúdo com `connect-src 'none'`).

- **O que fica guardado:** todas as respostas do caso, que incluem dados pessoais de sindicado, testemunhas e denunciante, sem criptografia, no perfil do navegador de quem usa o computador.
- **Quem pode ver:** quem usar o mesmo perfil do navegador. Em alguns navegadores, qualquer página local aberta nesse perfil também poderia ler esse armazenamento.
- **Transparência e controle:** aviso fixo na tela e botão "Apagar dados salvos neste navegador", com confirmação. O arquivo do caso (antes chamado "cópia de segurança", ADR 0011) é baixado só quando o usuário pede e contém os mesmos dados; no Chrome e no Edge, o caso também é gravado na pasta do caso, no próprio computador: guarde-os conforme a política da OM.
- **Pontos para o encarregado de dados:** definir retenção e descarte do navegador e das cópias de segurança nos equipamentos da OM, e vedar o uso em computador compartilhado sem apagar os dados ao terminar.

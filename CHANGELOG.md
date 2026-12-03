# Histórico de versões

## Não lançado

### Correções

- notificações dos Anexos I e J voltam a informar o prazo de três dias úteis e o rol de direitos de defesa do sindicado (#5, #6);
- notificação do Anexo K volta a citar a portaria instauradora e a cláusula dos demais atos de defesa (#10).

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

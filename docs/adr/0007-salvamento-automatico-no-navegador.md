# ADR 0007 — Salvamento automático do caso no navegador

_Documento técnico, para quem conhece o projeto. Quem vai só usar o programa deve começar pela Parte I do manual._

- **Data:** 11/12/2026
- **Status:** aceito
- **Issue:** #73 (spec #63)

## Contexto

O assistente (`ferramentas/assistente.html`) prometia que nada era guardado: fechar a aba sem baixar o rascunho perdia o trabalho. O spec #63 pede salvamento automático, sem rede, com aviso fixo e um botão para apagar. O armazenamento do navegador em páginas abertas de arquivo local (`file://`) varia entre navegadores, então o comportamento foi testado antes de prometer.

## Teste

Chromium 158 (Linux), perfil novo, controlado pelo protocolo de depuração, com o pacote montado por `ferramentas/empacotar.sh` e copiado para duas pastas (`A` e `B`).

| Situação | Resultado |
|---|---|
| `window.localStorage` em página `file://` | disponível, sem erro |
| Responder uma pergunta, fechar o navegador (encerramento normal), reabrir a mesma página | caso recuperado |
| Abrir o pacote copiado para outra pasta (`B`), mesmo perfil | caso recuperado: todos os arquivos `file://` compartilham o mesmo armazenamento |
| Renomear a pasta e reabrir | caso recuperado |
| Outro perfil do navegador (ou outro usuário do computador) | vazio |
| Botão "Apagar dados salvos neste navegador" (com confirmação), reabrir em qualquer pasta | vazio |
| Fechar o processo à força logo após digitar | o dado pode não ter ido ao disco (o navegador grava com atraso de alguns segundos) |

## Não verificado

- **Firefox, Safari e Edge.** Sabe-se que o Firefox trata cada arquivo local como origem própria (`privacy.file_unique_origin`), o que faria o caso ficar preso ao caminho exato do arquivo: uma pasta nova não o recuperaria. Não foi testado.
- Navegadores em modo privativo ou com dados limpos ao fechar: o armazenamento some ao fechar.

## Decisão

1. O caso (mesmo formato do rascunho, `versao: 1`) é gravado no `localStorage` a cada alteração e ao trocar de tela. A lógica de serializar e restaurar fica em `ferramentas/assistente-armazenamento.js`, sem DOM, e é testada em Node (`tests/armazenamento.test.js`). O arquivo de cópia de segurança usa o mesmo formato, portanto rascunhos antigos continuam abrindo.
2. Um aviso fixo diz que o caso fica só neste navegador e neste computador, e mostra a hora do último salvamento. O botão "Apagar dados salvos neste navegador" pede confirmação e remove o registro. Se o navegador negar o acesso, o aviso muda para pedir a cópia de segurança, e fechar a aba passa a pedir confirmação.
3. "Salvar rascunho" passa a "Baixar cópia de segurança" e "Abrir rascunho" a "Abrir cópia de segurança".
4. A política de segurança de conteúdo não muda: `connect-src 'none'` já impede qualquer envio, e `localStorage` não precisa de permissão extra.

## Mitigação e orientação ao usuário

- **Atualizar o pacote:** antes de extrair uma versão nova em outra pasta, baixe a cópia de segurança. Em navegadores que separam o armazenamento por arquivo, o caso não aparecerá na pasta nova; abra a cópia de segurança nela.
- **Navegadores que compartilham o armazenamento entre arquivos locais (como o testado):** o caso aparece em qualquer cópia do assistente aberta no mesmo perfil, e qualquer outra página local aberta nesse perfil poderia lê-lo. Em computador compartilhado, apague os dados ao terminar.
- O caso não é criptografado: quem usa o mesmo perfil do navegador o vê.
- O aviso na tela não promete persistência: só diz onde os dados ficam e como apagá-los.

## Consequências

- A afirmação "nada é guardado" sai do cabeçalho do HTML, do manual, do README e de `docs/REVISAO-JURIDICA-LGPD.md`. Passa a valer "nada sai do computador".
- O armazenamento do navegador passa a ser dado pessoal em repouso no equipamento do usuário, sujeito à política de retenção e descarte da OM.

Nota (v3.1.0): a "cópia de segurança" passou a se chamar "arquivo do caso" (ADR 0011).

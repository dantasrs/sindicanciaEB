# Avisos sobre conteúdo de terceiros

A licença do projeto (GNU AGPL, versão 3, arquivo `LICENSE`, com a permissão adicional de `PERMISSAO-ADICIONAL.md`) cobre o código, a classe LaTeX, os modelos, o assistente e a documentação original, salvo indicação expressa em contrário. As versões até a 2.4.0, inclusive, foram publicadas sob a licença MIT.

A licença do projeto **não concede direitos** sobre materiais cuja autoria, titularidade ou regime jurídico pertençam a terceiros, especialmente os itens abaixo.

## `bases/`

A pasta `bases/` reúne cópias de referência da **EB10-IG-09.001, 2ª edição, 2024**, aprovada pela Portaria - C Ex nº 2.394, de 5 de dezembro de 2024, e modelos documentais derivados dessa referência normativa.

Esses arquivos são mantidos para rastreabilidade e conferência do desenvolvimento. Eles não são relicenciados pelo autor deste projeto. A reprodução, redistribuição e utilização devem observar o regime jurídico do documento de origem e as regras aplicáveis do Exército Brasileiro e da administração pública.

## `figs/`

`figs/Coat.pdf` é um elemento gráfico institucional utilizado no cabeçalho dos modelos. Símbolos, brasões, marcas e identidades visuais oficiais não são abrangidos pela licença deste projeto. O usuário deve confirmar se possui autorização e se o uso pretendido respeita as normas institucionais aplicáveis.

## `texlive/` nos pacotes do usuário

Os pacotes do release (`sindicanciaEB-windows.zip`, `sindicanciaEB-macos.zip` e `sindicanciaEB-linux.zip`) trazem, na pasta `texlive/`, uma instalação mínima do **TeX Live**, montada por `ferramentas/montar-texlive.sh` com os pacotes de `pacote/texlive-pacotes.txt`. Cada componente mantém a licença própria (GPL, LPPL, OFL, entre outras), descrita em `texlive/LICENSE.TL` e `texlive/LICENSE.CTAN`; as versões instaladas estão em `texlive/VERSAO.txt`. O código-fonte do TeX Live está disponível em <https://tug.org/texlive/> e no arquivo histórico <https://ftp.math.utah.edu/pub/tex/historic/systems/texlive/>. A licença deste projeto não se aplica a essa pasta.

## Navegador baixado pelo atalho `abrir-assistente`

Quando o computador não tem Chrome, Chromium nem Edge, o atalho `abrir-assistente` baixa, com o aceite da pessoa, o **ungoogled-chromium** portátil, do projeto ungoogled-software (repositórios `ungoogled-chromium-portablelinux`, `ungoogled-chromium-windows` e `ungoogled-chromium-macos`, no GitHub). É software de terceiros, licenciado sob BSD de 3 cláusulas, mantido por voluntários, com builds não reproduzíveis. O pacote não o inclui nem o redistribui: a versão, a URL e a soma de verificação estão em `ferramentas/navegador-fixo.txt`. A licença deste projeto não se aplica a esse navegador.

## Responsabilidade do redistribuidor

Quem redistribuir o projeto deve:

- manter este aviso junto ao repositório;
- não apresentar materiais oficiais como se fossem licenciados pelo autor do software;
- verificar a procedência, a versão e as condições de uso de cada material externo;
- substituir ou remover elementos institucionais quando o uso não for autorizado.

Dúvidas sobre o regime jurídico dos materiais oficiais devem ser encaminhadas ao órgão competente. Este aviso não constitui parecer jurídico.

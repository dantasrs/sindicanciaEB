% ============================================================
% sindicancia.cls
% Classe para elaboração de documentos de Sindicância no EB
% Baseado em: EB10-IG-09.001 (2ª Ed, 2024)
% Autor original: projeto modelo
% Refatoração assistida: versão 2.0.0
% ============================================================

\NeedsTeXFormat{LaTeX2e}
\ProvidesClass{sindicancia}[2026/12/12 v3.1.2 Sindicancias EB - conformidade processual]

% ============================================================
% 1. OPÇÕES DA CLASSE
% ============================================================
\newif\ifsind@sumario
\newif\ifsind@ordinario
\newif\ifsind@permitirplaceholders
\sind@ordinariotrue
\sind@permitirplaceholdersfalse

\DeclareOption{sumario}{\sind@sumariotrue\sind@ordinariofalse}
\DeclareOption{ordinario}{\sind@ordinariotrue\sind@sumariofalse}
\DeclareOption{permitir-placeholders}{\sind@permitirplaceholderstrue}
\DeclareOption*{\PassOptionsToClass{\CurrentOption}{article}}
\ProcessOptions\relax

% API pública para opções da classe.
\newcommand{\getTipoSindicancia}{%
  \ifsind@sumario sumária\else ordinária\fi
}

% ============================================================
% 2. CLASSE BASE
% ============================================================
\LoadClass[12pt,a4paper]{article}
\makeatletter

% ============================================================
% 3. PACOTES ESSENCIAIS
% ============================================================
\RequirePackage{iftex}

\ifPDFTeX
  \ClassError{sindicancia}
    {Compile este documento com LuaLaTeX ou XeLaTeX}
    {Esta classe usa fontspec e nao e compativel com pdfLaTeX.}
\fi

\RequirePackage{fontspec}
\RequirePackage[brazilian]{babel}
\RequirePackage[
  a4paper,
  margin=2.5cm
]{geometry}
\RequirePackage{microtype}
\RequirePackage{graphicx}
\RequirePackage{enumitem}
\RequirePackage[normalem]{ulem}
\RequirePackage{titlesec}
\RequirePackage{setspace}
\RequirePackage{ragged2e}
\RequirePackage{tabularx}
\RequirePackage{array}
\RequirePackage{pdfpages}
\@ifundefined{NewDocumentCommand}{\RequirePackage{xparse}}{}
\RequirePackage{etoolbox}
\RequirePackage{tikz}

% Carregar hyperref por último reduz conflitos com layout e âncoras.
\RequirePackage[hidelinks]{hyperref}

% ============================================================
% 4. CONFIGURAÇÕES GLOBAIS DE FORMATAÇÃO
% ============================================================
% Sempre TeX Gyre Termes (equivalente à Times), que vem no TeX Live: o PDF sai igual em
% qualquer computador, sem depender das fontes instaladas nele.
\setmainfont{TeX Gyre Termes}


\setstretch{1.15}
\justifying
\setlength{\parindent}{1.25cm}
\setlength{\parskip}{0pt}
\pagestyle{empty}

% Títulos simples, sem alteração de tamanho.
\titleformat{\section}
  {\normalfont\normalsize\bfseries}
  {\thesection.}
  {0.6em}
  {}

\titleformat{\subsection}
  {\normalfont\normalsize\bfseries}
  {\thesubsection.}
  {0.6em}
  {}

% ============================================================
% 5. LISTAS
% ============================================================
\setlist[enumerate]{
  label=\arabic*.,
  leftmargin=0.5cm,
  itemindent=0cm,
  labelsep=0.3cm,
  itemsep=0pt,
  topsep=0pt,
  parsep=0pt
}

\setlist[itemize]{
  leftmargin=0.5cm,
  itemsep=0pt,
  topsep=0pt,
  parsep=0pt
}

% ============================================================
% 6. CAIXA "Fl. ____" GLOBAL
% ============================================================
\newif\ifsind@mostrarflbox
\sind@mostrarflboxfalse
\newif\ifsind@mostrarflboxanterior

% Usada para evitar caixa duplicada em páginas importadas por pdfpages.
% Nessas páginas, a caixa é aplicada diretamente pelo picturecommand do \incluirDocumento.
\newif\ifsind@paginaimportada
\sind@paginaimportadafalse

\newcommand{\MostrarCaixaFolha}{\sind@mostrarflboxtrue}
\newcommand{\OcultarCaixaFolha}{\sind@mostrarflboxfalse}
\newcommand{\SuspenderCaixaFolha}{%
  \ifsind@mostrarflbox\sind@mostrarflboxanteriortrue\else\sind@mostrarflboxanteriorfalse\fi
  \OcultarCaixaFolha
}
\newcommand{\RestaurarCaixaFolha}{%
  \ifsind@mostrarflboxanterior\MostrarCaixaFolha\else\OcultarCaixaFolha\fi
}

% Caixa com dimensão externa controlada: 2 cm x 1.5 cm.
\newcommand{\flbox}{%
  \tikz[baseline=(F.base)]{%
    \node[
      draw=black,
      line width=0.4pt,
      minimum width=2cm,
      minimum height=1.5cm,
      inner sep=0pt,
      align=left,
      font=\footnotesize
    ] (F) {Fl.\,\rule{1cm}{0.4pt}};%
  }%
}

% Desenho da caixa em páginas normais geradas pelo LaTeX.
\newcommand{\sind@desenharflbox}{%
  \ifsind@mostrarflbox
    \begin{tikzpicture}[remember picture,overlay]
      \node[
        anchor=north east,
        draw=black,
        line width=0.4pt,
        minimum width=2cm,
        minimum height=1.5cm,
        inner sep=0pt,
        align=left,
        font=\footnotesize
      ] at ([xshift=-2.5cm,yshift=-1.0cm]current page.north east)
      {Fl.\,\rule{1cm}{0.4pt}};
    \end{tikzpicture}%
  \fi
}

% Desenho da caixa em páginas importadas por pdfpages.
% pdfpages coloca o PDF importado sobre o pagecommand, então aqui usamos picturecommand.
\newcommand{\sind@desenharflboxpdfpages}{%
  \ifsind@mostrarflbox
    \put(\strip@pt\dimexpr\paperwidth-4.5cm\relax,\strip@pt\dimexpr\paperheight-2.5cm\relax){\flbox}%
  \fi
}

% Caixa posicionada dentro da margem superior, alinhada pela margem direita.
% Ajuste fino: xshift controla distância da borda direita; yshift controla distância do topo.
\newcommand{\sind@shipoutflbox}{%
  \ifsind@paginaimportada
    % Página importada: a caixa será aplicada por \incluirDocumento via picturecommand.
  \else
    \sind@desenharflbox
  \fi
}
\AddToHook{shipout/foreground}{\sind@shipoutflbox}

% ============================================================
% 7. CABEÇALHO INSTITUCIONAL
% ============================================================
\gdef\@arquivoBrasao{figs/Coat.pdf}
\newcommand{\arquivoBrasao}[1]{\gdef\@arquivoBrasao{#1}}

% Linhas extras do cabeçalho, repetíveis: \linhaCabecalhoAcima{...} entra antes do nome da OM
% e \linhaCabecalhoAbaixo{...} depois da denominação histórica. Texto simples, em negrito.
% Toda linha do cabeçalho sai em caixa alta, qualquer que seja a forma como foi escrita nos dados
% (o nome da OM costuma ficar em caixa baixa para ser reaproveitado no corpo dos textos).
\newcommand{\sind@cabLinha}[1]{\textbf{\MakeUppercase{#1}}\\}
\gdef\sind@cabAcima{}
\gdef\sind@cabAbaixo{}
\newcommand{\linhaCabecalhoAcima}[1]{\ifblank{#1}{}{\gappto\sind@cabAcima{\sind@cabLinha{#1}}}}
\newcommand{\linhaCabecalhoAbaixo}[1]{\ifblank{#1}{}{\gappto\sind@cabAbaixo{\sind@cabLinha{#1}}}}

\newcommand{\cabecalhoInstitucional}{%
  \begin{center}
    \includegraphics[height=2cm]{\@arquivoBrasao}\\[0.2cm]
    \textbf{MINISTÉRIO DA DEFESA}\\
    \textbf{EXÉRCITO BRASILEIRO}\\
    \SeCampoPreenchido{omSuperior}{\sind@cabLinha{\getOmSuperior}}%
    \sind@cabAcima
    \SeCampoPreenchido{om}{\sind@cabLinha{\getOm}}%
    \SeCampoPreenchido{omComplemento}{\sind@cabLinha{\getOmComplemento}}%
    \SeCampoPreenchido{omNomeHistorico}{\sind@cabLinha{``\getOmNomeHistorico''}}%
    \sind@cabAbaixo
    \@ifundefined{sind@cabecalhoClassificacao}{}{\sind@cabecalhoClassificacao}%
  \end{center}%
}

% Compatibilidade com modelos antigos.
\newcommand{\anexocabecalho}{\cabecalhoInstitucional\vspace{3em}}

% ============================================================
% 8. SISTEMA DE MÚLTIPLAS DATAS
% ============================================================
\newcommand{\newDateSlot}[1]{%
  \expandafter\gdef\csname #1@dia\endcsname{}%
  \expandafter\gdef\csname #1@mes\endcsname{}%
  \expandafter\gdef\csname #1@ano\endcsname{}%
  \expandafter\gdef\csname #1@cidade\endcsname{}%
}

\newDateSlot{dataii}
\newDateSlot{dataiii}
\newDateSlot{dataPortaria}
\newDateSlot{dataFato}
\newDateSlot{dataNotificacao}
\newDateSlot{dataInquiricaoSlot}
\newDateSlot{dataRemessa}

\newcommand{\criarData}[1]{\newDateSlot{#1}}
\newcommand{\setDataDia}[2]{\expandafter\gdef\csname #1@dia\endcsname{#2}}
\newcommand{\setDataMes}[2]{\expandafter\gdef\csname #1@mes\endcsname{#2}}
\newcommand{\setDataAno}[2]{\expandafter\gdef\csname #1@ano\endcsname{#2}}
\newcommand{\setDataCidade}[2]{\expandafter\gdef\csname #1@cidade\endcsname{#2}}

\newcommand{\getDataDia}[1]{\csname #1@dia\endcsname}
\newcommand{\getDataMes}[1]{\csname #1@mes\endcsname}
\newcommand{\getDataAno}[1]{\csname #1@ano\endcsname}
\newcommand{\getDataCidade}[1]{\csname #1@cidade\endcsname}

\newcommand{\dataExtensoX}[1]{%
  \getDataDia{#1}\ de \getDataMes{#1}\ de \getDataAno{#1}%
}

% \sind@ifempty é definido adiante; aqui só fica registrado para uso após o carregamento da classe.
\newcommand{\localDataX}[1]{%
  \ifcsempty{#1@cidade}%
    {\dataExtensoX{#1}}%
    {\getDataCidade{#1}, \dataExtensoX{#1}}%
}

% ============================================================
% 9. VARIÁVEIS GERAIS DA SINDICÂNCIA
% ============================================================
\newcommand{\dia}[1]{\gdef\@dia{#1}}
\newcommand{\mes}[1]{\gdef\@mes{#1}}
\newcommand{\ano}[1]{\gdef\@ano{#1}}
\newcommand{\cidade}[1]{\gdef\@cidade{#1}}

% A data principal da classe é a data de abertura dos trabalhos.
% Use estes aliases se quiser deixar o arquivo de dados mais explícito.
\newcommand{\aberturaDia}[1]{\dia{#1}}
\newcommand{\aberturaMes}[1]{\mes{#1}}
\newcommand{\aberturaAno}[1]{\ano{#1}}
\newcommand{\aberturaCidade}[1]{\cidade{#1}}

% Data própria do documento em geração.
% Deixe todos os argumentos vazios para herdar a data/local de abertura.
\gdef\@documentoDia{}
\gdef\@documentoMes{}
\gdef\@documentoAno{}
\gdef\@documentoCidade{}

\newcommand{\dataDocumento}[4]{%
  \gdef\@documentoDia{#1}%
  \gdef\@documentoMes{#2}%
  \gdef\@documentoAno{#3}%
  \gdef\@documentoCidade{#4}%
}
\newcommand{\limparDataDocumento}{%
  \gdef\@documentoDia{}%
  \gdef\@documentoMes{}%
  \gdef\@documentoAno{}%
  \gdef\@documentoCidade{}%
}

\newcommand{\getDiaAbertura}{\@dia}
\newcommand{\getMesAbertura}{\@mes}
\newcommand{\getAnoAbertura}{\@ano}
\newcommand{\getCidadeAbertura}{\@cidade}

\newcommand{\getDiaDocumento}{\ifcsempty{@documentoDia}{\@dia}{\@documentoDia}}
\newcommand{\getMesDocumento}{\ifcsempty{@documentoMes}{\@mes}{\@documentoMes}}
\newcommand{\getAnoDocumento}{\ifcsempty{@documentoAno}{\@ano}{\@documentoAno}}
\newcommand{\getCidadeDocumento}{\ifcsempty{@documentoCidade}{\@cidade}{\@documentoCidade}}

\newcommand{\om}[1]{\gdef\@om{#1}}
\newcommand{\omSuperior}[1]{\gdef\@omSuperior{#1}}
\newcommand{\omComplemento}[1]{\gdef\@omComplemento{#1}}
\newcommand{\omNomeHistorico}[1]{\gdef\@omNomeHistorico{#1}}
\newcommand{\portaria}[1]{\gdef\@portaria{#1}}
\newcommand{\nup}[1]{\gdef\@nup{#1}}
\newcommand{\objeto}[1]{\gdef\@objeto{#1}}
\newcommand{\prazo}[1]{\gdef\@prazo{#1}}

\gdef\@dia{}
\gdef\@mes{}
\gdef\@ano{}
\gdef\@cidade{}
\gdef\@om{}
\gdef\@omSuperior{}
\gdef\@omComplemento{}
\gdef\@omNomeHistorico{}
\gdef\@portaria{}
\gdef\@nup{}
\gdef\@objeto{}
\gdef\@prazo{}

% ============================================================
% 10. DADOS DOS ENVOLVIDOS E PARTES
% ============================================================
% Autoridade instauradora / nomeante
\newcommand{\autoridadeNome}[1]{\gdef\@autoridadeNome{#1}}
\newcommand{\autoridadeNomeGuerra}[1]{\gdef\@autoridadeNomeGuerra{#1}}\gdef\@autoridadeNomeGuerra{}
\newcommand{\autoridadePosto}[1]{\gdef\@autoridadePosto{#1}}
\newcommand{\autoridadeFuncao}[1]{\gdef\@autoridadeFuncao{#1}}
\gdef\@autoridadeNome{}\gdef\@autoridadePosto{}\gdef\@autoridadeFuncao{}

% Sindicante
\newcommand{\sindicanteNome}[1]{\gdef\@sindicanteNome{#1}}
\newcommand{\sindicanteNomeGuerra}[1]{\gdef\@sindicanteNomeGuerra{#1}}\gdef\@sindicanteNomeGuerra{}
\newcommand{\sindicantePosto}[1]{\gdef\@sindicantePosto{#1}}
\newcommand{\sindicanteOM}[1]{\gdef\@sindicanteOM{#1}}
\gdef\@sindicanteNome{}\gdef\@sindicantePosto{}\gdef\@sindicanteOM{}

% Sindicado
\newcommand{\sindicadoNome}[1]{\gdef\@sindicadoNome{#1}}
\newcommand{\sindicadoNomeGuerra}[1]{\gdef\@sindicadoNomeGuerra{#1}}\gdef\@sindicadoNomeGuerra{}
\newcommand{\sindicadoPosto}[1]{\gdef\@sindicadoPosto{#1}}
\newcommand{\sindicadoSU}[1]{\gdef\@sindicadoSU{#1}}
\newcommand{\sindicadoOM}[1]{\gdef\@sindicadoOM{#1}}
\newcommand{\sindicadoIdentidade}[1]{\gdef\@sindicadoIdentidade{#1}}
\newcommand{\sindicadoNascimento}[1]{\gdef\@sindicadoNascimento{#1}}
\newcommand{\sindicadoNaturalidade}[1]{\gdef\@sindicadoNaturalidade{#1}}
\newcommand{\sindicadoEstadoCivil}[1]{\gdef\@sindicadoEstadoCivil{#1}}
\newcommand{\sindicadoFiliacao}[1]{\gdef\@sindicadoFiliacao{#1}}
\newcommand{\sindicadoResidencia}[1]{\gdef\@sindicadoResidencia{#1}}
\newcommand{\sindicadoCelular}[1]{\gdef\@sindicadoCelular{#1}}
\newcommand{\sindicadoCPF}[1]{\gdef\@sindicadoCPF{#1}}
\gdef\@sindicadoNome{}\gdef\@sindicadoPosto{}\gdef\@sindicadoSU{}\gdef\@sindicadoOM{}
\gdef\@sindicadoIdentidade{}\gdef\@sindicadoNascimento{}\gdef\@sindicadoNaturalidade{}
\gdef\@sindicadoEstadoCivil{}\gdef\@sindicadoFiliacao{}\gdef\@sindicadoResidencia{}
\gdef\@sindicadoCelular{}\gdef\@sindicadoCPF{}

% Denunciante / ofendido
\newcommand{\denuncianteNome}[1]{\gdef\@denuncianteNome{#1}}
\newcommand{\denuncianteNomeGuerra}[1]{\gdef\@denuncianteNomeGuerra{#1}}\gdef\@denuncianteNomeGuerra{}
\newcommand{\denunciantePosto}[1]{\gdef\@denunciantePosto{#1}}
\newcommand{\denuncianteOM}[1]{\gdef\@denuncianteOM{#1}}
\gdef\@denuncianteNome{}\gdef\@denunciantePosto{}\gdef\@denuncianteOM{}

% Testemunha principal
\newcommand{\testemunhaNome}[1]{\gdef\@testemunhaNome{#1}}
\newcommand{\testemunhaNomeGuerra}[1]{\gdef\@testemunhaNomeGuerra{#1}}\gdef\@testemunhaNomeGuerra{}
\newcommand{\testemunhaPosto}[1]{\gdef\@testemunhaPosto{#1}}
\newcommand{\testemunhaOM}[1]{\gdef\@testemunhaOM{#1}}
\newcommand{\testemunhaProfissao}[1]{\gdef\@testemunhaProfissao{#1}}
\newcommand{\testemunhaIdentidade}[1]{\gdef\@testemunhaIdentidade{#1}}
\newcommand{\testemunhaNascimento}[1]{\gdef\@testemunhaNascimento{#1}}
\newcommand{\testemunhaNaturalidade}[1]{\gdef\@testemunhaNaturalidade{#1}}
\newcommand{\testemunhaEstadoCivil}[1]{\gdef\@testemunhaEstadoCivil{#1}}
\newcommand{\testemunhaResidencia}[1]{\gdef\@testemunhaResidencia{#1}}
\newcommand{\testemunhaFiliacao}[1]{\gdef\@testemunhaFiliacao{#1}}
\newcommand{\testemunhaCelular}[1]{\gdef\@testemunhaCelular{#1}}
\newcommand{\testemunhaCPF}[1]{\gdef\@testemunhaCPF{#1}}
\gdef\@testemunhaNome{}\gdef\@testemunhaPosto{}\gdef\@testemunhaOM{}
\gdef\@testemunhaProfissao{}\gdef\@testemunhaIdentidade{}\gdef\@testemunhaNascimento{}
\gdef\@testemunhaNaturalidade{}\gdef\@testemunhaEstadoCivil{}\gdef\@testemunhaResidencia{}
\gdef\@testemunhaFiliacao{}\gdef\@testemunhaCelular{}\gdef\@testemunhaCPF{}

% Testemunhas A e B, para acareação
\newcommand{\testemunhaANome}[1]{\gdef\@testemunhaANome{#1}}
\newcommand{\testemunhaANomeGuerra}[1]{\gdef\@testemunhaANomeGuerra{#1}}\gdef\@testemunhaANomeGuerra{}
\newcommand{\testemunhaAPosto}[1]{\gdef\@testemunhaAPosto{#1}}
\newcommand{\testemunhaBNome}[1]{\gdef\@testemunhaBNome{#1}}
\newcommand{\testemunhaBNomeGuerra}[1]{\gdef\@testemunhaBNomeGuerra{#1}}\gdef\@testemunhaBNomeGuerra{}
\newcommand{\testemunhaBPosto}[1]{\gdef\@testemunhaBPosto{#1}}
\gdef\@testemunhaANome{}\gdef\@testemunhaAPosto{}
\gdef\@testemunhaBNome{}\gdef\@testemunhaBPosto{}

% Testemunhas da inquirição
\newcommand{\testemunhaInquiricaoNome}[1]{\gdef\@testemunhaInquiricaoNome{#1}}
\newcommand{\testemunhaInquiricaoNomeGuerra}[1]{\gdef\@testemunhaInquiricaoNomeGuerra{#1}}\gdef\@testemunhaInquiricaoNomeGuerra{}
\newcommand{\testemunhaInquiricaoPosto}[1]{\gdef\@testemunhaInquiricaoPosto{#1}}
\newcommand{\testemunhaInquiricaoBNome}[1]{\gdef\@testemunhaInquiricaoBNome{#1}}
\newcommand{\testemunhaInquiricaoBNomeGuerra}[1]{\gdef\@testemunhaInquiricaoBNomeGuerra{#1}}\gdef\@testemunhaInquiricaoBNomeGuerra{}
\newcommand{\testemunhaInquiricaoBPosto}[1]{\gdef\@testemunhaInquiricaoBPosto{#1}}
\gdef\@testemunhaInquiricaoNome{}\gdef\@testemunhaInquiricaoPosto{}
\gdef\@testemunhaInquiricaoBNome{}\gdef\@testemunhaInquiricaoBPosto{}

% Advogados
\newcommand{\advogadoNome}[1]{\gdef\@advogadoNome{#1}}
\newcommand{\advogadoOAB}[1]{\gdef\@advogadoOAB{#1}}
\newcommand{\advogadoDenuncianteNome}[1]{\gdef\@advogadoDenuncianteNome{#1}}
\newcommand{\advogadoDenuncianteOAB}[1]{\gdef\@advogadoDenuncianteOAB{#1}}
\gdef\@advogadoNome{}\gdef\@advogadoOAB{}
\gdef\@advogadoDenuncianteNome{}\gdef\@advogadoDenuncianteOAB{}

% Peritos
\newcommand{\peritoNome}[1]{\gdef\@peritoNome{#1}}
\newcommand{\peritoNomeGuerra}[1]{\gdef\@peritoNomeGuerra{#1}}\gdef\@peritoNomeGuerra{}
\newcommand{\peritoPosto}[1]{\gdef\@peritoPosto{#1}}
\newcommand{\peritoFuncao}[1]{\gdef\@peritoFuncao{#1}}
\newcommand{\peritoEspecialidade}[1]{\gdef\@peritoEspecialidade{#1}}
\newcommand{\peritoBNome}[1]{\gdef\@peritoBNome{#1}}
\newcommand{\peritoBNomeGuerra}[1]{\gdef\@peritoBNomeGuerra{#1}}\gdef\@peritoBNomeGuerra{}
\newcommand{\peritoBPosto}[1]{\gdef\@peritoBPosto{#1}}
\gdef\@peritoNome{}\gdef\@peritoPosto{}\gdef\@peritoFuncao{}\gdef\@peritoEspecialidade{}
\gdef\@peritoBNome{}\gdef\@peritoBPosto{}

% Escrivão, substituto, interessado e comandante imediato
\newcommand{\escrivaoNome}[1]{\gdef\@escrivaoNome{#1}}
\newcommand{\escrivaoNomeGuerra}[1]{\gdef\@escrivaoNomeGuerra{#1}}\gdef\@escrivaoNomeGuerra{}
\newcommand{\escrivaoPosto}[1]{\gdef\@escrivaoPosto{#1}}
\newcommand{\substitutoNome}[1]{\gdef\@substitutoNome{#1}}
\newcommand{\substitutoNomeGuerra}[1]{\gdef\@substitutoNomeGuerra{#1}}\gdef\@substitutoNomeGuerra{}
\newcommand{\substitutoPosto}[1]{\gdef\@substitutoPosto{#1}}
\newcommand{\interessadoNome}[1]{\gdef\@interessadoNome{#1}}
\newcommand{\interessadoNomeGuerra}[1]{\gdef\@interessadoNomeGuerra{#1}}\gdef\@interessadoNomeGuerra{}
\newcommand{\interessadoPosto}[1]{\gdef\@interessadoPosto{#1}}
\newcommand{\comandanteNome}[1]{\gdef\@comandanteNome{#1}}
\newcommand{\comandanteNomeGuerra}[1]{\gdef\@comandanteNomeGuerra{#1}}\gdef\@comandanteNomeGuerra{}
\newcommand{\comandantePosto}[1]{\gdef\@comandantePosto{#1}}
\newcommand{\comandanteOM}[1]{\gdef\@comandanteOM{#1}}
\gdef\@escrivaoNome{}\gdef\@escrivaoPosto{}
\gdef\@substitutoNome{}\gdef\@substitutoPosto{}
\gdef\@interessadoNome{}\gdef\@interessadoPosto{}
\gdef\@comandanteNome{}\gdef\@comandantePosto{}\gdef\@comandanteOM{}

% Dados complementares específicos
\newcommand{\localInquiricao}[1]{\gdef\@localInquiricao{#1}}
\newcommand{\dataInquiricao}[1]{\gdef\@dataInquiricao{#1}}
\newcommand{\horaInquiricao}[1]{\gdef\@horaInquiricao{#1}}
\gdef\@localInquiricao{}\gdef\@dataInquiricao{}\gdef\@horaInquiricao{}

% ============================================================
% 11. GETTERS PÚBLICOS
% ============================================================
% Ponto único da caixa alta dos nomes de pessoa: todo \get...Nome e \ValorCampo de campo de nome passam por aqui.
% Só o que vem de campo; texto livre do editor rico fica como digitado.
\newcommand{\nomePessoa}[1]{\MakeUppercase{#1}}

% Nome de guerra: o nome completo em caixa alta com a(s) palavra(s) do nome de guerra em negrito (#1 nome, #2 nome de guerra).
% Palavra inteira, sem diferenciar maiúsculas nem acentos (alfabeto latino). Vazio, ausente do nome ou texto com comandos TeX: caixa alta simples.
% Expansível de propósito (\get...Nome entra em \nomePessoa e em x-expansões). As assinaturas usam \get...NomeSimples, sem destaque.
\directlua{
sind_fold = {}
for base, lista in pairs({A = "ÀÁÂÃÄÅàáâãäå", C = "Çç", E = "ÈÉÊËèéêë", I = "ÌÍÎÏìíîï", N = "Ññ", O = "ÒÓÔÕÖòóôõö", U = "ÙÚÛÜùúûü", Y = "ÝŸýÿ"}) do
  for c in lista:gmatch(utf8.charpattern) do sind_fold[c] = base end
end
function sind_norm(w)
  local o, n = {}, 0
  for c in w:gmatch(utf8.charpattern) do n = n + 1; o[n] = sind_fold[c] or c:upper() end
  return table.concat(o)
end
function sind_seguro(s)
  for i = 1, string.len(s) do
    local b = string.byte(s, i)
    if b == 92 or b == 123 or b == 125 or b == 36 or b == 38 or b == 35 or b == 94 or b == 95 or b == 126 or b == 37 then return false end
  end
  return true
end
function sind_g(full, g)
  if full == "" or g == "" or not sind_seguro(full) or not sind_seguro(g) then return "" end
  local set, o, n = {}, {}, 0
  for w in g:gmatch("[^ ]+") do set[sind_norm(w)] = true end
  for w in full:gmatch("[^ ]+") do
    n = n + 1
    o[n] = set[sind_norm(w)] and (string.char(92) .. "textbf{" .. w .. "}") or w
  end
  return string.char(92) .. "nomePessoa{" .. table.concat(o, " ") .. "}"
end
}
\newcommand{\nomeGuerra}[2]{%
  \ifnum\directlua{tex.sprint(sind_g("\luaescapestring{\detokenize\expandafter{#1}}","\luaescapestring{\detokenize\expandafter{#2}}") == "" and 0 or 1)}=1 %
    \directlua{tex.sprint(sind_g("\luaescapestring{\detokenize\expandafter{#1}}","\luaescapestring{\detokenize\expandafter{#2}}"))}%
  \else\nomePessoa{#1}\fi}

\newcommand{\getDia}{\getDiaDocumento}
\newcommand{\getMes}{\getMesDocumento}
\newcommand{\getAno}{\getAnoDocumento}
\newcommand{\getCidade}{\getCidadeDocumento}
\newcommand{\getOm}{\@om}
\newcommand{\getOmSuperior}{\@omSuperior}
\newcommand{\getOmComplemento}{\@omComplemento}
\newcommand{\getOmNomeHistorico}{\@omNomeHistorico}
\newcommand{\getPortaria}{\@portaria}
\newcommand{\getNup}{\@nup}
\newcommand{\getObjeto}{\@objeto}
\newcommand{\getPrazo}{\@prazo}

\newcommand{\getAutoridadeNome}{\nomeGuerra{\@autoridadeNome}{\@autoridadeNomeGuerra}}
\newcommand{\getAutoridadeNomeSimples}{\nomePessoa{\@autoridadeNome}}
\newcommand{\getAutoridadePosto}{\@autoridadePosto}
\newcommand{\getAutoridadeFuncao}{\@autoridadeFuncao}

\newcommand{\getSindicanteNome}{\nomeGuerra{\@sindicanteNome}{\@sindicanteNomeGuerra}}
\newcommand{\getSindicanteNomeSimples}{\nomePessoa{\@sindicanteNome}}
\newcommand{\getSindicantePosto}{\@sindicantePosto}
\newcommand{\getSindicanteOM}{\@sindicanteOM}

\newcommand{\getSindicadoNome}{\nomeGuerra{\@sindicadoNome}{\@sindicadoNomeGuerra}}
\newcommand{\getSindicadoNomeSimples}{\nomePessoa{\@sindicadoNome}}
\newcommand{\getSindicadoNomeGuerraBruto}{\@sindicadoNomeGuerra}
\newcommand{\getSindicadoNomeBruto}{\@sindicadoNome}
\newcommand{\getSindicadoPosto}{\@sindicadoPosto}
\newcommand{\getSindicadoSU}{\@sindicadoSU}
\newcommand{\getSindicadoOM}{\@sindicadoOM}
\newcommand{\getSindicadoIdentidade}{\@sindicadoIdentidade}
\newcommand{\getSindicadoNascimento}{\@sindicadoNascimento}
\newcommand{\getSindicadoNaturalidade}{\@sindicadoNaturalidade}
\newcommand{\getSindicadoEstadoCivil}{\@sindicadoEstadoCivil}
\newcommand{\getSindicadoFiliacao}{\@sindicadoFiliacao}
\newcommand{\getSindicadoResidencia}{\@sindicadoResidencia}
\newcommand{\getSindicadoCelular}{\@sindicadoCelular}
\newcommand{\getSindicadoCPF}{\@sindicadoCPF}

\newcommand{\getDenuncianteNome}{\nomeGuerra{\@denuncianteNome}{\@denuncianteNomeGuerra}}
\newcommand{\getDenuncianteNomeSimples}{\nomePessoa{\@denuncianteNome}}
\newcommand{\getDenunciantePosto}{\@denunciantePosto}
\newcommand{\getDenuncianteOM}{\@denuncianteOM}

\newcommand{\getTestemunhaNome}{\nomeGuerra{\@testemunhaNome}{\@testemunhaNomeGuerra}}
\newcommand{\getTestemunhaNomeSimples}{\nomePessoa{\@testemunhaNome}}
\newcommand{\getTestemunhaPosto}{\@testemunhaPosto}
\newcommand{\getTestemunhaOM}{\@testemunhaOM}
\newcommand{\getTestemunhaProfissao}{\@testemunhaProfissao}
\newcommand{\getTestemunhaIdentidade}{\@testemunhaIdentidade}
\newcommand{\getTestemunhaNascimento}{\@testemunhaNascimento}
\newcommand{\getTestemunhaNaturalidade}{\@testemunhaNaturalidade}
\newcommand{\getTestemunhaEstadoCivil}{\@testemunhaEstadoCivil}
\newcommand{\getTestemunhaResidencia}{\@testemunhaResidencia}
\newcommand{\getTestemunhaFiliacao}{\@testemunhaFiliacao}
\newcommand{\getTestemunhaCelular}{\@testemunhaCelular}
\newcommand{\getTestemunhaCPF}{\@testemunhaCPF}

\newcommand{\getTestemunhaANome}{\nomeGuerra{\@testemunhaANome}{\@testemunhaANomeGuerra}}
\newcommand{\getTestemunhaANomeSimples}{\nomePessoa{\@testemunhaANome}}
\newcommand{\getTestemunhaAPosto}{\@testemunhaAPosto}
\newcommand{\getTestemunhaBNome}{\nomeGuerra{\@testemunhaBNome}{\@testemunhaBNomeGuerra}}
\newcommand{\getTestemunhaBNomeSimples}{\nomePessoa{\@testemunhaBNome}}
\newcommand{\getTestemunhaBPosto}{\@testemunhaBPosto}

\newcommand{\getTestemunhaInquiricaoNome}{\nomeGuerra{\@testemunhaInquiricaoNome}{\@testemunhaInquiricaoNomeGuerra}}
\newcommand{\getTestemunhaInquiricaoNomeSimples}{\nomePessoa{\@testemunhaInquiricaoNome}}
\newcommand{\getTestemunhaInquiricaoPosto}{\@testemunhaInquiricaoPosto}
\newcommand{\getTestemunhaInquiricaoBNome}{\nomeGuerra{\@testemunhaInquiricaoBNome}{\@testemunhaInquiricaoBNomeGuerra}}
\newcommand{\getTestemunhaInquiricaoBNomeSimples}{\nomePessoa{\@testemunhaInquiricaoBNome}}
\newcommand{\getTestemunhaInquiricaoBPosto}{\@testemunhaInquiricaoBPosto}

\newcommand{\getAdvogadoNome}{\nomePessoa{\@advogadoNome}}
\newcommand{\getAdvogadoNomeSimples}{\getAdvogadoNome}
\newcommand{\getAdvogadoOAB}{\@advogadoOAB}
\newcommand{\getAdvogadoDenuncianteNome}{\nomePessoa{\@advogadoDenuncianteNome}}
\newcommand{\getAdvogadoDenuncianteNomeSimples}{\getAdvogadoDenuncianteNome}
\newcommand{\getAdvogadoDenuncianteOAB}{\@advogadoDenuncianteOAB}

\newcommand{\getPeritoNome}{\nomeGuerra{\@peritoNome}{\@peritoNomeGuerra}}
\newcommand{\getPeritoNomeSimples}{\nomePessoa{\@peritoNome}}
\newcommand{\getPeritoPosto}{\@peritoPosto}
\newcommand{\getPeritoFuncao}{\@peritoFuncao}
\newcommand{\getPeritoEspecialidade}{\@peritoEspecialidade}
\newcommand{\getPeritoBNome}{\nomeGuerra{\@peritoBNome}{\@peritoBNomeGuerra}}
\newcommand{\getPeritoBNomeSimples}{\nomePessoa{\@peritoBNome}}
\newcommand{\getPeritoBPosto}{\@peritoBPosto}

\newcommand{\getEscrivaoNome}{\nomeGuerra{\@escrivaoNome}{\@escrivaoNomeGuerra}}
\newcommand{\getEscrivaoNomeSimples}{\nomePessoa{\@escrivaoNome}}
\newcommand{\getEscrivaoPosto}{\@escrivaoPosto}
\newcommand{\getSubstitutoNome}{\nomeGuerra{\@substitutoNome}{\@substitutoNomeGuerra}}
\newcommand{\getSubstitutoNomeSimples}{\nomePessoa{\@substitutoNome}}
\newcommand{\getSubstitutoPosto}{\@substitutoPosto}
\newcommand{\getInteressadoNome}{\nomeGuerra{\@interessadoNome}{\@interessadoNomeGuerra}}
\newcommand{\getInteressadoNomeSimples}{\nomePessoa{\@interessadoNome}}
\newcommand{\getInteressadoPosto}{\@interessadoPosto}
\newcommand{\getComandanteNome}{\nomeGuerra{\@comandanteNome}{\@comandanteNomeGuerra}}
\newcommand{\getComandanteNomeSimples}{\nomePessoa{\@comandanteNome}}
\newcommand{\getComandantePosto}{\@comandantePosto}
\newcommand{\getComandanteOM}{\@comandanteOM}
\newcommand{\getLocalInquiricao}{\@localInquiricao}
\newcommand{\getDataInquiricao}{\@dataInquiricao}
\newcommand{\getHoraInquiricao}{\@horaInquiricao}

% ============================================================
% 12. DATAS PRINCIPAIS
% ============================================================
\newcommand{\dataExtensoAbertura}{%
  \@dia\ de \@mes\ de \@ano%
}

\newcommand{\localDataAbertura}{%
  \@cidade, \dataExtensoAbertura%
}

\newcommand{\dataExtenso}{%
  \getDia\ de \getMes\ de \getAno%
}

\newcommand{\localData}{%
  \getCidade, \dataExtenso%
}

\newcommand{\dataAtaDocumento}{%
  \getDia\ dias do mês de \getMes\ do ano de \getAno%
}

% ============================================================
% 13. VALIDAÇÃO E CONDICIONAIS
% ============================================================
% Teste interno de vazio com expansão controlada.
% Expande apenas o primeiro token, suficiente para \@campos antigos,
% sem forçar expansão completa de conteúdo frágil.
\newcommand{\sind@ifempty}[3]{%
  \expandafter\ifblank\expandafter{#1}{#2}{#3}%
}

% Gerador simples de setter/getter para novos campos da classe.
\newcommand{\sind@newfield}[3]{%
  \expandafter\gdef\csname @#1\endcsname{#3}%
  \expandafter\newcommand\csname #1\endcsname[1]{%
    \expandafter\gdef\csname @#1\endcsname{##1}%
  }%
  \expandafter\newcommand\csname get#2\endcsname{%
    \csname @#1\endcsname
  }%
}

% Validação central de valores obrigatórios.
% Além de campos vazios, rejeita marcadores de preenchimento comuns. A opção
% permitir-placeholders existe somente para a suíte de testes e para o PDF demo.
\ExplSyntaxOn
\tl_new:N \l__sind_validation_value_tl
\cs_new_protected:Npn \sind_validate_required:nn #1#2
  {
    \tl_set:No \l__sind_validation_value_tl {#1}
    \tl_trim_spaces:N \l__sind_validation_value_tl
    \tl_if_blank:VTF \l__sind_validation_value_tl
      {
        \ClassError{sindicancia}
          {Campo~obrigatorio~ausente:~#2}
          {Preencha~o~campo~antes~de~gerar~este~documento.}
      }
      {
        \ifsind@permitirplaceholders
        \else
          \exp_args:NnV \regex_match:nnTF
            {
              CIDADE/UF
              | ORGANIZA[CÇ][AÃ]O\s+MILITAR
              | ESCAL[AÃ]O\s+SUPERIOR
              | LINHA\s+COMPLEMENTAR\s+DA\s+OM
              | NOME\s+HIST[OÓ]RICO\s+DA\s+OM
              | AUTORIDADE\s+INSTAURADORA
              | SINDICANTE
              | SINDICADO
              | ESCRIV[AÃ]O
              | POSTO(/GRADUA[CÇ][AÃ]O)?
              | SUBUNIDADE/SE[CÇ][AÃ]O
              | NOME\s+(COMPLETO\s+)?D(A|O)\s+
              | NOME\s+DO\s+PAI
              | NOME\s+DA\s+M[AÃ]E
              | ESTADO\s+CIVIL
              | ENDERE[CÇ]O(\s+COMPLETO|\s+DA)?
              | DATA\s+DE\s+NASCIMENTO
              | NATURALIDADE-UF
              | [OÓ]RG[AÃ]O/UF
              | DIA\s+DO\s+T[EÉ]RMINO
              | DOCUMENTO/INFORMA[CÇ][AÃ]O
              | FINALIDADE\s+ESPEC[IÍ]FICA
              | DOCUMENTOS\s+E\s+INFORMA[CÇ][OÕ]ES
              | PER[IÍ]ODO\s+DOS\s+REGISTROS
              | UNIDADES\s+OU\s+AGENTES\s+AUTORIZADOS
              | PRAZO\s+OU\s+CRIT[EÉ]RIO\s+DE\s+RETEN[CÇ][AÃ]O
              | CANAL\s+DO\s+CONTROLADOR
              | \[?INSERIR\s+
              | 00\s+de\s+m[eê]s
              | Portaria\s+n[ºo]?\s*000
              | \A\s*00\s*\Z
              | \A\s*XX\s*\Z
              | \A\s*0{5}\.0{6}/[0-9]{4}-0{2}\s*\Z
              | \A\s*0{3}\.0{3}\.0{3}-0{2}\s*\Z
              | \A\s*\(00\)\s*0{5}-0{4}\s*\Z
            }
            \l__sind_validation_value_tl
            {
              \ClassError{sindicancia}
                {Placeholder~nao~substituido:~#2}
                {Substitua~o~texto~de~exemplo~por~um~valor~real~antes~de~gerar~o~documento.}
            }
            { }
        \fi
      }
  }
\cs_new_eq:NN \sindValidarValorObrigatorio \sind_validate_required:nn
\ExplSyntaxOff

\newcommand{\ValidarValorObrigatorio}[2]{%
  \sindValidarValorObrigatorio{#1}{#2}%
}

\newcommand{\CampoObrigatorio}[2]{%
  \ifcsundef{@#1}{%
    \ClassError{sindicancia}{Campo obrigatorio inexistente: #1}{O campo #1 nao foi definido na classe.}%
  }{%
    \expandafter\ValidarValorObrigatorio\expandafter{\csname @#1\endcsname}{#2}%
  }%
}

\newcommand{\SeCampoPreenchido}[2]{%
  \ifcsundef{@#1}{}{%
    \ifcsempty{@#1}{}{#2}%
  }%
}

\newcommand{\SeCampoVazio}[2]{%
  \ifcsundef{@#1}{#2}{%
    \ifcsempty{@#1}{#2}{}%
  }%
}

% Compatibilidade com modelos antigos que usavam \exibirSe{\@campo}{...}
\newcommand{\exibirSe}[2]{%
  \sind@ifempty{#1}{}{#2}%
}

\newcommand{\ValidarCamposBasicos}{%
  \CampoObrigatorio{dia}{dia da data principal}%
  \CampoObrigatorio{mes}{mes da data principal}%
  \CampoObrigatorio{ano}{ano da data principal}%
  \CampoObrigatorio{cidade}{cidade}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
}

% ============================================================
% 14. ASSINATURAS
% ============================================================
% Nome de quem assina: caixa alta e negrito inteiro (posto e função ficam como digitados).
\newcommand{\nomeAssinatura}[1]{\textbf{\nomePessoa{#1}}}

\newcommand{\assinaturaPessoa}[3]{%
  \vspace{3em}
  \begin{center}
    \nomeAssinatura{#1}\edef\sind@postoAssin{#2}\ifdefempty{\sind@postoAssin}{}{ -- #2}\\
    #3
  \end{center}%
}

\newcommand{\assinaturaSindicante}{%
  \assinaturaPessoa{\@sindicanteNome}{\@sindicantePosto}{Sindicante}%
}
\newcommand{\assinaturaSindicado}{%
  \assinaturaPessoa{\@sindicadoNome}{\@sindicadoPosto}{Sindicado}%
}
\newcommand{\assinaturaDenunciante}{%
  \assinaturaPessoa{\@denuncianteNome}{\@denunciantePosto}{Denunciante}%
}
\newcommand{\assinaturaTestemunha}{%
  \assinaturaPessoa{\@testemunhaNome}{\@testemunhaPosto}{Testemunha}%
}
\newcommand{\assinaturaTestemunhaA}{%
  \assinaturaPessoa{\@testemunhaANome}{\@testemunhaAPosto}{Testemunha A}%
}
\newcommand{\assinaturaTestemunhaB}{%
  \assinaturaPessoa{\@testemunhaBNome}{\@testemunhaBPosto}{Testemunha B}%
}
\newcommand{\assinaturaTestemunhaInquiricao}{%
  \assinaturaPessoa{\@testemunhaInquiricaoNome}{\@testemunhaInquiricaoPosto}{Testemunha da Inquirição}%
}
\newcommand{\assinaturaTestemunhaInquiricaoB}{%
  \assinaturaPessoa{\@testemunhaInquiricaoBNome}{\@testemunhaInquiricaoBPosto}{Testemunha da Inquirição}%
}
\newcommand{\assinaturaAdvogado}{%
  \vspace{3em}
  \begin{center}
    \nomeAssinatura{\@advogadoNome}\\
    \@advogadoOAB
  \end{center}%
}
\newcommand{\assinaturaAdvogadoDenunciante}{%
  \vspace{3em}
  \begin{center}
    \nomeAssinatura{\@advogadoDenuncianteNome}\\
    \@advogadoDenuncianteOAB
  \end{center}%
}
\newcommand{\assinaturaPerito}{%
  \assinaturaPessoa{\@peritoNome}{\@peritoPosto}{\@peritoFuncao}%
}
\newcommand{\assinaturaEscrivao}{%
  \assinaturaPessoa{\@escrivaoNome}{\@escrivaoPosto}{Escrivão}%
}
\newcommand{\assinaturaSubstituto}{%
  \assinaturaPessoa{\@substitutoNome}{\@substitutoPosto}{Sindicante Substituto}%
}
\newcommand{\assinaturaAutoridade}{%
  \assinaturaPessoa{\@autoridadeNome}{\@autoridadePosto}{\@autoridadeFuncao}%
}

% ============================================================
% 15. DOCUMENTOS E COMUNICAÇÕES
% ============================================================
% A numeração aqui não tenta adivinhar zeros à esquerda. Se quiser 05, informe 05.
\NewDocumentCommand{\diex}{m o}{%
  \noindent\textbf{DIEx nº} #1%
  \IfValueT{#2}{ -- #2}\\
  \textbf{EB:} \@nup
}

\NewDocumentCommand{\oficio}{m o}{%
  \noindent\textbf{Ofício nº} #1%
  \IfValueT{#2}{ -- #2}\\
  \textbf{EB:} \@nup
}

\newcommand{\incluirDocumento}[2][]{%
  \begingroup
  \sind@paginaimportadatrue
  \includepdf[
    pages=-,
    pagecommand={\thispagestyle{empty}},
    picturecommand={\sind@desenharflboxpdfpages},
    #1
  ]{#2}%
  \endgroup
}

% Mapa das peças: uma linha "modelo|página inicial|número|título" por peça em
% \jobname.pecas, ao lado do PDF. O título é o do primeiro marcador de PDF do
% modelo; a página é a física, gravada na expedição da página do marcador.
% O número só existe nas peças repetíveis (lista abaixo) e é o que a própria
% peça imprime; vira o sufixo do arquivo (ex. 03-juntada-1.pdf).
% ferramentas/separar-pecas.lua lê o mapa e recorta o PDF em pecas/.
\csdef{sind@numeropeca@juntada}{\getJuntadaNumero}
\csdef{sind@numeropeca@despacho}{\getDespachoNumero}
\csdef{sind@numeropeca@termo-inquiricao-testemunha}{\getInqTestemunhaNumero}
\csdef{sind@numeropeca@comparecimento-testemunha}{\getComparecimentoTestemunhaNumero}
\csdef{sind@numeropeca@carta-precatoria}{\getCartaPrecatoriaNumero}
\csdef{sind@numeropeca@diex}{\getDiexNumero}
\csdef{sind@numeropeca@oficio}{\getOficioNumero}
\newwrite\sind@mapapecas
\newif\ifsind@pecaaberta
\AtBeginDocument{%
  \immediate\openout\sind@mapapecas=\jobname.pecas\relax
  \NewCommandCopy\sind@pdfbookmarkoriginal\pdfbookmark
  \RenewDocumentCommand\pdfbookmark{O{0}mm}{%
    \sind@registrarpeca{#2}%
    \sind@pdfbookmarkoriginal[#1]{#2}{#3}%
  }%
}
\newcommand{\sind@registrarpeca}[1]{%
  \ifsind@pecaaberta
    \global\sind@pecaabertafalse
    \protected@edef\sind@pecatitulo{#1}%
    \protected@edef\sind@pecanumero{\ifcsdef{sind@numeropeca@\sind@pecamodelo}%
      {\csname sind@numeropeca@\sind@pecamodelo\endcsname}{}}%
    \edef\sind@tmp{%
      \write\sind@mapapecas{%
        \sind@pecamodelo|\noexpand\the\ReadonlyShipoutCounter|%
        \unexpanded\expandafter{\sind@pecanumero}|%
        \unexpanded\expandafter{\sind@pecatitulo}}}%
    \sind@tmp
  \fi
}

% Seleciona modelos por nome, procurando primeiro em modelos/ e depois em anexos/.
\newcommand{\GerarDocumento}[1]{%
  \ValidarEstadoDocumento{#1}%
  \ValidarDataDocumentoParaModelo{#1}%
  \gdef\sind@pecamodelo{#1}%
  \global\sind@pecaabertatrue
  \InputIfFileExists{modelos/#1.tex}{}{%
    \InputIfFileExists{anexos/#1.tex}{}{%
      \ClassError{sindicancia}{Modelo '#1' nao encontrado}{Crie modelos/#1.tex ou anexos/#1.tex.}%
    }%
  }%
  \ifsind@pecaaberta
    \global\sind@pecaabertafalse
    \ClassWarning{sindicancia}{Peca '#1' sem marcador de PDF (\string\pdfbookmark); ela nao entra no mapa de pecas nem sai em PDF separado}%
  \fi
  \limparDataDocumento
  \gdef\@notificacaoTipo{diex}%
}

% ============================================================
% 16. COMANDOS AUXILIARES
% ============================================================
\newcommand{\rulefill}{\leavevmode\leaders\hrule height 0.4pt\hfill\kern\z@}

\newcommand{\ateste}{%
  \vspace{3em}%
  \noindent\fbox{%
    \begin{minipage}[t][3cm][t]{0.6\textwidth}
      \footnotesize
      \centering
      \textbf{ATESTE DE RECEBIMENTO}

      \vspace{0.4em}

      Recebi, em \rule{1.2cm}{0.4pt} de \rule{2.5cm}{0.4pt} de \rule{1.2cm}{0.4pt},
      o presente documento, do qual tomei ciência.

      \vspace{1.0em}

      Nome: \rulefill

      \vspace{0.5em}

      Ass: \rulefill
    \end{minipage}%
  }%
  \vspace{3em}%
}


% Macros para perguntas e respostas em termos de inquirição.
% Padrão atual: texto corrido, em aspecto de ata, sem parágrafos internos.
% Use \PergResp{teve conhecimento dos fatos}{sim, teve conhecimento} para gerar
% "Perguntado se teve conhecimento dos fatos, respondeu que sim...;".
\newcommand{\PergResp}[2]{%
  \textbf{Perguntado se} #1, \textbf{respondeu que} #2;\space
}

% Para perguntas abertas, como "como o fato aconteceu".
\newcommand{\PergRespAberta}[2]{%
  \textbf{Perguntado} #1, \textbf{respondeu que} #2;\space
}

% Versão com aspas, mantida para compatibilidade.
\newcommand{\PergRespAspas}[2]{%
  \textbf{Perguntado se} ``#1'', \textbf{respondeu que} ``#2'';\space
}

% Alias antigo, preservado.
\newcommand{\prgr}[2]{\PergRespAspas{#1}{#2}}

% Para compor relato corrido no padrão "Declarou que...".
\newcommand{\DeclarouQue}[1]{%
  \textbf{Declarou que} #1;\space
}

% Para inserir texto corrido livre dentro da ata.
\newcommand{\AtaTexto}[1]{#1\space}

% ============================================================
% 17. COMPATIBILIDADE COM ESTILOS ANTIGOS
% ============================================================
% Os modelos antigos podem conter \pagestyle{anexos} ou \pagestyle{nada}.
% Como agora não há paginação e a caixa é global, esses estilos ficam vazios.
\let\ps@anexos\ps@empty
\let\ps@nada\ps@empty

% ============================================================
% 18. DADOS ESPECÍFICOS DE JUNTADA
% ============================================================
\newcommand{\sind@limparJuntada}{%
  \gdef\@juntadaNumero{}%
  \gdef\@juntadaArquivo{}%
  \gdef\@juntadaItens{}%
  \gdef\@juntadaForma{termo}%
}
\newcommand{\novaJuntada}{\sind@limparJuntada}

\newcommand{\juntadaNumero}[1]{%
  \gdef\@juntadaNumero{#1}%
  % "./": o TeX não procura o PDF da juntada na pasta do motor (nunca usa o de demonstração no lugar do do caso).
  \gdef\@juntadaArquivo{./documentos/docjuntada#1.pdf}%
}

\newcommand{\juntadaArquivo}[1]{%
  \gdef\@juntadaArquivo{#1}%
}

\newcommand{\juntadaItens}[1]{%
  \gdef\@juntadaItens{#1}%
}

% art. 24, VII: juntada por termo (Anexo E/L) ou por carimbo "Junte-se" no próprio documento.
\newcommand{\juntadaForma}[1]{%
  \ifstrequal{#1}{termo}{}{\ifstrequal{#1}{carimbo}{}{%
    \ClassError{sindicancia}{Forma de juntada invalida: #1}{Use termo ou carimbo.}}}%
  \gdef\@juntadaForma{#1}%
}
\newcommand{\SeJuntadaCarimbo}[2]{\ifdefstring{\@juntadaForma}{carimbo}{#1}{#2}}
% Carimbo do Anexo L, na parte superior esquerda da primeira página do documento juntado.
\newcommand{\CarimboJunteSe}{%
  \put(0,0){\makebox(0,0)[lb]{\hspace*{2cm}\raisebox{\dimexpr\paperheight-2cm-\height\relax}{%
    \fbox{\begin{minipage}{6.5cm}\centering\small
      Junte-se aos autos\\[0.3em]
      Em \getDia\ de \getMes\ de \getAno\\[1.6em]
      \rule{5.5cm}{0.4pt}\\
      \getSindicantePosto\ \nomeAssinatura{\getSindicanteNomeSimples}
    \end{minipage}}}}}%
}

\sind@limparJuntada

\newcommand{\getJuntadaNumero}{\@juntadaNumero}
\newcommand{\getJuntadaArquivo}{\@juntadaArquivo}
\newcommand{\getJuntadaItens}{\@juntadaItens}

\newcommand{\CampoObrigatorioRaw}[2]{%
  \ifcsundef{@#1}{%
    \ClassError{sindicancia}{Campo obrigatorio inexistente: #1}{O campo #1 nao foi definido na classe.}%
  }{%
    \expandafter\ValidarValorObrigatorio\expandafter{\csname @#1\endcsname}{#2}%
  }%
}

% Controle manual de expedientes.
% O usuário atualiza dados/controle-expedientes.tex; os modelos podem usar
% os próximos números quando o número específico do documento ficar vazio.
\gdef\@proximoDiex{}
\gdef\@proximoOficio{}

\newcommand{\proximoDiex}[1]{\gdef\@proximoDiex{#1}}
\newcommand{\proximoOficio}[1]{\gdef\@proximoOficio{#1}}
\newcommand{\getProximoDiex}{\@proximoDiex}
\newcommand{\getProximoOficio}{\@proximoOficio}

% Registros sem efeito tipográfico: servem como histórico editável em dados/.
\newcommand{\registroDiex}[3]{}
\newcommand{\registroOficio}[3]{}

\newcommand{\sind@getNumeroOuProximoDiex}[1]{%
  \ifcsempty{#1}{\@proximoDiex}{\csname #1\endcsname}%
}
\newcommand{\sind@getNumeroOuProximoOficio}[1]{%
  \ifcsempty{#1}{\@proximoOficio}{\csname #1\endcsname}%
}
\newcommand{\CampoObrigatorioRawOuProximoDiex}[2]{%
  \ifcsundef{@#1}{%
    \ClassError{sindicancia}{Campo obrigatorio inexistente: #1}{O campo #1 nao foi definido na classe.}%
  }{%
    \ifcsempty{@#1}{%
      \ValidarValorObrigatorio{\@proximoDiex}{#2}%
    }{%
      \expandafter\ValidarValorObrigatorio\expandafter{\csname @#1\endcsname}{#2}%
    }%
  }%
}
\newcommand{\CampoObrigatorioRawOuProximoOficio}[2]{%
  \ifcsundef{@#1}{%
    \ClassError{sindicancia}{Campo obrigatorio inexistente: #1}{O campo #1 nao foi definido na classe.}%
  }{%
    \ifcsempty{@#1}{%
      \ValidarValorObrigatorio{\@proximoOficio}{#2}%
    }{%
      \expandafter\ValidarValorObrigatorio\expandafter{\csname @#1\endcsname}{#2}%
    }%
  }%
}

\newcommand{\ValidarJuntada}{%
  \CampoObrigatorio{dia}{dia da juntada}%
  \CampoObrigatorio{mes}{mes da juntada}%
  \CampoObrigatorio{ano}{ano da juntada}%
  \CampoObrigatorio{cidade}{cidade da juntada}%
  \CampoObrigatorio{om}{organizacao militar}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRaw{juntadaNumero}{numero da juntada}%
  \CampoObrigatorioRaw{juntadaArquivo}{arquivo PDF da juntada}%
  \SeJuntadaCarimbo{}{\CampoObrigatorioRaw{juntadaItens}{lista de documentos da juntada}}%
}

% ============================================================
% 19. DADOS ESPECÍFICOS DE DESPACHO
% ============================================================
% Cada despacho é produzido pelo sindicante, sem PDF anexado.
% Para vários despachos, use dados-despacho1.tex, dados-despacho2.tex etc.,
% sempre redefinindo os campos antes de chamar \GerarDocumento{despacho}.
\newcommand{\sind@limparDespacho}{%
  \gdef\@despachoNumero{}%
  \gdef\@despachoTexto{}%
  \gdef\@despachoLocalData{}%
}
\newcommand{\novoDespacho}{\sind@limparDespacho}

\newcommand{\despachoNumero}[1]{\gdef\@despachoNumero{#1}}
\newcommand{\despachoTexto}[1]{\gdef\@despachoTexto{#1}}
\newcommand{\despachoLocalData}[1]{\gdef\@despachoLocalData{#1}}

\sind@limparDespacho

\newcommand{\getDespachoNumero}{\@despachoNumero}
\newcommand{\getDespachoTexto}{\@despachoTexto}
\newcommand{\getDespachoLocalData}{\@despachoLocalData}

\newcommand{\ValidarDespacho}{%
  \CampoObrigatorio{dia}{dia do despacho}%
  \CampoObrigatorio{mes}{mes do despacho}%
  \CampoObrigatorio{ano}{ano do despacho}%
  \CampoObrigatorio{cidade}{cidade do despacho}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRaw{despachoNumero}{numero do despacho}%
  \CampoObrigatorioRaw{despachoTexto}{texto do despacho}%
}



% ============================================================
% 20. DADOS ESPECÍFICOS DE NOTIFICAÇÃO PRÉVIA
% ============================================================
% A notificação prévia é documento produzido pelo sindicante para dar ciência
% ao sindicado sobre a sindicância, sobre sua inquirição e, se for o caso,
% sobre oitivas de denunciante/ofendido e testemunhas.
\newcommand{\sind@limparNotificacaoPrevia}{%
  \gdef\@notificacaoNumero{}%
  \gdef\@notificacaoLocalData{}%
  \gdef\@notificacaoLocalVista{}%
  \gdef\@notificacaoAnexos{}%
  \gdef\@notificacaoTestemunhas{}%
  \gdef\@notificacaoTextoComplementar{}%
}
\newcommand{\novaNotificacaoPrevia}{\sind@limparNotificacaoPrevia}

\newcommand{\notificacaoNumero}[1]{\gdef\@notificacaoNumero{#1}}
\newcommand{\notificacaoLocalData}[1]{\gdef\@notificacaoLocalData{#1}}
\newcommand{\notificacaoLocalVista}[1]{\gdef\@notificacaoLocalVista{#1}}
\newcommand{\notificacaoAnexos}[1]{\gdef\@notificacaoAnexos{#1}}
\newcommand{\notificacaoTestemunhas}[1]{\gdef\@notificacaoTestemunhas{#1}}
\newcommand{\notificacaoTextoComplementar}[1]{\gdef\@notificacaoTextoComplementar{#1}}

\sind@limparNotificacaoPrevia

\newcommand{\getNotificacaoNumero}{\sind@getNumeroNotificacao{@notificacaoNumero}}
\newcommand{\getNotificacaoLocalData}{\@notificacaoLocalData}
\newcommand{\getNotificacaoLocalVista}{\@notificacaoLocalVista}
\newcommand{\getNotificacaoAnexos}{\@notificacaoAnexos}
\newcommand{\getNotificacaoTestemunhas}{\@notificacaoTestemunhas}
\newcommand{\getNotificacaoTextoComplementar}{\@notificacaoTextoComplementar}

\newcommand{\ValidarNotificacaoPrevia}{%
  \CampoObrigatorio{dia}{dia da notificação}%
  \CampoObrigatorio{mes}{mes da notificação}%
  \CampoObrigatorio{ano}{ano da notificação}%
  \CampoObrigatorio{cidade}{cidade da notificação}%
  \CampoObrigatorio{om}{organização militar}%
  \CampoObrigatorio{nup}{NUP da sindicância}%
  \CampoObrigatorio{portaria}{portaria instauradora}%
  \CampoObrigatorio{objeto}{objeto da sindicância}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{sindicadoNome}{nome do sindicado}%
  \CampoObrigatorio{sindicadoPosto}{posto/graduação do sindicado}%
  \CampoObrigatorioRaw{notificacaoLocalVista}{local de vista dos autos}%
  \CampoObrigatorio{dataInquiricao}{data da inquirição do sindicado}%
  \CampoObrigatorio{horaInquiricao}{hora da inquirição do sindicado}%
  \sind@NumeroNotificacaoObrigatorio{notificacaoNumero}{número da notificação/DIEx}%
  \CampoObrigatorioRaw{notificacaoAnexos}{anexos da notificação}%
}




% ============================================================
% 21. DADOS ESPECÍFICOS DE DIEx
% ============================================================
% Padrão de uso: dados/dados-diex1.tex, dados/dados-diex2.tex etc.
% Documento produzido pelo sindicante para comunicação interna, salvo
% orientação específica diversa da OM.
\newcommand{\sind@limparDiex}{%
  \gdef\@diexNumero{}%
  \gdef\@diexOrigem{Sindicante}%
  \gdef\@diexRemetente{}%
  \gdef\@diexDestinatario{}%
  \gdef\@diexAssunto{}%
  \gdef\@diexReferencia{}%
  \gdef\@diexAnexos{}%
  \gdef\@diexTexto{}%
  \gdef\@diexLocalData{}%
  \gdef\@diexFecho{Atenciosamente,}%
}
\newcommand{\novoDiex}{\sind@limparDiex}

\newcommand{\diexNumero}[1]{\gdef\@diexNumero{#1}}
\newcommand{\diexOrigem}[1]{\gdef\@diexOrigem{#1}}
\newcommand{\diexRemetente}[1]{\gdef\@diexRemetente{#1}}
\newcommand{\diexDestinatario}[1]{\gdef\@diexDestinatario{#1}}
\newcommand{\diexAssunto}[1]{\gdef\@diexAssunto{#1}}
\newcommand{\diexReferencia}[1]{\gdef\@diexReferencia{#1}}
\newcommand{\diexAnexos}[1]{\gdef\@diexAnexos{#1}}
\newcommand{\diexTexto}[1]{\gdef\@diexTexto{#1}}
\newcommand{\diexLocalData}[1]{\gdef\@diexLocalData{#1}}
\newcommand{\diexFecho}[1]{\gdef\@diexFecho{#1}}

\sind@limparDiex

\newcommand{\getDiexNumero}{\sind@getNumeroOuProximoDiex{@diexNumero}}
\newcommand{\getDiexOrigem}{\@diexOrigem}
\newcommand{\getDiexRemetente}{\@diexRemetente}
\newcommand{\getDiexDestinatario}{\@diexDestinatario}
\newcommand{\getDiexAssunto}{\@diexAssunto}
\newcommand{\getDiexReferencia}{\@diexReferencia}
\newcommand{\getDiexAnexos}{\@diexAnexos}
\newcommand{\getDiexTexto}{\@diexTexto}
\newcommand{\getDiexLocalData}{\@diexLocalData}
\newcommand{\getDiexFecho}{\@diexFecho}

\newcommand{\ValidarDiex}{%
  \CampoObrigatorio{dia}{dia do DIEx}%
  \CampoObrigatorio{mes}{mes do DIEx}%
  \CampoObrigatorio{ano}{ano do DIEx}%
  \CampoObrigatorio{cidade}{cidade do DIEx}%
  \CampoObrigatorio{nup}{NUP/EB do DIEx}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRawOuProximoDiex{diexNumero}{número do DIEx}%
  \CampoObrigatorioRaw{diexRemetente}{remetente do DIEx}%
  \CampoObrigatorioRaw{diexDestinatario}{destinatário do DIEx}%
  \CampoObrigatorioRaw{diexAssunto}{assunto do DIEx}%
  \CampoObrigatorioRaw{diexTexto}{texto do DIEx}%
}

% ============================================================
% 22. DADOS ESPECÍFICOS DE OFÍCIO
% ============================================================
% Padrão de uso: dados/dados-oficio1.tex, dados/dados-oficio2.tex etc.
% Documento produzido pelo sindicante para comunicação externa, salvo
% orientação específica diversa da OM.
\newcommand{\sind@limparOficio}{%
  \gdef\@oficioNumero{}%
  \gdef\@oficioOrigem{Sindicante}%
  \gdef\@oficioRemetente{}%
  \gdef\@oficioDestinatario{}%
  \gdef\@oficioCargoDestinatario{}%
  \gdef\@oficioEnderecoDestinatario{}%
  \gdef\@oficioAssunto{}%
  \gdef\@oficioReferencia{}%
  \gdef\@oficioAnexos{}%
  \gdef\@oficioVocativo{Senhor,}%
  \gdef\@oficioTexto{}%
  \gdef\@oficioLocalData{}%
  \gdef\@oficioFecho{Atenciosamente,}%
}
\newcommand{\novoOficio}{\sind@limparOficio}

\newcommand{\oficioNumero}[1]{\gdef\@oficioNumero{#1}}
\newcommand{\oficioOrigem}[1]{\gdef\@oficioOrigem{#1}}
\newcommand{\oficioRemetente}[1]{\gdef\@oficioRemetente{#1}}
\newcommand{\oficioDestinatario}[1]{\gdef\@oficioDestinatario{#1}}
\newcommand{\oficioCargoDestinatario}[1]{\gdef\@oficioCargoDestinatario{#1}}
\newcommand{\oficioEnderecoDestinatario}[1]{\gdef\@oficioEnderecoDestinatario{#1}}
\newcommand{\oficioAssunto}[1]{\gdef\@oficioAssunto{#1}}
\newcommand{\oficioReferencia}[1]{\gdef\@oficioReferencia{#1}}
\newcommand{\oficioAnexos}[1]{\gdef\@oficioAnexos{#1}}
\newcommand{\oficioVocativo}[1]{\gdef\@oficioVocativo{#1}}
\newcommand{\oficioTexto}[1]{\gdef\@oficioTexto{#1}}
\newcommand{\oficioLocalData}[1]{\gdef\@oficioLocalData{#1}}
\newcommand{\oficioFecho}[1]{\gdef\@oficioFecho{#1}}

\sind@limparOficio

\newcommand{\getOficioNumero}{\sind@getNumeroOuProximoOficio{@oficioNumero}}
\newcommand{\getOficioOrigem}{\@oficioOrigem}
\newcommand{\getOficioRemetente}{\@oficioRemetente}
\newcommand{\getOficioDestinatario}{\@oficioDestinatario}
\newcommand{\getOficioCargoDestinatario}{\@oficioCargoDestinatario}
\newcommand{\getOficioEnderecoDestinatario}{\@oficioEnderecoDestinatario}
\newcommand{\getOficioAssunto}{\@oficioAssunto}
\newcommand{\getOficioReferencia}{\@oficioReferencia}
\newcommand{\getOficioAnexos}{\@oficioAnexos}
\newcommand{\getOficioVocativo}{\@oficioVocativo}
\newcommand{\getOficioTexto}{\@oficioTexto}
\newcommand{\getOficioLocalData}{\@oficioLocalData}
\newcommand{\getOficioFecho}{\@oficioFecho}

\newcommand{\ValidarOficio}{%
  \CampoObrigatorio{dia}{dia do Ofício}%
  \CampoObrigatorio{mes}{mes do Ofício}%
  \CampoObrigatorio{ano}{ano do Ofício}%
  \CampoObrigatorio{cidade}{cidade do Ofício}%
  \CampoObrigatorio{nup}{NUP/EB do Ofício}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRawOuProximoOficio{oficioNumero}{número do Ofício}%
  \CampoObrigatorioRaw{oficioRemetente}{remetente do Ofício}%
  \CampoObrigatorioRaw{oficioDestinatario}{destinatário do Ofício}%
  \CampoObrigatorioRaw{oficioAssunto}{assunto do Ofício}%
  \CampoObrigatorioRaw{oficioTexto}{texto do Ofício}%
}



% ============================================================
% 23. DADOS ESPECÍFICOS DE TERMO DE INQUIRIÇÃO DE SINDICADO
% ============================================================
% Padrão de uso: dados/dados-inquiricao-sindicado1.tex,
% dados/dados-inquiricao-sindicado2.tex etc.
% O conteúdo das perguntas deve usar preferencialmente \PergResp{...}{...}
% e \PergRespAberta{...}{...}. O modelo produz texto corrido, em aspecto de ata.
\newcommand{\sind@limparInqSindicado}{%
  \gdef\@inqSindicadoNumero{}%
  \gdef\@inqSindicadoDataAta{}%
  \gdef\@inqSindicadoDocumentoBase{}%
  \gdef\@inqSindicadoFls{}%
  \gdef\@inqSindicadoPerguntaConhecimento{tem conhecimento sobre os fatos constantes da}%%
  \gdef\@inqSindicadoRespostaConhecimento{sim, tem conhecimento}%%
  \gdef\@inqSindicadoRelato{}%
  \gdef\@inqSindicadoPerguntas{}%
  \gdef\@inqSindicadoAlgoMais{não}%%
  \gdef\@inqSindicadoPrazoDefesa{três dias úteis}%%
}
\newcommand{\novaInquiricaoSindicado}{\sind@limparInqSindicado}

\newcommand{\inquiricaoSindicadoNumero}[1]{\gdef\@inqSindicadoNumero{#1}}
\newcommand{\inquiricaoSindicadoDataAta}[1]{\gdef\@inqSindicadoDataAta{#1}}
\newcommand{\inquiricaoSindicadoDocumentoBase}[1]{\gdef\@inqSindicadoDocumentoBase{#1}}
\newcommand{\inquiricaoSindicadoFls}[1]{\gdef\@inqSindicadoFls{#1}}
\newcommand{\inquiricaoSindicadoPerguntaConhecimento}[1]{\gdef\@inqSindicadoPerguntaConhecimento{#1}}
\newcommand{\inquiricaoSindicadoRespostaConhecimento}[1]{\gdef\@inqSindicadoRespostaConhecimento{#1}}
\newcommand{\inquiricaoSindicadoRelato}[1]{\gdef\@inqSindicadoRelato{#1}}
\newcommand{\inquiricaoSindicadoPerguntas}[1]{\gdef\@inqSindicadoPerguntas{#1}}
\newcommand{\inquiricaoSindicadoAlgoMais}[1]{\gdef\@inqSindicadoAlgoMais{#1}}
\newcommand{\inquiricaoSindicadoPrazoDefesa}[1]{\gdef\@inqSindicadoPrazoDefesa{#1}}

% Horários reais do ato de inquirição.
\newcommand{\horaInicioInquiricao}[1]{\gdef\@horaInicioInquiricao{#1}}
\newcommand{\horaFimInquiricao}[1]{\gdef\@horaFimInquiricao{#1}}
\gdef\@horaInicioInquiricao{}
\gdef\@horaFimInquiricao{}

\sind@limparInqSindicado

\newcommand{\getInqSindicadoNumero}{\@inqSindicadoNumero}
\newcommand{\getInqSindicadoDataAta}{\ifcsempty{@inqSindicadoDataAta}{\dataAtaDocumento}{\@inqSindicadoDataAta}}
\newcommand{\getInqSindicadoDocumentoBase}{\@inqSindicadoDocumentoBase}
\newcommand{\getInqSindicadoFls}{\@inqSindicadoFls}
\newcommand{\getInqSindicadoPerguntaConhecimento}{\@inqSindicadoPerguntaConhecimento}
\newcommand{\getInqSindicadoRespostaConhecimento}{\@inqSindicadoRespostaConhecimento}
\newcommand{\getInqSindicadoRelato}{\@inqSindicadoRelato}
\newcommand{\getInqSindicadoPerguntas}{\@inqSindicadoPerguntas}
\newcommand{\getInqSindicadoAlgoMais}{\@inqSindicadoAlgoMais}
\newcommand{\getInqSindicadoPrazoDefesa}{\@inqSindicadoPrazoDefesa}
\newcommand{\getHoraInicioInquiricao}{\@horaInicioInquiricao}
\newcommand{\getHoraFimInquiricao}{\@horaFimInquiricao}

\newcommand{\ValidarInquiricaoSindicado}{%
  \CampoObrigatorio{cidade}{cidade da inquirição do sindicado}%
  \CampoObrigatorio{om}{organização militar}%
  \CampoObrigatorio{nup}{NUP da sindicância}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{sindicadoNome}{nome do sindicado}%
  \CampoObrigatorio{sindicadoPosto}{posto/graduação do sindicado}%
  \CampoObrigatorio{sindicadoNascimento}{data de nascimento do sindicado}%
  \CampoObrigatorio{sindicadoNaturalidade}{naturalidade do sindicado}%
  \CampoObrigatorio{sindicadoEstadoCivil}{estado civil do sindicado}%
  \CampoObrigatorio{sindicadoFiliacao}{filiação do sindicado}%
  \CampoObrigatorio{sindicadoResidencia}{residência do sindicado}%
  \CampoObrigatorio{sindicadoIdentidade}{identidade do sindicado}%
  \CampoObrigatorio{sindicadoCPF}{CPF do sindicado}%
  \CampoObrigatorio{localInquiricao}{local da inquirição}%
  \CampoObrigatorioRaw{inqSindicadoNumero}{número da inquirição do sindicado}%
  \CampoObrigatorioRaw{horaInicioInquiricao}{hora de início da inquirição}%
  \CampoObrigatorioRaw{horaFimInquiricao}{hora de término da inquirição}%
  \CampoObrigatorioRaw{inqSindicadoPerguntas}{perguntas e respostas da inquirição}%
  \ValidarRegrasInquiricao
  \ValidarLimiteTestemunhas
}


% ============================================================
% 24. DADOS ESPECÍFICOS DE TERMO DE INQUIRIÇÃO DE TESTEMUNHA
% ============================================================
% Padrão de uso: dados/dados-inquiricao-testemunha1.tex,
% dados/dados-inquiricao-testemunha2.tex etc.
% O conteúdo das perguntas deve usar preferencialmente \PergResp{...}{...}
% e \PergRespAberta{...}{...}. O modelo produz texto corrido, em aspecto de ata.
\newcommand{\sind@limparInqTestemunha}{%
  \gdef\@inqTestemunhaNumero{}%
  \gdef\@inqTestemunhaDataAta{}%
  \gdef\@inqTestemunhaDocumentoBase{}%
  \gdef\@inqTestemunhaFls{}%
  \gdef\@inqTestemunhaCompromisso{prestou o compromisso de dizer a verdade sobre o que souber e lhe for perguntado}%%
  \gdef\@inqTestemunhaPerguntaConhecimento{tem conhecimento sobre os fatos constantes da}%%
  \gdef\@inqTestemunhaRespostaConhecimento{sim, tem conhecimento}%%
  \gdef\@inqTestemunhaRelato{}%
  \gdef\@inqTestemunhaPerguntas{}%
  \gdef\@inqTestemunhaAlgoMais{não}%%
  \gdef\@inqTestemunhaPapel{testemunha}%
  \gdef\@inqTestemunhaIndicadaPor{sindicante}%
  \gdef\@inqTestemunhaJustificativaOrdem{}%
}
\newcommand{\novaInquiricaoTestemunha}{\sind@limparInqTestemunha}

\newcommand{\inquiricaoTestemunhaNumero}[1]{\gdef\@inqTestemunhaNumero{#1}}
\newcommand{\inquiricaoTestemunhaDataAta}[1]{\gdef\@inqTestemunhaDataAta{#1}}
\newcommand{\inquiricaoTestemunhaDocumentoBase}[1]{\gdef\@inqTestemunhaDocumentoBase{#1}}
\newcommand{\inquiricaoTestemunhaFls}[1]{\gdef\@inqTestemunhaFls{#1}}
\newcommand{\inquiricaoTestemunhaCompromisso}[1]{\gdef\@inqTestemunhaCompromisso{#1}}
\newcommand{\inquiricaoTestemunhaPerguntaConhecimento}[1]{\gdef\@inqTestemunhaPerguntaConhecimento{#1}}
\newcommand{\inquiricaoTestemunhaRespostaConhecimento}[1]{\gdef\@inqTestemunhaRespostaConhecimento{#1}}
\newcommand{\inquiricaoTestemunhaRelato}[1]{\gdef\@inqTestemunhaRelato{#1}}
\newcommand{\inquiricaoTestemunhaPerguntas}[1]{\gdef\@inqTestemunhaPerguntas{#1}}
\newcommand{\inquiricaoTestemunhaAlgoMais}[1]{\gdef\@inqTestemunhaAlgoMais{#1}}
% arts. 8º e 18: denunciante|testemunha; quem indicou: sindicante|denunciante|sindicado.
\newcommand{\inquiricaoTestemunhaPapel}[1]{\gdef\@inqTestemunhaPapel{#1}}
\newcommand{\inquiricaoTestemunhaIndicadaPor}[1]{\gdef\@inqTestemunhaIndicadaPor{#1}}
\newcommand{\inquiricaoJustificativaOrdem}[1]{\gdef\@inqTestemunhaJustificativaOrdem{#1}}

\sind@limparInqTestemunha

\newcommand{\getInqTestemunhaNumero}{\@inqTestemunhaNumero}
\newcommand{\getInqTestemunhaDataAta}{\ifcsempty{@inqTestemunhaDataAta}{\dataAtaDocumento}{\@inqTestemunhaDataAta}}
\newcommand{\getInqTestemunhaDocumentoBase}{\@inqTestemunhaDocumentoBase}
\newcommand{\getInqTestemunhaFls}{\@inqTestemunhaFls}
\newcommand{\getInqTestemunhaCompromisso}{\@inqTestemunhaCompromisso}
\newcommand{\getInqTestemunhaPerguntaConhecimento}{\@inqTestemunhaPerguntaConhecimento}
\newcommand{\getInqTestemunhaRespostaConhecimento}{\@inqTestemunhaRespostaConhecimento}
\newcommand{\getInqTestemunhaRelato}{\@inqTestemunhaRelato}
\newcommand{\getInqTestemunhaPerguntas}{\@inqTestemunhaPerguntas}
\newcommand{\getInqTestemunhaAlgoMais}{\@inqTestemunhaAlgoMais}

\newcommand{\ValidarInquiricaoTestemunha}{%
  \CampoObrigatorio{cidade}{cidade da inquirição da testemunha}%
  \CampoObrigatorio{om}{organização militar}%
  \CampoObrigatorio{nup}{NUP da sindicância}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{testemunhaNome}{nome da testemunha}%
  \CampoObrigatorio{testemunhaPosto}{posto/graduação ou qualificação da testemunha}%
  \CampoObrigatorio{localInquiricao}{local da inquirição}%
  \CampoObrigatorioRaw{inqTestemunhaNumero}{número da inquirição da testemunha}%
  \CampoObrigatorioRaw{horaInicioInquiricao}{hora de início da inquirição}%
  \CampoObrigatorioRaw{horaFimInquiricao}{hora de término da inquirição}%
  \CampoObrigatorioRaw{inqTestemunhaPerguntas}{perguntas e respostas da inquirição}%
  \ValidarRegrasInquiricao
  \ValidarLimiteTestemunhas
  \ValidarOrdemOitiva
}




% ============================================================
% 25. DADOS ESPECÍFICOS DE CARTA PRECATÓRIA
% ============================================================
% Padrão de uso: dados/dados-carta-precatoria1.tex,
% dados/dados-carta-precatoria2.tex etc.
% A carta precatória deve ser inserida após o despacho que determinou sua expedição.
\newcommand{\sind@limparCartaPrecatoria}{%
  \gdef\@cartaPrecatoriaNumero{}%
  \gdef\@cartaPrecatoriaOrigem{}%
  \gdef\@cartaPrecatoriaRemetente{}%
  \gdef\@cartaPrecatoriaAutoridadeDeprecada{}%
  \gdef\@cartaPrecatoriaOMDeprecada{}%
  \gdef\@cartaPrecatoriaEndereco{}%
  \gdef\@cartaPrecatoriaAssunto{Inquirição por carta precatória}%
  \gdef\@cartaPrecatoriaReferencia{}%
  \gdef\@cartaPrecatoriaAnexos{}%
  \gdef\@cartaPrecatoriaVocativo{Senhor Comandante,}%
  \gdef\@cartaPrecatoriaFinalidade{}%
  \gdef\@cartaPrecatoriaPessoaOuvida{}%
  \gdef\@cartaPrecatoriaQualificacaoPessoa{}%
  \gdef\@cartaPrecatoriaPrazo{10 (dez) dias}%
  \gdef\@cartaPrecatoriaQuesitos{}%
  \gdef\@cartaPrecatoriaTextoComplementar{}%
  \gdef\@cartaPrecatoriaLocalData{}%
  \gdef\@cartaPrecatoriaFecho{Respeitosamente,}%
}
\newcommand{\novaCartaPrecatoria}{\sind@limparCartaPrecatoria}

\newcommand{\cartaPrecatoriaNumero}[1]{\gdef\@cartaPrecatoriaNumero{#1}}
\newcommand{\cartaPrecatoriaOrigem}[1]{\gdef\@cartaPrecatoriaOrigem{#1}}
\newcommand{\cartaPrecatoriaRemetente}[1]{\gdef\@cartaPrecatoriaRemetente{#1}}
\newcommand{\cartaPrecatoriaAutoridadeDeprecada}[1]{\gdef\@cartaPrecatoriaAutoridadeDeprecada{#1}}
\newcommand{\cartaPrecatoriaOMDeprecada}[1]{\gdef\@cartaPrecatoriaOMDeprecada{#1}}
\newcommand{\cartaPrecatoriaEndereco}[1]{\gdef\@cartaPrecatoriaEndereco{#1}}
\newcommand{\cartaPrecatoriaAssunto}[1]{\gdef\@cartaPrecatoriaAssunto{#1}}
\newcommand{\cartaPrecatoriaReferencia}[1]{\gdef\@cartaPrecatoriaReferencia{#1}}
\newcommand{\cartaPrecatoriaAnexos}[1]{\gdef\@cartaPrecatoriaAnexos{#1}}
\newcommand{\cartaPrecatoriaVocativo}[1]{\gdef\@cartaPrecatoriaVocativo{#1}}
\newcommand{\cartaPrecatoriaFinalidade}[1]{\gdef\@cartaPrecatoriaFinalidade{#1}}
\newcommand{\cartaPrecatoriaPessoaOuvida}[1]{\gdef\@cartaPrecatoriaPessoaOuvida{#1}}
\newcommand{\cartaPrecatoriaQualificacaoPessoa}[1]{\gdef\@cartaPrecatoriaQualificacaoPessoa{#1}}
\newcommand{\cartaPrecatoriaPrazo}[1]{\gdef\@cartaPrecatoriaPrazo{#1}}
\newcommand{\cartaPrecatoriaQuesitos}[1]{\gdef\@cartaPrecatoriaQuesitos{#1}}
\newcommand{\cartaPrecatoriaTextoComplementar}[1]{\gdef\@cartaPrecatoriaTextoComplementar{#1}}
\newcommand{\cartaPrecatoriaLocalData}[1]{\gdef\@cartaPrecatoriaLocalData{#1}}
\newcommand{\cartaPrecatoriaFecho}[1]{\gdef\@cartaPrecatoriaFecho{#1}}

\sind@limparCartaPrecatoria

\newcommand{\getCartaPrecatoriaNumero}{\sind@getNumeroOuProximoDiex{@cartaPrecatoriaNumero}}
\newcommand{\getCartaPrecatoriaOrigem}{\@cartaPrecatoriaOrigem}
\newcommand{\getCartaPrecatoriaRemetente}{\@cartaPrecatoriaRemetente}
\newcommand{\getCartaPrecatoriaAutoridadeDeprecada}{\@cartaPrecatoriaAutoridadeDeprecada}
\newcommand{\getCartaPrecatoriaOMDeprecada}{\@cartaPrecatoriaOMDeprecada}
\newcommand{\getCartaPrecatoriaEndereco}{\@cartaPrecatoriaEndereco}
\newcommand{\getCartaPrecatoriaAssunto}{\@cartaPrecatoriaAssunto}
\newcommand{\getCartaPrecatoriaReferencia}{\@cartaPrecatoriaReferencia}
\newcommand{\getCartaPrecatoriaAnexos}{\@cartaPrecatoriaAnexos}
\newcommand{\getCartaPrecatoriaVocativo}{\@cartaPrecatoriaVocativo}
\newcommand{\getCartaPrecatoriaFinalidade}{\@cartaPrecatoriaFinalidade}
\newcommand{\getCartaPrecatoriaPessoaOuvida}{\@cartaPrecatoriaPessoaOuvida}
\newcommand{\getCartaPrecatoriaQualificacaoPessoa}{\@cartaPrecatoriaQualificacaoPessoa}
\newcommand{\getCartaPrecatoriaPrazo}{\@cartaPrecatoriaPrazo}
\newcommand{\getCartaPrecatoriaQuesitos}{\@cartaPrecatoriaQuesitos}
\newcommand{\getCartaPrecatoriaTextoComplementar}{\@cartaPrecatoriaTextoComplementar}
\newcommand{\getCartaPrecatoriaLocalData}{\@cartaPrecatoriaLocalData}
\newcommand{\getCartaPrecatoriaFecho}{\@cartaPrecatoriaFecho}

\newcommand{\ValidarCartaPrecatoria}{%
  \CampoObrigatorio{dia}{dia da carta precatória}%
  \CampoObrigatorio{mes}{mês da carta precatória}%
  \CampoObrigatorio{ano}{ano da carta precatória}%
  \CampoObrigatorio{cidade}{cidade da carta precatória}%
  \CampoObrigatorio{nup}{NUP/EB da carta precatória}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRawOuProximoDiex{cartaPrecatoriaNumero}{número da carta precatória}%
  \CampoObrigatorioRaw{cartaPrecatoriaAutoridadeDeprecada}{autoridade deprecada}%
  \CampoObrigatorioRaw{cartaPrecatoriaOMDeprecada}{OM/órgão deprecado}%
  \CampoObrigatorioRaw{cartaPrecatoriaAssunto}{assunto da carta precatória}%
  \CampoObrigatorioRaw{cartaPrecatoriaFinalidade}{finalidade da carta precatória}%
  \CampoObrigatorioRaw{cartaPrecatoriaPessoaOuvida}{pessoa a ser ouvida}%
  \CampoObrigatorioRaw{cartaPrecatoriaQuesitos}{quesitos da carta precatória}%
}




% ============================================================
% 26. DADOS ESPECÍFICOS DE VISTA AO SINDICADO PARA ALEGAÇÕES FINAIS
% ============================================================
% Padrão de uso: dados/dados-vista-alegacoes-finais.tex.
% Este documento vem após o termo de encerramento da instrução.
\newcommand{\sind@limparVistaAlegacoes}{%
  \gdef\@vistaAlegacoesNumero{}%
  \gdef\@vistaAlegacoesLocal{}%
  \gdef\@vistaAlegacoesPrazo{5 (cinco) dias corridos}%
  \gdef\@vistaAlegacoesObjeto{apresentar, caso queira, suas alegações finais por escrito}%
  \gdef\@vistaAlegacoesTextoComplementar{}%
  \gdef\@vistaAlegacoesLocalData{}%
  \gdef\@vistaAlegacoesHora{}%
}
\newcommand{\novaVistaAlegacoes}{\sind@limparVistaAlegacoes}

\newcommand{\vistaAlegacoesNumero}[1]{\gdef\@vistaAlegacoesNumero{#1}}
\newcommand{\vistaAlegacoesLocal}[1]{\gdef\@vistaAlegacoesLocal{#1}}
\newcommand{\vistaAlegacoesPrazo}[1]{\gdef\@vistaAlegacoesPrazo{#1}}
\newcommand{\vistaAlegacoesObjeto}[1]{\gdef\@vistaAlegacoesObjeto{#1}}
\newcommand{\vistaAlegacoesTextoComplementar}[1]{\gdef\@vistaAlegacoesTextoComplementar{#1}}
\newcommand{\vistaAlegacoesLocalData}[1]{\gdef\@vistaAlegacoesLocalData{#1}}
\newcommand{\vistaAlegacoesHora}[1]{\gdef\@vistaAlegacoesHora{#1}}

\sind@limparVistaAlegacoes

\newcommand{\getVistaAlegacoesNumero}{\@vistaAlegacoesNumero}
\newcommand{\getVistaAlegacoesLocal}{\@vistaAlegacoesLocal}
\newcommand{\getVistaAlegacoesPrazo}{\@vistaAlegacoesPrazo}
\newcommand{\getVistaAlegacoesObjeto}{\@vistaAlegacoesObjeto}
\newcommand{\getVistaAlegacoesTextoComplementar}{\@vistaAlegacoesTextoComplementar}
\newcommand{\getVistaAlegacoesLocalData}{\@vistaAlegacoesLocalData}
\newcommand{\getVistaAlegacoesHora}{\@vistaAlegacoesHora}

\newcommand{\ValidarVistaAlegacoes}{%
  \CampoObrigatorio{dia}{dia da vista para alegações finais}%
  \CampoObrigatorio{mes}{mês da vista para alegações finais}%
  \CampoObrigatorio{ano}{ano da vista para alegações finais}%
  \CampoObrigatorio{cidade}{cidade da vista para alegações finais}%
  \CampoObrigatorio{om}{organização militar}%
  \CampoObrigatorio{nup}{NUP da sindicância}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{sindicadoNome}{nome do sindicado}%
  \CampoObrigatorio{sindicadoPosto}{posto/graduação do sindicado}%
  \CampoObrigatorioRaw{vistaAlegacoesNumero}{número da vista para alegações finais}%
  \CampoObrigatorioRaw{vistaAlegacoesLocal}{local da vista para alegações finais}%
  % art. 33, § 2º: prazo fixo de cinco dias corridos; outro valor é erro.
  \ifdefstring{\@vistaAlegacoesPrazo}{5 (cinco) dias corridos}{}{%
    \ClassError{sindicancia}{Prazo de alegacoes finais invalido: \@vistaAlegacoesPrazo}{O art. 33, par. 2, das EB10-IG-09.001 fixa 5 (cinco) dias corridos. Remova \string\vistaAlegacoesPrazo\space ou use esse valor.}%
  }%
}




% ============================================================
% 27. ANEXO M - COMPARECIMENTO DE SINDICADO
% ============================================================
\newcommand{\sind@limparComparecimentoSindicado}{%
  \gdef\@compSindNumero{}%
  \gdef\@compSindOrigem{Sindicante}%
  \gdef\@compSindLocalData{}%
  \gdef\@compSindComandante{}%
  \gdef\@compSindData{}%
  \gdef\@compSindHora{}%
  \gdef\@compSindLocal{}%
}
\newcommand{\novoComparecimentoSindicado}{\sind@limparComparecimentoSindicado}

\newcommand{\comparecimentoSindicadoNumero}[1]{\gdef\@compSindNumero{#1}}
\newcommand{\comparecimentoSindicadoOrigem}[1]{\gdef\@compSindOrigem{#1}}
\newcommand{\comparecimentoSindicadoLocalData}[1]{\gdef\@compSindLocalData{#1}}
\newcommand{\comparecimentoSindicadoComandante}[1]{\gdef\@compSindComandante{#1}}
\newcommand{\comparecimentoSindicadoData}[1]{\gdef\@compSindData{#1}}
\newcommand{\comparecimentoSindicadoHora}[1]{\gdef\@compSindHora{#1}}
\newcommand{\comparecimentoSindicadoLocal}[1]{\gdef\@compSindLocal{#1}}

\sind@limparComparecimentoSindicado

\newcommand{\getComparecimentoSindicadoNumero}{\sind@getNumeroOuProximoDiex{@compSindNumero}}
\newcommand{\getComparecimentoSindicadoOrigem}{\@compSindOrigem}
\newcommand{\getComparecimentoSindicadoLocalData}{\@compSindLocalData}
\newcommand{\getComparecimentoSindicadoComandante}{\@compSindComandante}
\newcommand{\getComparecimentoSindicadoData}{\@compSindData}
\newcommand{\getComparecimentoSindicadoHora}{\@compSindHora}
\newcommand{\getComparecimentoSindicadoLocal}{\@compSindLocal}

\newcommand{\ValidarComparecimentoSindicado}{%
  \CampoObrigatorio{nup}{NUP/EB do DIEx de comparecimento de sindicado}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{sindicadoNome}{nome do sindicado}%
  \CampoObrigatorio{sindicadoPosto}{posto/graduação do sindicado}%
  \CampoObrigatorioRawOuProximoDiex{compSindNumero}{número do DIEx de comparecimento de sindicado}%
  \CampoObrigatorioRaw{compSindComandante}{comandante do sindicado}%
  \CampoObrigatorioRaw{compSindData}{data de comparecimento do sindicado}%
  \CampoObrigatorioRaw{compSindHora}{hora de comparecimento do sindicado}%
  \CampoObrigatorioRaw{compSindLocal}{local de comparecimento do sindicado}%
}

% ============================================================
% 28. ANEXO N - COMPARECIMENTO DE TESTEMUNHA
% ============================================================
\newcommand{\sind@limparComparecimentoTestemunha}{%
  \gdef\@compTestNumero{}%
  \gdef\@compTestOrigem{Sindicante}%
  \gdef\@compTestLocalData{}%
  \gdef\@compTestDestinatario{}%
  \gdef\@compTestData{}%
  \gdef\@compTestHora{}%
  \gdef\@compTestQuartel{}%
  \gdef\@compTestEndereco{}%
}
\newcommand{\novoComparecimentoTestemunha}{\sind@limparComparecimentoTestemunha}

\newcommand{\comparecimentoTestemunhaNumero}[1]{\gdef\@compTestNumero{#1}}
\newcommand{\comparecimentoTestemunhaOrigem}[1]{\gdef\@compTestOrigem{#1}}
\newcommand{\comparecimentoTestemunhaLocalData}[1]{\gdef\@compTestLocalData{#1}}
\newcommand{\comparecimentoTestemunhaDestinatario}[1]{\gdef\@compTestDestinatario{#1}}
\newcommand{\comparecimentoTestemunhaData}[1]{\gdef\@compTestData{#1}}
\newcommand{\comparecimentoTestemunhaHora}[1]{\gdef\@compTestHora{#1}}
\newcommand{\comparecimentoTestemunhaQuartel}[1]{\gdef\@compTestQuartel{#1}}
\newcommand{\comparecimentoTestemunhaEndereco}[1]{\gdef\@compTestEndereco{#1}}

\sind@limparComparecimentoTestemunha

\newcommand{\getComparecimentoTestemunhaNumero}{\sind@getNumeroOuProximoDiex{@compTestNumero}}
\newcommand{\getComparecimentoTestemunhaOrigem}{\@compTestOrigem}
\newcommand{\getComparecimentoTestemunhaLocalData}{\@compTestLocalData}
\newcommand{\getComparecimentoTestemunhaDestinatario}{\@compTestDestinatario}
\newcommand{\getComparecimentoTestemunhaData}{\@compTestData}
\newcommand{\getComparecimentoTestemunhaHora}{\@compTestHora}
\newcommand{\getComparecimentoTestemunhaQuartel}{\@compTestQuartel}
\newcommand{\getComparecimentoTestemunhaEndereco}{\@compTestEndereco}

\newcommand{\ValidarComparecimentoTestemunha}{%
  \CampoObrigatorio{nup}{NUP/EB do DIEx de comparecimento de testemunha}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRawOuProximoDiex{compTestNumero}{número do DIEx de comparecimento de testemunha}%
  \CampoObrigatorioRaw{compTestDestinatario}{destinatário do comparecimento de testemunha}%
  \CampoObrigatorioRaw{compTestData}{data de comparecimento da testemunha}%
  \CampoObrigatorioRaw{compTestHora}{hora de comparecimento da testemunha}%
  \CampoObrigatorioRaw{compTestQuartel}{quartel/local de comparecimento da testemunha}%
  \CampoObrigatorioRaw{compTestEndereco}{endereço do local de comparecimento da testemunha}%
}

% ============================================================
% 29. ANEXO V - CERTIDÃO
% ============================================================
\newcommand{\sind@limparCertidao}{%
  \gdef\@certidaoDataTerminoPrazo{}%
  \gdef\@certidaoTipoDocumento{DIEx}%
  \gdef\@certidaoNumeroDocumento{}%
  \gdef\@certidaoDataDocumento{}%
  \gdef\@certidaoLocalData{}%
  \gdef\@certidaoTexto{}%
  \gdef\@certidaoCiencia{}%
  \gdef\@certidaoVariante{decurso-prazo}%
  \gdef\@certidaoDataAto{}%
  \gdef\@certidaoAto{}%
  \gdef\@certidaoPessoa{}%
  \gdef\@certidaoProrrogacaoDias{}%
  \gdef\@certidaoBoletim{}%
}
\newcommand{\novaCertidao}{\sind@limparCertidao}

\newcommand{\certidaoDataTerminoPrazo}[1]{\gdef\@certidaoDataTerminoPrazo{#1}}
\newcommand{\certidaoTipoDocumento}[1]{\gdef\@certidaoTipoDocumento{#1}}
\newcommand{\certidaoNumeroDocumento}[1]{\gdef\@certidaoNumeroDocumento{#1}}
\newcommand{\certidaoDataDocumento}[1]{\gdef\@certidaoDataDocumento{#1}}
\newcommand{\certidaoLocalData}[1]{\gdef\@certidaoLocalData{#1}}
\newcommand{\certidaoTexto}[1]{\gdef\@certidaoTexto{#1}\gdef\@certidaoVariante{ocorrencia}}
\newcommand{\certidaoCiencia}[1]{\gdef\@certidaoCiencia{#1}}
\newcommand{\certidaoVariante}[1]{\gdef\@certidaoVariante{#1}}
% Variantes dos arts. 9º, 10, § 2º, e 31, § 2º.
\newcommand{\certidaoDataAto}[1]{\gdef\@certidaoDataAto{#1}}
\newcommand{\certidaoAto}[1]{\gdef\@certidaoAto{#1}}
\newcommand{\certidaoPessoa}[1]{\gdef\@certidaoPessoa{#1}}
\newcommand{\certidaoProrrogacaoDias}[1]{\gdef\@certidaoProrrogacaoDias{#1}}
\newcommand{\certidaoBoletim}[1]{\gdef\@certidaoBoletim{#1}}
\newcommand{\getCertidaoDataAto}{\@certidaoDataAto}
\newcommand{\getCertidaoAto}{\@certidaoAto}
\newcommand{\getCertidaoPessoa}{\@certidaoPessoa}
\newcommand{\getCertidaoProrrogacaoDias}{\@certidaoProrrogacaoDias}
\newcommand{\getCertidaoBoletim}{\@certidaoBoletim}

\sind@limparCertidao

\newcommand{\getCertidaoDataTerminoPrazo}{\@certidaoDataTerminoPrazo}
\newcommand{\getCertidaoTipoDocumento}{\@certidaoTipoDocumento}
\newcommand{\getCertidaoNumeroDocumento}{\@certidaoNumeroDocumento}
\newcommand{\getCertidaoDataDocumento}{\@certidaoDataDocumento}
\newcommand{\getCertidaoLocalData}{\@certidaoLocalData}
\newcommand{\getCertidaoTexto}{\@certidaoTexto}
\newcommand{\getCertidaoCiencia}{\@certidaoCiencia}
\newcommand{\getCertidaoVariante}{\@certidaoVariante}
\newcommand{\SeCertidaoVariante}[3]{\ifdefstring{\@certidaoVariante}{#1}{#2}{#3}}

\newcommand{\ValidarCertidao}{%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \ifdefstring{\@certidaoVariante}{decurso-prazo}{%
    \CampoObrigatorioRaw{certidaoDataTerminoPrazo}{data do término do prazo da certidão}%
    \CampoObrigatorioRaw{certidaoNumeroDocumento}{número do DIEx/Ofício da certidão}%
    \CampoObrigatorioRaw{certidaoDataDocumento}{data do DIEx/Ofício da certidão}%
  }{%
    \ifdefstring{\@certidaoVariante}{ocorrencia}{\CampoObrigatorioRaw{certidaoTexto}{texto da ocorrência certificada}}{%
      \ifdefstring{\@certidaoVariante}{ciencia}{\CampoObrigatorioRaw{certidaoCiencia}{ato de ciência certificado}}{%
        \ifdefstring{\@certidaoVariante}{ausencia-sindicado}{}{%
        \ifdefstring{\@certidaoVariante}{nao-comparecimento-sindicado}{%
          \CampoObrigatorioRaw{certidaoNumeroDocumento}{número do documento de notificação}%
          \CampoObrigatorioRaw{certidaoDataDocumento}{data do documento de notificação}%
          \CampoObrigatorioRaw{certidaoDataAto}{data da sessão de interrogatório}}{%
        \ifdefstring{\@certidaoVariante}{inercia-sindicado}{%
          \CampoObrigatorioRaw{certidaoNumeroDocumento}{número do documento de notificação}%
          \CampoObrigatorioRaw{certidaoDataDocumento}{data do documento de notificação}%
          \CampoObrigatorioRaw{certidaoAto}{ato para o qual o sindicado foi notificado}}{%
        \ifdefstring{\@certidaoVariante}{testemunha-ausente}{%
          \CampoObrigatorioRaw{certidaoPessoa}{nome da testemunha}%
          \CampoObrigatorioRaw{certidaoNumeroDocumento}{número do documento de convocação}%
          \CampoObrigatorioRaw{certidaoDataDocumento}{data do documento de convocação}%
          \CampoObrigatorioRaw{certidaoAto}{conduta da testemunha (ausência ou recusa)}}{%
        \ifdefstring{\@certidaoVariante}{publicacao-prorrogacao}{%
          \CampoObrigatorioRaw{certidaoProrrogacaoDias}{dias de prorrogação}%
          \CampoObrigatorioRaw{certidaoBoletim}{boletim interno da publicação}}{%
          \ClassError{sindicancia}{Variante de certidao invalida}{Use decurso-prazo, ocorrencia, ciencia, ausencia-sindicado, nao-comparecimento-sindicado, inercia-sindicado, testemunha-ausente ou publicacao-prorrogacao.}%
        }}}}%
        }%
      }%
    }%
  }%
}

% ============================================================
% 30. ANEXO W - RELATÓRIO
% ============================================================
\newcommand{\sind@limparRelatorio}{%
  \gdef\@relatorioIntroducao{}%
  \gdef\@relatorioDiligencias{}%
  \gdef\@relatorioParteExpositiva{}%
  \gdef\@relatorioParteConclusiva{}%
  \gdef\@relatorioLocalData{}%
}
\newcommand{\novoRelatorio}{\sind@limparRelatorio}

\newcommand{\relatorioIntroducao}[1]{\gdef\@relatorioIntroducao{#1}}
\newcommand{\relatorioDiligencias}[1]{\gdef\@relatorioDiligencias{#1}}
\newcommand{\relatorioParteExpositiva}[1]{\gdef\@relatorioParteExpositiva{#1}}
\newcommand{\relatorioParteConclusiva}[1]{\gdef\@relatorioParteConclusiva{#1}}
\newcommand{\relatorioLocalData}[1]{\gdef\@relatorioLocalData{#1}}

\sind@limparRelatorio

\newcommand{\getRelatorioIntroducao}{\@relatorioIntroducao}
\newcommand{\getRelatorioDiligencias}{\@relatorioDiligencias}
\newcommand{\getRelatorioParteExpositiva}{\@relatorioParteExpositiva}
\newcommand{\getRelatorioParteConclusiva}{\@relatorioParteConclusiva}
\newcommand{\getRelatorioLocalData}{\@relatorioLocalData}

\newcommand{\ValidarRelatorio}{%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRaw{relatorioIntroducao}{introdução do relatório}%
  \CampoObrigatorioRaw{relatorioDiligencias}{diligências realizadas no relatório}%
  \CampoObrigatorioRaw{relatorioParteExpositiva}{parte expositiva do relatório}%
  \CampoObrigatorioRaw{relatorioParteConclusiva}{parte conclusiva do relatório}%
  \SeDanoErario{\ValidarJuntadasDanoErario\ValidarManifestacoesDanoErario}{}%
}

% ============================================================
% 31. ANEXO X - TERMO DE ENCERRAMENTO
% ============================================================
\newcommand{\sind@limparTermoEncerramento}{%
  \gdef\@termoEncerramentoPortaria{}%
}
\newcommand{\novoTermoEncerramento}{\sind@limparTermoEncerramento}

\newcommand{\termoEncerramentoPortaria}[1]{\gdef\@termoEncerramentoPortaria{#1}}

\sind@limparTermoEncerramento

\newcommand{\getTermoEncerramentoPortaria}{\@termoEncerramentoPortaria}

\newcommand{\ValidarTermoEncerramento}{%
  \CampoObrigatorio{dia}{dia do termo de encerramento}%
  \CampoObrigatorio{mes}{mês do termo de encerramento}%
  \CampoObrigatorio{ano}{ano do termo de encerramento}%
  \CampoObrigatorio{cidade}{cidade do termo de encerramento}%
  \CampoObrigatorio{om}{organização militar}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
}

% ============================================================
% 32. ANEXO Y - DIEx DE REMESSA
% ============================================================
\newcommand{\sind@limparDiexRemessa}{%
  \gdef\@diexRemessaNumero{}%
  \gdef\@diexRemessaOrigem{Sindicante}%
  \gdef\@diexRemessaLocalData{}%
  \gdef\@diexRemessaDestinatario{}%
  \gdef\@diexRemessaFolhas{}%
  \gdef\@diexRemessaReferencia{}%
  \gdef\@diexRemessaTextoComplementar{}%
}
\newcommand{\novoDiexRemessa}{\sind@limparDiexRemessa}

\newcommand{\diexRemessaNumero}[1]{\gdef\@diexRemessaNumero{#1}}
\newcommand{\diexRemessaOrigem}[1]{\gdef\@diexRemessaOrigem{#1}}
\newcommand{\diexRemessaLocalData}[1]{\gdef\@diexRemessaLocalData{#1}}
\newcommand{\diexRemessaDestinatario}[1]{\gdef\@diexRemessaDestinatario{#1}}
\newcommand{\diexRemessaFolhas}[1]{\gdef\@diexRemessaFolhas{#1}}
\newcommand{\diexRemessaReferencia}[1]{\gdef\@diexRemessaReferencia{#1}}
\newcommand{\diexRemessaTextoComplementar}[1]{\gdef\@diexRemessaTextoComplementar{#1}}

\sind@limparDiexRemessa

\newcommand{\getDiexRemessaNumero}{\sind@getNumeroOuProximoDiex{@diexRemessaNumero}}
\newcommand{\getDiexRemessaOrigem}{\@diexRemessaOrigem}
\newcommand{\getDiexRemessaLocalData}{\@diexRemessaLocalData}
\newcommand{\getDiexRemessaDestinatario}{\@diexRemessaDestinatario}
\newcommand{\getDiexRemessaFolhas}{\@diexRemessaFolhas}
\newcommand{\getDiexRemessaReferencia}{\@diexRemessaReferencia}
\newcommand{\getDiexRemessaTextoComplementar}{\@diexRemessaTextoComplementar}

\newcommand{\ValidarDiexRemessa}{%
  \CampoObrigatorio{nup}{NUP/EB do DIEx de remessa}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRawOuProximoDiex{diexRemessaNumero}{número do DIEx de remessa}%
  \CampoObrigatorioRaw{diexRemessaDestinatario}{destinatário do DIEx de remessa}%
  \CampoObrigatorioRaw{diexRemessaFolhas}{quantidade real de folhas dos autos}%
}

% ============================================================
% 33. MODELO AUXILIAR - SOLICITAÇÃO DE PRORROGAÇÃO DE PRAZO
% ============================================================
\newcommand{\sind@limparProrrogacao}{%
  \gdef\@prorrogacaoNumero{}%
  \gdef\@prorrogacaoOrigem{Sindicante}%
  \gdef\@prorrogacaoLocalData{}%
  \gdef\@prorrogacaoDestinatario{}%
  \gdef\@prorrogacaoReferencia{}%
  \gdef\@prorrogacaoPrazo{}%
  \gdef\@prorrogacaoDataInicio{}%
  \gdef\@prorrogacaoFaseAndamento{}%
  \gdef\@prorrogacaoJustificativa{}%
  \gdef\@prorrogacaoAtosRealizados{}%
  \gdef\@prorrogacaoDataSolicitacao{}%
  \gdef\@prorrogacaoTerminoPrazoAtual{}%
  \gdef\@prorrogacaoAntecedenciaHoras{}%
}
\newcommand{\novaSolicitacaoProrrogacao}{\sind@limparProrrogacao}

\newcommand{\prorrogacaoNumero}[1]{\gdef\@prorrogacaoNumero{#1}}
\newcommand{\prorrogacaoOrigem}[1]{\gdef\@prorrogacaoOrigem{#1}}
\newcommand{\prorrogacaoLocalData}[1]{\gdef\@prorrogacaoLocalData{#1}}
\newcommand{\prorrogacaoDestinatario}[1]{\gdef\@prorrogacaoDestinatario{#1}}
\newcommand{\prorrogacaoReferencia}[1]{\gdef\@prorrogacaoReferencia{#1}}
\newcommand{\prorrogacaoPrazo}[1]{\gdef\@prorrogacaoPrazo{#1}}
\newcommand{\prorrogacaoDataInicio}[1]{\gdef\@prorrogacaoDataInicio{#1}}
\newcommand{\prorrogacaoFaseAndamento}[1]{\gdef\@prorrogacaoFaseAndamento{#1}}
\newcommand{\prorrogacaoJustificativa}[1]{\gdef\@prorrogacaoJustificativa{#1}}
\newcommand{\prorrogacaoAtosRealizados}[1]{\gdef\@prorrogacaoAtosRealizados{#1}}
\newcommand{\prorrogacaoDataSolicitacao}[1]{\gdef\@prorrogacaoDataSolicitacao{#1}}
\newcommand{\prorrogacaoTerminoPrazoAtual}[1]{\gdef\@prorrogacaoTerminoPrazoAtual{#1}}
\newcommand{\prorrogacaoAntecedenciaHoras}[1]{\gdef\@prorrogacaoAntecedenciaHoras{#1}}

\sind@limparProrrogacao

\newcommand{\getProrrogacaoNumero}{\sind@getNumeroOuProximoDiex{@prorrogacaoNumero}}
\newcommand{\getProrrogacaoOrigem}{\@prorrogacaoOrigem}
\newcommand{\getProrrogacaoLocalData}{\@prorrogacaoLocalData}
\newcommand{\getProrrogacaoDestinatario}{\@prorrogacaoDestinatario}
\newcommand{\getProrrogacaoReferencia}{\@prorrogacaoReferencia}
\newcommand{\getProrrogacaoPrazo}{\@prorrogacaoPrazo}
\newcommand{\getProrrogacaoDataInicio}{\@prorrogacaoDataInicio}
\newcommand{\getProrrogacaoFaseAndamento}{\@prorrogacaoFaseAndamento}
\newcommand{\getProrrogacaoJustificativa}{\@prorrogacaoJustificativa}
\newcommand{\getProrrogacaoAtosRealizados}{\@prorrogacaoAtosRealizados}
\newcommand{\getProrrogacaoDataSolicitacao}{\@prorrogacaoDataSolicitacao}
\newcommand{\getProrrogacaoTerminoPrazoAtual}{\@prorrogacaoTerminoPrazoAtual}
\newcommand{\getProrrogacaoAntecedenciaHoras}{\@prorrogacaoAntecedenciaHoras}

\newcommand{\ValidarSolicitacaoProrrogacao}{%
  \CampoObrigatorio{nup}{NUP/EB da solicitação de prorrogação}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRawOuProximoDiex{prorrogacaoNumero}{número do DIEx de prorrogação}%
  \CampoObrigatorioRaw{prorrogacaoDestinatario}{destinatário da solicitação de prorrogação}%
  \CampoObrigatorioRaw{prorrogacaoReferencia}{referência da solicitação de prorrogação}%
  \CampoObrigatorioRaw{prorrogacaoPrazo}{prazo solicitado na prorrogação}%
  \CampoObrigatorioRaw{prorrogacaoDataInicio}{data inicial da prorrogação}%
  \CampoObrigatorioRaw{prorrogacaoFaseAndamento}{fase atual da sindicância}%
  \CampoObrigatorioRaw{prorrogacaoJustificativa}{justificativa da prorrogação}%
  \CampoObrigatorioRaw{prorrogacaoAtosRealizados}{atos já realizados}%
  \CampoObrigatorioRaw{prorrogacaoDataSolicitacao}{data da solicitação}%
  \CampoObrigatorioRaw{prorrogacaoTerminoPrazoAtual}{término do prazo vigente}%
  \CampoObrigatorioRaw{prorrogacaoAntecedenciaHoras}{antecedência da solicitação em horas}%
  \ifnum\@prorrogacaoAntecedenciaHoras<48\relax
    \ClassError{sindicancia}{Solicitacao de prorrogacao com antecedencia inferior a 48 horas}{Registre e observe a antecedencia minima de 48 horas.}%
  \fi
  % arts. 30 e 31: cada prorrogação é de até vinte dias corridos; o prazo deve começar pelo número.
  \edef\sind@prorrogacaoDias{\directlua{tex.sprint(string.match("\luaescapestring{\@prorrogacaoPrazo}", "^[ ]*([0-9]+)") or "-1")}}%
  \ifnum\sind@prorrogacaoDias<1\relax
    \ClassError{sindicancia}{Prazo de prorrogacao sem numero de dias}{Comece \string\prorrogacaoPrazo\space pelo numero de dias, por exemplo 20 (vinte) dias corridos.}%
  \else\ifnum\sind@prorrogacaoDias>20\relax
    \ClassError{sindicancia}{Prorrogacao superior a vinte dias}{Os arts. 30 e 31 limitam cada prorrogacao a vinte dias corridos.}%
  \fi\fi
}




% ============================================================
% 34. ANEXO F - DESIGNAÇÃO DE ESCRIVÃO
% ============================================================
\newcommand{\sind@limparDesignacaoEscrivao}{%
  \gdef\@designacaoEscrivaoNumero{}%
  \gdef\@designacaoEscrivaoLocalData{}%
  \gdef\@designacaoEscrivaoPortaria{}%
}
\newcommand{\novaDesignacaoEscrivao}{\sind@limparDesignacaoEscrivao}

\newcommand{\designacaoEscrivaoNumero}[1]{\gdef\@designacaoEscrivaoNumero{#1}}
\newcommand{\designacaoEscrivaoLocalData}[1]{\gdef\@designacaoEscrivaoLocalData{#1}}
\newcommand{\designacaoEscrivaoPortaria}[1]{\gdef\@designacaoEscrivaoPortaria{#1}}

\sind@limparDesignacaoEscrivao

\newcommand{\getDesignacaoEscrivaoNumero}{\@designacaoEscrivaoNumero}
\newcommand{\getDesignacaoEscrivaoLocalData}{\@designacaoEscrivaoLocalData}
\newcommand{\getDesignacaoEscrivaoPortaria}{%
  \ifcsempty{@designacaoEscrivaoPortaria}{\@portaria}{\@designacaoEscrivaoPortaria}%
}

\newcommand{\ValidarDesignacaoEscrivao}{%
  \CampoObrigatorio{escrivaoNome}{nome do escrivão designado}%
  \CampoObrigatorio{escrivaoPosto}{posto/graduação do escrivão designado}%
  \CampoObrigatorio{autoridadeNome}{nome da autoridade nomeante}%
  \CampoObrigatorio{autoridadePosto}{posto/graduação da autoridade nomeante}%
  \CampoObrigatorio{portaria}{portaria instauradora}%
}

% ============================================================
% 35. ANEXO G - COMPROMISSO DE ESCRIVÃO
% ============================================================
\newcommand{\sind@limparCompromissoEscrivao}{%
  \gdef\@compromissoEscrivaoLocalData{}%
}
\newcommand{\novoCompromissoEscrivao}{\sind@limparCompromissoEscrivao}

\newcommand{\compromissoEscrivaoLocalData}[1]{\gdef\@compromissoEscrivaoLocalData{#1}}

\sind@limparCompromissoEscrivao

\newcommand{\getCompromissoEscrivaoLocalData}{\@compromissoEscrivaoLocalData}

\newcommand{\ValidarCompromissoEscrivao}{%
  \CampoObrigatorio{dia}{dia do compromisso de escrivão}%
  \CampoObrigatorio{mes}{mês do compromisso de escrivão}%
  \CampoObrigatorio{ano}{ano do compromisso de escrivão}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{escrivaoNome}{nome do escrivão}%
  \CampoObrigatorio{escrivaoPosto}{posto/graduação do escrivão}%
  \CampoObrigatorio{autoridadeNome}{nome da autoridade nomeante}%
}

% ============================================================
% 36. ANEXO J - NOTIFICAÇÃO DE ENVOLVIDO QUE PASSA À CONDIÇÃO DE SINDICADO
% ============================================================
\newcommand{\sind@limparNotificacaoNovoSindicado}{%
  \gdef\@notNovoSindNumero{}%
  \gdef\@notNovoSindOrigem{Sindicante}%
  \gdef\@notNovoSindLocalData{}%
  \gdef\@notNovoSindDestinatario{}%
  \gdef\@notNovoSindAnexos{}%
  \gdef\@notNovoSindLocalVista{}%
  \gdef\@notNovoSindDataReinquiricao{}%
  \gdef\@notNovoSindHoraReinquiricao{}%
  \gdef\@notNovoSindLocalReinquiricao{}%
}
\newcommand{\novaNotificacaoNovoSindicado}{\sind@limparNotificacaoNovoSindicado}

\newcommand{\notificacaoNovoSindicadoNumero}[1]{\gdef\@notNovoSindNumero{#1}}
\newcommand{\notificacaoNovoSindicadoOrigem}[1]{\gdef\@notNovoSindOrigem{#1}}
\newcommand{\notificacaoNovoSindicadoLocalData}[1]{\gdef\@notNovoSindLocalData{#1}}
\newcommand{\notificacaoNovoSindicadoDestinatario}[1]{\gdef\@notNovoSindDestinatario{#1}}
\newcommand{\notificacaoNovoSindicadoAnexos}[1]{\gdef\@notNovoSindAnexos{#1}}
\newcommand{\notificacaoNovoSindicadoLocalVista}[1]{\gdef\@notNovoSindLocalVista{#1}}
\newcommand{\notificacaoNovoSindicadoDataReinquiricao}[1]{\gdef\@notNovoSindDataReinquiricao{#1}}
\newcommand{\notificacaoNovoSindicadoHoraReinquiricao}[1]{\gdef\@notNovoSindHoraReinquiricao{#1}}
\newcommand{\notificacaoNovoSindicadoLocalReinquiricao}[1]{\gdef\@notNovoSindLocalReinquiricao{#1}}

\sind@limparNotificacaoNovoSindicado

\newcommand{\getNotificacaoNovoSindicadoNumero}{\sind@getNumeroNotificacao{@notNovoSindNumero}}
\newcommand{\getNotificacaoNovoSindicadoOrigem}{\@notNovoSindOrigem}
\newcommand{\getNotificacaoNovoSindicadoLocalData}{\@notNovoSindLocalData}
\newcommand{\getNotificacaoNovoSindicadoDestinatario}{\@notNovoSindDestinatario}
\newcommand{\getNotificacaoNovoSindicadoAnexos}{\@notNovoSindAnexos}
\newcommand{\getNotificacaoNovoSindicadoLocalVista}{\@notNovoSindLocalVista}
\newcommand{\getNotificacaoNovoSindicadoDataReinquiricao}{\@notNovoSindDataReinquiricao}
\newcommand{\getNotificacaoNovoSindicadoHoraReinquiricao}{\@notNovoSindHoraReinquiricao}
\newcommand{\getNotificacaoNovoSindicadoLocalReinquiricao}{\@notNovoSindLocalReinquiricao}

\newcommand{\ValidarNotificacaoNovoSindicado}{%
  \CampoObrigatorio{nup}{NUP/EB da notificação de novo sindicado}%
  \CampoObrigatorio{portaria}{portaria instauradora}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{sindicadoNome}{nome do novo sindicado}%
  \CampoObrigatorio{sindicadoPosto}{posto/graduação do novo sindicado}%
  \sind@NumeroNotificacaoObrigatorio{notNovoSindNumero}{número do DIEx de notificação de novo sindicado}%
  \CampoObrigatorioRaw{notNovoSindDestinatario}{destinatário da notificação de novo sindicado}%
  \CampoObrigatorioRaw{notNovoSindLocalVista}{local de vista dos autos}%
}

% ============================================================
% 37. ANEXO K - NOTIFICAÇÃO DE DILIGÊNCIAS COMPLEMENTARES
% ============================================================
\newcommand{\sind@limparNotificacaoDiligencias}{%
  \gdef\@notDilNumero{}%
  \gdef\@notDilOrigem{Sindicante}%
  \gdef\@notDilLocalData{}%
  \gdef\@notDilDestinatario{}%
  \gdef\@notDilAutoridadeFuncao{}%
  \gdef\@notDilLocalVista{}%
  \gdef\@notDilDescricao{}%
  \gdef\@notDilTipoAudiencia{}%
  \gdef\@notDilDataAudiencia{}%
  \gdef\@notDilHoraAudiencia{}%
  \gdef\@notDilLocalAudiencia{}%
}
\newcommand{\novaNotificacaoDiligencias}{\sind@limparNotificacaoDiligencias}

\newcommand{\notificacaoDiligenciasNumero}[1]{\gdef\@notDilNumero{#1}}
\newcommand{\notificacaoDiligenciasOrigem}[1]{\gdef\@notDilOrigem{#1}}
\newcommand{\notificacaoDiligenciasLocalData}[1]{\gdef\@notDilLocalData{#1}}
\newcommand{\notificacaoDiligenciasDestinatario}[1]{\gdef\@notDilDestinatario{#1}}
\newcommand{\notificacaoDiligenciasAutoridadeFuncao}[1]{\gdef\@notDilAutoridadeFuncao{#1}}
\newcommand{\notificacaoDiligenciasLocalVista}[1]{\gdef\@notDilLocalVista{#1}}
\newcommand{\notificacaoDiligenciasDescricao}[1]{\gdef\@notDilDescricao{#1}}
\newcommand{\notificacaoDiligenciasTipoAudiencia}[1]{\gdef\@notDilTipoAudiencia{#1}}
\newcommand{\notificacaoDiligenciasDataAudiencia}[1]{\gdef\@notDilDataAudiencia{#1}}
\newcommand{\notificacaoDiligenciasHoraAudiencia}[1]{\gdef\@notDilHoraAudiencia{#1}}
\newcommand{\notificacaoDiligenciasLocalAudiencia}[1]{\gdef\@notDilLocalAudiencia{#1}}

\sind@limparNotificacaoDiligencias

\newcommand{\getNotificacaoDiligenciasNumero}{\sind@getNumeroNotificacao{@notDilNumero}}
\newcommand{\getNotificacaoDiligenciasOrigem}{\@notDilOrigem}
\newcommand{\getNotificacaoDiligenciasLocalData}{\@notDilLocalData}
\newcommand{\getNotificacaoDiligenciasDestinatario}{\@notDilDestinatario}
\newcommand{\getNotificacaoDiligenciasAutoridadeFuncao}{%
  \ifcsempty{@notDilAutoridadeFuncao}{\@autoridadeFuncao}{\@notDilAutoridadeFuncao}%
}
\newcommand{\getNotificacaoDiligenciasLocalVista}{\@notDilLocalVista}
\newcommand{\getNotificacaoDiligenciasDescricao}{\@notDilDescricao}
\newcommand{\getNotificacaoDiligenciasTipoAudiencia}{\@notDilTipoAudiencia}
\newcommand{\getNotificacaoDiligenciasDataAudiencia}{\@notDilDataAudiencia}
\newcommand{\getNotificacaoDiligenciasHoraAudiencia}{\@notDilHoraAudiencia}
\newcommand{\getNotificacaoDiligenciasLocalAudiencia}{\@notDilLocalAudiencia}

\newcommand{\ValidarNotificacaoDiligencias}{%
  \CampoObrigatorio{nup}{NUP/EB da notificação de diligências complementares}%
  \CampoObrigatorio{portaria}{portaria instauradora}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorio{sindicadoNome}{nome do sindicado}%
  \CampoObrigatorio{sindicadoPosto}{posto/graduação do sindicado}%
  \sind@NumeroNotificacaoObrigatorio{notDilNumero}{número do DIEx de notificação de diligências complementares}%
  \CampoObrigatorioRaw{notDilDestinatario}{destinatário da notificação de diligências complementares}%
  \CampoObrigatorioRaw{notDilLocalVista}{local de vista dos autos}%
  \CampoObrigatorioRaw{notDilDescricao}{descrição ou referência das diligências complementares}%
}

% ============================================================
% 38. ANEXO R - SUBSTITUIÇÃO DE SINDICANTE
% ============================================================
\newcommand{\sind@limparSubstituicaoSindicante}{%
  \gdef\@substSindNumero{}%
  \gdef\@substSindOrigem{Sindicante}%
  \gdef\@substSindLocalData{}%
  \gdef\@substSindDestinatario{}%
  \gdef\@substSindRelatoSucinto{}%
  \gdef\@substSindFls{}%
  \gdef\@substSindMotivo{}%
}
\newcommand{\novaSubstituicaoSindicante}{\sind@limparSubstituicaoSindicante}

\newcommand{\substituicaoSindicanteNumero}[1]{\gdef\@substSindNumero{#1}}
\newcommand{\substituicaoSindicanteOrigem}[1]{\gdef\@substSindOrigem{#1}}
\newcommand{\substituicaoSindicanteLocalData}[1]{\gdef\@substSindLocalData{#1}}
\newcommand{\substituicaoSindicanteDestinatario}[1]{\gdef\@substSindDestinatario{#1}}
\newcommand{\substituicaoSindicanteRelatoSucinto}[1]{\gdef\@substSindRelatoSucinto{#1}}
\newcommand{\substituicaoSindicanteFls}[1]{\gdef\@substSindFls{#1}}
\newcommand{\substituicaoSindicanteMotivo}[1]{\gdef\@substSindMotivo{#1}}

\sind@limparSubstituicaoSindicante

\newcommand{\getSubstituicaoSindicanteNumero}{\sind@getNumeroOuProximoDiex{@substSindNumero}}
\newcommand{\getSubstituicaoSindicanteOrigem}{\@substSindOrigem}
\newcommand{\getSubstituicaoSindicanteLocalData}{\@substSindLocalData}
\newcommand{\getSubstituicaoSindicanteDestinatario}{\@substSindDestinatario}
\newcommand{\getSubstituicaoSindicanteRelatoSucinto}{\@substSindRelatoSucinto}
\newcommand{\getSubstituicaoSindicanteFls}{\@substSindFls}
\newcommand{\getSubstituicaoSindicanteMotivo}{\@substSindMotivo}

\newcommand{\ValidarSubstituicaoSindicante}{%
  \CampoObrigatorio{nup}{NUP/EB do DIEx de substituição de sindicante}%
  \CampoObrigatorio{portaria}{portaria instauradora}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRawOuProximoDiex{substSindNumero}{número do DIEx de substituição de sindicante}%
  \CampoObrigatorioRaw{substSindDestinatario}{destinatário do DIEx de substituição de sindicante}%
  \CampoObrigatorioRaw{substSindRelatoSucinto}{relato sucinto da sindicância}%
  \CampoObrigatorioRaw{substSindFls}{folhas do documento que fundamenta a substituição}%
  \CampoObrigatorioRaw{substSindMotivo}{motivo da substituição}%
}

% ============================================================
% 39. ANEXO S - TERMO DE ACAREAÇÃO
% ============================================================
\newcommand{\sind@limparAcareacao}{%
  \gdef\@acareacaoDataAta{}%
  \gdef\@acareacaoLocal{}%
  \gdef\@acareacaoPontosDivergencia{}%
  \gdef\@acareacaoDeclaracaoA{}%
  \gdef\@acareacaoDeclaracaoB{}%
  \gdef\@acareacaoDeclaracaoSindicado{}%
}
\newcommand{\novaAcareacao}{\sind@limparAcareacao}

\newcommand{\acareacaoDataAta}[1]{\gdef\@acareacaoDataAta{#1}}
\newcommand{\acareacaoLocal}[1]{\gdef\@acareacaoLocal{#1}}
\newcommand{\acareacaoPontosDivergencia}[1]{\gdef\@acareacaoPontosDivergencia{#1}}
\newcommand{\acareacaoDeclaracaoA}[1]{\gdef\@acareacaoDeclaracaoA{#1}}
\newcommand{\acareacaoDeclaracaoB}[1]{\gdef\@acareacaoDeclaracaoB{#1}}
\newcommand{\acareacaoDeclaracaoSindicado}[1]{\gdef\@acareacaoDeclaracaoSindicado{#1}}

\sind@limparAcareacao

\newcommand{\getAcareacaoDataAta}{\ifcsempty{@acareacaoDataAta}{\dataAtaDocumento}{\@acareacaoDataAta}}
\newcommand{\getAcareacaoLocal}{\@acareacaoLocal}
\newcommand{\getAcareacaoPontosDivergencia}{\@acareacaoPontosDivergencia}
\newcommand{\getAcareacaoDeclaracaoA}{\@acareacaoDeclaracaoA}
\newcommand{\getAcareacaoDeclaracaoB}{\@acareacaoDeclaracaoB}
\newcommand{\getAcareacaoDeclaracaoSindicado}{\@acareacaoDeclaracaoSindicado}

\newcommand{\ValidarAcareacao}{%
  \CampoObrigatorio{nup}{NUP da sindicância}%
  \CampoObrigatorio{cidade}{cidade da acareação}%
  \CampoObrigatorio{om}{organização militar}%
  \CampoObrigatorio{sindicanteNome}{nome do sindicante}%
  \CampoObrigatorio{sindicantePosto}{posto/graduação do sindicante}%
  \CampoObrigatorioRaw{acareacaoPontosDivergencia}{pontos de divergência}%
  \ValidarAcareacaoDinamica
}


% ============================================================
% 33. AUXILIARES DE ASSINATURA E RECIBO
% ============================================================
\newcommand{\assinaturaCentral}[2]{%
  \vspace{3em}%
  \begin{center}
    \rule{\ifdim\linewidth<8cm \linewidth\else 8cm\fi}{0.4pt}\\
    #1\\
    #2
  \end{center}%
}

\newcommand{\reciboCienciaSindicado}{%
  \vspace{0.8cm}%
  \noindent Declaro que tenho ciência.\\[0.8em]
  \noindent Data: \rule{1.2cm}{0.4pt}/\rule{1.2cm}{0.4pt}/\rule{1.8cm}{0.4pt}
  \vspace{3em}
  \begin{center}
    \rule{\ifdim\linewidth<8cm \linewidth\else 8cm\fi}{0.4pt}\\
    \getSindicadoPosto\ \nomeAssinatura{\getSindicadoNomeSimples}
  \end{center}%
}

% Estado processual, regras de aplicabilidade e extensoes da 2a edicao/2024.
\input{sindicancia-procedimento.tex}
\input{sindicancia-dano-erario.tex}

\makeatother
\endinput

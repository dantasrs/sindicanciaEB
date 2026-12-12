@echo off
rem Sucesso: a janela fecha sozinha e a pasta de saida abre. Erro: a janela fica aberta com o resumo em portugues.
rem Compila o main.tex com o TeX portatil da pasta texlive\ e abre a pasta pecas\ com um PDF por peca.
rem Usa so esse TeX, mesmo que o computador tenha outro instalado: e o que foi testado com esta versao.
rem Com "--caso <pasta-do-caso>" (chamado pelo atalho da pasta do caso), le de entrada\ e grava so em geradas\,
rem sem tocar em assinadas\.
setlocal
cd /d "%~dp0"
set "MOTOR=%CD%"
set "SAIDA=." & set "PASTA=pecas" & set "ABRIR=pecas" & set "CASO="
if /i "%~1"=="--caso" (
  if not exist "%~2\entrada\" (
    echo Nao achei a pasta entrada dentro de %2.
    echo Confira se este atalho esta dentro da pasta da sindicancia, a que tem as pastas entrada, geradas e assinadas.
    goto sair
  )
  set "CASO=%~2"
  set "SAIDA=../geradas" & set "PASTA=geradas" & set "ABRIR=..\geradas"
  if not exist "%~2\geradas\" mkdir "%~2\geradas"
)
set "TEXBIN=%~dp0texlive\bin\windows"
if not exist "%TEXBIN%\lualatex.exe" (
  echo Faltam arquivos do programa ^(a pasta texlive\bin\windows nao esta completa^).
  echo Baixe de novo o pacote do Windows e extraia-o por inteiro.
  goto sair
)
rem Nenhuma configuracao de outro TeX do computador pode entrar.
for %%v in (TEXINPUTS TEXMFCNF TEXMF TEXMFDBS TEXMFHOME TEXMFVAR TEXMFCONFIG TEXMFLOCAL TEXMFSYSVAR TEXMFSYSCONFIG TEXMFDIST TEXMFMAIN TEXMFAUXTREES LUAINPUTS TEXFONTS OPENTYPEFONTS TTFONTS TFMFONTS VFFONTS T1FONTS AFMFONTS ENCFONTS TEXFONTMAPS KPATHSEA_DEBUG) do set "%%v="
set "PATH=%TEXBIN%;%PATH%"

if defined CASO (
  set "TEXINPUTS=.;%MOTOR%;" & set "LUAINPUTS=.;%MOTOR%;"
  cd /d "%CASO%\entrada"
  set "OUTDIR=-output-directory=%SAIDA%"
) else set "OUTDIR="
rem Repete ate as referencias se estabilizarem, como o latexmk.
set /a passada=0
:compilar
set /a passada+=1
echo Compilando (passada %passada%)...
"%TEXBIN%\lualatex.exe" -interaction=nonstopmode -halt-on-error -file-line-error %OUTDIR% main.tex > "%SAIDA%/compilacao.log" 2>&1
if errorlevel 1 (
  echo.
  chcp 65001 >nul
  "%TEXBIN%\texlua.exe" "%MOTOR%\ferramentas\resumo-erro.lua" "%SAIDA%/compilacao.log" "%SAIDA%/main.log"
  goto sair
)
if %passada% geq 4 goto separar
findstr /c:"Rerun to get" /c:"may have changed" "%SAIDA%/main.log" >nul && goto compilar

:separar
if defined CASO ("%TEXBIN%\texlua.exe" "%MOTOR%\ferramentas\separar-pecas.lua" "%SAIDA%/main.pdf" --geradas) else "%TEXBIN%\texlua.exe" "%MOTOR%\ferramentas\separar-pecas.lua" "%SAIDA%/main.pdf"
if errorlevel 1 (
  echo.
  echo O PDF com os autos completos saiu, mas nao consegui separar as pecas ^(mensagem acima^).
  goto sair
)
echo.
echo Pronto: main.pdf com os autos completos e um PDF por peca em %PASTA%\.
if not defined SEM_ABRIR start "" "%CD%\%ABRIR%"
exit /b 0

:sair
rem Erro: a janela fica aberta com o resumo ate a pessoa apertar Enter. Sucesso termina antes, sem pausa.
echo.
if not defined SEM_ABRIR set /p "=Tecle Enter para fechar." 
exit /b 1

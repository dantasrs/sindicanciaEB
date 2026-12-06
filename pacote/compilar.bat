@echo off
rem Compila o main.tex com o TeX portatil da pasta texlive\ e abre a pasta pecas\ com um PDF por peca.
rem Usa so esse TeX, mesmo que o computador tenha outro instalado: e o que foi testado com esta versao.
setlocal
cd /d "%~dp0"
set "TEXBIN=%~dp0texlive\bin\windows"
if not exist "%TEXBIN%\lualatex.exe" (
  echo O TeX portatil nao esta em texlive\bin\windows. Baixe de novo o pacote do Windows.
  goto sair
)
rem Nenhuma configuracao de outro TeX do computador pode entrar.
for %%v in (TEXINPUTS TEXMFCNF TEXMF TEXMFDBS TEXMFHOME TEXMFVAR TEXMFCONFIG TEXMFLOCAL TEXMFSYSVAR TEXMFSYSCONFIG TEXMFDIST TEXMFMAIN TEXMFAUXTREES LUAINPUTS TEXFONTS OPENTYPEFONTS TTFONTS TFMFONTS VFFONTS T1FONTS AFMFONTS ENCFONTS TEXFONTMAPS KPATHSEA_DEBUG) do set "%%v="
set "PATH=%TEXBIN%;%PATH%"

rem Repete ate as referencias se estabilizarem, como o latexmk.
set /a passada=0
:compilar
set /a passada+=1
echo Compilando (passada %passada%)...
"%TEXBIN%\lualatex.exe" -interaction=nonstopmode -halt-on-error -file-line-error main.tex > compilacao.log 2>&1
if errorlevel 1 (
  powershell -NoProfile -Command "Get-Content compilacao.log -Tail 20"
  echo.
  echo A compilacao falhou. A causa esta nas linhas acima ^(procure por "Error"^); detalhes em main.log.
  goto sair
)
if %passada% geq 4 goto separar
findstr /c:"Rerun to get" /c:"may have changed" main.log >nul && goto compilar

:separar
"%TEXBIN%\texlua.exe" ferramentas\separar-pecas.lua main.pdf
if errorlevel 1 (
  echo.
  echo O main.pdf saiu, mas a separacao das pecas falhou ^(mensagem acima^).
  goto sair
)
echo.
echo Pronto: main.pdf com os autos completos e um PDF por peca em pecas\.
if not defined SEM_ABRIR start "" pecas
exit /b 0

:sair
if not defined SEM_ABRIR pause
exit /b 1

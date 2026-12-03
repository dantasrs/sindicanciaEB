@echo off
rem Compila o main.tex e abre a pasta pecas\ com um PDF por peca. Exige TeX Live (ou MiKTeX) com LuaLaTeX e latexmk.
cd /d "%~dp0"
latexmk -lualatex -interaction=nonstopmode -halt-on-error main.tex
if errorlevel 1 (
  echo.
  echo A compilacao falhou. A causa esta nas ultimas linhas acima ^(procure por "Error"^).
  pause
  exit /b 1
)
echo.
echo Pronto: main.pdf com os autos completos e um PDF por peca em pecas\.
start "" pecas

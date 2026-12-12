@echo off
rem Compila esta sindicancia com o motor da pasta ao lado (sindicanciaEB).
rem Le de entrada\ e grava so em geradas\; a pasta assinadas\ nunca e tocada.
setlocal
cd /d "%~dp0"
set "MOTOR=..\sindicanciaEB"
if not exist "%MOTOR%\compilar.bat" goto semmotor
if not exist "%MOTOR%\sindicancia.cls" goto semmotor
if exist caso.json if exist "%MOTOR%\VERSAO.txt" (
  powershell -NoProfile -Command "$r=(Get-Content caso.json -Raw|ConvertFrom-Json).versaoMotor; $a=(Get-Content '%MOTOR%\VERSAO.txt' -TotalCount 1).Trim(); if($r -and $r -ne $a){Write-Host \"Aviso: esta sindicancia foi feita com a versao $r do programa e o motor ao lado e a $a.\"; Write-Host 'A compilacao continua; confira o resultado.'}"
)
call "%MOTOR%\compilar.bat" --caso "%~dp0."
exit /b %errorlevel%

:semmotor
echo Nao achei o motor ^(a pasta sindicanciaEB^) ao lado desta pasta.
echo Extraia o pacote do programa na mesma pasta onde esta esta sindicancia e tente de novo.
echo.
if not defined SEM_ABRIR set /p "=Tecle Enter para fechar." 
exit /b 1

@echo off
rem Abre o assistente em modo aplicativo no Chrome, Chromium ou Edge ja instalados (nesta ordem), com perfil
rem proprio fora do pacote. Sucesso: a janela fecha sozinha. Aviso ou erro: fica aberta ate o Enter, em portugues.
rem Qualquer falha cai no navegador padrao (ABRIR-ASSISTENTE.html). SIND_DADOS troca a pasta de dados e SIND_NAVEGADOR_FIXO a lista de versoes (testes).
rem So para o teste do CI: SIND_SEM_INSTALADOS=1 ignora os navegadores instalados, SIND_ACEITAR=1 aceita o download sem perguntar, SIND_NAV_ARGS acrescenta opcoes ao navegador.
setlocal EnableDelayedExpansion
cd /d "%~dp0"
set "RAIZ=%CD%"
set "HTML=%RAIZ%\ferramentas\assistente.html"
if not defined SIND_DADOS set "SIND_DADOS=%LOCALAPPDATA%\sindicanciaEB"
if not defined SIND_NAVEGADOR_FIXO set "SIND_NAVEGADOR_FIXO=%RAIZ%\ferramentas\navegador-fixo.txt"
if not exist "%HTML%" (
  echo Nao achei o assistente em %HTML%.
  echo Baixe de novo o pacote e extraia-o por inteiro.
  goto sair
)
set "NOME=" & set "NAV=" & set "PERDEU=" & set "MSG="
rem Escolha gravada: o navegador nao muda sozinho, porque os rascunhos ficam no armazenamento dele.
if exist "%SIND_DADOS%\navegador" (set /p NOME=& set /p NAV=) <"%SIND_DADOS%\navegador"
if defined NAV if not exist "!NAV!" set "PERDEU=!NOME!" & set "NOME=" & set "NAV="
if not defined NAV if not defined SIND_SEM_INSTALADOS for %%n in (chrome chromium edge) do if not defined NAV call :achar %%n
if not defined NAV (
  rem Nenhum dos tres: baixa o ungoogled-chromium da versao fixada (aviso, soma conferida), ou cai no padrao.
  set "MOTIVO=Nao encontrei o Google Chrome, o Chromium nem o Microsoft Edge neste computador."
  set "SAIDA=%TEMP%\sind-nav-%RANDOM%.txt"
  if not exist "%SIND_DADOS%\" mkdir "%SIND_DADOS%"
  powershell -NoProfile -ExecutionPolicy Bypass -File "%RAIZ%\ferramentas\baixar-navegador.ps1" -Lista "%SIND_NAVEGADOR_FIXO%" -Dados "%SIND_DADOS%" -Saida "!SAIDA!"
  if exist "!SAIDA!" for /f "usebackq tokens=1,* delims=|" %%a in ("!SAIDA!") do (
    if "%%a"=="OK" (set "NAV=%%b" & set "NOME=ungoogled") else set "MOTIVO=%%b"
  )
  del "!SAIDA!" 2>nul
  if not defined NAV goto padrao
)
set "PERFIL=%SIND_DADOS%\perfil\%NOME%"
if not exist "%PERFIL%\" mkdir "%PERFIL%"
if not exist "%PERFIL%\" (
  set "MOTIVO=Nao consegui criar a pasta de dados do assistente (%SIND_DADOS%)."
  goto padrao
)
echo Abrindo o assistente...
set "SEMSB="
powershell -NoProfile -ExecutionPolicy Bypass -File "%RAIZ%\ferramentas\abrir-navegador.ps1" -Nav "%NAV%" -Html "%HTML%" -Perfil "%PERFIL%"
if errorlevel 1 (
  powershell -NoProfile -ExecutionPolicy Bypass -File "%RAIZ%\ferramentas\abrir-navegador.ps1" -Nav "%NAV%" -Html "%HTML%" -Perfil "%PERFIL%" -SemSandbox
  if errorlevel 1 (
    set "MOTIVO=O navegador nao abriu, nem sem a protecao extra (sandbox)."
    goto padrao
  )
  set "SEMSB=1"
)
> "%SIND_DADOS%\navegador" (echo !NOME!& echo !NAV!)
if defined PERDEU (
  echo.
  echo O navegador usado antes (!PERDEU!) nao esta mais neste computador.
  echo Abri o assistente no !NOME!. Os rascunhos guardados no navegador anterior nao vao aparecer neste.
  set "MSG=1"
)
if defined SEMSB (
  echo.
  echo O assistente abriu sem a protecao extra ^(sandbox^) do navegador, que nao conseguiu abrir com ela.
  echo Isso e aceitavel aqui: o navegador so abre o arquivo local do assistente, que nao usa a internet.
  set "MSG=1"
)
if defined MSG goto sair
exit /b 0

:achar
if "%1"=="chrome" for %%p in ("%ProgramFiles%\Google\Chrome\Application\chrome.exe" "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe") do if not defined NAV if exist %%p set "NAV=%%~p" & set "NOME=chrome"
if "%1"=="chromium" for %%p in ("%LOCALAPPDATA%\Chromium\Application\chrome.exe" "%ProgramFiles%\Chromium\Application\chrome.exe") do if not defined NAV if exist %%p set "NAV=%%~p" & set "NOME=chromium"
if "%1"=="edge" for %%p in ("%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe") do if not defined NAV if exist %%p set "NAV=%%~p" & set "NOME=edge"
exit /b 0

:padrao
echo.
echo !MOTIVO!
echo Vou abrir o assistente no navegador padrao do computador. Nele, o botao "Gravar na pasta do caso" pode
echo nao existir: para te-lo, instale o Google Chrome ou o Microsoft Edge e abra este atalho de novo.
start "" "%RAIZ%\ABRIR-ASSISTENTE.html"

:sair
echo.
set /p "=Tecle Enter para fechar." 
exit /b 1

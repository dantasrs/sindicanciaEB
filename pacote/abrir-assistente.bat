@echo off
rem Abre o assistente em modo aplicativo no Chrome, Chromium ou Edge ja instalados (nesta ordem), com perfil
rem proprio fora do pacote. Sucesso: a janela fecha sozinha. Aviso ou erro: fica aberta ate o Enter, em portugues.
rem Qualquer falha cai no navegador padrao (ABRIR-ASSISTENTE.html).
rem Variaveis de teste, que so valem com SIND_TESTE=1 (sem ela sao ignoradas): SIND_DADOS (pasta de dados), SIND_NAVEGADOR_FIXO (lista de versoes),
rem SIND_SEM_INSTALADOS=1 (ignora os navegadores instalados), SIND_ACEITAR=1 (aceita o download sem perguntar), SIND_NAV_ARGS (opcoes ao navegador),
rem SIND_ALVO, SIND_APPS, ASSISTENTE_ESPERA e SEM_ABRIR.
setlocal EnableDelayedExpansion
if not defined SIND_TESTE for %%v in (SIND_ACEITAR SIND_SEM_INSTALADOS SIND_NAV_ARGS SIND_ALVO SIND_NAVEGADOR_FIXO SIND_APPS SIND_DADOS ASSISTENTE_ESPERA SEM_ABRIR) do set "%%v="
cd /d "%~dp0"
set "RAIZ=%CD%"
set "HTML=%RAIZ%\ferramentas\assistente.html"
if not defined SIND_DADOS set "SIND_DADOS=%LOCALAPPDATA%\sindicanciaEB"
if not defined SIND_NAVEGADOR_FIXO set "SIND_NAVEGADOR_FIXO=%RAIZ%\ferramentas\navegador-fixo.txt"
if "%SIND_DADOS%"=="\sindicanciaEB" (
  echo Nao consegui descobrir a sua pasta de usuario ^(LOCALAPPDATA^).
  goto sair
)
if not exist "%HTML%" (
  echo Nao achei o assistente em %HTML%.
  echo Baixe de novo o pacote e extraia-o por inteiro.
  goto sair
)
set "NOME=" & set "NAV=" & set "PERDEU=" & set "MSG=" & set "TAGATUAL="
rem Escolha gravada: o navegador nao muda sozinho, porque os rascunhos ficam no armazenamento dele.
if exist "%SIND_DADOS%\navegador" (set /p NOME=& set /p NAV=) <"%SIND_DADOS%\navegador"
if defined NAV if not exist "!NAV!" set "PERDEU=!NOME!" & set "NOME=" & set "NAV="
if defined PERDEU call :legivel PERDEU LEGP
if not defined NAV if not defined SIND_SEM_INSTALADOS for %%n in (chrome chromium edge) do if not defined NAV call :achar %%n
if not defined NAV (
  rem Nenhum dos tres: baixa o ungoogled-chromium da versao fixada (aviso, soma conferida), ou cai no padrao.
  set "MOTIVO=Nao encontrei o Google Chrome, o Chromium nem o Microsoft Edge neste computador."
  set "SAIDA=%TEMP%\sind-nav-%RANDOM%.txt"
  if not exist "%SIND_DADOS%\" mkdir "%SIND_DADOS%"
  powershell -NoProfile -ExecutionPolicy Bypass -File "%RAIZ%\ferramentas\baixar-navegador.ps1" -Lista "%SIND_NAVEGADOR_FIXO%" -Dados "%SIND_DADOS%" -Saida "!SAIDA!"
  if exist "!SAIDA!" for /f "usebackq tokens=1,2,3 delims=|" %%a in ("!SAIDA!") do (
    if "%%a"=="OK" (set "NAV=%%b" & set "NOME=ungoogled" & set "TAGATUAL=%%c") else set "MOTIVO=%%b"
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
  set "COD1=!errorlevel!"
  powershell -NoProfile -ExecutionPolicy Bypass -File "%RAIZ%\ferramentas\abrir-navegador.ps1" -Nav "%NAV%" -Html "%HTML%" -Perfil "%PERFIL%" -SemSandbox
  if errorlevel 1 (
    set "MOTIVO=O navegador nao abriu, nem sem a protecao extra (sandbox). Na primeira tentativa ele saiu com o codigo !COD1!; o problema pode nao ser o sandbox."
    goto padrao
  )
  set "SEMSB=1"
)
> "%SIND_DADOS%\navegador" (echo !NOME!& echo !NAV!)
rem Escolha gravada: so agora apaga as versoes antigas do navegador baixado, e so elas.
if defined TAGATUAL if exist "%SIND_DADOS%\navegador-baixado\" for /d %%d in ("%SIND_DADOS%\navegador-baixado\*") do if /i not "%%~nxd"=="!TAGATUAL!" rd /s /q "%%d"
if defined PERDEU (
  echo.
  call :notaperdeu
  call :legivel NOME LEGN
  echo Abri o assistente no !LEGN!.
  set "MSG=1"
)
if defined SEMSB (
  echo.
  echo O assistente abriu sem a protecao extra ^(sandbox^) do navegador, que nao conseguiu abrir com ela ^(codigo de saida !COD1! na primeira tentativa^).
  echo Esse codigo pode indicar outro problema, nao so o sandbox. Abrir sem a protecao extra e aceitavel aqui: o navegador
  echo so abre o arquivo local do assistente, que nao usa a internet.
  set "MSG=1"
)
if defined MSG goto sair
exit /b 0

:achar
if "%1"=="chrome" for %%p in ("%ProgramFiles%\Google\Chrome\Application\chrome.exe" "%ProgramFiles(x86)%\Google\Chrome\Application\chrome.exe" "%LOCALAPPDATA%\Google\Chrome\Application\chrome.exe") do if not defined NAV if exist %%p set "NAV=%%~p" & set "NOME=chrome"
if "%1"=="chromium" for %%p in ("%LOCALAPPDATA%\Chromium\Application\chrome.exe" "%ProgramFiles%\Chromium\Application\chrome.exe") do if not defined NAV if exist %%p set "NAV=%%~p" & set "NOME=chromium"
if "%1"=="edge" for %%p in ("%ProgramFiles(x86)%\Microsoft\Edge\Application\msedge.exe" "%ProgramFiles%\Microsoft\Edge\Application\msedge.exe") do if not defined NAV if exist %%p set "NAV=%%~p" & set "NOME=edge"
exit /b 0

:legivel
rem Uso: call :legivel VARIAVEL_COM_O_NOME VARIAVEL_DESTINO (chrome, chromium, edge ou ungoogled viram o nome legivel)
set "%2=!%1!"
if "!%1!"=="chrome" set "%2=Google Chrome"
if "!%1!"=="chromium" set "%2=Chromium"
if "!%1!"=="edge" set "%2=Microsoft Edge"
if "!%1!"=="ungoogled" set "%2=ungoogled-chromium"
exit /b 0

:notaperdeu
echo O navegador usado antes ^(!LEGP!^) nao esta mais neste computador. Os rascunhos guardados nele nao vao aparecer em outro navegador.
exit /b 0

:padrao
echo.
if defined PERDEU call :notaperdeu
echo !MOTIVO!
echo Vou abrir o assistente no navegador padrao do computador. Nele, o botao "Gravar na pasta do caso" pode
echo nao existir: para te-lo, instale o Google Chrome ou o Microsoft Edge e abra este atalho de novo.
start "" "%RAIZ%\ABRIR-ASSISTENTE.html"

:sair
echo.
set /p "=Tecle Enter para fechar." 
exit /b 1

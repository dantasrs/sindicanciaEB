# Chamado por abrir-assistente.bat: abre o navegador em modo aplicativo e espera alguns segundos.
# Sai com o codigo do navegador se ele terminar logo (erro de abertura); 0 se ficou aberto.
param([string]$Nav, [string]$Html, [string]$Perfil, [switch]$SemSandbox, [int]$Espera = 4)
$a = @('--app=' + ([uri]$Html).AbsoluteUri, ('--user-data-dir="' + $Perfil + '"'), '--no-first-run', '--no-default-browser-check')
if ($env:SIND_NAV_ARGS) { $a += $env:SIND_NAV_ARGS.Trim() -split '\s+' }   # só o teste do CI usa (SIND_NAV_ARGS)
if ($SemSandbox) { $a += '--no-sandbox' }
$p = Start-Process -FilePath $Nav -ArgumentList $a -PassThru
if ($p.WaitForExit($Espera * 1000)) { exit $p.ExitCode }
exit 0

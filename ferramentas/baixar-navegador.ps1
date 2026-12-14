# Chamado por abrir-assistente.bat quando não há Chrome, Chromium nem Edge: avisa, pergunta, baixa o
# ungoogled-chromium da versão fixada em navegador-fixo.txt, confere o sha256 e instala em %LOCALAPPDATA%.
# Resultado em -Saida, uma linha: "OK|caminho do chrome.exe" ou "ERRO|motivo" (ASCII, o .bat mostra no console).
# Para testes: SIND_ALVO troca o alvo da lista; a URL pode ser um caminho de arquivo ou file://.
param([string]$Lista, [string]$Dados, [string]$Saida)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
function Fim($ok, $txt) { Set-Content -Path $Saida -Value "$ok|$txt" -Encoding ASCII; exit $(if ($ok -eq 'OK') { 0 } else { 1 }) }
$tmp = Join-Path $Dados 'baixando'
try {
  $alvo = if ($env:SIND_ALVO) { $env:SIND_ALVO } else { 'windows-x64' }
  $proc = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
  if (-not $env:SIND_ALVO -and $proc -ne 'AMD64') { Fim 'ERRO' 'Nao ha navegador portatil para este processador (sem build para este sistema).' }
  $linha = @(Get-Content -Path $Lista | Where-Object { $_ -notmatch '^\s*#' -and $_ -match ('^' + [regex]::Escape($alvo) + '\s') })[0]
  if (-not $linha) { Fim 'ERRO' "Nao ha navegador portatil para este sistema ($alvo): sem build na lista do pacote." }
  $tag, $soma, $url = ($linha -split '\s+')[1..3]
  $dest = Join-Path $Dados "navegador-baixado\$tag"
  # Versão já baixada: reaproveita sem perguntar. Outra versão só por pedido (apagando a escolha gravada).
  $exe = Get-ChildItem -Path $dest -Recurse -Filter chrome.exe -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($exe) { Fim 'OK' $exe.FullName }

  $mb = 300
  try { $mb = [int]([long](Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing).Headers['Content-Length'] / 1MB) + 1 } catch {}
  Add-Type -AssemblyName System.Windows.Forms
  $texto = "O assistente precisa de um navegador moderno e não encontrou Chrome, Chromium nem Edge neste computador.`n`n" +
    "Vou baixar o ungoogled-chromium (cerca de $mb MB) direto do GitHub, do projeto ungoogled-software, e guardá-lo na sua pasta de usuário ($Dados). Ele será usado só para o assistente.`n" +
    "Nada do seu caso é enviado: só o navegador é baixado.`n`nBaixar agora?"
  if (-not $env:SIND_ACEITAR -and [System.Windows.Forms.MessageBox]::Show($texto, 'Sindicância', 'YesNo', 'Question') -ne 'Yes') { Fim 'ERRO' 'Voce preferiu nao baixar o navegador.' }

  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Path "$tmp\x" -Force | Out-Null
  Write-Host 'Baixando o navegador (pode levar alguns minutos). Nao feche esta janela...'
  try {
    if (([uri]$url).IsFile -or (Test-Path -LiteralPath $url)) { Copy-Item -LiteralPath ($url -replace '^file:///?', '') -Destination "$tmp\arquivo" }
    else { Invoke-WebRequest -Uri $url -OutFile "$tmp\arquivo" -UseBasicParsing }
  } catch { Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue; Fim 'ERRO' 'Nao consegui baixar o navegador (sem internet, ou o endereco mudou).' }
  if ((Get-FileHash -Path "$tmp\arquivo" -Algorithm SHA256).Hash.ToLower() -ne $soma.ToLower()) {
    Remove-Item -Recurse -Force $tmp; Fim 'ERRO' 'O arquivo baixado nao passou na conferencia da soma de verificacao e foi apagado.'
  }
  try { Expand-Archive -Path "$tmp\arquivo" -DestinationPath "$tmp\x" -Force } catch {}
  if (-not (Get-ChildItem -Path "$tmp\x" -Recurse -Filter chrome.exe -ErrorAction SilentlyContinue)) {
    Remove-Item -Recurse -Force $tmp; Fim 'ERRO' 'Nao consegui extrair o navegador baixado.'
  }
  Remove-Item -Recurse -Force (Join-Path $Dados 'navegador-baixado') -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Path (Join-Path $Dados 'navegador-baixado') -Force | Out-Null
  Move-Item -Path "$tmp\x" -Destination $dest
  Remove-Item -Recurse -Force $tmp
  $exe = Get-ChildItem -Path $dest -Recurse -Filter chrome.exe | Select-Object -First 1
  Fim 'OK' $exe.FullName
} catch {
  Remove-Item -Recurse -Force $tmp -ErrorAction SilentlyContinue
  Fim 'ERRO' 'Nao consegui preparar o navegador baixado.'
}

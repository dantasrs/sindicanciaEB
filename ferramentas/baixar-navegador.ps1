# Chamado por abrir-assistente.bat quando não há Chrome, Chromium nem Edge: avisa, pergunta, baixa o
# ungoogled-chromium da versão fixada em navegador-fixo.txt, confere o sha256 e instala em %LOCALAPPDATA%.
# Resultado em -Saida, uma linha: "OK|caminho do chrome.exe|tag" ou "ERRO|motivo" (ASCII, o .bat mostra no console).
# As versões antigas em navegador-baixado\ NÃO são apagadas aqui: o .bat as apaga depois de gravar a escolha.
# Para testes (só valem com SIND_TESTE=1): SIND_ALVO troca o alvo da lista; SIND_ACEITAR aceita sem perguntar;
# a URL pode ser um caminho de arquivo ou file://.
param([string]$Lista, [string]$Dados, [string]$Saida)
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
if (-not $env:SIND_TESTE) { 'SIND_ALVO', 'SIND_ACEITAR' | ForEach-Object { Remove-Item -LiteralPath "Env:$_" -ErrorAction SilentlyContinue } }
function Fim($ok, $txt) { Set-Content -LiteralPath $Saida -Value "$ok|$txt" -Encoding ASCII; exit $(if ($ok -eq 'OK') { 0 } else { 1 }) }
if (-not $Dados -or -not $Saida -or -not $Lista) { Write-Host 'Faltam parametros.'; exit 1 }
$tmp = Join-Path $Dados 'baixando'
try {
  try { [Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12 } catch {}
  $alvo = if ($env:SIND_ALVO) { $env:SIND_ALVO } else { 'windows-x64' }
  $proc = if ($env:PROCESSOR_ARCHITEW6432) { $env:PROCESSOR_ARCHITEW6432 } else { $env:PROCESSOR_ARCHITECTURE }
  if (-not $env:SIND_ALVO -and $proc -ne 'AMD64') { Fim 'ERRO' 'Nao ha navegador portatil para este processador (sem build para este sistema).' }
  $linha = @(Get-Content -LiteralPath $Lista | Where-Object { $_ -notmatch '^\s*#' -and $_ -match ('^' + [regex]::Escape($alvo) + '\s') })[0]
  if (-not $linha) { Fim 'ERRO' "Nao ha navegador portatil para este sistema ($alvo): sem build na lista do pacote." }
  $tag, $soma, $url = ($linha -split '\s+')[1..3]
  if ($tag -notmatch '^[A-Za-z0-9][A-Za-z0-9._-]*$') { Fim 'ERRO' "A lista de versoes do navegador esta com uma versao invalida ($tag)." }
  $dest = Join-Path $Dados "navegador-baixado\$tag"
  # Versão já baixada: reaproveita sem perguntar. Outra versão só por pedido (apagando a escolha gravada).
  $exe = Get-ChildItem -LiteralPath $dest -Recurse -Filter chrome.exe -ErrorAction SilentlyContinue | Select-Object -First 1
  if ($exe) { Fim 'OK' "$($exe.FullName)|$tag" }

  $tam = 'algumas centenas de MB'
  try { $tam = 'cerca de ' + ([int]([long]@((Invoke-WebRequest -Uri $url -Method Head -UseBasicParsing).Headers['Content-Length'])[0] / 1MB) + 1) + ' MB' } catch {}
  Add-Type -AssemblyName System.Windows.Forms
  $texto = "O assistente precisa de um navegador moderno e não encontrou Chrome, Chromium nem Edge neste computador.`n`n" +
    "Vou baixar o ungoogled-chromium ($tam) direto do GitHub, do projeto ungoogled-software, e guardá-lo na sua pasta de usuário ($Dados). Ele será usado só para o assistente.`n" +
    "Nada do seu caso é enviado: só o navegador é baixado.`n`nBaixar agora?"
  if (-not $env:SIND_ACEITAR -and [System.Windows.Forms.MessageBox]::Show($texto, 'Sindicância', 'YesNo', 'Question') -ne 'Yes') { Fim 'ERRO' 'Voce preferiu nao baixar o navegador.' }

  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Path "$tmp\x" -Force | Out-Null
  $zip = "$tmp\arquivo.zip"
  Write-Host 'Baixando o navegador (pode levar alguns minutos). Nao feche esta janela...'
  try {
    if (([uri]$url).IsFile -or (Test-Path -LiteralPath $url)) { Copy-Item -LiteralPath ($url -replace '^file:///?', '') -Destination $zip }
    else { Invoke-WebRequest -Uri $url -OutFile $zip -UseBasicParsing }
  } catch { Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue; Fim 'ERRO' 'Nao consegui baixar o navegador (sem internet, ou o endereco mudou).' }
  if ((Get-FileHash -LiteralPath $zip -Algorithm SHA256).Hash.ToLower() -ne $soma.ToLower()) {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue; Fim 'ERRO' 'O arquivo baixado nao passou na conferencia da soma de verificacao e foi apagado.'
  }
  $falha = ''
  try {
    Add-Type -AssemblyName System.IO.Compression.FileSystem
    [IO.Compression.ZipFile]::ExtractToDirectory($zip, "$tmp\x")
  } catch { $falha = $_.Exception.Message }
  if (-not (Get-ChildItem -LiteralPath "$tmp\x" -Recurse -Filter chrome.exe -ErrorAction SilentlyContinue)) {
    Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
    Fim 'ERRO' ('Nao consegui extrair o navegador baixado. ' + $falha)
  }
  Remove-Item -LiteralPath $zip -Force -ErrorAction SilentlyContinue
  New-Item -ItemType Directory -Path (Join-Path $Dados 'navegador-baixado') -Force | Out-Null
  Remove-Item -LiteralPath $dest -Recurse -Force -ErrorAction SilentlyContinue
  try { Move-Item -LiteralPath "$tmp\x" -Destination $dest }
  catch { $m = $_.Exception.Message; Remove-Item -LiteralPath $tmp, $dest -Recurse -Force -ErrorAction SilentlyContinue; Fim 'ERRO' ('Nao consegui instalar o navegador na pasta de usuario. ' + $m) }
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
  $exe = Get-ChildItem -LiteralPath $dest -Recurse -Filter chrome.exe | Select-Object -First 1
  Fim 'OK' "$($exe.FullName)|$tag"
} catch {
  $m = $_.Exception.Message
  Remove-Item -LiteralPath $tmp -Recurse -Force -ErrorAction SilentlyContinue
  Fim 'ERRO' ('Nao consegui preparar o navegador baixado. ' + $m)
}

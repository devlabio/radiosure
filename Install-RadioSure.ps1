# devlabio - Instalar RadioSure via PowerShell
# Uso (PowerShell):
#   irm https://raw.githubusercontent.com/devlabio/radiosure/main/Install-RadioSure.ps1 | iex
# Ou local: powershell -ExecutionPolicy Bypass -File .\Install-RadioSure.ps1
# Parametros: -InstallPath "C:\RadioSure"  -NoShortcut

param(
    [string]$InstallPath = "$env:LOCALAPPDATA\RadioSure",
    [switch]$NoShortcut
)

$ErrorActionPreference = "Stop"
$repoRaw = "https://raw.githubusercontent.com/devlabio/radiosure/main"
$installerUrl = "$repoRaw/1%20-%20(%20Install%20)%20RadioSure-2.2.1046.exe"

Write-Host "devlabio - Instalacao RadioSure" -ForegroundColor Cyan
Write-Host "Pasta: $InstallPath"

if (-not (Test-Path $InstallPath)) { New-Item -ItemType Directory -Path $InstallPath -Force | Out-Null }

$installer = Join-Path $env:TEMP "RadioSure-2.2.1046.exe"
Write-Host "A descarregar instalador..."
Invoke-WebRequest -Uri $installerUrl -OutFile $installer -UseBasicParsing

Write-Host "A instalar (silencioso)..."
# Instalador NSIS: /S silencioso, /D= pasta destino (ultimo parametro, sem aspas)
$p = Start-Process $installer -ArgumentList "/S", "/D=$InstallPath" -Wait -PassThru
if ($p.ExitCode -ne 0) { Write-Host "Instalador terminou com codigo $($p.ExitCode), a verificar na mesma..." -ForegroundColor Yellow }

if (-not (Test-Path (Join-Path $InstallPath "RadioSure.exe"))) {
    # Fallback: instalacao normal interativa
    Write-Host "Instalacao silenciosa nao resultou. A abrir instalador normal..." -ForegroundColor Yellow
    Start-Process $installer -Wait
    foreach ($c in @("$env:ProgramFiles\RadioSure", "${env:ProgramFiles(x86)}\RadioSure", $InstallPath)) {
        if (Test-Path (Join-Path $c "RadioSure.exe")) { $InstallPath = $c; break }
    }
}
if (-not (Test-Path (Join-Path $InstallPath "RadioSure.exe"))) { throw "RadioSure.exe nao encontrado apos instalacao." }

Write-Host "A descarregar launcher de verificacao da database..."
foreach ($f in @("RadioSure-Start.ps1", "RadioSure.bat")) {
    Invoke-WebRequest -Uri "$repoRaw/$f" -OutFile (Join-Path $InstallPath $f) -UseBasicParsing
}

if (-not $NoShortcut) {
    Write-Host "A criar atalho no ambiente de trabalho..."
    $desktop = [Environment]::GetFolderPath("Desktop")
    $shell = New-Object -ComObject WScript.Shell
    $shortcut = $shell.CreateShortcut((Join-Path $desktop "RadioSure.lnk"))
    $shortcut.TargetPath = Join-Path $InstallPath "RadioSure.bat"
    $shortcut.WorkingDirectory = $InstallPath
    $shortcut.IconLocation = Join-Path $InstallPath "RadioSure.exe"
    $shortcut.Description = "RadioSure - verifica database ao abrir (devlabio)"
    $shortcut.Save()
}

Write-Host ""
Write-Host "Pronto. Abre pelo atalho 'RadioSure' no ambiente de trabalho:" -ForegroundColor Green
Write-Host "verifica a database RB2RS e abre o programa atualizado."

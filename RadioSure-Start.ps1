# devlabio - RadioSure launcher
# Verifica a base de dados de estacoes (RB2RS / radiosure.fr) e abre o RadioSure.
# Uso: powershell -ExecutionPolicy Bypass -File .\RadioSure-Start.ps1
# Parametros: -RadioSurePath "C:\RadioSure"  -DatabaseUrl "http://rb2rs.freemyip.com/latest.zip"

param(
    [string]$RadioSurePath = "",
    [string]$DatabaseUrl = "http://rb2rs.freemyip.com/latest.zip",
    [string]$DatabaseIpUrl = "http://82.66.77.189/latest.zip"
)

$ErrorActionPreference = "Continue"

function Find-RadioSure {
    if ($RadioSurePath -and (Test-Path (Join-Path $RadioSurePath "RadioSure.exe"))) { return $RadioSurePath }
    $candidates = @(
        $PSScriptRoot,
        (Join-Path $PSScriptRoot "RadioSure"),
        "$env:ProgramFiles\RadioSure",
        "${env:ProgramFiles(x86)}\RadioSure",
        "$env:LOCALAPPDATA\RadioSure",
        "$env:USERPROFILE\RadioSure"
    )
    foreach ($c in $candidates) {
        if ($c -and (Test-Path (Join-Path $c "RadioSure.exe"))) { return $c }
    }
    return $null
}

$folder = Find-RadioSure
if (-not $folder) {
    Write-Host "RadioSure nao encontrado. Instala primeiro com o instalador deste repositorio" -ForegroundColor Yellow
    Write-Host "ou indica a pasta: .\RadioSure-Start.ps1 -RadioSurePath 'C:\RadioSure'"
    exit 1
}

$stationsFolder = Join-Path $folder "Stations"
if (-not (Test-Path $stationsFolder)) { New-Item -ItemType Directory -Path $stationsFolder | Out-Null }

# Verificar database: HEAD, comparar ETag/Last-Modified com o guardado
$stateFile = Join-Path $folder "devlabio-db-state.txt"
$zipFile = Join-Path $env:TEMP "radiosure-latest.zip"
$downloaded = $false

foreach ($url in @($DatabaseUrl, $DatabaseIpUrl)) {
    try {
        Write-Host "A verificar database em $url ..."
        $head = Invoke-WebRequest -Uri $url -Method Head -TimeoutSec 15 -UseBasicParsing
        $etag = $head.Headers["ETag"]
        $lastModified = $head.Headers["Last-Modified"]
        $known = if (Test-Path $stateFile) { Get-Content $stateFile -Raw } else { "" }

        if ($known -match [regex]::Escape("$etag|$lastModified") -and (Get-ChildItem $stationsFolder -Filter "*.rsd" -ErrorAction SilentlyContinue)) {
            Write-Host "Database ja esta atualizada ($lastModified)." -ForegroundColor Green
            $downloaded = $true
            break
        }

        Write-Host "Nova database disponivel ($lastModified). A descarregar..."
        Invoke-WebRequest -Uri $url -OutFile $zipFile -TimeoutSec 120 -UseBasicParsing

        $tmp = Join-Path $env:TEMP "radiosure-db"
        if (Test-Path $tmp) { Remove-Item $tmp -Recurse -Force }
        Expand-Archive -Path $zipFile -DestinationPath $tmp -Force

        $rsd = Get-ChildItem $tmp -Filter "*.rsd" -Recurse | Select-Object -First 1
        if (-not $rsd) { throw "O zip nao contem ficheiro .rsd" }

        Get-ChildItem $stationsFolder -Filter "stations-*.rsd" -ErrorAction SilentlyContinue | Remove-Item -Force
        Copy-Item $rsd.FullName (Join-Path $stationsFolder $rsd.Name) -Force
        Set-Content -Path $stateFile -Value "$etag|$lastModified"
        Write-Host "Database atualizada: $($rsd.Name)" -ForegroundColor Green
        $downloaded = $true
        break
    } catch {
        Write-Host "Falhou em $url : $($_.Exception.Message)" -ForegroundColor Yellow
    }
}

if (-not $downloaded) {
    Write-Host "Sem ligacao a database. A abrir o RadioSure com a base atual." -ForegroundColor Yellow
}

Start-Process (Join-Path $folder "RadioSure.exe") -WorkingDirectory $folder

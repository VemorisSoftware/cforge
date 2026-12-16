# tests/instalar/actualizar.ps1 PAQUETE.zip VERSION [ANTERIOR]
# Windows: instala la versión publicada ANTERIOR (por defecto, la Latest de
# GitHub) con install.ps1, la ejecuta y después instala encima el PAQUETE
# nuevo con el mismo install.ps1 (servidor local). Comprueba que el binario
# nuevo arranque y tenga la versión esperada.
param([string]$Paquete, [string]$Version, [string]$Anterior = '')
$ErrorActionPreference = 'Stop'
$Raiz = Resolve-Path (Join-Path $PSScriptRoot '..\..')
$env:CFORGE_SIN_ICONOS = '1'
if (-not $Anterior) {
  $Anterior = (Invoke-RestMethod 'https://api.github.com/repos/VemorisSoftware/cforge/releases/latest').tag_name -replace '^v', ''
}
if (-not $Anterior) { throw 'no se pudo saber la versión anterior' }
$Bin = Join-Path $env:LOCALAPPDATA 'Programs\cforge\cforge.exe'

# 1. la versión anterior publicada, instalada y ejecutada
$env:CFORGE_VERSION = $Anterior; Remove-Item Env:CFORGE_GITHUB_URL -ErrorAction SilentlyContinue
& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Raiz 'install.ps1')
if ($LASTEXITCODE -ne 0) { throw "install.ps1 falló con la $Anterior" }
$v = & $Bin --version; Write-Host $v
if ($v -notmatch "^C-Forge $([regex]::Escape($Anterior)) ") { throw "no quedó instalada la $Anterior" }

# 2. la versión nueva encima, con el install.ps1 de este commit
$T = Join-Path ([IO.Path]::GetTempPath()) ("act-" + [Guid]::NewGuid())
$D = Join-Path $T "srv\releases\download\v$Version"
New-Item -ItemType Directory -Force -Path $D | Out-Null
Copy-Item $Paquete $D
$n = Split-Path $Paquete -Leaf
$h = (Get-FileHash (Join-Path $D $n) -Algorithm SHA256).Hash.ToLower()
Set-Content -Path (Join-Path $D 'SHA256SUMS') -Value "$h  $n" -NoNewline -Encoding ascii
$puerto = 21000 + ($PID % 20000)
$srv = Start-Process python -ArgumentList '-m', 'http.server', $puerto, '--bind', '127.0.0.1', '--directory', (Join-Path $T 'srv') -PassThru -WindowStyle Hidden
# esperar a que el servidor responda (en ARM64 Python tarda más en arrancar)
$listo = $false
for ($i = 0; $i -lt 60 -and -not $listo; $i++) {
  try { Invoke-WebRequest "http://127.0.0.1:$puerto/" -UseBasicParsing -TimeoutSec 2 | Out-Null; $listo = $true } catch { Start-Sleep -Milliseconds 500 }
}
if (-not $listo) { throw "el servidor local no respondió en 30 s" }
try {
  # (paquete recien compilado, sin la firma de una version publicada; la firma se prueba en ensayo-firma.yml)
  $env:CFORGE_SIN_FIRMA = '1'
  $env:CFORGE_VERSION = $Version; $env:CFORGE_GITHUB_URL = "http://127.0.0.1:$puerto"
  & powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Raiz 'install.ps1')
  if ($LASTEXITCODE -ne 0) { throw "install.ps1 falló con la $Version" }
  $v = & $Bin --version; Write-Host $v
  if ($v -notmatch "^C-Forge $([regex]::Escape($Version)) ") { throw "el binario nuevo no es la $Version" }
} finally {
  Stop-Process -Id $srv.Id -ErrorAction SilentlyContinue
  Remove-Item $T -Recurse -Force -ErrorAction SilentlyContinue
}
Write-Host "✓ Windows: actualizar de $Anterior a $Version con install.ps1 — el binario nuevo arranca"

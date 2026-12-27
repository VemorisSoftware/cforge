# tests/actualizar/series.ps1 [versión…] — Windows.
# Los actualizadores ya publicados (6.26 a 6.29.1) frente a un latest.json
# con el campo «actual» (una versión nueva que no continúa la serie): tienen
# que ignorarlo y quedar en la versión de «version», la última 6.29. Usa los
# binarios reales, bajados de GitHub, contra un servidor de prueba (igual que
# tests/actualizar/series.sh).
param([string[]]$Versiones = @('6.26.0', '6.26.2', '6.27.0', '6.27.3', '6.28.0', '6.28.3', '6.28.4', '6.29.0', '6.29.1'))
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Raiz = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$Ultima = if ($env:CFORGE_SERIE_ULTIMA) { $env:CFORGE_SERIE_ULTIMA } else { '6.29.1' }
$P = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'windows-arm64' } else { 'windows-x64' }
function Bajar([string]$v, [string]$f) {
  $carpeta = Join-Path $Raiz ".cache-pruebas\v$v"
  New-Item -ItemType Directory -Force -Path $carpeta | Out-Null
  $destino = Join-Path $carpeta $f
  if (-not (Test-Path $destino)) { Invoke-WebRequest "https://github.com/VemorisSoftware/cforge/releases/download/v$v/$f" -OutFile $destino -UseBasicParsing }
  return $destino
}
$T = Join-Path ([IO.Path]::GetTempPath()) ("cforge-prueba-series-" + [Guid]::NewGuid())
$D = Join-Path $T "srv\releases\download\v$Ultima"
New-Item -ItemType Directory -Force -Path $D, (Join-Path $T 'srv\releases\latest\download'), (Join-Path $T 'tmp') | Out-Null
foreach ($f in 'SHA256SUMS', 'SHA256SUMS.sig', "cforge-$Ultima-$P.zip") { Copy-Item (Bajar $Ultima $f) $D }
Set-Content (Join-Path $T 'srv\releases\latest\download\latest.json') "{`"version`": `"$Ultima`", `"actual`": {`"version`": `"99.0.0`", `"aviso_es`": `"AVISO DE PRUEBA`", `"aviso_en`": `"TEST NOTICE`"}}" -NoNewline
$Puerto = 20000 + (Get-Random -Maximum 2000)
$Srv = Start-Process python -ArgumentList '-m', 'http.server', "$Puerto", '--bind', '127.0.0.1', '--directory', (Join-Path $T 'srv') -PassThru -WindowStyle Hidden
$listo = $false
for ($i = 0; $i -lt 60 -and -not $listo; $i++) {
  try { Invoke-WebRequest "http://127.0.0.1:$Puerto/" -UseBasicParsing -TimeoutSec 2 | Out-Null; $listo = $true } catch { Start-Sleep -Milliseconds 500 }
}
if (-not $listo) { throw 'el servidor local no respondió en 30 s' }
$env:CFORGE_GITHUB_URL = "http://127.0.0.1:$Puerto"
$env:NO_PROXY = '127.0.0.1'
$env:TEMP = Join-Path $T 'tmp'; $env:TMP = $env:TEMP
Remove-Item Env:\CFORGE_STDLIB -ErrorAction SilentlyContinue
$fallas = 0
try {
  foreach ($v in $Versiones) {
    $zip = Bajar $v "cforge-$v-$P.zip"
    $x = Join-Path $T 'x'; $pre = Join-Path $T 'pre'
    foreach ($c in $x, $pre) { if (Test-Path $c) { Remove-Item $c -Recurse -Force } }
    Expand-Archive $zip -DestinationPath $x
    $exe = Get-ChildItem $x -Recurse -Filter cforge.exe | Select-Object -First 1
    Copy-Item $exe.Directory.FullName $pre -Recurse
    $cf = Join-Path $pre 'cforge.exe'
    $salida = (& $cf actualizar 2>&1 | Out-String); $codigo = $LASTEXITCODE
    $queda = ((& $cf --version | Select-Object -First 1) -replace '^C-Forge ([0-9.]+).*$', '$1')
    if ($codigo -eq 0 -and $queda -eq $Ultima -and $salida -notmatch '99\.0\.0') { Write-Host "  ✓ series: la $v queda en la $Ultima y no mira «actual»" }
    else { Write-Host "  ✗ series: la $v (código $codigo, quedó en «$queda»): $salida"; $fallas++ }
  }
} finally {
  Stop-Process -Id $Srv.Id -ErrorAction SilentlyContinue
  Remove-Item $T -Recurse -Force -ErrorAction SilentlyContinue
}
if ($fallas -gt 0) { exit 1 }
# (sin esto queda el código del último programa que se corrió, que en una
# prueba de rechazo es distinto de cero a propósito)
exit 0

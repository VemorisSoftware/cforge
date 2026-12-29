# tests/actualizar/prueba.ps1 CFORGE.EXE — cforge actualizar/update y
# desinstalar/uninstall en Windows, contra los archivos reales y firmados de
# la 6.25.0 servidos desde 127.0.0.1 (igual que tests/actualizar/prueba.sh).
param([string]$Cforge)
$ErrorActionPreference = 'Stop'
$Raiz = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$V = '6.25.0'
$P = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'windows-arm64' } else { 'windows-x64' }
$Paq = "cforge-$V-$P.zip"
$Cache = Join-Path $Raiz ".cache-pruebas\v$V"
New-Item -ItemType Directory -Force -Path $Cache | Out-Null
foreach ($f in 'SHA256SUMS', 'SHA256SUMS.sig', $Paq) {
  $destino = Join-Path $Cache $f
  if (-not (Test-Path $destino)) { Invoke-WebRequest "https://github.com/VemorisSoftware/cforge/releases/download/v$V/$f" -OutFile $destino -UseBasicParsing }
}
$T = Join-Path ([IO.Path]::GetTempPath()) ("cforge-prueba-actualizar-" + [Guid]::NewGuid())
$D = Join-Path $T "srv\releases\download\v$V"
New-Item -ItemType Directory -Force -Path $D, (Join-Path $T 'srv\releases\latest\download'), (Join-Path $T 'tmp') | Out-Null
Copy-Item (Join-Path $Cache 'SHA256SUMS'), (Join-Path $Cache 'SHA256SUMS.sig'), (Join-Path $Cache $Paq) $D
Set-Content (Join-Path $T 'srv\releases\latest\download\latest.json') "{`"version`": `"$V`"}" -NoNewline
$Puerto = 18000 + (Get-Random -Maximum 2000)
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
$script:Fallas = 0
function Bien($m) { Write-Host "  ✓ actualizar: $m" }
function Mal($m) { Write-Host "  ✗ actualizar: $m"; $script:Fallas++ }
function Correr([string]$exe, [string[]]$argumentos) {
  $salida = (& $exe @argumentos 2>&1 | Out-String)
  return @{ Codigo = $LASTEXITCODE; Salida = $salida }
}
$Pre = Join-Path $T 'pre'
function Instalar-Prueba {
  if (Test-Path $Pre) { Remove-Item $Pre -Recurse -Force }
  New-Item -ItemType Directory -Path $Pre | Out-Null
  Copy-Item $Cforge (Join-Path $Pre 'cforge.exe')
  Copy-Item (Join-Path $Raiz 'stdlib') (Join-Path $Pre 'stdlib') -Recurse
}
$CF = Join-Path $Pre 'cforge.exe'
function Suma($f) { (Get-FileHash $f -Algorithm SHA256).Hash }

try {
  Instalar-Prueba
  # la versión de este cforge, como si fuera la última publicada
  $Esta = ((& $CF --version) -replace '^C-Forge ([0-9.]+).*$', '$1')
  $Latest = Join-Path $T 'srv\releases\latest\download\latest.json'
  Set-Content $Latest "{`"version`": `"$Esta`"}" -NoNewline
  $r = Correr $CF @('actualizar')
  if ($r.Codigo -eq 0 -and $r.Salida -match "ya tienes la última versión: $Esta") { Bien 'ya es la última' } else { Mal "ya es la última ($($r.Codigo)): $($r.Salida)" }
  $r = Correr $CF @('update')
  if ($r.Codigo -eq 0 -and $r.Salida -match "you already have the latest version: $Esta") { Bien 'update en inglés' } else { Mal "update en inglés ($($r.Codigo)): $($r.Salida)" }
  # latest.json con una versión nueva que no continúa la serie («actual»):
  # sin --si se explica y se queda en la serie; con --si va a la nueva.
  Set-Content $Latest "{`"version`": `"$Esta`", `"actual`": {`"version`": `"99.0.0`", `"aviso_es`": `"AVISO\u001b[31m DE PRUEBA`", `"aviso_en`": `"TEST NOTICE`"}}" -NoNewline
  $antes = Suma $CF
  $r = Correr $CF @('actualizar')
  if ($r.Codigo -eq 0 -and $r.Salida -match 'hay una versión nueva, la 99\.0\.0' -and $r.Salida -match 'cforge migrar --revisar' -and $r.Salida -match 'cforge actualizar --si' -and $r.Salida -match 'AVISO .31m DE PRUEBA' -and $r.Salida -match "ya tienes la última versión: $Esta" -and (Suma $CF) -eq $antes) { Bien 'versión de otra serie: explica, ofrece revisar y se queda en la serie' } else { Mal "versión de otra serie sin --si ($($r.Codigo)): $($r.Salida)" }
  if ($r.Salida.Contains([string][char]27)) { Mal 'el aviso de la red llegó con caracteres de control' } else { Bien 'el aviso de la red se muestra sin caracteres de control' }
  $r = Correr $CF @('update')
  if ($r.Codigo -eq 0 -and $r.Salida -match 'there is a new version, 99\.0\.0' -and $r.Salida -match 'TEST NOTICE' -and $r.Salida -match 'cforge update --yes') { Bien 'versión de otra serie, en inglés' } else { Mal "versión de otra serie, en inglés ($($r.Codigo)): $($r.Salida)" }
  $r = Correr $CF @('actualizar', '--si')
  if ($r.Codigo -eq 1 -and $r.Salida -match '99\.0\.0' -and (Suma $CF) -eq $antes) { Bien 'con --si va a la versión nueva (aquí no existe: falla sin tocar nada)' } else { Mal "versión de otra serie con --si ($($r.Codigo)): $($r.Salida)" }
  # quien ya está en la serie nueva sigue en ella aunque «version» diga la anterior
  Set-Content $Latest "{`"version`": `"$V`", `"actual`": {`"version`": `"$Esta`"}}" -NoNewline
  $r = Correr $CF @('actualizar')
  if ($r.Codigo -eq 0 -and $r.Salida -match "ya tienes la última versión: $Esta" -and $r.Salida -notmatch 'hay una versión nueva') { Bien 'en la serie nueva: sigue en ella' } else { Mal "en la serie nueva ($($r.Codigo)): $($r.Salida)" }
  # «actual» dañado o con una versión que no es una versión: se ignora y manda «version»
  $n = 0
  $rotos = @('"actual": "99.0.0"', '"actual": 7', '"actual": null', '"actual": []', '"actual": {}', '"actual": {"version": 99}',
    '"actual": {"version": null}', '"actual": {"version": "99"}', '"actual": {"version": "99.0.0; rm -rf ~"}',
    '"actual": {"version": "../../99.0.0"}', '"actual": {"version": ""}', '"actual": {"version": "99.0.0", "aviso_es": 5, "aviso_en": ["x"]}')
  foreach ($roto in $rotos) {
    Set-Content $Latest "{`"version`": `"$Esta`", $roto}" -NoNewline
    $antes = Suma $CF
    $r = Correr $CF @('actualizar')
    if ($r.Codigo -eq 0 -and $r.Salida -match "ya tienes la última versión: $Esta" -and (Suma $CF) -eq $antes) { $n++ } else { Mal "«actual» dañado ($roto) ($($r.Codigo)): $($r.Salida)" }
    if ($roto -match 'aviso_es') { if ($r.Salida -notmatch 'hay una versión nueva, la 99\.0\.0') { Mal "aviso que no es texto: tenía que anunciar la versión igual: $($r.Salida)" } }
    elseif ($r.Salida -match 'hay una versión nueva') { Mal "«actual» dañado ($roto): no tenía que anunciar nada: $($r.Salida)" }
  }
  if ($n -eq 12) { Bien '«actual» dañado o con versión inválida: se ignora (12 formas)' }
  Set-Content $Latest "{`"version`": `"$Esta`", `"actual`": {`"version`": `"99.0.0; rm -rf ~`"}}" -NoNewline
  $r = Correr $CF @('actualizar', '--si')
  if ($r.Codigo -eq 0 -and $r.Salida -match "ya tienes la última versión: $Esta") { Bien 'versión inválida con --si: se ignora' } else { Mal "versión inválida con --si ($($r.Codigo)): $($r.Salida)" }
  Set-Content $Latest "{`"version`": `"$Esta`"}" -NoNewline
  $r = Correr $CF @('actualizar')
  if ($r.Codigo -eq 0 -and $r.Salida -match "ya tienes la última versión: $Esta" -and $r.Salida -notmatch 'hay una versión nueva') { Bien 'latest.json sin «actual»: como siempre' } else { Mal "sin «actual» ($($r.Codigo)): $($r.Salida)" }
  Set-Content $Latest "{`"version`": `"$V`"}" -NoNewline
  # más nueva que la publicada: no se baja de versión sin pedirlo
  if ($Esta -ne $V) {
    $antes = Suma $CF
    $r = Correr $CF @('actualizar')
    if ($r.Codigo -eq 0 -and $r.Salida -match "tienes la $Esta y la última publicada es la $V" -and (Suma $CF) -eq $antes) { Bien 'más nueva que la publicada: no la cambia' } else { Mal "más nueva ($($r.Codigo)): $($r.Salida)" }
  }

  Add-Content (Join-Path $D 'SHA256SUMS') '# alterado'
  $antes = Suma $CF
  $r = Correr $CF @('actualizar', '--forzar')
  if ($r.Codigo -eq 1 -and $r.Salida -match 'la firma de SHA256SUMS no corresponde' -and (Suma $CF) -eq $antes) { Bien 'SHA256SUMS alterado: rechazado, nada cambió' } else { Mal "SHA256SUMS alterado ($($r.Codigo)): $($r.Salida)" }
  Copy-Item (Join-Path $Cache 'SHA256SUMS') $D -Force

  Add-Content (Join-Path $D $Paq) 'x'
  $r = Correr $CF @('actualizar', '--forzar')
  if ($r.Codigo -eq 1 -and $r.Salida -match 'no coincide con SHA256SUMS' -and (Suma $CF) -eq $antes) { Bien 'paquete alterado: rechazado, nada cambió' } else { Mal "paquete alterado ($($r.Codigo)): $($r.Salida)" }
  Copy-Item (Join-Path $Cache $Paq) $D -Force

  $r = Correr $CF @('actualizar', '--forzar')
  $oficial = Join-Path $T 'oficial'
  Expand-Archive (Join-Path $Cache $Paq) $oficial
  $sumaOficial = Suma (Join-Path $oficial "cforge-$V-$P\cforge.exe")
  if ($r.Codigo -eq 0 -and $r.Salida -match 'firma verificada' -and (Suma $CF) -eq $sumaOficial -and (Test-Path (Join-Path $Pre 'c-forge.exe')) -and (Test-Path (Join-Path $Pre 'stdlib\json.cfv')) -and -not (Test-Path (Join-Path $Pre 'stdlib.viejo'))) {
    Bien "actualizar instala el binario oficial de la $V (idéntico byte por byte)"
  } else { Mal "actualizar --forzar ($($r.Codigo)): $($r.Salida)" }

  Instalar-Prueba
  $r = Correr $CF @('desinstalar')
  if ($r.Codigo -eq 2 -and $r.Salida -match 'cforge desinstalar --si' -and (Test-Path $CF)) { Bien 'desinstalar sin --si: solo lista' } else { Mal "desinstalar sin --si ($($r.Codigo)): $($r.Salida)" }
  $r = Correr $CF @('uninstall', '--yes')
  Start-Sleep -Seconds 8
  if ($r.Codigo -eq 0 -and -not (Test-Path $Pre)) { Bien 'uninstall --yes: la carpeta se borra al terminar' } else { Mal "uninstall --yes ($($r.Codigo)), queda: $(Test-Path $Pre): $($r.Salida)" }
} finally {
  Stop-Process $Srv -ErrorAction SilentlyContinue
  Remove-Item $T -Recurse -Force -ErrorAction SilentlyContinue
}
if ($script:Fallas -ne 0) { exit 1 }

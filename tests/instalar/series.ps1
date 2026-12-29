# tests/instalar/series.ps1 — Windows.
# install.ps1 frente a una «última versión» que abre una serie nueva (su
# latest.json trae «actual»), igual que tests/instalar/series.sh: paquetes
# reales y firmados, bajados de GitHub, y un servidor de prueba. La 6.29.1
# hace de versión nueva y la 6.28.4 de última de la serie anterior.
# Instala en la carpeta de siempre (%LOCALAPPDATA%\Programs\cforge): es para
# el CI, no para la máquina de trabajo.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$Raiz = (Resolve-Path (Join-Path $PSScriptRoot '..\..')).Path
$Nueva = '6.29.1'; $Serie = '6.28.4'; $Vieja = '6.28.3'
$P = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'windows-arm64' } else { 'windows-x64' }
$T = Join-Path ([IO.Path]::GetTempPath()) ("cforge-prueba-instalar-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Force -Path (Join-Path $T 'srv\releases\latest\download') | Out-Null
foreach ($v in $Nueva, $Serie, $Vieja) {
  $cache = Join-Path $Raiz ".cache-pruebas\v$v"; $d = Join-Path $T "srv\releases\download\v$v"
  New-Item -ItemType Directory -Force -Path $cache, $d | Out-Null
  foreach ($f in 'SHA256SUMS', 'SHA256SUMS.sig', "cforge-$v-$P.zip") {
    $destino = Join-Path $cache $f
    if (-not (Test-Path $destino)) { Invoke-WebRequest "https://github.com/VemorisSoftware/cforge/releases/download/v$v/$f" -OutFile $destino -UseBasicParsing }
    Copy-Item $destino $d
  }
}
# El servidor de prueba: /releases/latest redirige a la etiqueta de la última
# versión, como GitHub; lo demás son archivos.
$servidor = @'
import http.server, sys
RAIZ, ULTIMA = sys.argv[2], sys.argv[3]
class M(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k): super().__init__(*a, directory=RAIZ, **k)
    def log_message(self, *a): pass
    def responder(self):
        if self.path == '/releases/latest':
            self.send_response(302); self.send_header('Location', '/releases/tag/v' + ULTIMA); self.send_header('Content-Length', '0'); self.end_headers(); return True
        if self.path.startswith('/releases/tag/'):
            self.send_response(200); self.send_header('Content-Length', '0'); self.end_headers(); return True
        return False
    def do_HEAD(self):
        if not self.responder(): super().do_HEAD()
    def do_GET(self):
        if not self.responder(): super().do_GET()
http.server.ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1])), M).serve_forever()
'@
Set-Content (Join-Path $T 'servidor.py') $servidor -Encoding ascii
$Puerto = 22000 + (Get-Random -Maximum 2000)
$Srv = Start-Process python -ArgumentList (Join-Path $T 'servidor.py'), "$Puerto", (Join-Path $T 'srv'), $Nueva -PassThru -WindowStyle Hidden
$listo = $false
for ($i = 0; $i -lt 60 -and -not $listo; $i++) {
  try { Invoke-WebRequest "http://127.0.0.1:$Puerto/releases/tag/x" -UseBasicParsing -TimeoutSec 2 | Out-Null; $listo = $true } catch { Start-Sleep -Milliseconds 500 }
}
if (-not $listo) { throw 'el servidor de prueba no respondió en 30 s' }
$env:CFORGE_GITHUB_URL = "http://127.0.0.1:$Puerto"
$env:NO_PROXY = '127.0.0.1'
$env:CFORGE_SIN_ICONOS = '1'; $env:CFORGE_SIN_TERMINAL = '1'
$Dest = Join-Path $env:LOCALAPPDATA 'Programs\cforge'
$Bin = Join-Path $Dest 'cforge.exe'
$LJ = Join-Path $T 'srv\releases\latest\download\latest.json'
function ConActual([string]$v) { Set-Content $LJ "{`n  `"version`": `"$Serie`",`n  `"released_at`": `"x`",`n  `"manifest`": `"x`",`n  `"actual`": {`"version`": `"$v`", `"aviso_es`": `"a`", `"aviso_en`": `"b`"}`n}" }
function Tiene { if (Test-Path $Bin) { return ((& $Bin --version | Select-Object -First 1) -replace '^C-Forge ([0-9.]+).*$', '$1') } else { return '' } }
function Instalar([string]$version) {
  if ($version) { $env:CFORGE_VERSION = $version } else { Remove-Item Env:\CFORGE_VERSION -ErrorAction SilentlyContinue }
  $salida = (& powershell -NoProfile -ExecutionPolicy Bypass -File (Join-Path $Raiz 'install.ps1') *>&1 | Out-String)
  $r = @{ Codigo = $LASTEXITCODE; Salida = $salida }
  Remove-Item Env:\CFORGE_VERSION -ErrorAction SilentlyContinue
  return $r
}
$script:Fallas = 0
function Bien($m) { Write-Host "  ✓ instalar/series: $m" }
function Mal($m) { Write-Host "  ✗ instalar/series: $m"; $script:Fallas++ }
try {
  # 1. sin nada instalado: la nueva
  if (Test-Path $Dest) { Remove-Item $Dest -Recurse -Force }
  ConActual $Nueva
  $r = Instalar ''
  if ($r.Codigo -eq 0 -and (Tiene) -eq $Nueva) { Bien "sin nada instalado: instala la $Nueva" } else { Mal "sin nada instalado ($($r.Codigo), quedó «$(Tiene)»): $($r.Salida)" }

  # 2. con la serie anterior instalada y sin terminal: avisa y deja la última de esa serie
  $r = Instalar $Vieja
  if ((Tiene) -ne $Vieja) { Mal "no se pudo preparar la ${Vieja}: $($r.Salida)" }
  $r = Instalar ''
  if ($r.Codigo -eq 0 -and (Tiene) -eq $Serie -and $r.Salida -match 'abre una serie nueva' -and $r.Salida -match 'cforge migrar --revisar' -and $r.Salida -match "CFORGE_VERSION = '$([regex]::Escape($Nueva))'") { Bien "con la $Vieja instalada y sin terminal: avisa y queda en la $Serie" } else { Mal "serie anterior sin terminal ($($r.Codigo), quedó «$(Tiene)»): $($r.Salida)" }

  # 3. pedida con CFORGE_VERSION: se instala, sin preguntar
  $r = Instalar $Nueva
  if ($r.Codigo -eq 0 -and (Tiene) -eq $Nueva -and $r.Salida -notmatch 'abre una serie nueva') { Bien "con CFORGE_VERSION=${Nueva}: instala esa" } else { Mal "con CFORGE_VERSION ($($r.Codigo), quedó «$(Tiene)»): $($r.Salida)" }

  # 4. latest.json sin «actual» (la última versión continúa la serie): como siempre
  $r = Instalar $Vieja
  Set-Content $LJ "{`n  `"version`": `"$Nueva`",`n  `"released_at`": `"x`",`n  `"manifest`": `"x`"`n}"
  $r = Instalar ''
  if ($r.Codigo -eq 0 -and (Tiene) -eq $Nueva -and $r.Salida -notmatch 'abre una serie nueva') { Bien 'latest.json sin «actual»: instala la última, como siempre' } else { Mal "sin «actual» ($($r.Codigo), quedó «$(Tiene)»): $($r.Salida)" }

  # 5. latest.json dañado, ausente o que no coincide: no se cambia de serie
  $n = 0
  foreach ($caso in 'roto', 'ausente', 'otra_version', 'actual_sin_version', 'serie_mayor') {
    $r = Instalar $Vieja
    switch ($caso) {
      'roto' { Set-Content $LJ 'esto no es json' }
      'ausente' { Remove-Item $LJ -ErrorAction SilentlyContinue }
      'otra_version' { ConActual '99.0.0' }
      'actual_sin_version' { Set-Content $LJ "{`"version`": `"$Serie`", `"actual`": {`"aviso_es`": `"a`"}}" }
      'serie_mayor' { Set-Content $LJ "{`"version`": `"99.1.0`", `"actual`": {`"version`": `"$Nueva`"}}" }
    }
    $r = Instalar ''
    if ($r.Codigo -ne 0 -and (Tiene) -eq $Vieja -and $r.Salida -match 'No se cambio nada') { $n++ } else { Mal "latest.json $caso ($($r.Codigo), quedó «$(Tiene)»): $($r.Salida)" }
  }
  if ($n -eq 5) { Bien 'latest.json dañado, ausente o que no coincide (5 formas): no cambia nada' }
} finally {
  Stop-Process -Id $Srv.Id -ErrorAction SilentlyContinue
  Remove-Item $T -Recurse -Force -ErrorAction SilentlyContinue
}
if ($script:Fallas -gt 0) { exit 1 }
# (sin esto queda el código del último programa que se corrió, que en una
# prueba de rechazo es distinto de cero a propósito)
exit 0

# ============================================================================
# Instalador oficial de C-Forge para Windows - https://c-forge.org
#
#   irm https://c-forge.org/install.ps1 | iex
#
# Variables opcionales:
#   $env:CFORGE_VERSION = "6.0.0"   instala una version concreta
#   $env:CFORGE_SIMPLE = "1"        sin animaciones ni colores (tambien NO_COLOR)
#   $env:CFORGE_SIN_ICONOS = "1"    no registra el icono de los archivos .cfv
#   $env:CFORGE_GITHUB_URL          solo para probar con un servidor local
# ============================================================================
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'

$Repo = 'VemorisSoftware/cforge'

# Llave publica de C-Forge (RSA-4096: modulo y exponente en base64) con la
# que se firma SHA256SUMS de cada version. La pone
# herramientas/firma/poner-llave.sh; la privada vive solo en los secretos de
# GitHub del repositorio.
# >>> llave publica
$LlaveModulo = 'i/2CDhUeqhPkriU1FSKYKqJDqTVTOd1OkXQIp/ONHZHbSVnH0fJ8vhM+/b+GPp9QzaihIYuPF+6/2+xJfKnjIyvrxqZWJXrX3IN5JcfWb7F9SZzGSQZ/6RG/T9hBvuVNuQjYULXm1GrnJBWdyNNMZlKHuEtWb5F49l3yRa8nKG6o1wyrugNe75So7yvlyuQ4lf865g+GPtSRfh7QVfNm6S8HP9yOlLEqmsBvQmsSTxrWfR4CU4c/lx0WNtWped6LTXMh1D7OVh7a1PhsQGfkMzBc2JZDHLnJIRF7ywUOYcR5RzxiwXR9qjLE7OIu8ET3NgY108iSTPQkjlSQyYDn2I8xSIAPWETJsj6Diy/yQzClWMLk0XMmNRDpribTOuDV4tPmklzaS9yBvrROEWKInjlNnViIEs33CJ0dvp92osSSG6OJAGXcSzYAgf381WZEXan0NK++U2gDtsn6aj3NHwJGCN+ruA6fjuRu+HHPsO4Z134x7T04UG+0QatoXwa2hNxvC0yYKThdmacrYN3XrOCVIaqo6SeA8aYYrYm+wUh06jp2QbUaZOlodE5Y4QEKj0BmH6XkhVJF3cE692wZ8RnG57se9OIEpbzAEx3qsNJeEhKsnVi4ra8E5S2fq5wFR4m90v6b4BRMYn05VunG44IkRJg5eYnt/GlZTWvVf4E='
$LlaveExponente = 'AQAB'
# <<< llave publica
# CFORGE_GITHUB_URL solo sirve para probar el instalador con un servidor local.
$GitHub = if ($env:CFORGE_GITHUB_URL) { $env:CFORGE_GITHUB_URL } else { "https://github.com/$Repo" }
$Reloj = [Diagnostics.Stopwatch]::StartNew()

# -- Interfaz ---------------------------------------------------------------
# Con una terminal que entiende colores (Windows Terminal, PowerShell 7 y la
# consola de Windows 10+): el logo se calienta, la descarga tiene barra de
# metal fundido y al final corre el primer programa. Si no: texto simple.
$Animar = $false
try {
  $Animar = (-not [Console]::IsOutputRedirected) -and (-not $env:NO_COLOR) -and ($env:CFORGE_SIMPLE -ne '1') -and $Host.UI.SupportsVirtualTerminal
} catch { $Animar = $false }
if ($env:CFORGE_FORZAR_ANIMACION -eq '1') { $Animar = $true }     # pruebas del instalador
function Ancho { try { [Console]::WindowWidth } catch { 80 } }
$Esc = [char]27
function C($n) { "$Esc[38;5;${n}m" }
$Rst = "$Esc[0m"; $Neg = "$Esc[1m"; $Ten = "$Esc[2m"; $Ver = "$Esc[32m"; $Roj = "$Esc[31m"; $Ama = "$Esc[33m"
$Nar = C 202
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }

function Info($m) { if ($Animar) { Write-Host "  $Ten$m$Rst" } else { Write-Host "[C-Forge] $m" } }
function Ok($m) { if ($Animar) { Write-Host "  $Ver$([char]0x2713)$Rst $m" } else { Write-Host "[C-Forge] $m" } }
function Fail($m) {
  if ($Animar) { Write-Host "`r$Esc[2K  $Roj$([char]0x2717) $m$Rst"; Write-Host -NoNewline "$Esc[?25h" } else { Write-Host "[error] $m" -ForegroundColor Red }
  exit 1
}

# "C-FORGE" en bloques: una ola de calor del rojo oscuro al blanco y luego
# se templa en el naranja de C-Forge.
function Logo-Forja {
  $l = @(
    ' ######        #######  ######  ######   ######  #######',
    '##             ##      ##    ## ##   ## ##       ##     ',
    '##      #####  #####   ##    ## ######  ##   ### #####  ',
    '##             ##      ##    ## ##   ## ##    ## ##     ',
    ' ######        ##       ######  ##   ##  ######  #######')
  $calor = 52, 88, 124, 160, 166, 202
  $ancho = 57
  for ($t = 0; $t -le 16; $t++) {
    $sb = New-Object Text.StringBuilder
    if ($t -gt 0) { [void]$sb.Append("$Esc[5A") }
    for ($y = 0; $y -lt 5; $y++) {
      [void]$sb.Append('  ')
      for ($x = 1; $x -le $ancho; $x++) {
        $ch = if ($x -le $l[$y].Length) { $l[$y][$x - 1] } else { ' ' }
        if ($ch -ne '#') { [void]$sb.Append(' '); continue }
        if ($t -eq 16) { [void]$sb.Append("$Esc[38;2;255;106;50m$([char]0x2588)"); continue }
        $niv = [int][Math]::Floor($t * 0.9 - $x / 9 + ((($y + 1) % 2) * 0.3))
        if ($niv -lt 1) { $niv = 1 }; if ($niv -gt 6) { $niv = 6 }
        [void]$sb.Append("$Esc[38;5;$($calor[$niv - 1])m$([char]0x2588)")
      }
      [void]$sb.Append("$Rst`n")
    }
    [Console]::Write($sb.ToString())
    if ($t -lt 16) { Start-Sleep -Milliseconds 30 }
  }
}

function MB($b) { ('{0:N1}' -f ($b / 1MB)).Replace('.', ',') }

# Barra de metal fundido. $p: 0-100 o -1 si no se conoce el tamano.
function Barra($p, $k, $txt) {
  $w = [Math]::Min(30, [Math]::Max(10, (Ancho) - 48))
  $g = 124, 160, 196, 202, 202, 208, 208, 214, 214, 220
  $chispas = "$([char]0x2726)", "$([char]0x2727)", "$([char]0x00B7)", "$([char]0x2727)"
  $sb = New-Object Text.StringBuilder
  [void]$sb.Append("`r$Esc[2K  $(C 208)$([char]0x2692)$Rst  ")
  if ($p -lt 0) {
    $pos = ($k % ($w + 6)) - 3
    for ($x = 0; $x -lt $w; $x++) {
      $d = [Math]::Abs($x - $pos)
      if ($d -le 2) { $c = if ($d -eq 0) { 231 } else { 208 }; [void]$sb.Append("$(C $c)$([char]0x2501)") } else { [void]$sb.Append("$(C 238)$([char]0x2500)") }
    }
  } else {
    $lleno = [int][Math]::Floor($p * $w / 100)
    for ($x = 0; $x -lt $w; $x++) {
      if ($x -lt $lleno) { [void]$sb.Append("$(C $g[[int][Math]::Floor($x * 10 / $w)])$([char]0x2501)") }
      elseif ($x -eq $lleno -and $p -lt 100) { [void]$sb.Append("$(C 231)$([char]0x2578)") }
      else { [void]$sb.Append("$(C 238)$([char]0x2500)") }
    }
  }
  [void]$sb.Append($Rst)
  if ($p -ge 0 -and $p -lt 100) { [void]$sb.Append(" $(C 220)$($chispas[$k % 4])$Rst") } else { [void]$sb.Append('  ') }
  [void]$sb.Append(" $txt")
  [Console]::Write($sb.ToString())
}

# Descarga con la barra: avance, tamano y velocidad reales.
function Descargar($url, $destino, $etiqueta) {
  if (-not $Animar) { Invoke-WebRequest $url -OutFile $destino -UseBasicParsing; return }
  $req = [Net.HttpWebRequest]::Create($url)
  $req.UserAgent = 'cforge-install'
  $resp = $req.GetResponse()
  $total = $resp.ContentLength
  $entrada = $resp.GetResponseStream()
  $salida = [IO.File]::Create($destino)
  $buf = New-Object byte[] 65536
  $leido = 0; $k = 0
  $t0 = [Diagnostics.Stopwatch]::StartNew(); $ultimo = -1000
  try {
    while (($n = $entrada.Read($buf, 0, $buf.Length)) -gt 0) {
      $salida.Write($buf, 0, $n); $leido += $n
      if ($t0.ElapsedMilliseconds - $ultimo -ge 80) {
        $ultimo = $t0.ElapsedMilliseconds; $k++
        $vel = ('{0:N1}' -f ($leido / 1MB / [Math]::Max(0.001, $t0.Elapsed.TotalSeconds))).Replace('.', ',')
        if ($total -gt 0) {
          $pct = [Math]::Min(99, [int][Math]::Floor($leido * 100 / $total))
          Barra $pct $k ("{0,3}%  $Ten$(MB $leido)/$(MB $total) MB $([char]0x00B7) $vel MB/s$Rst" -f $pct)
        } else {
          Barra -1 $k "$Ten$(MB $leido) MB $([char]0x00B7) $vel MB/s$Rst"
        }
      }
    }
  } finally { $salida.Close(); $entrada.Close(); $resp.Close() }
  Barra 100 0 "100%  $Ten$(MB $leido) MB$Rst"
  [Console]::Write("`r$Esc[2K  $Ver$([char]0x2713)$Rst Descargado $etiqueta $Ten($(MB $leido) MB)$Rst`n")
}

# Un paso con Forge martillando mientras corre en segundo plano.
function Paso($msg, $hecho, [scriptblock]$accion) {
  if (-not $Animar) { & $accion; return }
  $trabajo = [PowerShell]::Create().AddScript($accion.ToString())
  foreach ($v in 'Zip', 'Tmp', 'Dest', 'Src', 'Name', 'Base') { [void]$trabajo.Runspace.SessionStateProxy.SetVariable($v, (Get-Variable $v -ValueOnly -ErrorAction SilentlyContinue)) }
  $estado = $trabajo.BeginInvoke()
  $cuadros = "$Nar$([char]0x2692)$Rst   ", "$Nar$([char]0x2692)$Rst$(C 220)$([char]0x00B7)$Rst  ", "$Nar$([char]0x2692)$Rst$(C 231)$([char]0x2726)$(C 220)$([char]0x00B7)$Rst ", "$Nar$([char]0x2692)$Rst $(C 220)$([char]0x2727)$([char]0x2726)$Rst", "$Nar$([char]0x2692)$Rst  $(C 214)$([char]0x2727)$Rst", "$Nar$([char]0x2692)$Rst   "
  $i = 0
  while (-not $estado.IsCompleted) {
    [Console]::Write("`r$Esc[2K  $($cuadros[$i % 6]) $msg"); $i++; Start-Sleep -Milliseconds 80
  }
  $fallo = $null
  try { $res = $trabajo.EndInvoke($estado) } catch { $fallo = $_.Exception; $res = $null }
  if (-not $fallo -and $trabajo.Streams.Error.Count -gt 0) { $fallo = $trabajo.Streams.Error[0].Exception }
  $trabajo.Dispose()
  if ($fallo) {
    [Console]::Write("`r$Esc[2K  $Roj$([char]0x2717)$Rst $msg`n")
    while ($fallo.InnerException) { $fallo = $fallo.InnerException }
    throw $fallo
  }
  [Console]::Write("`r$Esc[2K  $Ver$([char]0x2713)$Rst $hecho`n")
  return $res
}

# Forge, la mascota (igual que en c-forge.org), en medios bloques.
$Forge = @{
  normal = @('..OOOOOOOOOOO..', '.OOOOOOOOOOOOO.', 'OOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOO', 'OOWWWWWOWWWWWOO', 'OOWDDWWOWDDWWOO', 'OOWDDWWOWDDWWOO', 'OOWWWWWOWWWWWOO', 'OOWWWWWOWWWWWOO', 'OOOOOOOOOOOOOOO', 'OOOOODOOODOOOOO', 'OOOOOODDDOOOOOO', 'OOOOOOOOOOOOOOO', '.OOOOOOOOOOOOO.', '..OOOOOOOOOOO..', '...............')
  der = @('..OOOOOOOOOOO..', '.OOOOOOOOOOOOO.', 'OOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOO', 'OOWWWWWOWWWWWOO', 'OOWWDDWOWWDDWOO', 'OOWWDDWOWWDDWOO', 'OOWWWWWOWWWWWOO', 'OOWWWWWOWWWWWOO', 'OOOOOOOOOOOOOOO', 'OOOOODOOODOOOOO', 'OOOOOODDDOOOOOO', 'OOOOOOOOOOOOOOO', '.OOOOOOOOOOOOO.', '..OOOOOOOOOOO..', '...............')
  parpadeo = @('..OOOOOOOOOOO..', '.OOOOOOOOOOOOO.', 'OOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOO', 'OOWWWWWOWWWWWOO', 'OOOOOOOOOOOOOOO', 'OOOOOOOOOOOOOOO', 'OOOOODOOODOOOOO', 'OOOOOODDDOOOOOO', 'OOOOOOOOOOOOOOO', '.OOOOOOOOOOOOO.', '..OOOOOOOOOOO..', '...............')
}
function Dibujar-Forge($cuadro, $txt) {
  $f = $Forge[$cuadro]
  $col = @{ 'O' = '255;106;50'; 'W' = '255;255;255'; 'D' = '24;24;24' }
  $sb = New-Object Text.StringBuilder
  for ($y = 0; $y -lt $f.Count; $y += 2) {
    [void]$sb.Append('  ')
    for ($x = 0; $x -lt $f[$y].Length; $x++) {
      $a = [string]$f[$y][$x]; $b = [string]$f[$y + 1][$x]
      if ($a -eq '.' -and $b -eq '.') { [void]$sb.Append(' ') }
      elseif ($a -eq '.') { [void]$sb.Append("$Esc[38;2;$($col[$b])m$([char]0x2584)$Rst") }
      elseif ($b -eq '.') { [void]$sb.Append("$Esc[38;2;$($col[$a])m$([char]0x2580)$Rst") }
      else { [void]$sb.Append("$Esc[38;2;$($col[$a]);48;2;$($col[$b])m$([char]0x2580)$Rst") }
    }
    [void]$sb.Append("   $($txt[$y / 2])$Esc[K`n")
  }
  [Console]::Write($sb.ToString())
}

function Teclear($t) { foreach ($c in $t.ToCharArray()) { [Console]::Write($c); Start-Sleep -Milliseconds 12 } }

if (-not [Environment]::Is64BitOperatingSystem) { Fail 'C-Forge requiere Windows de 64 bits.' }

# -- Version ----------------------------------------------------------------
$Version = $env:CFORGE_VERSION
if (-not $Version) {
  try {
    $req = [System.Net.WebRequest]::Create("$GitHub/releases/latest")
    $req.AllowAutoRedirect = $false
    $resp = $req.GetResponse()
    $Version = ($resp.Headers['Location'] -split '/tag/v?')[-1]
    $resp.Close()
  } catch { }
  if (-not $Version) { Fail "no se pudo detectar la $([char]0x00FA)ltima versi$([char]0x00F3)n; define `$env:CFORGE_VERSION" }
}
$Version = $Version.TrimStart('v')
if ($Version -notmatch '^[0-9]+(\.[0-9]+)*$') { Fail "versi$([char]0x00F3)n inv$([char]0x00E1)lida: $Version (ejemplo: 6.0.0)" }

# ARM64 también si esta PowerShell corre emulada como x64 (en Windows 11
# ARM64 la variable dice AMD64): se pregunta la arquitectura del sistema.
$Arquitectura = 'x64'
if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64' -or $env:PROCESSOR_ARCHITEW6432 -eq 'ARM64') { $Arquitectura = 'arm64' }
try {
  if ([System.Runtime.InteropServices.RuntimeInformation]::OSArchitecture -eq [System.Runtime.InteropServices.Architecture]::Arm64) { $Arquitectura = 'arm64' }
} catch { }
if ($env:CFORGE_ARCH) { $Arquitectura = $env:CFORGE_ARCH }
$Name = "cforge-$Version-windows-$Arquitectura"
$Base = "$GitHub/releases/download/v$Version"
$Dest = Join-Path $env:LOCALAPPDATA 'Programs\cforge'
$Tmp = Join-Path ([IO.Path]::GetTempPath()) ("cforge-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $Tmp | Out-Null

# -- Bienvenida -------------------------------------------------------------
if ($Animar) {
  Write-Host -NoNewline "$Esc[?25l"
  Write-Host ''
  if ((Ancho) -ge 62) {
    Logo-Forja
    Write-Host "`n  ${Neg}v$Version$Rst $Ten$([char]0x00B7) Instalador oficial $([char]0x00B7) Windows $Arquitectura $([char]0x00B7) c-forge.org$Rst`n"
  } else {
    Write-Host "  $Neg${Nar}C-Forge$Rst ${Neg}v$Version$Rst`n  $Ten Windows $Arquitectura $([char]0x00B7) c-forge.org$Rst`n"
  }
} else {
  Info "instalando C-Forge v$Version"
}

try {
  $Zip = Join-Path $Tmp "$Name.zip"
  try { Descargar "$Base/$Name.zip" $Zip $Name } catch { Fail "no se pudo descargar $Base/$Name.zip" }
  $Bytes = (Get-Item $Zip).Length

  # Verificacion SHA-256 obligatoria: sin SHA256SUMS no se instala nada.
  try {
    $sumsBytes = (New-Object Net.WebClient).DownloadData("$Base/SHA256SUMS")
  } catch { Fail 'no se pudo descargar SHA256SUMS para verificar la descarga' }
  $sums = [Text.Encoding]::UTF8.GetString($sumsBytes)
  $line = ($sums -split "`n") | Where-Object { $_ -match " $([regex]::Escape("$Name.zip"))\s*$" } | Select-Object -First 1
  if (-not $line) { Fail "SHA256SUMS no incluye $Name.zip" }
  $expected = ($line -split '\s+')[0].ToLower()
  $actual = (Paso 'Verificando la suma SHA-256' 'SHA-256 verificado' { (Get-FileHash $Zip -Algorithm SHA256).Hash.ToLower() })
  if ($actual -is [array]) { $actual = $actual[-1] }
  if ($expected -ne "$actual") { Fail 'la suma SHA-256 no coincide; descarga corrupta' }
  if (-not $Animar) { Info 'SHA-256 verificado' }

  # -- Firma --------------------------------------------------------------
  # Desde la 6.25.0, SHA256SUMS va firmado (RSA-4096, SHA-256) con la llave
  # de C-Forge; la llave publica viene en este instalador y se comprueba con
  # .NET, que trae Windows. Sin firma valida no se instala nada.
  # CFORGE_SIN_FIRMA=1 instala sin comprobarla, con una advertencia.
  $vp = $Version.Split('.')
  $conFirma = $true
  if (([int]$vp[0] -lt 6) -or (([int]$vp[0] -eq 6) -and ([int]$vp[1] -lt 25))) {
    # >>> transitorio: se quita al publicar la 6.25.0
    # Mientras la 6.25.0 no este publicada, la ultima version es la 6.24.2,
    # que salio sin firma: se instala con una advertencia.
    if ((-not $env:CFORGE_VERSION) -and ($Version -ne '6.24.2')) { Fail "la ultima version que informa el servidor ($Version) es anterior a las firmas: no se instala. Si de verdad quieres esa version: `$env:CFORGE_VERSION = '$Version'" }
    # <<< transitorio
    $conFirma = $false
    Write-Warning "La $Version se publico SIN FIRMA (las firmas empiezan en la 6.25.0). Solo se comprobo la suma SHA-256: eso detecta una descarga danada, no garantiza que los archivos sean los que publico C-Forge."
  }
  if ($conFirma -and ($env:CFORGE_SIN_FIRMA -eq '1')) {
    Write-Warning 'CFORGE_SIN_FIRMA=1. La firma NO se comprobo: nada garantiza que estos archivos sean los que publico C-Forge.'
  } elseif ($conFirma) {
    $comoSeguir = "Para instalar sin comprobar la firma (no recomendado): `$env:CFORGE_SIN_FIRMA = '1'"
    if ($LlaveModulo -match 'PENDIENTE') { Fail "este instalador todavia no trae la llave publica de C-Forge: no puede comprobar la firma. $comoSeguir" }
    try { $firmaBytes = (New-Object Net.WebClient).DownloadData("$Base/SHA256SUMS.sig") }
    catch { Fail "esta descarga no trae la firma (SHA256SUMS.sig): no se instala. Revisa tu conexion y vuelve a intentar. $comoSeguir" }
    $firmaValida = $false
    try {
      $rsa = New-Object System.Security.Cryptography.RSACryptoServiceProvider
      $par = New-Object System.Security.Cryptography.RSAParameters
      $par.Modulus = [Convert]::FromBase64String($LlaveModulo)
      $par.Exponent = [Convert]::FromBase64String($LlaveExponente)
      $rsa.ImportParameters($par)
      $firmaValida = $rsa.VerifyData($sumsBytes, 'SHA256', $firmaBytes)
    } catch { Fail "no se pudo comprobar la firma con .NET ($($_.Exception.Message)). $comoSeguir" }
    if (-not $firmaValida) { Fail "la firma no corresponde: estos archivos no son los que publico C-Forge. No se instala. Vuelve a descargar desde https://c-forge.org; si se repite, avisa en https://github.com/$Repo/security" }
    Ok 'Firma verificada (llave de C-Forge, RSA-4096)'
    # Comprobacion extra: procedencia de Sigstore, si hay GitHub CLI con sesion.
    if (($env:CFORGE_PRUEBA_SIN_GH -ne '1') -and (Get-Command gh -ErrorAction SilentlyContinue)) {
      $eap = $ErrorActionPreference; $ErrorActionPreference = 'Continue'
      $sigstore = (& gh attestation verify $Zip --repo $Repo 2>&1 | Out-String)
      $codigoSigstore = $LASTEXITCODE
      $ErrorActionPreference = $eap
      if ($codigoSigstore -eq 0) { Ok "Procedencia verificada tambien con Sigstore ($Repo)" }
      elseif ($sigstore -notmatch 'gh auth login|authentication|GH_TOKEN|HTTP 401|HTTP 403') { Fail "la procedencia de Sigstore no corresponde a este archivo: no se instala ($(($sigstore.Trim() -split "`n")[-1]))" }
    }
  }

  Paso "Forjando en $Dest" "Instalado en $Dest" {
    Expand-Archive $Zip -DestinationPath $Tmp -Force
    $Src = Join-Path $Tmp $Name
    if (-not (Test-Path (Join-Path $Src 'cforge.exe'))) { throw 'el paquete no contiene cforge.exe' }
    if (Test-Path $Dest) { Remove-Item $Dest -Recurse -Force }
    New-Item -ItemType Directory -Path $Dest | Out-Null
    Copy-Item (Join-Path $Src '*') $Dest -Recurse -Force
    Copy-Item (Join-Path $Dest 'cforge.exe') (Join-Path $Dest 'c-forge.exe') -Force
  } | Out-Null
} catch {
  Fail "$($_.Exception.Message)"
} finally {
  Remove-Item $Tmp -Recurse -Force -ErrorAction SilentlyContinue
}

# -- PATH del usuario -------------------------------------------------------
$NuevoPath = $false
$UserPath = [Environment]::GetEnvironmentVariable('Path', 'User')
if (-not (($UserPath -split ';') -contains $Dest)) {
  [Environment]::SetEnvironmentVariable('Path', (($UserPath, $Dest) -join ';').Trim(';'), 'User')
  $NuevoPath = $true
}
$env:Path = "$Dest;$env:Path"

# -- Archivos .cfv con el icono de C-Forge (como .java o .cpp) --------------
# Solo para el usuario actual (HKCU), sin permisos de administrador.
function Registrar-Cfv {
  $ProgressPreference = 'SilentlyContinue'
  $ico = Join-Path $Dest 'iconos\cfv.ico'
  if (-not (Test-Path $ico)) {
    New-Item -ItemType Directory -Force -Path (Split-Path $ico) | Out-Null
    $base = if ($env:CFORGE_ICONOS_URL) { $env:CFORGE_ICONOS_URL } else { 'https://c-forge.org/iconos' }
    Invoke-WebRequest "$base/cfv.ico" -OutFile $ico -UseBasicParsing
  }
  $c = 'HKCU:\Software\Classes'
  New-Item "$c\.cfv" -Force | Out-Null
  Set-ItemProperty "$c\.cfv" -Name '(default)' -Value 'CForge.Fuente'
  Set-ItemProperty "$c\.cfv" -Name 'Content Type' -Value 'text/x-cforge'
  Set-ItemProperty "$c\.cfv" -Name 'PerceivedType' -Value 'text'
  New-Item "$c\CForge.Fuente\DefaultIcon" -Force | Out-Null
  Set-ItemProperty "$c\CForge.Fuente" -Name '(default)' -Value "C$([char]0x00F3)digo C-Forge"
  Set-ItemProperty "$c\CForge.Fuente\DefaultIcon" -Name '(default)' -Value "`"$ico`",0"
  # Avisa al Explorador para que muestre el icono sin reiniciar.
  try {
    Add-Type -Namespace CForge -Name Shell -MemberDefinition '[DllImport("shell32.dll")] public static extern void SHChangeNotify(int e, uint f, IntPtr a, IntPtr b);' -ErrorAction SilentlyContinue
    [CForge.Shell]::SHChangeNotify(0x08000000, 0, [IntPtr]::Zero, [IntPtr]::Zero)
  } catch { }
}
if ($env:CFORGE_SIN_ICONOS -ne '1') {
  $msgIco = "Archivos .cfv con el $([char]0x00ED)cono de C-Forge"
  try {
    if ($Animar) { Paso "Dando a los archivos .cfv el $([char]0x00ED)cono de C-Forge" $msgIco ${function:Registrar-Cfv} | Out-Null }
    else { Registrar-Cfv; Info $msgIco }
  } catch {
    if ($Animar) { Write-Host "  $Ama!$Rst No se pudo registrar el $([char]0x00ED)cono de los archivos .cfv (C-Forge funciona igual)." }
    else { Info "no se pudo registrar el icono de los archivos .cfv (C-Forge funciona igual)" }
  }
}

$Cforge = Join-Path $Dest 'cforge.exe'
$installed = & $Cforge --version | Select-Object -First 1
if (-not $installed) { Fail 'el binario instalado no arranca' }

if (-not $Animar) {
  Write-Host ""
  Write-Host "[C-Forge] $installed instalado en $Dest" -ForegroundColor Green
  if ($NuevoPath) { Info "agregado $Dest al PATH (abre una terminal nueva)" }
  Write-Host ""
  Write-Host "  Prueba:"
  Write-Host "    [IO.File]::WriteAllText(""`$PWD\hola.cfv"", 'mostrar(""Hola, mundo"")')"
  Write-Host "    cforge hola.cfv"
  Write-Host ""
  return
}

# -- Final: el primer programa, en vivo ------------------------------------
Ok 'El compilador arranca'
$Seg = ('{0:N1}' -f $Reloj.Elapsed.TotalSeconds).Replace('.', ',')
Write-Host ""
$T2 = '', '', "$Neg$Nar$([char]0x00A1)C-Forge est$([char]0x00E1) listo!$Rst", "$Ten$installed$Rst", "$Ten$Cforge$Rst", '', '', ''
Dibujar-Forge 'normal' $T2; Start-Sleep -Milliseconds 250
foreach ($cuadro in 'der', 'normal', 'parpadeo', 'normal') { [Console]::Write("$Esc[8A"); Dibujar-Forge $cuadro $T2; Start-Sleep -Milliseconds 150 }
Write-Host ""
$Demo = Join-Path ([IO.Path]::GetTempPath()) ("cforge-hola-" + [Guid]::NewGuid())
New-Item -ItemType Directory -Path $Demo | Out-Null
$Salida = ''
try {
  [IO.File]::WriteAllText((Join-Path $Demo 'hola.cfv'), 'mostrar("Hola, mundo")')
  Push-Location $Demo
  $Salida = (& $Cforge hola.cfv 2>$null | Out-String).Trim()
} catch { } finally { Pop-Location; Remove-Item $Demo -Recurse -Force -ErrorAction SilentlyContinue }
if ($Salida -eq 'Hola, mundo') {
  [Console]::Write("  $Nar$([char]0x276F)$Rst "); Teclear "Set-Content hola.cfv 'mostrar(""Hola, mundo"")'"; [Console]::Write("`n")
  [Console]::Write("  $Nar$([char]0x276F)$Rst "); Teclear 'cforge hola.cfv'; [Console]::Write("`n")
  Start-Sleep -Milliseconds 100
  Write-Host "  $Neg$Salida$Rst`n"
} else {
  Write-Host "  ${Ten}Empieza as$([char]0x00ED):$Rst"
  Write-Host "    $Nar$([char]0x276F)$Rst Set-Content hola.cfv 'mostrar(""Hola, mundo"")'"
  Write-Host "    $Nar$([char]0x276F)$Rst cforge hola.cfv`n"
}
Write-Host "  ${Ten}Forjado en $Seg s $([char]0x00B7) $(MB $Bytes) MB $([char]0x00B7) SHA-256 $([char]0x2713)$Rst"
if ($NuevoPath) { Write-Host "`n  $Ama!$Rst Agregado $Dest al PATH: abre una terminal nueva para usar ${Neg}cforge$Rst." }
Write-Host "`n  ${Ten}Crea un proyecto:$Rst ${Neg}cforge init mi_app$Rst   ${Ten}Ayuda:$Rst ${Neg}cforge --help$Rst`n"
Write-Host -NoNewline "$Esc[?25h"

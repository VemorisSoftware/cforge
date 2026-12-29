# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# ============================================================================
# Instalador oficial de C-Forge para Windows - https://c-forge.org
#
#   irm https://c-forge.org/install.ps1 | iex
#
# Variables opcionales:
#   $env:CFORGE_VERSION = "6.0.0"   instala una version concreta
#   $env:CFORGE_SIN_ICONOS = "1"    no registra el icono de los archivos .cfv
#   $env:CFORGE_SIN_TERMINAL = "1"  no pregunta nada aunque haya terminal (para scripts y pruebas)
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

# -- Interfaz ---------------------------------------------------------------
# Solo texto ("[C-Forge] ..."): sin dibujos, animaciones ni colores, igual en
# una terminal que en un log.
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }

function Info($m) { Write-Host "[C-Forge] $m" }
function Ok($m) { Write-Host "[C-Forge] $m" }
function Fail($m) { Write-Host "[error] $m"; exit 1 }
function Descargar($url, $destino, $etiqueta) { Invoke-WebRequest $url -OutFile $destino -UseBasicParsing }
function Paso($msg, $hecho, [scriptblock]$accion) { & $accion }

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

# -- Una version que abre una serie nueva ----------------------------------
# Cuando la ultima version no continua la serie anterior (cambia cosas del
# lenguaje), su latest.json trae en "version" la ultima de la serie anterior
# y en "actual" la nueva. Quien instala por primera vez recibe la nueva.
# Quien ya tiene una serie anterior instalada recibe un aviso y decide: con
# terminal se le pregunta; sin terminal queda en la ultima de la serie
# anterior. Con $env:CFORGE_VERSION no se pregunta nada: se instala esa.
function SerieDe($v) {
  $p = "$v".Split('.')
  if ($p.Count -lt 2) { return 0 }
  $a = 0; $b = 0
  if (-not ([int]::TryParse($p[0], [ref]$a) -and [int]::TryParse($p[1], [ref]$b))) { return 0 }
  return $a * 1000 + $b
}
if (-not $env:CFORGE_VERSION) {
  $Instalada = ''
  $YaHay = Join-Path (Join-Path $env:LOCALAPPDATA 'Programs\cforge') 'cforge.exe'
  if (Test-Path $YaHay) {
    try {
      $primera = (& $YaHay --version 2>$null | Select-Object -First 1)
      if ("$primera" -match '^C-Forge ([0-9]+\.[0-9]+\.[0-9]+)') { $Instalada = $Matches[1] }
    } catch { }
  }
  if ($Instalada -and (SerieDe $Instalada) -gt 0 -and (SerieDe $Instalada) -lt (SerieDe $Version)) {
    $VSerie = ''; $VActual = ''; $TieneActual = $false; $Leido = $false
    try {
      $texto = (Invoke-WebRequest "$GitHub/releases/latest/download/latest.json" -UseBasicParsing).Content
      if ($texto -is [byte[]]) { $texto = [Text.Encoding]::UTF8.GetString($texto) }
      $j = $texto | ConvertFrom-Json
      if ($j -is [System.Management.Automation.PSCustomObject]) {
        $Leido = $true
        if ($j.version -is [string] -and $j.version -match '^[0-9]+\.[0-9]+\.[0-9]+$') { $VSerie = $j.version }
        if ($j.PSObject.Properties.Name -contains 'actual') {
          $TieneActual = $true
          if ($j.actual -is [System.Management.Automation.PSCustomObject] -and $j.actual.version -is [string] -and $j.actual.version -match '^[0-9]+\.[0-9]+\.[0-9]+$') { $VActual = $j.actual.version }
        }
      }
    } catch { $Leido = $false }
    if ($Leido -and $VSerie -and -not $TieneActual) {
      # la ultima version continua la serie: se instala como siempre
    } elseif ($Leido -and $VSerie -and $VActual -eq $Version -and (SerieDe $VSerie) -lt (SerieDe $Version) -and (SerieDe $VSerie) -ge (SerieDe $Instalada)) {
      Info "tienes instalada la $Instalada. La ultima version, la $Version, abre una serie nueva: cambia cosas del lenguaje y algunos programas tienen que cambiar."
      Info "antes de pasar, revisa tu proyecto con: cforge migrar --revisar"
      $Respuesta = ''
      $HayTerminal = (-not $env:CFORGE_SIN_TERMINAL) -and [Environment]::UserInteractive
      try { if ([Console]::IsInputRedirected) { $HayTerminal = $false } } catch { $HayTerminal = $false }
      if ($HayTerminal) {
        try { $Respuesta = Read-Host "[C-Forge] instalar la ${Version}? Con 'no' queda la $VSerie, la ultima de la serie anterior. [s/N]" } catch { $Respuesta = '' }
      } else {
        Info "sin terminal no se pregunta: se instala la $VSerie, la ultima de la serie anterior. Para pasar a la ${Version}: `$env:CFORGE_VERSION = '$Version'"
      }
      if ("$Respuesta".Trim() -notmatch "^(s|si|s$([char]0x00ED)|y|yes)$") { $Version = $VSerie }
    } else {
      # no se pudo saber si la ultima version abre una serie nueva: no se
      # cambia de serie sin que lo pidas
      Fail "tienes instalada la $Instalada y no se pudo leer latest.json para saber si la $Version abre una serie nueva. No se cambio nada. Para instalarla igual: `$env:CFORGE_VERSION = '$Version'"
    }
  }
}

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

Info "instalando C-Forge v$Version"

try {
  $Zip = Join-Path $Tmp "$Name.zip"
  try { Descargar "$Base/$Name.zip" $Zip $Name } catch { Fail "no se pudo descargar $Base/$Name.zip" }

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
  Info 'SHA-256 verificado'

  # -- Firma --------------------------------------------------------------
  # Desde la 6.25.0, SHA256SUMS va firmado (RSA-4096, SHA-256) con la llave
  # de C-Forge; la llave publica viene en este instalador y se comprueba con
  # .NET, que trae Windows. Sin firma valida no se instala nada.
  # CFORGE_SIN_FIRMA=1 instala sin comprobarla, con una advertencia.
  $vp = $Version.Split('.')
  $conFirma = $true
  if (([int]$vp[0] -lt 6) -or (([int]$vp[0] -eq 6) -and ([int]$vp[1] -lt 25))) {
    if (-not $env:CFORGE_VERSION) { Fail "la ultima version que informa el servidor ($Version) es anterior a las firmas: no se instala. Si de verdad quieres esa version: `$env:CFORGE_VERSION = '$Version'" }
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
      # El archivo ya paso el SHA-256 y la firma RSA: solo se detiene si
      # Sigstore respondio y dice que el archivo no corresponde. Si no responde
      # (sin red, sin sesion, limite de la API, caida del servicio), se avisa y
      # se sigue.
      $sinRespuesta = $sigstore -match 'timeout|timed out|dial tcp|connection|no such host|handshake|HTTP 5\d\d|HTTP 429|HTTP 40[134]|rate limit|TUF|temporar|gh auth login|authentication|GH_TOKEN'
      $noCorresponde = (-not $sinRespuesta) -and ($sigstore -match 'verification failed|failed to verify|verifying with issuer|does not match|mismatch|invalid signature')
      if ($codigoSigstore -eq 0) { Ok "Procedencia verificada tambien con Sigstore ($Repo)" }
      elseif (-not $noCorresponde) { if ($sigstore -notmatch 'gh auth login|authentication|GH_TOKEN|HTTP 401|HTTP 403') { Ok 'Sigstore no respondio: se sigue con el SHA-256 y la firma RSA, ya verificados' } }
      else { Fail "la procedencia de Sigstore no corresponde a este archivo: no se instala ($(($sigstore.Trim() -split "`n")[-1]))" }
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
    Registrar-Cfv; Info $msgIco
  } catch {
    Info "no se pudo registrar el icono de los archivos .cfv (C-Forge funciona igual)"
  }
}

$Cforge = Join-Path $Dest 'cforge.exe'
$installed = & $Cforge --version | Select-Object -First 1
if (-not $installed) { Fail 'el binario instalado no arranca' }

Write-Host ""
Write-Host "[C-Forge] $installed instalado en $Dest"
if ($NuevoPath) { Info "agregado $Dest al PATH (abre una terminal nueva)" }
Write-Host ""
Write-Host "  Prueba:"
Write-Host "    [IO.File]::WriteAllText(""`$PWD\hola.cfv"", 'mostrar(""Hola, mundo"")')"
Write-Host "    cforge hola.cfv"
Write-Host ""

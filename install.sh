#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# ============================================================================
# Instalador oficial de C-Forge — https://c-forge.org
#
#   curl -fsSL https://c-forge.org/install.sh | sh
#
# Variables opcionales:
#   CFORGE_VERSION=6.0.0   instala una versión concreta (por defecto: la última)
#   CFORGE_PREFIX=$HOME/.local   carpeta de instalación (por defecto: /usr/local)
#   CFORGE_FROM_SOURCE=1   compila desde el código fuente en vez de bajar binario
#   CFORGE_SIN_ICONOS=1   no registra el ícono de los archivos .cfv
#   CFORGE_SIN_FIRMA=1     instala sin comprobar la firma (no recomendado; muestra una advertencia)
#   CFORGE_SIN_TERMINAL=1  no pregunta nada aunque haya terminal (para scripts y pruebas)
# ============================================================================
set -eu

# Todo va dentro de main(): si la descarga de este script se corta a la
# mitad, sh no ejecuta un fragmento incompleto.
main() {

REPO="VemorisSoftware/cforge"

# Llave pública de C-Forge (RSA-4096) con la que se firma SHA256SUMS de cada
# versión. La pone herramientas/firma/poner-llave.sh; la privada vive solo en
# los secretos de GitHub del repositorio.
# >>> llave pública
LLAVE_PUBLICA='-----BEGIN PUBLIC KEY-----
MIICIjANBgkqhkiG9w0BAQEFAAOCAg8AMIICCgKCAgEAi/2CDhUeqhPkriU1FSKY
KqJDqTVTOd1OkXQIp/ONHZHbSVnH0fJ8vhM+/b+GPp9QzaihIYuPF+6/2+xJfKnj
IyvrxqZWJXrX3IN5JcfWb7F9SZzGSQZ/6RG/T9hBvuVNuQjYULXm1GrnJBWdyNNM
ZlKHuEtWb5F49l3yRa8nKG6o1wyrugNe75So7yvlyuQ4lf865g+GPtSRfh7QVfNm
6S8HP9yOlLEqmsBvQmsSTxrWfR4CU4c/lx0WNtWped6LTXMh1D7OVh7a1PhsQGfk
MzBc2JZDHLnJIRF7ywUOYcR5RzxiwXR9qjLE7OIu8ET3NgY108iSTPQkjlSQyYDn
2I8xSIAPWETJsj6Diy/yQzClWMLk0XMmNRDpribTOuDV4tPmklzaS9yBvrROEWKI
njlNnViIEs33CJ0dvp92osSSG6OJAGXcSzYAgf381WZEXan0NK++U2gDtsn6aj3N
HwJGCN+ruA6fjuRu+HHPsO4Z134x7T04UG+0QatoXwa2hNxvC0yYKThdmacrYN3X
rOCVIaqo6SeA8aYYrYm+wUh06jp2QbUaZOlodE5Y4QEKj0BmH6XkhVJF3cE692wZ
8RnG57se9OIEpbzAEx3qsNJeEhKsnVi4ra8E5S2fq5wFR4m90v6b4BRMYn05VunG
44IkRJg5eYnt/GlZTWvVf4ECAwEAAQ==
-----END PUBLIC KEY-----'
# <<< llave pública
# CFORGE_GITHUB_URL solo sirve para probar el instalador con un servidor local.
GITHUB="${CFORGE_GITHUB_URL:-https://github.com/${REPO}}"

# ── Interfaz ───────────────────────────────────────────────────────────────
# Solo texto ("[C-Forge] …"): sin dibujos, animaciones ni colores, igual en
# una terminal que en un log.
info() { printf '[C-Forge] %s\n' "$1"; }
ok()   { printf '[C-Forge] %s\n' "$1"; }
warn() { printf '[C-Forge] %s\n' "$1"; }
fail() { printf '[error] %s\n' "$1" >&2; exit 1; }
tiene() { command -v "$1" >/dev/null 2>&1; }
# ¿La salida de «gh attestation verify» dice que el archivo no corresponde?
# Solo cuenta una verificación que se hizo y falló; un error de red, del
# servicio o de sesión no.
sigstore_no_corresponde() {
  if grep -qi "timeout\|timed out\|dial tcp\|connection\|no such host\|handshake\|HTTP 5[0-9][0-9]\|HTTP 429\|HTTP 40[134]\|rate limit\|TUF\|temporar\|gh auth login\|authentication\|GH_TOKEN" "$1"; then return 1; fi
  grep -qi "verification failed\|failed to verify\|verifying with issuer\|does not match\|mismatch\|invalid signature" "$1"
}

# Ejecuta un paso; si falla, muestra lo que escribió.
paso() {  # paso "Mensaje" "Mensaje al terminar" comando…
  info "$1"; shift 2
  "$@" > "$TMP/paso.log" 2>&1 || { cat "$TMP/paso.log" >&2; return 1; }
}

descargar() { # url destino
  if tiene curl; then curl -fsSL --retry 3 "$1" -o "$2"
  elif tiene wget; then wget -q "$1" -O "$2"
  else fail "se necesita curl o wget"; fi
}

# ── Versión ────────────────────────────────────────────────────────────────
VERSION="${CFORGE_VERSION:-}"
if [ -z "$VERSION" ]; then
  # La redirección de /releases/latest no consume el límite de la API.
  if tiene curl; then
    VERSION=$(curl -fsSLI -o /dev/null -w '%{url_effective}' "${GITHUB}/releases/latest" 2>/dev/null \
      | sed -n 's#.*/tag/v\{0,1\}\([0-9][0-9.]*\)$#\1#p')
  fi
  [ -n "$VERSION" ] || fail "no se pudo detectar la última versión; usa CFORGE_VERSION=6.0.0"
fi
VERSION="${VERSION#v}"
case "$VERSION" in
  ""|*[!0-9.]*) fail "versión inválida: ${VERSION} (ejemplo: CFORGE_VERSION=6.0.0)" ;;
esac

# ── Una versión que abre una serie nueva ───────────────────────
# Cuando la última versión no continúa la serie anterior (cambia cosas del
# lenguaje), su latest.json trae en «version» la última de la serie anterior
# y en «actual» la nueva. Quien instala por primera vez recibe la nueva.
# Quien ya tiene una serie anterior instalada recibe un aviso y decide: con
# terminal se le pregunta; sin terminal queda en la última de la serie
# anterior. Con CFORGE_VERSION no se pregunta nada: se instala esa.
serie_de() { # 6.29.1 -> 6029 (para comparar)
  s_may=${1%%.*}; s_res=${1#*.}; s_men=${s_res%%.*}
  case "$s_may$s_men" in ""|*[!0-9]*) echo 0; return ;; esac
  echo $((s_may * 1000 + s_men))
}
version_instalada() {
  for i_bin in "${CFORGE_PREFIX:+$CFORGE_PREFIX/bin/cforge}" /usr/local/bin/cforge "$HOME/.local/bin/cforge" "$(command -v cforge 2>/dev/null || true)"; do
    [ -n "$i_bin" ] && [ -x "$i_bin" ] || continue
    i_v=$("$i_bin" --version 2>/dev/null | sed -n '1s/^C-Forge \([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p')
    [ -n "$i_v" ] && { echo "$i_v"; return; }
  done
  # (con CFORGE_PREFIX solo cuenta lo que hay en esa carpeta)
}
if [ -z "${CFORGE_VERSION:-}" ]; then
  if [ -n "${CFORGE_PREFIX:-}" ]; then
    INSTALADA=""
    [ -x "$CFORGE_PREFIX/bin/cforge" ] && INSTALADA=$("$CFORGE_PREFIX/bin/cforge" --version 2>/dev/null | sed -n '1s/^C-Forge \([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\).*/\1/p')
  else
    INSTALADA=$(version_instalada)
  fi
  if [ -n "$INSTALADA" ] && [ "$(serie_de "$INSTALADA")" -gt 0 ] && [ "$(serie_de "$INSTALADA")" -lt "$(serie_de "$VERSION")" ]; then
    TMP_SERIE=$(mktemp -d)
    V_SERIE=""; V_ACTUAL=""
    if descargar "${GITHUB}/releases/latest/download/latest.json" "$TMP_SERIE/latest.json" 2>/dev/null; then
      # una sola línea, y de ahí «version» (la primera) y la de «actual»
      UNA=$(tr -d '\n\r' < "$TMP_SERIE/latest.json" | cut -c1-4000)
      V_SERIE=$(printf '%s' "$UNA" | sed -n 's/^[[:space:]]*{[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)".*/\1/p')
      V_ACTUAL=$(printf '%s' "$UNA" | sed -n 's/.*"actual"[[:space:]]*:[[:space:]]*{[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)".*/\1/p')
      LEIDO=1
    else
      LEIDO=0
    fi
    rm -rf "$TMP_SERIE"
    if [ "$LEIDO" = 1 ] && [ -n "$V_SERIE" ] && [ -z "$V_ACTUAL" ] && ! printf '%s' "$UNA" | grep -q '"actual"'; then
      : # la última versión continúa la serie: se instala como siempre
    elif [ "$LEIDO" = 1 ] && [ -n "$V_SERIE" ] && [ "$V_ACTUAL" = "$VERSION" ] && [ "$(serie_de "$V_SERIE")" -lt "$(serie_de "$VERSION")" ] && [ "$(serie_de "$V_SERIE")" -ge "$(serie_de "$INSTALADA")" ]; then
      warn "tienes instalada la ${INSTALADA}. La última versión, la ${VERSION}, abre una serie nueva: cambia cosas del lenguaje y algunos programas tienen que cambiar."
      warn "antes de pasar, revisa tu proyecto con: cforge migrar --revisar"
      RESPUESTA=""
      if [ -z "${CFORGE_SIN_TERMINAL:-}" ] && [ -r /dev/tty ] && [ -w /dev/tty ] && (exec < /dev/tty) 2>/dev/null; then
        printf '[C-Forge] ¿instalar la %s? Con «no» queda la %s, la última de la serie anterior. [s/N] ' "$VERSION" "$V_SERIE" > /dev/tty
        read -r RESPUESTA < /dev/tty || RESPUESTA=""
      else
        warn "sin terminal no se pregunta: se instala la ${V_SERIE}, la última de la serie anterior. Para pasar a la ${VERSION}: CFORGE_VERSION=${VERSION}"
      fi
      case "$RESPUESTA" in
        s|S|si|SI|Si|sí|Sí|SÍ|y|Y|yes|YES|Yes) : ;;
        *) VERSION=$V_SERIE ;;
      esac
    else
      # no se pudo saber si la última versión abre una serie nueva: no se
      # cambia de serie sin que lo pidas
      fail "tienes instalada la ${INSTALADA} y no se pudo leer latest.json para saber si la ${VERSION} abre una serie nueva. No se cambió nada. Para instalarla igual: CFORGE_VERSION=${VERSION}"
    fi
  fi
fi

# ── Plataforma ─────────────────────────────────────────────────────────────
OS=$(uname -s); ARCH=$(uname -m)
# Terminal emulada con Rosetta en un Mac Apple Silicon: uname dice x86_64,
# pero conviene el binario ARM64 nativo.
if [ "$OS" = "Darwin" ] && [ "$ARCH" = "x86_64" ] && [ "$(sysctl -n sysctl.proc_translated 2>/dev/null)" = "1" ]; then ARCH=arm64; fi
[ -n "${CFORGE_ARCH:-}" ] && ARCH=$CFORGE_ARCH
PAQUETE=""
case "$OS-$ARCH" in
  Linux-x86_64|Linux-amd64)  PAQUETE="cforge-${VERSION}-linux-x64" ;;
  Linux-aarch64|Linux-arm64) PAQUETE="cforge-${VERSION}-linux-arm64" ;;
  Linux-riscv64)             PAQUETE="cforge-${VERSION}-linux-riscv64" ;;
  Darwin-arm64)              PAQUETE="cforge-${VERSION}-macos-arm64" ;;
  Darwin-x86_64)             PAQUETE="cforge-${VERSION}-macos-x64" ;;
  *) fail "sistema no soportado: ${OS} ${ARCH}. En Windows: irm https://c-forge.org/install.ps1 | iex" ;;
esac
[ "${CFORGE_FROM_SOURCE:-0}" = "1" ] && PAQUETE=""

# ── Destino ────────────────────────────────────────────────────────────────
PREFIX="${CFORGE_PREFIX:-/usr/local}"
SUDO=""
if [ -z "${CFORGE_PREFIX:-}" ]; then
  if [ ! -w "$PREFIX" ] || { [ -d "$PREFIX/bin" ] && [ ! -w "$PREFIX/bin" ]; }; then
    if tiene sudo; then SUDO="sudo"; info "se pedirá tu contraseña (sudo) para instalar en ${PREFIX}"
    else PREFIX="$HOME/.local"; fi
  fi
fi
BIN_DIR="$PREFIX/bin"
LIB_DIR="$PREFIX/lib/cforge"

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT INT TERM

info "instalando C-Forge v${VERSION} para ${OS} ${ARCH}"

verificar_sha() {
  descargar "${BASE}/SHA256SUMS" "$TMP/SHA256SUMS" \
    || { echo "no se pudo descargar SHA256SUMS para verificar la descarga"; return 1; }
  ESPERADO=$(grep " ${PAQUETE}.tar.gz\$" "$TMP/SHA256SUMS" | cut -d' ' -f1 || true)
  [ -n "$ESPERADO" ] || { echo "SHA256SUMS no incluye ${PAQUETE}.tar.gz"; return 1; }
  if tiene sha256sum; then REAL=$(sha256sum "$TMP/${PAQUETE}.tar.gz" | cut -d' ' -f1)
  elif tiene shasum; then REAL=$(shasum -a 256 "$TMP/${PAQUETE}.tar.gz" | cut -d' ' -f1)
  else echo "se necesita sha256sum o shasum para verificar la descarga"; return 1; fi
  [ "$ESPERADO" = "$REAL" ] || { echo "la suma SHA-256 no coincide; descarga corrupta"; return 1; }
}

if [ -n "$PAQUETE" ]; then
  # ── Binario oficial ──────────────────────────────────────────────────────
  BASE="${GITHUB}/releases/download/v${VERSION}"
  paso "Descargando ${PAQUETE}" "" descargar "${BASE}/${PAQUETE}.tar.gz" "$TMP/${PAQUETE}.tar.gz" \
    || fail "no se pudo descargar ${BASE}/${PAQUETE}.tar.gz"
  # La verificación es obligatoria: sin SHA256SUMS o sin la línea del
  # paquete no se instala nada.
  paso "Verificando la suma SHA-256" "SHA-256 verificado" verificar_sha \
    || fail "$(cat "$TMP/paso.log" 2>/dev/null | tail -1)"
  ok "SHA-256 verificado"
  # ── Firma ────────────────────────────────────────────────────
  # Desde la 6.25.0, SHA256SUMS va firmado (RSA-4096, SHA-256) con la llave
  # de C-Forge; la llave pública viene en este instalador y se comprueba con
  # openssl, que traen macOS y Linux. Sin firma válida no se instala nada.
  # CFORGE_SIN_FIRMA=1 instala sin comprobarla, con una advertencia.
  V_MAYOR=${VERSION%%.*}; V_RESTO=${VERSION#*.}; V_MENOR=${V_RESTO%%.*}
  CON_FIRMA=1
  if [ "$V_MAYOR" -lt 6 ] || { [ "$V_MAYOR" -eq 6 ] && [ "$V_MENOR" -lt 25 ]; }; then
    # Las versiones anteriores a la 6.25.0 se publicaron sin firma: solo se
    # aceptan si se pidieron por su número (nunca como "la última").
    [ -n "${CFORGE_VERSION:-}" ] || fail "la última versión que informa el servidor (${VERSION}) es anterior a las firmas: no se instala. Si de verdad quieres esa versión: CFORGE_VERSION=${VERSION}"
    CON_FIRMA=0
    printf '%s\n' "[C-Forge] ADVERTENCIA: la ${VERSION} se publicó SIN FIRMA (las firmas empiezan en la 6.25.0). Solo se comprobó la suma SHA-256: eso detecta una descarga dañada, no garantiza que los archivos sean los que publicó C-Forge." >&2
  fi
  if [ "$CON_FIRMA" = "1" ] && [ "${CFORGE_SIN_FIRMA:-0}" = "1" ]; then
    printf '%s\n' "[C-Forge] ADVERTENCIA: CFORGE_SIN_FIRMA=1. La firma NO se comprobó: nada garantiza que estos archivos sean los que publicó C-Forge." >&2
  elif [ "$CON_FIRMA" = "1" ]; then
    COMO_SEGUIR="Para instalar sin comprobar la firma (no recomendado): CFORGE_SIN_FIRMA=1"
    case "$LLAVE_PUBLICA" in *PENDIENTE*) fail "este instalador todavía no trae la llave pública de C-Forge: no puede comprobar la firma. ${COMO_SEGUIR}" ;; esac
    tiene openssl || fail "no se puede comprobar la firma: falta openssl. Instálalo (Debian/Ubuntu: apt install openssl · Fedora: dnf install openssl · Alpine: apk add openssl) y vuelve a correr el instalador. ${COMO_SEGUIR}"
    descargar "${BASE}/SHA256SUMS.sig" "$TMP/SHA256SUMS.sig" \
      || fail "esta descarga no trae la firma (SHA256SUMS.sig): no se instala. Revisa tu conexión y vuelve a intentar. ${COMO_SEGUIR}"
    printf '%s\n' "$LLAVE_PUBLICA" > "$TMP/llave.pem"
    if openssl dgst -sha256 -verify "$TMP/llave.pem" -signature "$TMP/SHA256SUMS.sig" "$TMP/SHA256SUMS" > "$TMP/firma.log" 2>&1; then
      ok "Firma verificada (llave de C-Forge, RSA-4096)"
    else
      fail "la firma no corresponde: estos archivos no son los que publicó C-Forge. No se instala. Vuelve a descargar desde https://c-forge.org; si se repite, avisa en https://github.com/${REPO}/security"
    fi
    # Comprobación extra: procedencia de Sigstore, si hay GitHub CLI con sesión.
    # El archivo ya pasó el SHA-256 y la firma RSA: aquí solo se detiene la
    # instalación si Sigstore respondió y dice que el archivo no corresponde.
    # Si no responde (sin red, sin sesión, límite de la API, caída del
    # servicio), se avisa y se sigue.
    if [ "${CFORGE_PRUEBA_SIN_GH:-0}" != "1" ] && tiene gh; then
      LIMITE=""
      if tiene timeout; then LIMITE="timeout 60"; fi
      if $LIMITE gh attestation verify "$TMP/${PAQUETE}.tar.gz" --repo "$REPO" > "$TMP/sigstore.log" 2>&1; then
        ok "Procedencia verificada también con Sigstore (${REPO})"
      elif sigstore_no_corresponde "$TMP/sigstore.log"; then
        fail "la procedencia de Sigstore no corresponde a este archivo: no se instala ($(tail -1 "$TMP/sigstore.log"))"
      elif ! grep -qi "gh auth login\|authentication\|GH_TOKEN\|HTTP 401\|HTTP 403" "$TMP/sigstore.log"; then
        warn "Sigstore no respondió: se sigue con el SHA-256 y la firma RSA, ya verificados"
      fi
    fi
  fi
  tar -xzf "$TMP/${PAQUETE}.tar.gz" -C "$TMP"
  ORIGEN="$TMP/${PAQUETE}"
  [ -x "$ORIGEN/cforge" ] || fail "el paquete no contiene el binario cforge"
elif [ "$OS" = "Linux" ] && { [ "$ARCH" = "x86_64" ] || [ "$ARCH" = "amd64" ]; }; then
  # ── Desde el código fuente: la semilla compila cforge (sin C++) ─────────
  tiene make || fail "se necesita make"
  paso "Descargando el código fuente v${VERSION}" "Código fuente v${VERSION} descargado" \
    descargar "${GITHUB}/archive/refs/tags/v${VERSION}.tar.gz" "$TMP/src.tar.gz" \
    || fail "no existe la versión v${VERSION}"
  tar -xzf "$TMP/src.tar.gz" -C "$TMP"
  ORIGEN=$(find "$TMP" -maxdepth 1 -type d \( -name 'cforge-*' -o -name 'C-Forge-*' \) | head -1)
  [ -f "$ORIGEN/bootstrap/semilla/cforge-linux-x64" ] || fail "esta versión no trae la semilla nativa"
  compilar() { (cd "$ORIGEN" && make build >/dev/null); }
  paso "Compilando cforge desde el código fuente" "cforge compilado desde el código fuente" compilar \
    || fail "la compilación falló"
else
  fail "no hay binario para ${OS} ${ARCH}"
fi

# ── Instalar ───────────────────────────────────────────────────────────────
instalar() {
  $SUDO mkdir -p "$BIN_DIR" "$LIB_DIR"
  $SUDO rm -rf "$LIB_DIR/stdlib"
  $SUDO cp -R "$ORIGEN/stdlib" "$LIB_DIR/stdlib"
  # Nunca se escribe encima del binario anterior: macOS guarda la firma del
  # archivo ya ejecutado y mata el nuevo ("Killed: 9"). Se copia a un
  # archivo temporal en la misma carpeta y se reemplaza con mv (un archivo
  # nuevo; el cambio de nombre es atómico).
  NUEVO="$BIN_DIR/.cforge.nuevo.$$"
  $SUDO rm -f "$NUEVO"
  $SUDO cp "$ORIGEN/cforge" "$NUEVO"
  $SUDO chmod 755 "$NUEVO"
  if [ "$OS" = "Darwin" ]; then
    # Quita la cuarentena de Gatekeeper del binario descargado.
    $SUDO xattr -d com.apple.quarantine "$NUEVO" 2>/dev/null || true
    # Apple Silicon exige firma (al menos ad-hoc): los binarios ARM64 ya la
    # traen; si faltara, se firma ad-hoc. El binario x86-64 sale sin firma y
    # corre así: firmarlo con codesign lo rompe (Segmentation fault), así que
    # no se toca.
    if [ "$ARCH" = arm64 ] && tiene codesign && ! codesign -v "$NUEVO" 2>/dev/null; then
      $SUDO codesign --force --sign - "$NUEVO" || { $SUDO rm -f "$NUEVO"; return 1; }
    fi
  fi
  $SUDO mv -f "$NUEVO" "$BIN_DIR/cforge"
  $SUDO ln -sf cforge "$BIN_DIR/c-forge"
}
paso "Instalando en ${BIN_DIR}" "Instalado en ${BIN_DIR}" instalar || fail "no se pudo instalar en ${BIN_DIR}"
paso "Probando el compilador" "El compilador arranca" "$BIN_DIR/cforge" --version \
  || fail "el binario instalado no arranca"

# ── Archivos .cfv con el ícono de C-Forge (como .java o .cpp) ──────────────
# Linux: tipo MIME text/x-cforge en ~/.local/share. macOS: una app mínima en
# ~/Applications declara el tipo .cfv con su ícono. Si algo falla, solo avisa.
ICONOS_URL="${CFORGE_ICONOS_URL:-https://c-forge.org/iconos}"
icono() {  # icono ARCHIVO DESTINO
  for o in "$ORIGEN/iconos" "$ORIGEN/herramientas/iconos"; do
    [ -f "$o/$1" ] && { cp "$o/$1" "$2"; return 0; }
  done
  descargar "$ICONOS_URL/$1" "$2"
}
registrar_cfv() {
  case "$OS" in
    Linux)
      d="${XDG_DATA_HOME:-$HOME/.local/share}"
      mkdir -p "$d/mime/packages"
      for s in 16 32 48 64 128 256; do
        mkdir -p "$d/icons/hicolor/${s}x${s}/mimetypes"
        icono "cfv-$s.png" "$d/icons/hicolor/${s}x${s}/mimetypes/text-x-cforge.png" || return 1
      done
      # Versión vectorial: nítida en cualquier tamaño.
      mkdir -p "$d/icons/hicolor/scalable/mimetypes"
      icono cfv.svg "$d/icons/hicolor/scalable/mimetypes/text-x-cforge.svg" || true
      cat > "$d/mime/packages/cforge.xml" <<'XML'
<?xml version="1.0" encoding="UTF-8"?>
<mime-info xmlns="http://www.freedesktop.org/standards/shared-mime-info">
  <mime-type type="text/x-cforge">
    <comment>Código C-Forge</comment>
    <sub-class-of type="text/plain"/>
    <icon name="text-x-cforge"/>
    <glob pattern="*.cfv"/>
  </mime-type>
</mime-info>
XML
      if tiene update-mime-database; then update-mime-database "$d/mime" >/dev/null 2>&1 || true; fi
      touch "$d/icons/hicolor" 2>/dev/null || true
      if tiene gtk-update-icon-cache; then gtk-update-icon-cache -f -t "$d/icons/hicolor" >/dev/null 2>&1 || true; fi
      ;;
    Darwin)
      app="$HOME/Applications/C-Forge.app"
      rm -rf "$app"
      mkdir -p "$app/Contents/MacOS" "$app/Contents/Resources"
      icono cfv.icns "$app/Contents/Resources/cfv.icns" || return 1
      printf '#!/bin/sh\nexit 0\n' > "$app/Contents/MacOS/C-Forge"
      chmod 755 "$app/Contents/MacOS/C-Forge"
      cat > "$app/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleIdentifier</key><string>org.c-forge.tipos</string>
  <key>CFBundleName</key><string>C-Forge</string>
  <key>CFBundleExecutable</key><string>C-Forge</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>${VERSION}</string>
  <key>LSUIElement</key><true/>
  <key>CFBundleDocumentTypes</key><array><dict>
    <key>CFBundleTypeName</key><string>Código C-Forge</string>
    <key>CFBundleTypeRole</key><string>None</string>
    <key>LSHandlerRank</key><string>None</string>
    <key>CFBundleTypeIconFile</key><string>cfv.icns</string>
    <key>LSItemContentTypes</key><array><string>org.c-forge.cfv</string></array>
  </dict></array>
  <key>UTExportedTypeDeclarations</key><array><dict>
    <key>UTTypeIdentifier</key><string>org.c-forge.cfv</string>
    <key>UTTypeDescription</key><string>Código C-Forge</string>
    <key>UTTypeIconFile</key><string>cfv.icns</string>
    <key>UTTypeConformsTo</key><array><string>public.source-code</string><string>public.plain-text</string></array>
    <key>UTTypeTagSpecification</key><dict>
      <key>public.filename-extension</key><array><string>cfv</string></array>
      <key>public.mime-type</key><array><string>text/x-cforge</string></array>
    </dict>
  </dict></array>
</dict></plist>
PLIST
      ls_reg=/System/Library/Frameworks/CoreServices.framework/Frameworks/LaunchServices.framework/Support/lsregister
      [ -x "$ls_reg" ] && "$ls_reg" -f "$app" >/dev/null 2>&1
      return 0
      ;;
  esac
}
if [ "${CFORGE_SIN_ICONOS:-0}" != "1" ]; then
  if paso "Dando a los archivos .cfv el ícono de C-Forge" "Archivos .cfv con el ícono de C-Forge" registrar_cfv 2>/dev/null; then
    ok "archivos .cfv con el ícono de C-Forge"
  else
    warn "no se pudo registrar el ícono de los archivos .cfv (C-Forge funciona igual)"
  fi
fi

VERSION_TXT=$("$BIN_DIR/cforge" --version | head -1)
EN_PATH=1
case ":$PATH:" in *":$BIN_DIR:"*) ;; *) EN_PATH=0 ;; esac

printf "\n"
ok "${VERSION_TXT} instalado en ${BIN_DIR}/cforge"
[ "$EN_PATH" = "1" ] || warn "agrega ${BIN_DIR} a tu PATH:  export PATH=\"${BIN_DIR}:\$PATH\""
printf "\n  Prueba:\n    echo 'mostrar(\"Hola, mundo\")' > hola.cfv\n    cforge hola.cfv\n\n"
}

main "$@"

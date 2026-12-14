#!/bin/sh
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
#   CFORGE_SIMPLE=1        sin colores ni indicadores (también NO_COLOR=1)
#   CFORGE_SIN_FIRMA=1     instala sin comprobar la firma (no recomendado; muestra una advertencia)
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
# Con terminal de verdad: colores, barra de descarga y pasos con indicador.
# Sin terminal (CI, logs) o con NO_COLOR/CFORGE_SIMPLE: texto simple.
ANIMAR=0
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${CFORGE_SIMPLE:-0}" != "1" ] && [ "${TERM:-dumb}" != "dumb" ]; then
  ANIMAR=1
fi
E=$(printf '\033')
if [ "$ANIMAR" = "1" ]; then
  B="${E}[1m"; G="${E}[32m"; R="${E}[31m"; O="${E}[33m"; D="${E}[2m"; N="${E}[0m"
  printf '%s' "${E}[?25l"
else
  B=''; G=''; R=''; O=''; D=''; N=''
fi

restaurar() { [ "$ANIMAR" = "1" ] && printf '%s' "${E}[?25h${E}[0m"; return 0; }

info()  { if [ "$ANIMAR" = "1" ]; then printf "  ${D}%s${N}\n" "$1"; else printf "[C-Forge] %s\n" "$1"; fi; }
ok()    { if [ "$ANIMAR" = "1" ]; then printf "  ✅ %s\n" "$1"; else printf "[C-Forge] %s\n" "$1"; fi; }
warn()  { if [ "$ANIMAR" = "1" ]; then printf "  ⚠️  %s\n" "$1"; else printf "[C-Forge] %s\n" "$1"; fi; }
fail()  {
  if [ "$ANIMAR" = "1" ]; then printf "\r${E}[2K  ❌ ${R}%s${N}\n" "$1" >&2; else printf "[error] %s\n" "$1" >&2; fi
  restaurar; exit 1
}
tiene() { command -v "$1" >/dev/null 2>&1; }

# Reloj en milisegundos (GNU date con %N; si no, segundos).
ahora_ms() {
  t=$(date +%s%N 2>/dev/null)
  case "$t" in *N|"") echo $(( $(date +%s) * 1000 )) ;; *) echo $(( t / 1000000 )) ;; esac
}
INICIO_MS=$(ahora_ms)

COLUMNAS=$( (stty size </dev/tty) 2>/dev/null | awk '{print $2}')
[ -n "$COLUMNAS" ] || COLUMNAS=$(tput cols 2>/dev/null || echo 80)

# ── Barra de descarga ────────────────────────────────────────────────────
# barra PORCENTAJE(0-100 o -1 si no se sabe) CUADRO TEXTO
barra() {
  awk -v e="$E" -v p="$1" -v k="$2" -v txt="$3" -v cols="$COLUMNAS" 'BEGIN {
    w = cols - 44; if (w > 30) w = 30; if (w < 10) w = 10
    s = "  "
    if (p < 0) {                       # sin tamaño: un tramo que avanza
      pos = k % (w + 4) - 2
      for (x = 0; x < w; x++) s = s ((x >= pos && x < pos + 4) ? "█" : e "[2m░" e "[0m")
    } else {
      lleno = int(p * w / 100)
      for (x = 0; x < w; x++) s = s (x < lleno ? "█" : e "[2m░" e "[0m")
    }
    printf "\r%s[2K%s %s", e, s, txt
  }'
}

# MB con un decimal y coma (1,8 MB)
mb() { awk -v b="$1" 'BEGIN { v = sprintf("%.1f", b / 1048576); sub(/\./, ",", v); print v }'; }

# Descarga mostrando la barra con el avance, el tamaño y la velocidad reales.
descargar_con_barra() { # url destino etiqueta
  if [ "$ANIMAR" != "1" ] || ! tiene curl; then
    paso "Descargando $3" "Descargado $3" descargar "$1" "$2"; return
  fi
  : > "$TMP/cabeceras"
  curl -fsSL --retry 3 -D "$TMP/cabeceras" "$1" -o "$2" 2>"$TMP/paso.log" &
  pid=$!
  t0=$(ahora_ms); k=0
  while kill -0 "$pid" 2>/dev/null; do
    total=$(awk 'tolower($1) == "content-length:" { n = $2 } END { print n + 0 }' "$TMP/cabeceras" 2>/dev/null | tr -d '\r')
    actual=0
    [ -f "$2" ] && actual=$(wc -c < "$2" | tr -d ' ')
    dt=$(( $(ahora_ms) - t0 )); [ "$dt" -gt 0 ] || dt=1
    vel=$(awk -v a="$actual" -v t="$dt" 'BEGIN { v = sprintf("%.1f", a / 1048.576 / t); sub(/\./, ",", v); print v }')
    if [ "${total:-0}" -gt 0 ]; then
      pct=$(( actual * 100 / total )); [ "$pct" -le 99 ] || pct=99
      if [ "$COLUMNAS" -ge 66 ]; then
        barra "$pct" "$k" "$(printf '%3d%%' "$pct")  ${D}$(mb "$actual")/$(mb "$total") MB · ${vel} MB/s${N}"
      else
        barra "$pct" "$k" "$(printf '%3d%%' "$pct")"
      fi
    else
      barra -1 "$k" "${D}$(mb "$actual") MB${N}"
    fi
    k=$((k + 1)); sleep 0.08
  done
  if wait "$pid"; then
    BYTES=$(wc -c < "$2" | tr -d ' ')
    printf "\r${E}[2K  ✅ Descargado %s ${D}(%s MB)${N}\n" "$3" "$(mb "$BYTES")"
    return 0
  fi
  printf "\r${E}[2K  ❌ Descargando %s\n" "$3"
  return 1
}

# Ejecuta un paso largo con un indicador; al terminar deja ✅ o ❌.
paso() {  # paso "Mensaje" "Mensaje al terminar" comando…
  msg=$1; hecho=$2; shift 2
  if [ "$ANIMAR" != "1" ]; then
    info "$msg"
    "$@" > "$TMP/paso.log" 2>&1 || { cat "$TMP/paso.log" >&2; return 1; }
    return 0
  fi
  "$@" > "$TMP/paso.log" 2>&1 &
  pid=$!
  i=0
  while kill -0 "$pid" 2>/dev/null; do
    case $((i % 10)) in
      0) c="⠋";; 1) c="⠙";; 2) c="⠹";; 3) c="⠸";; 4) c="⠼";; 5) c="⠴";; 6) c="⠦";; 7) c="⠧";; 8) c="⠇";; *) c="⠏";;
    esac
    printf "\r${E}[2K  ${D}%s${N} %s" "$c" "$msg"
    i=$((i + 1)); sleep 0.08
  done
  if wait "$pid"; then
    printf "\r${E}[2K  ✅ %s\n" "$hecho"; return 0
  fi
  printf "\r${E}[2K  ❌ %s\n" "$msg"
  sed 's/^/    /' "$TMP/paso.log" | tail -5 >&2
  return 1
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
case "$OS" in Darwin) SISTEMA="macOS" ;; *) SISTEMA="$OS" ;; esac

# ── Bienvenida ─────────────────────────────────────────────────────────────
if [ "$ANIMAR" = "1" ]; then
  printf "\n  ${B}C-Forge v${VERSION}${N} ${D}· ${SISTEMA} ${ARCH}${N}\n\n"
fi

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
trap 'rm -rf "$TMP"; restaurar' EXIT INT TERM

# sudo pide la contraseña antes de las animaciones, no en medio de ellas.
if [ -n "$SUDO" ] && [ "$ANIMAR" = "1" ]; then
  printf '%s' "${E}[?25h"; sudo -v || fail "se necesita sudo para instalar en ${PREFIX}"; printf '%s' "${E}[?25l"
fi

[ "$ANIMAR" = "1" ] || info "instalando C-Forge v${VERSION} para ${OS} ${ARCH}"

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
  descargar_con_barra "${BASE}/${PAQUETE}.tar.gz" "$TMP/${PAQUETE}.tar.gz" "${PAQUETE}" \
    || fail "no se pudo descargar ${BASE}/${PAQUETE}.tar.gz"
  BYTES=$(wc -c < "$TMP/${PAQUETE}.tar.gz" | tr -d ' ')
  # La verificación es obligatoria: sin SHA256SUMS o sin la línea del
  # paquete no se instala nada.
  paso "Verificando la suma SHA-256" "SHA-256 verificado" verificar_sha \
    || fail "$(cat "$TMP/paso.log" 2>/dev/null | tail -1)"
  [ "$ANIMAR" = "1" ] || ok "SHA-256 verificado"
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
    # >>> transitorio: se quita al publicar la 6.25.0
    # Mientras la 6.25.0 no esté publicada, la última versión es la 6.24.2,
    # que salió sin firma: se instala con una advertencia. Cualquier otra
    # versión anterior sigue pidiéndose por su número.
    if [ -z "${CFORGE_VERSION:-}" ] && [ "$VERSION" != "6.24.2" ]; then
      fail "la última versión que informa el servidor (${VERSION}) es anterior a las firmas: no se instala. Si de verdad quieres esa versión: CFORGE_VERSION=${VERSION}"
    fi
    # <<< transitorio
    CON_FIRMA=0
    printf '%s\n' "[C-Forge] ⚠ ADVERTENCIA: la ${VERSION} se publicó SIN FIRMA (las firmas empiezan en la 6.25.0). Solo se comprobó la suma SHA-256: eso detecta una descarga dañada, no garantiza que los archivos sean los que publicó C-Forge." >&2
  fi
  if [ "$CON_FIRMA" = "1" ] && [ "${CFORGE_SIN_FIRMA:-0}" = "1" ]; then
    printf '%s\n' "[C-Forge] ⚠ ADVERTENCIA: CFORGE_SIN_FIRMA=1. La firma NO se comprobó: nada garantiza que estos archivos sean los que publicó C-Forge." >&2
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
    if [ "${CFORGE_PRUEBA_SIN_GH:-0}" != "1" ] && tiene gh; then
      if gh attestation verify "$TMP/${PAQUETE}.tar.gz" --repo "$REPO" > "$TMP/sigstore.log" 2>&1; then
        ok "Procedencia verificada también con Sigstore (${REPO})"
      elif ! grep -qi "gh auth login\|authentication\|GH_TOKEN\|HTTP 401\|HTTP 403" "$TMP/sigstore.log"; then
        fail "la procedencia de Sigstore no corresponde a este archivo: no se instala ($(tail -1 "$TMP/sigstore.log"))"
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
    [ "$ANIMAR" = "1" ] || ok "archivos .cfv con el ícono de C-Forge"
  else
    warn "no se pudo registrar el ícono de los archivos .cfv (C-Forge funciona igual)"
  fi
fi

VERSION_TXT=$("$BIN_DIR/cforge" --version | head -1)
EN_PATH=1
case ":$PATH:" in *":$BIN_DIR:"*) ;; *) EN_PATH=0 ;; esac

if [ "$ANIMAR" != "1" ]; then
  printf "\n"
  ok "${VERSION_TXT} instalado en ${BIN_DIR}/cforge"
  [ "$EN_PATH" = "1" ] || warn "agrega ${BIN_DIR} a tu PATH:  export PATH=\"${BIN_DIR}:\$PATH\""
  printf "\n  Prueba:\n    echo 'mostrar(\"Hola, mundo\")' > hola.cfv\n    cforge hola.cfv\n\n"
  return 0
fi

# ── Final ──────────────────────────────────────────────────────────────────
FIN_MS=$(ahora_ms)
SEG=$(awk -v ms="$(( FIN_MS - INICIO_MS ))" 'BEGIN { v = sprintf("%.1f", ms / 1000); sub(/\./, ",", v); print v }')
if [ -n "${BYTES:-}" ]; then DETALLE="$(mb "$BYTES") MB · SHA-256 verificado"; else DETALLE="desde el código fuente"; fi
printf "\n  🚀 ${B}C-Forge v%s listo${N} en %s\n     ${D}%s s · %s${N}\n" "$VERSION" "${BIN_DIR}/cforge" "$SEG" "$DETALLE"
if [ "$EN_PATH" = "0" ]; then
  printf "\n  ⚠️  Agrega C-Forge a tu PATH:\n     export PATH=\"%s:\$PATH\"\n" "$BIN_DIR"
fi
printf "\n  ${D}Primeros pasos:${N} cforge init mi_app   ${D}·${N}   cforge --help\n\n"
restaurar
}

main "$@"

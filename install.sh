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
#   CFORGE_SIMPLE=1        sin animaciones ni colores (también NO_COLOR=1)
# ============================================================================
set -eu

# Todo va dentro de main(): si la descarga de este script se corta a la
# mitad, sh no ejecuta un fragmento incompleto.
main() {

REPO="VemorisSoftware/cforge"
# CFORGE_GITHUB_URL solo sirve para probar el instalador con un servidor local.
GITHUB="${CFORGE_GITHUB_URL:-https://github.com/${REPO}}"

# ── Interfaz ───────────────────────────────────────────────────────────────
# Con terminal de verdad: Forge (la mascota) animado, colores y pasos con
# indicador de progreso. Sin terminal (CI, logs) o con NO_COLOR/CFORGE_SIMPLE:
# texto simple, igual que siempre.
ANIMAR=0
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${CFORGE_SIMPLE:-0}" != "1" ] && [ "${TERM:-dumb}" != "dumb" ]; then
  ANIMAR=1
fi
E=$(printf '\033')
if [ "$ANIMAR" = "1" ]; then
  case "${COLORTERM:-}" in
    truecolor|24bit) NARANJA="${E}[38;2;255;106;50m"; F_NAR="38;2;255;106;50"; B_NAR="48;2;255;106;50"
                     F_BLA="38;2;255;255;255"; B_BLA="48;2;255;255;255"; F_OSC="38;2;24;24;24"; B_OSC="48;2;24;24;24" ;;
    *)               NARANJA="${E}[38;5;202m"; F_NAR="38;5;202"; B_NAR="48;5;202"
                     F_BLA="38;5;231"; B_BLA="48;5;231"; F_OSC="38;5;234"; B_OSC="48;5;234" ;;
  esac
  B="${E}[1m"; G="${E}[32m"; R="${E}[31m"; O="${E}[33m"; D="${E}[2m"; N="${E}[0m"
  printf '%s' "${E}[?25l"
else
  NARANJA=''; B=''; G=''; R=''; O=''; D=''; N=''
fi

restaurar() { [ "$ANIMAR" = "1" ] && printf '%s' "${E}[?25h${E}[0m"; return 0; }

info()  { if [ "$ANIMAR" = "1" ]; then printf "  ${D}%s${N}\n" "$1"; else printf "[C-Forge] %s\n" "$1"; fi; }
ok()    { if [ "$ANIMAR" = "1" ]; then printf "  ${G}✓${N} %s\n" "$1"; else printf "[C-Forge] %s\n" "$1"; fi; }
warn()  { if [ "$ANIMAR" = "1" ]; then printf "  ${O}!${N} %s\n" "$1"; else printf "[C-Forge] %s\n" "$1"; fi; }
fail()  {
  if [ "$ANIMAR" = "1" ]; then printf "\r${E}[2K  ${R}✗ %s${N}\n" "$1" >&2; else printf "[error] %s\n" "$1" >&2; fi
  restaurar; exit 1
}
tiene() { command -v "$1" >/dev/null 2>&1; }

# Forge, la mascota, en medios bloques: O naranja, W blanco, D oscuro, . vacío.
forge_rejilla() {  # igual que en c-forge.org: ojos cuadrados con la pupila arriba a la izquierda
  case "$1" in
    parpadeo) printf '%s\n' "..OOOOOOOOOOO.." ".OOOOOOOOOOOOO." "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOWWWWWOWWWWWOO" "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOOOODOOODOOOOO" "OOOOOODDDOOOOOO" "OOOOOOOOOOOOOOO" ".OOOOOOOOOOOOO." "..OOOOOOOOOOO.." "..............." ;;
    der)      printf '%s\n' "..OOOOOOOOOOO.." ".OOOOOOOOOOOOO." "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOWWWWWOWWWWWOO" "OOWWDDWOWWDDWOO" "OOWWDDWOWWDDWOO" "OOWWWWWOWWWWWOO" "OOWWWWWOWWWWWOO" "OOOOOOOOOOOOOOO" "OOOOODOOODOOOOO" "OOOOOODDDOOOOOO" "OOOOOOOOOOOOOOO" ".OOOOOOOOOOOOO." "..OOOOOOOOOOO.." "..............." ;;
    arriba)   printf '%s\n' "..OOOOOOOOOOO.." ".OOOOOOOOOOOOO." "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOWDDWWOWDDWWOO" "OOWDDWWOWDDWWOO" "OOWWWWWOWWWWWOO" "OOWWWWWOWWWWWOO" "OOWWWWWOWWWWWOO" "OOOOOOOOOOOOOOO" "OOOOODOOODOOOOO" "OOOOOODDDOOOOOO" "OOOOOOOOOOOOOOO" ".OOOOOOOOOOOOO." "..OOOOOOOOOOO.." "..............." ;;
    *)        printf '%s\n' "..OOOOOOOOOOO.." ".OOOOOOOOOOOOO." "OOOOOOOOOOOOOOO" "OOOOOOOOOOOOOOO" "OOWWWWWOWWWWWOO" "OOWDDWWOWDDWWOO" "OOWDDWWOWDDWWOO" "OOWWWWWOWWWWWOO" "OOWWWWWOWWWWWOO" "OOOOOOOOOOOOOOO" "OOOOODOOODOOOOO" "OOOOOODDDOOOOOO" "OOOOOOOOOOOOOOO" ".OOOOOOOOOOOOO." "..OOOOOOOOOOO.." "..............." ;;
  esac
}

# Dibuja a Forge (8 líneas) con un texto al lado de cada línea.
forge() {  # forge CUADRO "línea1|línea2|…|línea6"
  forge_rejilla "$1" | awk -v e="$E" -v t="$2" \
    -v fo="$F_NAR" -v bo="$B_NAR" -v fw="$F_BLA" -v bw="$B_BLA" -v fd="$F_OSC" -v bd="$B_OSC" '
    function fg(c) { return c == "O" ? fo : (c == "W" ? fw : fd) }
    function bg(c) { return c == "O" ? bo : (c == "W" ? bw : bd) }
    { fila[NR] = $0 }
    END {
      split(t, txt, "|")
      for (y = 1; y < NR; y += 2) {
        a = fila[y]; b = fila[y + 1]; s = "  "
        for (x = 1; x <= length(a); x++) {
          ca = substr(a, x, 1); cb = substr(b, x, 1)
          if (ca == "." && cb == ".") s = s " "
          else if (ca == ".") s = s e "[" fg(cb) "m▄" e "[0m"
          else if (cb == ".") s = s e "[" fg(ca) "m▀" e "[0m"
          else s = s e "[" fg(ca) ";" bg(cb) "m▀" e "[0m"
        }
        printf "%s   %s\n", s, txt[(y + 1) / 2]
      }
    }'
}

subir() { printf '%s' "${E}[${1}A"; }   # sube el cursor N líneas

# Reloj en milisegundos (GNU date con %N; si no, segundos).
ahora_ms() {
  t=$(date +%s%N 2>/dev/null)
  case "$t" in *N|"") echo $(( $(date +%s) * 1000 )) ;; *) echo $(( t / 1000000 )) ;; esac
}
INICIO_MS=$(ahora_ms)

# Columnas de la terminal (para no romper el dibujo en ventanas angostas).
COLUMNAS=$( (stty size </dev/tty) 2>/dev/null | awk '{print $2}')
[ -n "$COLUMNAS" ] || COLUMNAS=$(tput cols 2>/dev/null || echo 80)

# ── El logo se calienta ──────────────────────────────────────────────────
# "C-FORGE" en bloques: una ola de calor lo lleva del rojo oscuro al blanco
# incandescente y al final se templa en el naranja de C-Forge. Un solo awk
# dibuja todos los cuadros.
logo_forja() {
  awk -v e="$E" -v fin="$F_NAR" 'BEGIN {
    l[1] = " ######        #######  ######  ######   ######  #######"
    l[2] = "##             ##      ##    ## ##   ## ##       ##     "
    l[3] = "##      #####  #####   ##    ## ######  ##   ### #####  "
    l[4] = "##             ##      ##    ## ##   ## ##    ## ##     "
    l[5] = " ######        ##       ######  ##   ##  ######  #######"
    split("52 88 124 160 166 202", calor, " ")   # se enciende del rojo oscuro al naranja
    ancho = 57
    for (t = 0; t <= 16; t++) {
      if (t > 0) printf "%s[5A", e
      for (y = 1; y <= 5; y++) {
        s = "  "
        for (x = 1; x <= ancho; x++) {
          ch = substr(l[y], x, 1)
          if (ch != "#") { s = s " "; continue }
          if (t == 16) { s = s e "[" fin "m█"; continue }   # termina en el naranja de C-Forge
          n = int(t * 0.9 - x / 9 + (y % 2) * 0.3)
          if (n < 1) n = 1; if (n > 6) n = 6
          s = s e "[38;5;" calor[n] "m█"
        }
        printf "%s%s[0m\n", s, e
      }
      fflush()
      if (t < 16) system("sleep 0.03")
    }
  }'
}

# ── Barra de descarga de metal fundido ───────────────────────────────────
# barra PORCENTAJE(0-100 o -1 si no se sabe) CUADRO TEXTO
barra() {
  awk -v e="$E" -v p="$1" -v k="$2" -v txt="$3" -v cols="$COLUMNAS" 'BEGIN {
    w = cols - 48; if (w > 30) w = 30; if (w < 10) w = 10
    split("124 160 196 202 202 208 208 214 214 220", g, " ")
    split("✦ ✧ · ✧", chispa, " ")
    s = "  " e "[38;5;208m⚒" e "[0m  "
    if (p < 0) {                       # sin tamaño: una veta caliente que corre
      pos = k % (w + 6) - 3
      for (x = 0; x < w; x++) {
        d = x - pos; if (d < 0) d = -d
        if (d <= 2) s = s e "[38;5;" (d == 0 ? 231 : 208) "m━"
        else s = s e "[38;5;238m─"
      }
    } else {
      lleno = int(p * w / 100)
      for (x = 0; x < w; x++) {
        if (x < lleno) s = s e "[38;5;" g[int(x * 10 / w) + 1] "m━"
        else if (x == lleno && p < 100) s = s e "[38;5;231m╸"
        else s = s e "[38;5;238m─"
      }
    }
    s = s e "[0m"
    if (p >= 0 && p < 100) s = s " " e "[38;5;220m" chispa[k % 4 + 1] e "[0m"
    else s = s "  "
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
    elif [ "$COLUMNAS" -ge 66 ]; then
      barra -1 "$k" "${D}$(mb "$actual") MB · ${vel} MB/s${N}"
    else
      barra -1 "$k" "${D}$(mb "$actual") MB${N}"
    fi
    k=$((k + 1)); sleep 0.08
  done
  if wait "$pid"; then
    BYTES=$(wc -c < "$2" | tr -d ' ')
    barra 100 0 "100%  ${D}$(mb "$BYTES") MB${N}"
    printf "\r${E}[2K  ${G}✓${N} Descargado %s ${D}(%s MB)${N}\n" "$3" "$(mb "$BYTES")"
    return 0
  fi
  printf "\r${E}[2K  ${R}✗${N} Descargando %s\n" "$3"
  return 1
}

# Escribe un texto letra por letra, como si alguien lo tecleara.
teclear() {
  awk -v t="$1" 'BEGIN { for (i = 1; i <= length(t); i++) { printf "%s", substr(t, i, 1); fflush(); system("sleep 0.012") } }'
}

# Ejecuta un paso largo con un indicador animado; al terminar deja ✓ o ✗.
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
    # Forge golpea el yunque: el martillo sube, baja y saltan chispas.
    case $((i % 6)) in
      0) c="${NARANJA}⚒${N}   ";;
      1) c="${NARANJA}⚒${N}${E}[38;5;220m·${N}  ";;
      2) c="${NARANJA}⚒${N}${E}[38;5;231m✦${E}[38;5;220m·${N} ";;
      3) c="${NARANJA}⚒${N} ${E}[38;5;220m✧✦${N}";;
      4) c="${NARANJA}⚒${N}  ${E}[38;5;214m✧${N}";;
      *) c="${NARANJA}⚒${N}   ";;
    esac
    printf "\r${E}[2K  %s %s" "$c" "$msg"
    i=$((i + 1)); sleep 0.08
  done
  if wait "$pid"; then
    printf "\r${E}[2K  ${G}✓${N} %s\n" "$hecho"; return 0
  fi
  printf "\r${E}[2K  ${R}✗${N} %s\n" "$msg"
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
  printf '\n'
  if [ "$COLUMNAS" -ge 62 ]; then
    logo_forja
    printf "\n  ${B}v${VERSION}${N} ${D}· Instalador oficial · ${SISTEMA} ${ARCH} · c-forge.org${N}\n\n"
  else
    printf "  ${B}${NARANJA}C-Forge${N} ${B}v${VERSION}${N}\n  ${D}${SISTEMA} ${ARCH} · c-forge.org${N}\n\n"
  fi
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
  paso "Forjando cforge con la semilla (C-Forge se compila a sí mismo)" "cforge forjado desde el código fuente" compilar \
    || fail "la compilación falló"
else
  fail "no hay binario para ${OS} ${ARCH}"
fi

# ── Instalar ───────────────────────────────────────────────────────────────
instalar() {
  $SUDO mkdir -p "$BIN_DIR" "$LIB_DIR"
  $SUDO rm -rf "$LIB_DIR/stdlib"
  $SUDO cp -R "$ORIGEN/stdlib" "$LIB_DIR/stdlib"
  $SUDO cp "$ORIGEN/cforge" "$BIN_DIR/cforge"
  $SUDO chmod 755 "$BIN_DIR/cforge"
  $SUDO ln -sf cforge "$BIN_DIR/c-forge"
  if [ "$OS" = "Darwin" ]; then
    # Quita la cuarentena de Gatekeeper del binario descargado.
    $SUDO xattr -d com.apple.quarantine "$BIN_DIR/cforge" 2>/dev/null || true
  fi
}
paso "Forjando en ${BIN_DIR}" "Instalado en ${BIN_DIR}" instalar || fail "no se pudo instalar en ${BIN_DIR}"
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

# ── Final: Forge celebra y corre el primer programa ───────────────────────
FIN_MS=$(ahora_ms)
SEG=$(awk -v ms="$(( FIN_MS - INICIO_MS ))" 'BEGIN { v = sprintf("%.1f", ms / 1000); sub(/\./, ",", v); print v }')
T2="||${B}${NARANJA}¡C-Forge está listo!${N}|${D}${VERSION_TXT}${N}|${D}${BIN_DIR}/cforge${N}|||"
printf '\n'
forge normal "$T2"; sleep 0.25
for cuadro in der normal parpadeo normal; do
  subir 8; forge "$cuadro" "$T2"; sleep 0.15
done
printf '\n'

# El primer programa, en vivo, con el cforge recién instalado.
printf 'mostrar("Hola, mundo")\n' > "$TMP/hola.cfv"
SALIDA=$(cd "$TMP" && "$BIN_DIR/cforge" hola.cfv 2>/dev/null || true)
if [ "$SALIDA" = "Hola, mundo" ]; then
  printf "  ${NARANJA}❯${N} "; teclear "echo 'mostrar(\"Hola, mundo\")' > hola.cfv"; printf '\n'
  printf "  ${NARANJA}❯${N} "; teclear "cforge hola.cfv"; printf '\n'
  sleep 0.1
  printf "  ${B}%s${N}\n\n" "$SALIDA"
else
  printf "  ${D}Empieza así:${N}\n"
  printf "    ${NARANJA}❯${N} echo 'mostrar(\"Hola, mundo\")' > hola.cfv\n"
  printf "    ${NARANJA}❯${N} cforge hola.cfv\n\n"
fi

if [ -n "${BYTES:-}" ]; then
  printf "  ${D}Forjado en %s s · %s MB · SHA-256 ✓${N}\n" "$SEG" "$(mb "$BYTES")"
else
  printf "  ${D}Forjado en %s s desde el código fuente${N}\n" "$SEG"
fi
if [ "$EN_PATH" = "0" ]; then
  printf "\n  ${O}!${N} Agrega C-Forge a tu PATH:\n"
  printf "    ${B}export PATH=\"%s:\$PATH\"${N}\n" "$BIN_DIR"
fi
printf "\n  ${D}Crea un proyecto:${N} ${B}cforge init mi_app${N}   ${D}Ayuda:${N} ${B}cforge --help${N}\n\n"
restaurar
}

main "$@"

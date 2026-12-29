#!/bin/sh
# tests/instalar/series.sh
# install.sh frente a una «última versión» que abre una serie nueva (su
# latest.json trae «actual»). Con paquetes reales y firmados, bajados de
# GitHub, y un servidor de prueba: la 6.29.1 hace de versión nueva y la
# 6.28.4 de última de la serie anterior.
#   - sin nada instalado: instala la nueva;
#   - con una serie anterior instalada y sin terminal: avisa y deja la última
#     de la serie anterior;
#   - con CFORGE_VERSION: instala la que se pide, sin preguntar;
#   - latest.json sin «actual»: como siempre;
#   - latest.json dañado, o que no coincide con la última versión: no cambia nada.
# Linux y macOS.
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
. "$RAIZ/tests/limite.sh"
NUEVA=6.29.1; SERIE=6.28.4; VIEJA=6.28.3
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) P=linux-x64 ;;
  Linux-aarch64|Linux-arm64) P=linux-arm64 ;;
  Darwin-arm64) P=macos-arm64 ;;
  Darwin-x86_64) P=macos-x64 ;;
  *) echo "  · instalar/series: sin paquete para $(uname -s)-$(uname -m), omitido"; exit 0 ;;
esac
T=$(mktemp -d /tmp/cforge-prueba-instalar.XXXXXX)
mkdir -p "$T/srv/releases/latest/download"
for v in $NUEVA $SERIE $VIEJA; do
  mkdir -p "$RAIZ/.cache-pruebas/v$v" "$T/srv/releases/download/v$v"
  for f in SHA256SUMS SHA256SUMS.sig "cforge-$v-$P.tar.gz"; do
    [ -s "$RAIZ/.cache-pruebas/v$v/$f" ] || limite 180 curl -fsSL --retry 3 -o "$RAIZ/.cache-pruebas/v$v/$f" "https://github.com/VemorisSoftware/cforge/releases/download/v$v/$f" \
      || { echo "  ✗ instalar/series: no se pudo bajar $f de la $v"; rm -rf "$T"; exit 1; }
    cp "$RAIZ/.cache-pruebas/v$v/$f" "$T/srv/releases/download/v$v/"
  done
done
# El servidor de prueba: /releases/latest redirige a la etiqueta de la última
# versión, como GitHub; lo demás son archivos.
cat > "$T/servidor.py" <<'PY'
import http.server, sys, os
RAIZ, ULTIMA = sys.argv[2], sys.argv[3]
class M(http.server.SimpleHTTPRequestHandler):
    def __init__(self, *a, **k): super().__init__(*a, directory=RAIZ, **k)
    def log_message(self, *a): pass
    def responder(self, cuerpo):
        if self.path == '/releases/latest':
            self.send_response(302); self.send_header('Location', '/releases/tag/v' + ULTIMA); self.end_headers(); return True
        if self.path.startswith('/releases/tag/'):
            self.send_response(200); self.send_header('Content-Length', '0'); self.end_headers(); return True
        return False
    def do_HEAD(self):
        if not self.responder(False): super().do_HEAD()
    def do_GET(self):
        if not self.responder(True): super().do_GET()
http.server.ThreadingHTTPServer(('127.0.0.1', int(sys.argv[1])), M).serve_forever()
PY
PUERTO=$((22000 + $$ % 2000))
python3 "$T/servidor.py" "$PUERTO" "$T/srv" "$NUEVA" > "$T/srv.log" 2>&1 &
SRV=$!
trap 'kill $SRV 2>/dev/null; rm -rf "$T"' EXIT
i=0; while ! curl -fs "http://127.0.0.1:$PUERTO/releases/tag/x" >/dev/null 2>&1; do i=$((i + 1)); [ $i -gt 50 ] && { echo "  ✗ instalar/series: el servidor de prueba no arrancó"; exit 1; }; sleep 0.1; done
export CFORGE_GITHUB_URL="http://127.0.0.1:$PUERTO" NO_PROXY=127.0.0.1 no_proxy=127.0.0.1
export HOME="$T/casa" CFORGE_SIN_ICONOS=1 CFORGE_SIN_TERMINAL=1
mkdir -p "$HOME"
unset CFORGE_STDLIB CFORGE_HOME CFORGE_VERSION
LJ="$T/srv/releases/latest/download/latest.json"
con_actual() { python3 "$RAIZ/herramientas/publicar/latest_json.py" nuevo "$1" 2026-12-27T10:00:00Z --anterior "$SERIE" --fecha-anterior 2026-12-01T00:00:00Z > "$LJ"; }
fallas=0
mal() { echo "  ✗ instalar/series: $1"; fallas=$((fallas + 1)); }
bien() { echo "  ✓ instalar/series: $1"; }
tiene() { "$1/bin/cforge" --version 2>/dev/null | sed -n '1s/^C-Forge \([0-9][0-9.]*\).*/\1/p'; }
instalar() { # prefijo [VAR=valor…]
  pre=$1; shift
  salida=$(limite 300 env CFORGE_PREFIX="$pre" "$@" sh "$RAIZ/install.sh" 2>&1 < /dev/null); codigo=$?
}

# 1. sin nada instalado: la nueva
con_actual "$NUEVA"
instalar "$T/a"
[ $codigo = 0 ] && [ "$(tiene "$T/a")" = "$NUEVA" ] && bien "sin nada instalado: instala la $NUEVA" || mal "sin nada instalado (código $codigo, quedó «$(tiene "$T/a")»): $salida"

# 2. con la serie anterior instalada y sin terminal: avisa y deja la última de esa serie
instalar "$T/b" CFORGE_VERSION=$VIEJA
[ "$(tiene "$T/b")" = "$VIEJA" ] || mal "no se pudo preparar la $VIEJA: $salida"
instalar "$T/b"
[ $codigo = 0 ] && [ "$(tiene "$T/b")" = "$SERIE" ] && echo "$salida" | grep -q "abre una serie nueva" && echo "$salida" | grep -q "cforge migrar --revisar" && echo "$salida" | grep -q "CFORGE_VERSION=$NUEVA" \
  && bien "con la $VIEJA instalada y sin terminal: avisa y queda en la $SERIE" || mal "serie anterior sin terminal (código $codigo, quedó «$(tiene "$T/b")»): $salida"

# 3. pedida con CFORGE_VERSION: se instala, sin preguntar
instalar "$T/b" CFORGE_VERSION=$NUEVA
[ $codigo = 0 ] && [ "$(tiene "$T/b")" = "$NUEVA" ] && ! echo "$salida" | grep -q "abre una serie nueva" && bien "con CFORGE_VERSION=$NUEVA: instala esa" || mal "con CFORGE_VERSION (código $codigo, quedó «$(tiene "$T/b")»): $salida"

# 4. latest.json sin «actual» (la última versión continúa la serie): como siempre
instalar "$T/c" CFORGE_VERSION=$VIEJA
printf '{\n  "version": "%s",\n  "released_at": "x",\n  "manifest": "x"\n}\n' "$NUEVA" > "$LJ"
instalar "$T/c"
[ $codigo = 0 ] && [ "$(tiene "$T/c")" = "$NUEVA" ] && ! echo "$salida" | grep -q "abre una serie nueva" && bien "latest.json sin «actual»: instala la última, como siempre" || mal "sin «actual» (código $codigo, quedó «$(tiene "$T/c")»): $salida"

# 5. latest.json dañado, ausente o que no coincide: no se cambia de serie
n=0
for caso in roto ausente otra_version actual_sin_version serie_mayor; do
  instalar "$T/d-$caso" CFORGE_VERSION=$VIEJA
  case $caso in
    roto) printf 'esto no es json' > "$LJ" ;;
    ausente) rm -f "$LJ" ;;
    otra_version) con_actual 99.0.0 ;;
    actual_sin_version) printf '{"version": "%s", "actual": {"aviso_es": "a"}}\n' "$SERIE" > "$LJ" ;;
    serie_mayor) printf '{"version": "99.1.0", "actual": {"version": "%s"}}\n' "$NUEVA" > "$LJ" ;;
  esac
  instalar "$T/d-$caso"
  if [ $codigo != 0 ] && [ "$(tiene "$T/d-$caso")" = "$VIEJA" ] && echo "$salida" | grep -q "No se cambió nada"; then n=$((n + 1)); else mal "latest.json $caso (código $codigo, quedó «$(tiene "$T/d-$caso")»): $salida"; fi
done
[ $n = 5 ] && bien "latest.json dañado, ausente o que no coincide (5 formas): no cambia nada"
[ $fallas = 0 ] || exit 1

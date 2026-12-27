#!/bin/sh
# Los actualizadores ya publicados (6.26 a 6.29.1) frente a un latest.json
# con el campo «actual» (una versión nueva que no continúa la serie): tienen
# que ignorarlo y quedar en la versión de «version», la última 6.29.
# Usa los binarios reales, bajados de GitHub, contra un servidor de prueba.
# Uso: sh tests/actualizar/series.sh [versión…]
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
. "$RAIZ/tests/limite.sh"
ULTIMA=${CFORGE_SERIE_ULTIMA:-6.29.1}
[ $# -gt 0 ] || set -- 6.26.0 6.26.2 6.27.0 6.27.3 6.28.0 6.28.3 6.28.4 6.29.0 6.29.1
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) P=linux-x64 ;;
  Linux-aarch64|Linux-arm64) P=linux-arm64 ;;
  Darwin-arm64) P=macos-arm64 ;;
  Darwin-x86_64) P=macos-x64 ;;
  *) echo "  · series: sin paquete para $(uname -s)-$(uname -m), omitido"; exit 0 ;;
esac
bajar() { # versión archivo
  mkdir -p "$RAIZ/.cache-pruebas/v$1"
  [ -s "$RAIZ/.cache-pruebas/v$1/$2" ] || limite 180 curl -fsSL --retry 3 -o "$RAIZ/.cache-pruebas/v$1/$2" "https://github.com/VemorisSoftware/cforge/releases/download/v$1/$2"
}
T=$(mktemp -d /tmp/cforge-prueba-series.XXXXXX)
D="$T/srv/releases/download/v$ULTIMA"
mkdir -p "$D" "$T/srv/releases/latest/download"
for f in SHA256SUMS SHA256SUMS.sig "cforge-$ULTIMA-$P.tar.gz"; do
  bajar "$ULTIMA" "$f" || { echo "  ✗ series: no se pudo bajar $f de la $ULTIMA"; exit 1; }
  cp "$RAIZ/.cache-pruebas/v$ULTIMA/$f" "$D/"
done
printf '{"version": "%s", "actual": {"version": "99.0.0", "aviso_es": "AVISO DE PRUEBA", "aviso_en": "TEST NOTICE"}}\n' "$ULTIMA" > "$T/srv/releases/latest/download/latest.json"
PUERTO=$((20000 + $$ % 2000))
python3 -m http.server "$PUERTO" --bind 127.0.0.1 --directory "$T/srv" > "$T/srv.log" 2>&1 &
SRV=$!
trap 'kill $SRV 2>/dev/null; rm -rf "$T"' EXIT
i=0; while ! curl -fs "http://127.0.0.1:$PUERTO/releases/latest/download/latest.json" >/dev/null 2>&1; do i=$((i + 1)); [ $i -gt 50 ] && { echo "  ✗ series: el servidor de prueba no arrancó"; exit 1; }; sleep 0.1; done
export CFORGE_GITHUB_URL="http://127.0.0.1:$PUERTO" NO_PROXY=127.0.0.1 no_proxy=127.0.0.1
export HOME="$T/casa" XDG_DATA_HOME="$T/casa/.local/share" TMPDIR="$T/tmp"
mkdir -p "$TMPDIR" "$HOME"
unset CFORGE_STDLIB CFORGE_HOME
fallas=0
for v in "$@"; do
  bajar "$v" "cforge-$v-$P.tar.gz" || { echo "  ✗ series: no se pudo bajar la $v"; fallas=$((fallas + 1)); continue; }
  rm -rf "$T/x" "$T/pre"; mkdir -p "$T/x" "$T/pre/bin" "$T/pre/lib/cforge"
  tar -xzf "$RAIZ/.cache-pruebas/v$v/cforge-$v-$P.tar.gz" -C "$T/x"
  bin=$(find "$T/x" -type f -name cforge | head -1); std=$(find "$T/x" -type d -name stdlib | head -1)
  cp "$bin" "$T/pre/bin/cforge"; cp -R "$std" "$T/pre/lib/cforge/stdlib"; ln -sf cforge "$T/pre/bin/c-forge"
  salida=$(limite 300 "$T/pre/bin/cforge" actualizar 2>&1); c=$?
  queda=$("$T/pre/bin/cforge" --version | sed -n 's/^C-Forge \([0-9][0-9.]*\).*/\1/p')
  if [ $c = 0 ] && [ "$queda" = "$ULTIMA" ] && ! echo "$salida" | grep -q "99.0.0"; then echo "  ✓ series: la $v queda en la $ULTIMA y no mira «actual»"
  else echo "  ✗ series: la $v (código $c, quedó en «$queda»): $salida"; fallas=$((fallas + 1)); fi
done
[ $fallas = 0 ] || exit 1

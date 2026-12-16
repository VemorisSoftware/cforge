#!/bin/sh
# tests/instalar/actualizar.sh PAQUETE.tar.gz VERSION [ANTERIOR]
# Instala la versión publicada ANTERIOR (por defecto, la Latest de GitHub)
# con install.sh en /usr/local, la ejecuta y después instala encima el
# PAQUETE nuevo con el mismo install.sh (servidor local). Comprueba que el
# binario nuevo arranque, tenga la versión esperada y, en macOS, una firma
# válida. Linux y macOS.
set -eu
PAQUETE=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
VERSION=$2
ANTERIOR=${3:-}
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
export CFORGE_SIN_ICONOS=1
if [ -z "$ANTERIOR" ]; then
  ANTERIOR=$(curl -fsSLI -o /dev/null -w '%{url_effective}' https://github.com/VemorisSoftware/cforge/releases/latest | sed -n 's#.*/tag/v\{0,1\}\([0-9][0-9.]*\)$#\1#p')
fi
[ -n "$ANTERIOR" ] || { echo "no se pudo saber la versión anterior"; exit 1; }
BIN=/usr/local/bin/cforge

# 1. la versión anterior publicada, instalada y ejecutada
CFORGE_VERSION=$ANTERIOR sh "$RAIZ/install.sh"
"$BIN" --version
"$BIN" --version | grep -q "^C-Forge $ANTERIOR " || { echo "no quedó instalada la $ANTERIOR"; exit 1; }

# 2. la versión nueva encima, con el install.sh de este commit
T=$(mktemp -d)
N=$(basename "$PAQUETE" .tar.gz)
mkdir -p "$T/srv/releases/download/v$VERSION"
cp "$PAQUETE" "$T/srv/releases/download/v$VERSION/"
(cd "$T/srv/releases/download/v$VERSION" && { sha256sum "$N.tar.gz" 2>/dev/null || shasum -a 256 "$N.tar.gz"; } > SHA256SUMS)
PUERTO=$((20000 + $$ % 20000))
python3 -m http.server "$PUERTO" --bind 127.0.0.1 --directory "$T/srv" >/dev/null 2>&1 &
SERVIDOR=$!
trap 'kill $SERVIDOR 2>/dev/null; rm -rf "$T"' EXIT
i=0; while ! curl -fs "http://127.0.0.1:$PUERTO/" >/dev/null 2>&1; do i=$((i + 1)); [ $i -gt 300 ] && { echo "el servidor local no respondió en 30 s"; exit 1; }; sleep 0.1; done
# (el paquete de esta prueba se acaba de compilar: no lleva la firma de una
# versión publicada. La firma se prueba en .github/workflows/ensayo-firma.yml)
CFORGE_SIN_FIRMA=1 CFORGE_GITHUB_URL="http://127.0.0.1:$PUERTO" CFORGE_VERSION=$VERSION sh "$RAIZ/install.sh"
"$BIN" --version
"$BIN" --version | grep -q "^C-Forge $VERSION " || { echo "el binario nuevo no es la $VERSION"; exit 1; }
# Apple Silicon: firma válida (en Intel el binario va sin firma)
if [ "$(uname -s)" = Darwin ] && [ "$(uname -m)" = arm64 ]; then codesign -v "$BIN"; fi
if ls /usr/local/bin/.cforge.nuevo.* >/dev/null 2>&1; then echo "quedó un archivo temporal del instalador"; exit 1; fi
echo "✓ $(uname -s) $(uname -m): actualizar de $ANTERIOR a $VERSION con install.sh — el binario nuevo arranca"

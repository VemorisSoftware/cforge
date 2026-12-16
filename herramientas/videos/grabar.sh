#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Graba la terminal real de C-Forge para los videos:
#   sh herramientas/videos/grabar.sh [ruta de cforge]
# Con VHS (vhs) deja saludo.gif y saludo.mp4; sin VHS, con asciinema,
# saludo.cast. Usa el cforge indicado (o el del PATH), sin animaciones.
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd)
CFORGE=${1:-$(command -v cforge || true)}
[ -n "$CFORGE" ] && [ -x "$CFORGE" ] || { echo "falta cforge (pásalo como argumento o ponlo en el PATH)"; exit 1; }
BIN=$(mktemp -d)
ln -s "$(cd "$(dirname "$CFORGE")" && pwd)/$(basename "$CFORGE")" "$BIN/cforge"
GRABAR_DIR=$(mktemp -d)
export PATH="$BIN:$PATH" GRABAR_DIR
echo "cforge: $("$BIN/cforge" --version)"
if command -v vhs >/dev/null 2>&1; then
    (cd "$AQUI" && vhs saludo.tape)
    echo "✓ $AQUI/saludo.gif y saludo.mp4"
elif command -v asciinema >/dev/null 2>&1; then
    asciinema rec --overwrite -c "sh -c 'cd \"$GRABAR_DIR\" && for c in \"cforge nuevo saludo\" \"cd saludo\" \"cforge build principal.cfv --release -o saludo\" \"./saludo\"; do printf \"\\$ %s\\n\" \"\$c\"; eval \"\$c\"; sleep 1; done'" "$AQUI/saludo.cast"
    echo "✓ $AQUI/saludo.cast"
else
    echo "instala vhs (recomendado) o asciinema"; exit 1
fi
rm -rf "$BIN" "$GRABAR_DIR"

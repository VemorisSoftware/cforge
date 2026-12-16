#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# herramientas/videos/interop/grabar.sh [cforge] — prepara la demo y graba
# la terminal real: con VHS deja interop.gif e interop.mp4; sin VHS, con
# asciinema, interop.cast; con --sin-grabar solo la corre (CI).
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd)
SIN_GRABAR=0
[ "${1:-}" = "--sin-grabar" ] && { SIN_GRABAR=1; shift; }
CFORGE=${1:-$(command -v cforge || true)}
[ -n "$CFORGE" ] && [ -x "$CFORGE" ] || { echo "falta cforge (pásalo como argumento o ponlo en el PATH)"; exit 1; }
CFORGE=$(cd "$(dirname "$CFORGE")" && pwd)/$(basename "$CFORGE")
export DEMO_DIR=${DEMO_DIR:-$(mktemp -d)}
sh "$AQUI/preparar.sh" "$CFORGE"
if [ "$SIN_GRABAR" = 1 ]; then sh "$AQUI/ejecutar.sh" "$CFORGE"; exit 0; fi
BIN=$(mktemp -d)
ln -s "$CFORGE" "$BIN/cforge"
export PATH="$BIN:$PATH" CFORGE_INTEROP="$DEMO_DIR/interop" DOTNET_ROOT="$(cat "$DEMO_DIR/dotnet_root")"
echo "cforge: $("$BIN/cforge" --version)"
if command -v vhs >/dev/null 2>&1; then
    (cd "$AQUI" && vhs demo.tape)
    echo "✓ $AQUI/interop.gif y interop.mp4"
elif command -v asciinema >/dev/null 2>&1; then
    asciinema rec --overwrite -c "sh '$AQUI/ejecutar.sh' '$CFORGE'" "$AQUI/interop.cast"
    echo "✓ $AQUI/interop.cast"
else
    echo "instala vhs (recomendado: brew install vhs) o asciinema"; exit 1
fi
rm -rf "$BIN"

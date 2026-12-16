#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# herramientas/videos/interop/ejecutar.sh [cforge] — corre la demo ya
# preparada (preparar.sh): el programa nativo y el de npm, con la salida real.
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd)
CFORGE=${1:-$(command -v cforge || true)}
CFORGE=$(cd "$(dirname "$CFORGE")" && pwd)/$(basename "$CFORGE")
OUT=$(cd "${DEMO_DIR:-$AQUI/salida}" && pwd)
export CFORGE_INTEROP="$OUT/interop" DOTNET_ROOT="$(cat "$OUT/dotnet_root")"
cd "$OUT"
"$CFORGE" build demo.cfv -o demo >/dev/null
./demo
"$CFORGE" build npm/npm.cfv --target wasm -o npm/npm >/dev/null
node npm/npm.mjs

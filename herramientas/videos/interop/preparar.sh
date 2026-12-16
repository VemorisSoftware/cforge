#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# herramientas/videos/interop/preparar.sh [cforge] — compila las partes de
# la demo (C, C++ con plantilla, Rust con genéricos, Java, C# y un paquete
# de npm) en $DEMO_DIR (por defecto ./salida). Pensado para un Mac con Apple
# Silicon; también corre en Linux. Necesita cc, clang++, cargo, javac,
# dotnet, node y npm.
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd)
CFORGE=${1:-$(command -v cforge || true)}
[ -n "$CFORGE" ] && [ -x "$CFORGE" ] || { echo "falta cforge (pásalo como argumento o ponlo en el PATH)"; exit 1; }
CFORGE=$(cd "$(dirname "$CFORGE")" && pwd)/$(basename "$CFORGE")
OUT=${DEMO_DIR:-$AQUI/salida}
mkdir -p "$OUT"
OUT=$(cd "$OUT" && pwd)
export CFORGE_INTEROP="$OUT/interop"
for h in cc clang++ cargo javac dotnet node npm; do
    [ "${DEMO_SIN:-}" = "$h" ] || command -v "$h" >/dev/null 2>&1 || { echo "falta $h"; exit 1; }
done
cd "$AQUI"
echo "· C: libgeometria"
case "$(uname -s)" in
  Darwin) EXT=dylib; cc -O2 -dynamiclib -o "$OUT/libgeometria.dylib" c/geometria.c ;;
  *) EXT=so; cc -O2 -shared -fPIC -o "$OUT/libgeometria.so" c/geometria.c -lm ;;
esac
# extern con la ruta de la biblioteca (en macOS, SIP borra DYLD_LIBRARY_PATH)
sed "s|extern \"geometria\"|extern \"$OUT/libgeometria.$EXT\"|" demo.cfv > "$OUT/demo.cfv"
echo "· C++: Caja<double> y Caja<std::string>"
cp cpp/figuras.hpp.txt "$OUT/figuras.hpp"
"$CFORGE" bindgen "$OUT/figuras.hpp" --instancias "Caja<double>; Caja<std::string>" | head -1
echo "· Rust: Pila<i64> con el trait Contenedor<T>"
"$CFORGE" bindgen rust:rust/pila --instancias "Pila<i64>" | head -1
echo "· Java"
mkdir -p "$OUT/java"
javac -d "$OUT/java" java/Saludo.java
if [ "${DEMO_SIN:-}" != dotnet ]; then
echo "· C#"
DOTNET=$(command -v dotnet)
BASE=$(dirname "$(readlink -f "$DOTNET" 2>/dev/null || echo "$DOTNET")")
SDK=$(ls -d "$BASE"/sdk/*/ | sort -V | tail -1)
RT=$(ls -d "$BASE"/shared/Microsoft.NETCore.App/*/ | sort -V | tail -1)
mkdir -p "$OUT/csharp/bin"
"$DOTNET" "$SDK/Roslyn/bincore/csc.dll" -nologo -target:library -nostdlib -out:"$OUT/csharp/bin/Calc.dll" \
    -r:"$RT/System.Runtime.dll" -r:"$RT/System.Runtime.InteropServices.dll" -r:"$RT/System.Private.CoreLib.dll" csharp/Calc.cs >/dev/null
echo "$BASE" > "$OUT/dotnet_root"
fi
echo "· npm: lodash"
mkdir -p "$OUT/npm"
cp npm/package.json npm/npm.cfv "$OUT/npm/"
(cd "$OUT/npm" && npm install --silent --no-audit --no-fund >/dev/null)
echo "✓ listo en $OUT"

#!/bin/sh
# tests/ffi/prueba.sh [CFORGE] — compila structs.c como biblioteca compartida
# con el compilador de C del sistema y corre prueba.cfv (structs de C por
# valor, float y variádicas). Opcionales: CC, CFORGE_TARGET (p. ej.
# linux-riscv64) y QEMU (cómo ejecutar el programa, p. ej. "qemu-riscv64 -L
# /usr/riscv64-linux-gnu").
set -e
C=$(cd "$(dirname "${1:-./cforge}")" && pwd)/$(basename "${1:-./cforge}")
D=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d)
CC=${CC:-cc}
sistema=$(uname -s)
[ -n "${CFORGE_TARGET:-}" ] && sistema=Linux
case "$sistema" in
  Darwin) $CC -O1 -dynamiclib -o "$T/libstructs.dylib" "$D/structs.c" ;;
  MINGW*|MSYS*|CYGWIN*|Windows_NT) $CC -O1 -shared -o "$T/structs.dll" "$D/structs.c" ;;
  *) $CC -O1 -shared -fPIC -o "$T/libstructs.so" "$D/structs.c" ;;
esac
cp "$D/fallo.cfv" "$T/fallo.cfv"
if [ -n "${CFORGE_TARGET:-}" ]; then
  "$C" build "$D/prueba.cfv" --target "$CFORGE_TARGET" -o "$T/prueba" >/dev/null
  (cd "$T" && "$C" build fallo.cfv --target "$CFORGE_TARGET" -o fallo >/dev/null)
else
  "$C" build "$D/prueba.cfv" -o "$T/prueba" >/dev/null
  (cd "$T" && "$C" build fallo.cfv -o fallo >/dev/null)
fi
cd "$T"
programa=./prueba
fallo=./fallo
[ -f prueba.exe ] && programa=./prueba.exe
[ -f fallo.exe ] && fallo=./fallo.exe
if [ -n "${QEMU:-}" ]; then
  salida=$($QEMU -E LD_LIBRARY_PATH="$T" $programa 2>&1) || true
  salida_fallo=$($QEMU -E LD_LIBRARY_PATH="$T" $fallo 2>&1) || true
else
  salida=$(LD_LIBRARY_PATH="$T" DYLD_LIBRARY_PATH="$T" PATH="$T:$PATH" $programa 2>&1) || true
  salida_fallo=$(LD_LIBRARY_PATH="$T" DYLD_LIBRARY_PATH="$T" PATH="$T:$PATH" $fallo 2>&1) || true
fi
echo "$salida"
cd /
rm -rf "$T"
echo "$salida" | grep -q '^\[OK\]'
# Fallo de memoria dentro de C: mensaje, y la pila de C-Forge que la llamó.
if echo "$salida_fallo" | grep -q "dentro de una función de C (extern)" \
   && echo "$salida_fallo" | grep -q "en leer (fallo.cfv:6)" \
   && echo "$salida_fallo" | grep -q "en principal (fallo.cfv:10)" \
   && echo "$salida_fallo" | grep -q "en <principal> (fallo.cfv:13)" \
   && ! echo "$salida_fallo" | grep -q "no se llega"; then
  echo "[OK] fallo dentro de C: mensaje y pila de llamadas de C-Forge"
else
  echo "$salida_fallo"
  echo "✗ fallo dentro de C: se esperaba el mensaje y la pila (leer, principal, <principal>)"
  exit 1
fi

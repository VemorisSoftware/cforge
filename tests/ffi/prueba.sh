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
cp "$D/hilos.cfv" "$T/hilos.cfv"
if [ -n "${CFORGE_TARGET:-}" ]; then
  "$C" build "$D/prueba.cfv" --target "$CFORGE_TARGET" -o "$T/prueba" >/dev/null
  (cd "$T" && "$C" build fallo.cfv --target "$CFORGE_TARGET" -o fallo >/dev/null)
else
  "$C" build "$D/prueba.cfv" -o "$T/prueba" >/dev/null
  (cd "$T" && "$C" build fallo.cfv -o fallo >/dev/null)
fi
# Hilos y funciones de C a la vez (no en Windows: usa libc), con el
# recolector en estrés: el marco "dentro de C" no puede pisar al asignador.
hilos_ok=omitido
case "$sistema" in
  MINGW*|MSYS*|CYGWIN*|Windows_NT) ;;
  *)
    if [ -n "${CFORGE_TARGET:-}" ]; then
      (cd "$T" && "$C" build hilos.cfv --target "$CFORGE_TARGET" -o hilos >/dev/null)
    else
      (cd "$T" && "$C" build hilos.cfv -o hilos >/dev/null)
    fi
    hilos_ok=si
    for vuelta in 1 2 3; do
      if [ -n "${QEMU:-}" ]; then
        r=$(cd "$T" && $QEMU -E CFORGE_GC_ESTRES=1 ./hilos 2>&1 | tail -1) || true
      else
        r=$(cd "$T" && CFORGE_GC_ESTRES=1 ./hilos 2>&1 | tail -1) || true
      fi
      [ "$r" = "180450" ] || {
        hilos_ok="no ($r)"
        echo "── salida completa (vuelta $vuelta) ──"
        if [ -n "${QEMU:-}" ]; then (cd "$T" && $QEMU -E CFORGE_GC_ESTRES=1 ./hilos 2>&1 | tail -30) || true
        else (cd "$T" && CFORGE_GC_ESTRES=1 ./hilos 2>&1 | tail -30) || true; (cd "$T" && ./hilos 2>&1 | tail -5; echo "sin estrés: código $?") || true; fi
        break
      }
    done ;;
esac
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
# Callbacks de C (c_callback): donde el compilador los tiene (x86-64).
cp "$D/callback.cfv" "$T/callback.cfv"
if [ -n "${CFORGE_TARGET:-}" ]; then r_cb=$("$C" build callback.cfv --target "$CFORGE_TARGET" -o callback 2>&1) || true
else r_cb=$("$C" build callback.cfv -o callback 2>&1) || true; fi
callback_ok=si
if echo "$r_cb" | grep -q "c_callback: por ahora solo en x86-64"; then
  callback_ok=omitido
else
  cb=./callback; [ -f callback.exe ] && cb=./callback.exe
  for entorno in "" "CFORGE_GC_ESTRES=1"; do
    s_cb=$(env $entorno LD_LIBRARY_PATH="$T" DYLD_LIBRARY_PATH="$T" PATH="$T:$PATH" $cb 2>&1) || true
    echo "$s_cb" | grep -q '^\[OK\] callbacks de C' || { echo "$r_cb"; echo "$s_cb"; callback_ok=no; }
  done
fi
# libc desde 4 tareas a la vez (malloc y free): 3 vueltas.
cp "$D/libc_hilos.cfv" "$T/libc_hilos.cfv"
if [ -n "${CFORGE_TARGET:-}" ]; then "$C" build libc_hilos.cfv --target "$CFORGE_TARGET" -o libc_hilos >/dev/null
else "$C" build libc_hilos.cfv -o libc_hilos >/dev/null; fi
lh=./libc_hilos; [ -f libc_hilos.exe ] && lh=./libc_hilos.exe
libc_ok=si
# RISC-V todavía crea sus hilos con clone (sin bloque de libc por hilo).
case "${CFORGE_TARGET:-}" in *riscv*) libc_ok=omitido ;; esac
[ "$libc_ok" = omitido ] || for vuelta in 1 2 3; do
  if [ -n "${QEMU:-}" ]; then r_lh=$($QEMU $lh 2>&1 | tr -d '\r' | tail -1) || true
  else r_lh=$($lh 2>&1 | tr -d '\r' | tail -1) || true; fi
  [ "$r_lh" = "1200000" ] || libc_ok="no ($r_lh)"
done
cd /
rm -rf "$T"
echo "$salida" | grep -q '^\[OK\]'
case "$libc_ok" in
  si) echo "[OK] libc desde 4 tareas a la vez (malloc y free, 3 vueltas)" ;;
  omitido) echo "- libc desde 4 tareas a la vez: RISC-V todavía crea los hilos con clone" ;;
  *) echo "✗ libc desde 4 tareas a la vez: $libc_ok"; exit 1 ;;
esac
case "$callback_ok" in
  si) echo "[OK] callbacks de C: qsort desde el hilo principal y 4 tareas (también con el recolector en estrés)" ;;
  omitido) echo "- callbacks de C: esta arquitectura todavía no los tiene (solo x86-64; aquí c_callback da un error claro al compilar)" ;;
  *) echo "✗ callbacks de C"; exit 1 ;;
esac
case "$hilos_ok" in
  si) echo "[OK] hilos y funciones de C a la vez (recolector en estrés, 3 vueltas)" ;;
  omitido) ;;
  *) echo "✗ hilos y funciones de C a la vez: $hilos_ok"; exit 1 ;;
esac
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

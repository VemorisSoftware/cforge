#!/bin/sh
# Contexto por hilo en las bibliotecas (6.12): 16 hilos del sistema × 100 000
# iteraciones (cada una, 4 llamadas o más: texto, error de esa llamada,
# listas y una llamada anidada C → biblioteca → C → biblioteca cada 1000),
# normal y con el recolector en modo estrés, y el lado C con TSan si el
# compilador lo tiene.
#   sh prueba.sh CFORGE [salida: so | dll | dylib]
set -e
C=$1
TIPO=${2:-so}
cd "$(dirname "$0")"
CC=${CC:-cc}
BIN=./prueba
case "$TIPO" in
    so) "$C" build hilos.cfv --lib -o libhilos.so >/dev/null
        "$CC" -O2 -pthread prueba.c -L. -lhilos -Wl,-rpath,. -o prueba ;;
    dylib) "$C" build hilos.cfv --lib -o libhilos.dylib >/dev/null
        "$CC" -O2 -pthread prueba.c -L. -lhilos -Wl,-rpath,@executable_path -o prueba ;;
    dll) "$C" build hilos.cfv --lib -o hilos.dll >/dev/null
        "$CC" -O2 -pthread prueba.c hilos.dll -o prueba.exe
        BIN=./prueba.exe ;;
esac
# (sin tuberías: el código de salida de cada corrida cuenta)
r=$("$BIN" 16 100000); echo "$r" | tr -d '\r'
r=$(CFORGE_GC_ESTRES=1 "$BIN" 16 100000); echo "$r" | tr -d '\r'
if [ "$TIPO" != dll ] && "$CC" -fsanitize=thread -O1 -g -pthread prueba.c -L. -lhilos -o prueba_tsan -Wl,-rpath,. -Wl,-rpath,@executable_path 2>/dev/null; then
    r=$(TSAN_OPTIONS=halt_on_error=1 ./prueba_tsan 16 100000); echo "$r (TSan)"
else
    echo "- TSan: este compilador no lo tiene, se salta"
fi
rm -f prueba prueba.exe prueba_tsan libhilos.so libhilos.dylib hilos.dll hilos.def hilos.h

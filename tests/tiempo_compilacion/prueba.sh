#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# tests/tiempo_compilacion/prueba.sh — compilar no puede ser más lento que en
# la 6.24.2. Cuenta las instrucciones que ejecuta ./cforge al compilar cada
# archivo de referencia.txt (valgrind, determinista: no depende de la carga
# de la máquina, que mueve el tiempo de reloj hasta un 20 %) y falla si
# alguna pasa la referencia. También muestra el tiempo de reloj (mediana de 5),
# solo como dato.
#
#   sh tests/tiempo_compilacion/prueba.sh [./cforge]
set -u
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
cd "$RAIZ"
CF=${1:-./cforge}
if [ "$(uname -s)-$(uname -m)" != "Linux-x86_64" ]; then echo "  - tiempo de compilación: se mide en Linux x86-64, se omite"; exit 0; fi
if ! command -v valgrind >/dev/null 2>&1; then echo "  ✗ tiempo de compilación: falta valgrind (apt-get install valgrind)"; exit 1; fi
SAL=$(mktemp -d /tmp/cforge-tiempo.XXXXXX)
trap 'rm -rf "$SAL"' EXIT
fallas=0
peor=0
while read -r archivo modo ref; do
    case "$archivo" in ''|\#*) continue ;; esac
    bandera=""; [ "$modo" = release ] && bandera="--release"
    # shellcheck disable=SC2086
    n=$(CFORGE_STDLIB=./stdlib timeout 600 valgrind --tool=callgrind --callgrind-out-file=/dev/null "$CF" build "$archivo" $bandera -o "$SAL/p" 2>&1 >/dev/null | sed -n 's/.*refs: *//p' | tr -d ',')
    if [ -z "$n" ]; then echo "  ✗ $archivo ($modo): no se pudo medir"; fallas=$((fallas + 1)); continue; fi
    ms=""
    for _ in 1 2 3 4 5; do
        a=$(date +%s%N)
        # shellcheck disable=SC2086
        CFORGE_STDLIB=./stdlib timeout 120 "$CF" build "$archivo" $bandera -o "$SAL/p" >/dev/null 2>&1
        b=$(date +%s%N)
        ms="$ms $(( (b - a) / 1000000 ))"
    done
    med=$(echo $ms | tr ' ' '\n' | sort -n | sed -n 3p)
    pct=$(( n * 100 / ref ))
    [ "$pct" -gt "$peor" ] && peor=$pct
    if [ "$n" -gt "$ref" ]; then
        echo "  ✗ $archivo ($modo): $n instrucciones, la 6.24.2 usaba $ref ($pct %)"
        fallas=$((fallas + 1))
    else
        echo "    $archivo ($modo): $pct % de las instrucciones de la 6.24.2 · $med ms"
    fi
done < tests/tiempo_compilacion/referencia.txt
[ "$fallas" -eq 0 ] || exit 1
echo "  ✓ compilar no es más lento que en la 6.24.2 (el peor caso usa el $peor % de sus instrucciones)"

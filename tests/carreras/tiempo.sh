#!/bin/sh
# tests/carreras/tiempo.sh CFORGE — la revisión de carreras al compilar no es
# cuadrática: 40 tareas con variables locales se revisan en segundos. En la
# 6.25.0 cada una costaba ~0,8 s (se recorría todo el runtime por cada
# identificador), así que esto tardaba más de 30 s.
set -u
C=$1
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-carreras-tiempo.XXXXXX)
trap 'rm -rf "$T"' EXIT
i=0
while [ $i -lt 40 ]; do
  printf 'sea t%d = tarea(funcion() {\n    sea s = %d\n    para k en rango(0, 3) { s = s + k }\n    retornar s\n})\nmostrar(esperar(t%d))\n' $i $i $i >> "$T/tareas.cfv"
  i=$((i + 1))
done
inicio=$(date +%s)
if CFORGE_STDLIB="$R/stdlib" limite 15 "$C" check "$T/tareas.cfv" > "$T/salida.txt" 2>&1; then
  echo "  ✓ carreras: 40 tareas revisadas al compilar en $(( $(date +%s) - inicio )) s (tope: 15 s)"
else
  echo "  ✗ carreras: revisar 40 tareas pasó los 15 s o falló:"; cat "$T/salida.txt"; exit 1
fi

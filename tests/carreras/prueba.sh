#!/bin/sh
# tests/carreras/prueba.sh COMPILADOR — los 12 casos prohibidos del motor de
# hilos de Fuzz Lab, cada uno escrito directo en la tarea (_directo) y a
# través de una función con nombre (_funcion). Ninguno puede pasar sin
# error; cuenta cuántos frena el compilador y cuántos la ejecución, y
# comprueba que los del compilador no retrocedan (al_compilar.esperado).
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
cd "$(dirname "$0")"
compilar=0; ejecutar=0; ninguno=0; lista=""
for f in *.cfv; do
    if ! "$C" check "$f" >/dev/null 2>&1; then
        compilar=$((compilar + 1)); lista="$lista$f
"
    elif timeout 30 "$C" "$f" 2>&1 | grep -q 'SIN ERROR'; then
        ninguno=$((ninguno + 1)); echo "  ✗ $f: pasó sin error"
    else
        ejecutar=$((ejecutar + 1))
    fi
done
total=$((compilar + ejecutar + ninguno))
if [ "$2" = "--guardar" ]; then printf '%s' "$lista" > al_compilar.esperado; fi
if [ "$(printf '%s' "$lista")" != "$(cat al_compilar.esperado)" ]; then
    echo "  ✗ carreras: cambió lo que se atrapa al compilar"; printf '%s' "$lista" | diff al_compilar.esperado - ; exit 1
fi
[ "$ninguno" -eq 0 ] || exit 1
echo "carreras: $total casos prohibidos · $compilar al compilar ($((compilar * 100 / total)) %) · $ejecutar al ejecutar · $ninguno sin error"

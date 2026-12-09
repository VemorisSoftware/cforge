#!/bin/sh
# tests/errores/prueba.sh [cforge] — los errores dicen dónde: en ejecución,
# archivo, línea, función y pila de llamadas (en español o inglés); al
# compilar, columna, ^ y "¿quisiste decir…?". Cada caso compara la salida
# completa (stdout + stderr) con su .esperado.
set -eu
AQUI=$(cd "$(dirname "$0")" && pwd)
C=${1:-./cforge}
C=$(cd "$(dirname "$C")" && pwd)/$(basename "$C")
cd "$AQUI"
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
fallas=0
for caso in division indice clave desborde limpieza ingles c_variable c_funcion c_parentesis c_ingles; do
    codigo=0
    "$C" $caso.cfv > "$T/$caso.txt" 2>&1 || codigo=$?
    # la salida normal del programa (antes del error) no se compara, salvo
    # en los casos que la esperan
    grep -v '^[0-9.]*$' "$T/$caso.txt" > "$T/$caso.err" || true
    grep -v '^[0-9.]*$' $caso.esperado > "$T/$caso.esp" || true
    if [ "$codigo" -ne 1 ] || ! diff -u "$T/$caso.esp" "$T/$caso.err"; then
        echo "  ✗ tests/errores/$caso.cfv (código $codigo)"; fallas=1
    fi
done
# nulo: el mensaje y las tres líneas de la pila
"$C" nulo.cfv > "$T/nulo.txt" 2>&1 || true
grep -q "el valor es nulo" "$T/nulo.txt" && grep -q "en edad_de (nulo.cfv:7)" "$T/nulo.txt" && grep -q "en <principal> (nulo.cfv:10)" "$T/nulo.txt" || { cat "$T/nulo.txt"; echo "  ✗ tests/errores/nulo.cfv"; fallas=1; }
# recursión infinita: los 10 marcos de arriba, cuántos más y los 2 de abajo
"$C" recursion.cfv > "$T/rec.txt" 2>&1 || true
grep -q "desbordamiento de pila: recursión demasiado profunda" "$T/rec.txt" && [ "$(grep -c 'en bajar (recursion.cfv:' "$T/rec.txt")" -eq 10 ] && grep -q "marcos más" "$T/rec.txt" && grep -q "en empezar (recursion.cfv:4)" "$T/rec.txt" && [ "$(tail -1 "$T/rec.txt")" = "    en <principal> (recursion.cfv:5)" ] || { head -20 "$T/rec.txt"; echo "  ✗ tests/errores/recursion.cfv"; fallas=1; }
# también en un ejecutable --release
"$C" build division.cfv --release -o "$T/division" >/dev/null
"$T/division" 2>&1 | grep -v '^[0-9.]*$' | diff -u division.esperado - || { echo "  ✗ tests/errores: --release"; fallas=1; }
[ "$fallas" -eq 0 ] || exit 1
echo "  ✓ errores: archivo, línea, función y pila al ejecutar (español e inglés); columna, ^ y sugerencias al compilar"

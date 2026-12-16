#!/bin/sh
# tests/peso/prueba.sh CFORGE — cforge peso / bloat: qué ocupa cada archivo y
# las funciones más grandes del código del ejecutable.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-peso.XXXXXX)
trap 'rm -rf "$T"' EXIT
export CFORGE_STDLIB="$R/stdlib"
fallas=0
bien() { echo "  ✓ peso: $1"; }
mal() { echo "  ✗ peso: $1"; fallas=$((fallas + 1)); }
printf 'importar "json"\nfuncion doble(x) { retornar x * 2 }\nmostrar(json_serializar({"a": doble(21)}))\n' > "$T/app.cfv"
cd "$T"
limite 120 "$C" peso app.cfv --release > salida.txt 2>&1; c=$?
n=$(grep -c "código del ejecutable" salida.txt)
[ $c = 0 ] && [ "$n" = 1 ] && grep -Eq "^ +[0-9,]+ (B|KB) +[0-9,]+ % +app\.cfv +\(1\)$" salida.txt && grep -q "stdlib/json.cfv" salida.txt \
  && grep -q "runtime de C-Forge" salida.txt && bien "--release: un informe, con el archivo del programa, la stdlib y el runtime" || mal "peso --release ($c, $n informes): $(cat salida.txt)"
total_rel=$(sed -n 's/.*ejecutable: \([0-9,]*\) KB.*/\1/p' salida.txt | tr -d ,)
limite 120 "$C" peso app.cfv > salida2.txt 2>&1; c=$?
total=$(sed -n 's/.*ejecutable: \([0-9,]*\) KB.*/\1/p' salida2.txt | tr -d ,)
[ $c = 0 ] && grep -q "sin --release" salida2.txt && [ -n "$total" ] && [ -n "$total_rel" ] && [ "$total_rel" -lt "$total" ] && bien "sin --release es más grande (${total%?},${total#${total%?}} KB contra ${total_rel%?},${total_rel#${total_rel%?}} KB)" || mal "peso sin --release ($c): $(head -3 salida2.txt)"
[ "$(grep -c "^ \{4\}" salida2.txt)" -ge 20 ] && bien "las 20 funciones más grandes" || mal "funciones: $(cat salida2.txt)"
limite 120 "$C" bloat app.cfv --release > salida3.txt 2>&1; c=$?
[ $c = 0 ] && grep -q "executable code" salida3.txt && grep -q "Largest functions" salida3.txt && bien "bloat en inglés" || mal "bloat ($c): $(head -3 salida3.txt)"
ls "$T" | grep -Eqv '\.txt$|^app\.cfv$' && mal "dejó archivos: $(ls "$T")" || bien "no escribe ningún ejecutable"
[ $fallas = 0 ]

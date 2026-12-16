#!/bin/sh
# tests/explicar/prueba.sh CFORGE — códigos de error y cforge explicar / explain.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-explicar.XXXXXX)
trap 'rm -rf "$T"' EXIT
export CFORGE_STDLIB="$R/stdlib"
fallas=0
bien() { echo "  ✓ explicar: $1"; }
mal() { echo "  ✗ explicar: $1"; fallas=$((fallas + 1)); }
# los dos lados tienen los mismos códigos
grep -o 'E0[0-9][0-9][0-9]' "$R/bootstrap/nativo/cforge_self.cfv" | sort -u > "$T/compilador.txt"
grep -o '"E0[0-9][0-9][0-9]": \[' "$R/herramientas/ordenes/explicar.cfv" | grep -o 'E0[0-9]*' | sort -u > "$T/explicar.txt"
diff "$T/compilador.txt" "$T/explicar.txt" > /dev/null && bien "$(wc -l < "$T/explicar.txt" | tr -d ' ') códigos, los mismos en el compilador y en explicar" || mal "códigos distintos: $(diff "$T/compilador.txt" "$T/explicar.txt" | tr '\n' ' ')"
# cada error de tests/tipos lleva su código
sin=""
for f in "$R"/tests/tipos/error_*.cfv; do
  limite 30 "$C" check "$f" > "$T/o.txt" 2>&1
  grep -q "= más información: cforge explicar E0" "$T/o.txt" || sin="$sin $(basename "$f")"
done
[ -z "$sin" ] && bien "los $(ls "$R"/tests/tipos/error_*.cfv | wc -l | tr -d ' ') errores de tests/tipos llevan código" || mal "sin código:$sin"
cd "$T"
printf 'sea x: entero = "hola"\n' > a.cfv
limite 30 "$C" check a.cfv > o.txt 2>&1
[ "$(head -1 o.txt)" = "[C-Forge] a.cfv:1:17: error de tipos: la variable x espera entero y recibe texto" ] && grep -q "cforge explicar E0001$" o.txt \
  && bien "la primera línea no cambia; el código va al final" || mal "salida: $(cat o.txt)"
limite 30 "$C" check a.cfv --diagnosticos d.txt > o.txt 2>&1
cat o.txt d.txt 2>/dev/null | grep -q "E0001" && mal "--diagnosticos (editor) lleva el código: $(cat o.txt d.txt)" || bien "el modo del editor (--diagnosticos) queda igual"
limite 60 "$C" explicar E0001 > o.txt 2>&1; c=$?
[ $c = 0 ] && grep -q "^E0001: El valor no es del tipo de la variable" o.txt && grep -q "^Falla:" o.txt && grep -q "^Así sí:" o.txt && bien "explicar E0001 con ejemplo" || mal "explicar ($c): $(cat o.txt)"
limite 60 "$C" explain e27 > o.txt 2>&1; c=$?
[ $c = 0 ] && grep -q "^E0027: Data race" o.txt && grep -q "^Works:" o.txt && bien "explain e27 (minúsculas y sin ceros)" || mal "explain ($c): $(cat o.txt)"
limite 60 "$C" explicar --lista > o.txt 2>&1; c=$?
[ $c = 0 ] && [ "$(grep -c '^  E0' o.txt)" -ge 35 ] && bien "--lista" || mal "--lista ($c): $(head -3 o.txt)"
limite 60 "$C" explicar E9999 > o.txt 2>&1; c=$?
[ $c = 1 ] && grep -q "no hay ningún error con el código E9999" o.txt && bien "código inexistente: error y código 1" || mal "E9999 ($c): $(cat o.txt)"
# cada ejemplo es un programa completo que da (o no) su código
PY=python3; command -v python3 >/dev/null 2>&1 || PY=python
"$PY" "$R/tests/explicar/ejemplos.py" "$C" || fallas=$((fallas + 1))
[ $fallas = 0 ]

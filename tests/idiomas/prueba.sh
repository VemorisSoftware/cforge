#!/bin/sh
# tests/idiomas/prueba.sh CFORGE — el mismo programa escrito en español, en
# inglés y mezclado da exactamente la misma salida: el compilador trata
# igual las palabras clave de los dos idiomas.
C="$1"; D=$(cd "$(dirname "$0")" && pwd)
case "$C" in /*) ;; *) C="$PWD/$C" ;; esac
CFORGE_AVISOS_7=0 "$C" "$D/es.cfv" > /dev/null 2>&1 || { echo "  ✗ idiomas: es.cfv no corre"; CFORGE_AVISOS_7=0 "$C" "$D/es.cfv" 2>&1 | head -4; exit 1; }
es=$(CFORGE_AVISOS_7=0 "$C" "$D/es.cfv" 2>&1 | tr -d '\r')
[ "$(echo "$es" | wc -l | tr -d ' ')" = 4 ] || { echo "  ✗ idiomas: es.cfv no dio sus 4 líneas"; exit 1; }
for otro in en mezcla; do
  sale=$(CFORGE_AVISOS_7=0 "$C" "$D/$otro.cfv" 2>&1 | tr -d '\r')
  [ "$sale" = "$es" ] || { echo "  ✗ idiomas: $otro.cfv no da lo mismo que es.cfv"; echo "$es" | head -5; echo "---"; echo "$sale" | head -5; exit 1; }
done
echo "  ✓ idiomas: el mismo programa en español, en inglés y mezclado da la misma salida"

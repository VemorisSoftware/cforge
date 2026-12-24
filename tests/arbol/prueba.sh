#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Cuatro formas en que la gramática de hoy une dos líneas en una sola
# expresión (encontradas al escribir el árbol del revisor, etapa 1). No se
# cambian sin decisión de Vemoris: esta prueba fija lo que hacen hoy, para
# que un cambio no pase sin verse. docs/DISENO-REVISOR-ARBOL.md §10.
#   sh tests/arbol/prueba.sh [cforge]
CF="${1:-./cforge}"
D="$(dirname "$0")"
mal=0
probar() {
    sale=$(CFORGE_AVISOS_7=0 timeout 60 "$CF" "$D/$1.cfv" 2>&1 | tr -d '\r' | head -n 1)
    if [ "$sale" != "$2" ]; then echo "  ✗ tests/arbol/$1.cfv: se esperaba $2 y salió: $sale"; mal=1; fi
}
probar indice_en_la_linea_siguiente 20
probar retornar_y_valor_en_la_linea_siguiente 5
probar operador_en_la_linea_siguiente 5
probar llamada_en_la_linea_siguiente 4
[ $mal -eq 0 ] && echo "  ✓ árbol: las 4 uniones de líneas de la gramática siguen como están documentadas"
exit $mal

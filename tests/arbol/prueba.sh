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
# Etapa 2: a qué se refiere cada nombre (bootstrap/nativo/nombres.cfv). Las
# últimas líneas del volcado son las del programa; antes va el preludio.
esperado="$D/nombres.esperado"
cuantas=$(wc -l < "$esperado" | tr -d ' ')
sale=$(CFORGE_ARBOL=nombres CFORGE_AVISOS_7=0 timeout 60 "$CF" check "$D/nombres.cfv" 2>&1 | tr -d '\r' | grep '^nombres: [0-9]' | sed 's/^nombres: [0-9]* //' | tail -n "$cuantas")
if [ "$sale" != "$(tr -d '\r' < "$esperado")" ]; then echo "  ✗ tests/arbol/nombres.cfv: los nombres no se resuelven como en nombres.esperado"; mal=1; fi
coteja=$(CFORGE_ARBOL=1 CFORGE_AVISOS_7=0 timeout 60 "$CF" check "$D/nombres.cfv" 2>&1 | tr -d '\r' | grep -c '^nombres: generador ok, distintos 0 ')
if [ "$coteja" != "1" ]; then echo "  ✗ tests/arbol/nombres.cfv: el generador y la pasada de nombres no coinciden"; mal=1; fi
[ $mal -eq 0 ] && echo "  ✓ árbol: las 4 uniones de líneas siguen como están documentadas y los nombres se resuelven como en el generador"
exit $mal

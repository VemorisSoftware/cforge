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
coteja=$(CFORGE_ARBOL=1 CFORGE_AVISOS_7=0 timeout 60 "$CF" check "$D/nombres.cfv" 2>&1 | tr -d '\r' | grep -c '^nombres: generador ok, distintos 0 .* sin pareja 0 · textos con interpolación iguales 1$')
# Etapa 3: la bajada a Flujo (bootstrap/nativo/flujo.cfv), por construcción:
# el grafo de tests/flujo/basico.cfv tiene que ser el de basico.esperado.
flujo=$(CFORGE_ARBOL=flujo CFORGE_FLUJO=resumen CFORGE_AVISOS_7=0 timeout 60 "$CF" check "$D/../flujo/basico.cfv" 2>&1 | tr -d '\r' | grep '^flujo:' | grep -v '^flujo: ok')
if [ "$flujo" != "$(tr -d '\r' < "$D/../flujo/basico.esperado")" ]; then echo "  ✗ tests/flujo/basico.cfv: la bajada a Flujo no es la de basico.esperado"; mal=1; fi
flujo=$(CFORGE_ARBOL=flujo CFORGE_FLUJO=recorrer CFORGE_AVISOS_7=0 timeout 60 "$CF" check "$D/../flujo/control.cfv" 2>&1 | tr -d '\r' | grep '^flujo:' | grep -v '^flujo: ok')
if [ "$flujo" != "$(tr -d '\r' < "$D/../flujo/control.esperado")" ]; then echo "  ✗ tests/flujo/control.cfv: la bajada a Flujo no es la de control.esperado"; mal=1; fi
# La orden «cforge flujo archivo.cfv función» (y «flow») muestra ese grafo.
orden=$(CFORGE_AVISOS_7=0 timeout 60 "$CF" flujo "$D/../flujo/control.cfv" area 2>&1 | tr -d '\r')
if [ "$orden" != "$(tr -d '\r' < "$D/../flujo/area.esperado")" ]; then echo "  ✗ cforge flujo tests/flujo/control.cfv area: no es area.esperado"; mal=1; fi
orden_en=$(CFORGE_AVISOS_7=0 timeout 60 "$CF" flow "$D/../flujo/control.cfv" area 2>&1 | tr -d '\r')
if [ "$orden_en" != "$orden" ]; then echo "  ✗ cforge flow no da lo mismo que cforge flujo"; mal=1; fi
# Un método con esto, un global, finalmente con retornar adentro y una
# captura con mover: el archivo entero.
orden=$(CFORGE_AVISOS_7=0 timeout 60 "$CF" flujo "$D/../flujo/detalle.cfv" 2>&1 | tr -d '\r')
if [ "$orden" != "$(tr -d '\r' < "$D/../flujo/detalle.esperado")" ]; then echo "  ✗ cforge flujo tests/flujo/detalle.cfv: no es detalle.esperado"; mal=1; fi
# Etapa 2: la clase de cada valor (bootstrap/nativo/clases.cfv), y que el
# revisor viejo no diga «dueña» donde la pasada nueva dice que se copia.
clases=$(CFORGE_PROPIEDAD=1 CFORGE_PROPIEDAD_STDLIB=1 CFORGE_PROPIEDAD_TODOS=1 CFORGE_ARBOL=1 CFORGE_AVISOS_7=0 timeout 60 "$CF" check "$D/clases.cfv" 2>&1 | tr -d '\r' | grep -c '^clases: revisor viejo .* dueña que aquí se copia 0$')
if [ "$clases" != "1" ]; then echo "  ✗ tests/arbol/clases.cfv: las clases no coinciden con el revisor viejo"; mal=1; fi
if [ "$coteja" != "1" ]; then echo "  ✗ tests/arbol/nombres.cfv: el generador y la pasada de nombres no coinciden"; mal=1; fi
# La herramienta del corpus tiene que marcar como falla un archivo en el que
# el compilador se detiene antes de la comparación. Se le pasan dos
# compiladores de mentira: uno se detiene después del árbol y el otro después
# de los nombres; sin CFORGE_ARBOL los dos «compilan».
if command -v python3 >/dev/null 2>&1 && [ "$(uname -s 2>/dev/null | cut -c1-5)" != "MINGW" ]; then
    falso=$(mktemp -d)
    printf '#!/bin/sh\nif [ -n "$CFORGE_ARBOL" ]; then echo "arbol: ok 10 palabras 5 nodos 0 tramos sin abrir con 0 palabras" >&2; echo "error: se detuvo" >&2; exit 1; fi\nexit 0\n' > "$falso/uno"
    printf '#!/bin/sh\nif [ -n "$CFORGE_ARBOL" ]; then echo "arbol: ok 10 palabras 5 nodos 0 tramos sin abrir con 0 palabras" >&2; echo "nombres: ok 3 usos" >&2; echo "error: se detuvo" >&2; exit 1; fi\nexit 0\n' > "$falso/dos"
    chmod +x "$falso/uno" "$falso/dos"
    for f in uno dos; do
        ve=$(timeout 300 python3 "$D/../../herramientas/propiedad/arbol_corpus.py" --check --cforge "$falso/$f" tests/arbol 2>&1 | grep -c '✗ \(nombres\|detenido\|flujo\): tests/arbol/nombres.cfv')
        if [ "$ve" != "1" ]; then echo "  ✗ arbol_corpus.py no marca como falla un compilador que se detiene antes de comparar ($f)"; mal=1; fi
    done
    rm -f "$falso/uno" "$falso/dos"; rmdir "$falso"
fi
# Etapa 4 (movimientos y préstamos sobre Flujo): lo que el análisis nuevo
# encuentra por sí solo, sin el revisor de hoy. Cada caso dice en su última
# línea «// nuevo: E00NN…» o «// nuevo: ninguno».
casos=0
for f in "$D"/../movimientos/*.cfv; do
    esp=$(sed -n 's|^// nuevo: ||p' "$f" | tr -d '\r')
    sale=$(CFORGE_ARBOL=1 CFORGE_MOVIMIENTOS=1 CFORGE_AVISOS_7=0 timeout 60 "$CF" check --propiedad --todos "$f" 2>&1 | tr -d '\r' | grep -a '^movimientos: E' | sed 's/^movimientos: \(E[0-9]*\).*/\1/' | sort -u | tr '\n' ' ' | sed 's/ $//')
    [ -z "$sale" ] && sale=ninguno
    if [ -z "$esp" ]; then echo "  ✗ tests/movimientos/$(basename "$f"): le falta la línea «// nuevo:»"; mal=1; fi
    if [ "$sale" != "$esp" ]; then echo "  ✗ tests/movimientos/$(basename "$f"): el análisis nuevo tenía que dar $esp y dio $sale"; mal=1; fi
    casos=$((casos + 1))
done
[ $casos -ge 18 ] || { echo "  ✗ tests/movimientos: faltan casos (hay $casos)"; mal=1; }
# El E0037 de una vista que nació en un «sea» trae la línea ya corregida, en
# español y en inglés, y el arreglo («&mut » delante del valor) va al informe
# para cforge migrar.
f="$D/../movimientos/vista_que_se_modifica.cfv"
sale=$(CFORGE_AVISOS_7=0 timeout 60 "$CF" check --propiedad --todos "$f" 2>&1 | tr -d '\r')
echo "$sale" | grep -q 'E0037: «actual» está prestada solo para leer y aquí se modifica — pide el préstamo para modificar donde nace la vista, en la línea 3: sea actual = &mut pila\[longitud(pila) - 1\]' || { echo "  ✗ E0037: el mensaje no trae la línea corregida: $sale"; mal=1; }
sale=$(CFORGE_IDIOMA=en CFORGE_AVISOS_7=0 timeout 60 "$CF" check --propiedad --todos "$f" 2>&1 | tr -d '\r')
echo "$sale" | grep -q 'ask for the borrow to modify where the view is created, on line 3: sea actual = &mut pila' || { echo "  ✗ E0037: el mensaje en inglés no trae la línea corregida: $sale"; mal=1; }
inf=$(mktemp)
CFORGE_AVISOS_7=0 timeout 60 "$CF" check "$f" --propiedad --todos --silencioso --informe "$inf" > /dev/null 2>&1
grep -A1 'E0037: «actual»' "$inf" | tr -d '\r' | grep -q "^	=> .*vista_que_se_modifica.cfv:3:18	&mut $" || { echo "  ✗ E0037: el informe no trae el arreglo «&mut »: $(cat "$inf")"; mal=1; }
rm -f "$inf"
[ $mal -eq 0 ] && echo "  ✓ árbol: las 4 uniones de líneas siguen como están documentadas y los nombres se resuelven como en el generador"
exit $mal

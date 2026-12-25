#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Diagnóstico de dudect: repite una medición muchas veces, cuenta cuántas
# dan [OK], [FUGA] y [RUIDO], y vuelve a correr cada [FUGA] con su misma
# semilla para ver si se repite.
#   sh tests/seguridad/dudect/diagnostico.sh "ORDEN" QUÉ REPETICIONES [MUESTRAS]
#   ORDEN: el ejecutable del arnés, o "python3 tests/seguridad/dudect/control_externo.py"
#   DUDECT_REPLAYS (5): cuántas veces se repite cada [FUGA] con su semilla
# No falla nunca: es una medición para decidir, no una prueba.
ORDEN="$1"; QUE="$2"; REPS="${3:-30}"; N="$4"
REPLAYS="${DUDECT_REPLAYS:-5}"
DUDECT_PLATAFORMA="${DUDECT_PLATAFORMA:-$(uname -sm 2>/dev/null | tr ' ' '-')}"
export DUDECT_PLATAFORMA
ok=0; fuga=0; ruido=0; otro=0; i=0
: > fugas.txt
while [ $i -lt "$REPS" ]; do
    i=$((i + 1))
    todo=$(DUDECT_SEMILLA= DUDECT_CBC= $ORDEN $QUE $N 2>&1 | tr -d '\r')
    linea=$(printf '%s\n' "$todo" | tail -n 1)
    datos=$(printf '%s\n' "$todo" | grep '^datos: ' | head -n 1)
    case "$linea" in
        "[OK]"*) ok=$((ok + 1)) ;;
        "[FUGA]"*) fuga=$((fuga + 1)); echo "$datos" >> fugas.txt; echo "  $linea"; echo "    $datos" ;;
        "[RUIDO]"*) ruido=$((ruido + 1)); echo "  $linea" ;;
        *) otro=$((otro + 1)); echo "  (sin veredicto) $linea" ;;
    esac
done
echo "RESUMEN $QUE · $DUDECT_PLATAFORMA · ${VARIANTE:-normal} · $REPS repeticiones: OK $ok · FUGA $fuga · RUIDO $ruido · otros $otro"
# cada [FUGA], otra vez con su misma semilla
while read -r datos; do
    [ -z "$datos" ] && continue
    semilla=$(printf '%s\n' "$datos" | sed -n 's/.* semilla=\([^ ]*\).*/\1/p')
    cbc=$(printf '%s\n' "$datos" | sed -n 's/.* cbc=\([^ ]*\).*/\1/p')
    rf=0; ro=0; j=0
    while [ $j -lt "$REPLAYS" ]; do
        j=$((j + 1))
        linea=$(DUDECT_SEMILLA="$semilla" DUDECT_CBC="$cbc" $ORDEN $QUE $N 2>&1 | tr -d '\r' | tail -n 1)
        case "$linea" in "[FUGA]"*) rf=$((rf + 1)) ;; "[OK]"*) ro=$((ro + 1)) ;; esac
    done
    echo "REPETIDA $QUE semilla=$semilla: FUGA $rf de $REPLAYS · OK $ro"
done < fugas.txt
exit 0

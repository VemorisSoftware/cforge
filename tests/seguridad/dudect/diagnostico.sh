#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Diagnóstico de dudect en UNA máquina: repite una medición, y por cada
# [FUGA] prueba qué la causa cambiando una sola cosa cada vez.
#   sh tests/seguridad/dudect/diagnostico.sh EJECUTABLE QUÉ REPETICIONES [MUESTRAS]
#   DUDECT_VECES (4): cuántas veces se corre cada variante de una [FUGA]
#   DUDECT_CONTROL=1: además, el mismo método sobre OpenSSL en esta máquina
# Variantes de cada [FUGA] (la corrida original tiene semilla S y, en cbc, cifrado C):
#   igual        la misma semilla y el mismo cifrado
#   otro-orden   el mismo cifrado, otra semilla (cambia el orden de las clases y las entradas al azar)
#   otro-dato    la misma semilla, otro cifrado (solo cbc)
#   sin-recol    igual, con el recolector apagado (CFORGE_GC=0)
# No falla nunca: es una medición para decidir, no una prueba.
# DUDECT_VECES=0 se salta las variantes y deja solo las repeticiones.
BIN="$1"; QUE="$2"; REPS="${3:-12}"; N="$4"
VECES="${DUDECT_VECES:-4}"
DUDECT_PLATAFORMA="${DUDECT_PLATAFORMA:-$(uname -sm 2>/dev/null | tr ' ' '-')}"
export DUDECT_PLATAFORMA
CPU=$(grep -m1 "model name" /proc/cpuinfo 2>/dev/null | sed 's/.*: //'); [ -z "$CPU" ] && CPU=$(sysctl -n machdep.cpu.brand_string 2>/dev/null); [ -z "$CPU" ] && CPU="$PROCESSOR_IDENTIFIER"
echo "CPU: $CPU"
veredicto() { printf '%s\n' "$1" | tail -n 1 | sed 's/^\[\([A-Z]*\)\].*/\1/'; }
ok=0; fuga=0; ruido=0; i=0
: > fugas.txt
while [ $i -lt "$REPS" ]; do
    i=$((i + 1))
    todo=$(DUDECT_SEMILLA= DUDECT_CBC= "$BIN" $QUE $N 2>&1 | tr -d '\r')
    case "$(veredicto "$todo")" in
        OK) ok=$((ok + 1)) ;;
        FUGA) fuga=$((fuga + 1)); printf '%s\n' "$todo" | grep '^datos: ' | head -n 1 >> fugas.txt; printf '%s\n' "$todo" | sed 's/^/    /' ;;
        *) ruido=$((ruido + 1)); printf '%s\n' "$todo" | tail -n 1 | sed 's/^/    /' ;;
    esac
done
echo "RESUMEN $QUE · $DUDECT_PLATAFORMA · $CPU · $REPS repeticiones: OK $ok · FUGA $fuga · otros $ruido"
variante() {   # nombre, semilla, cbc, gc
    f=0; j=0
    while [ $j -lt "$VECES" ]; do
        j=$((j + 1))
        if [ "$4" = "0" ]; then todo=$(CFORGE_GC=0 DUDECT_SEMILLA="$2" DUDECT_CBC="$3" "$BIN" $QUE $N 2>&1 | tr -d '\r')
        else todo=$(DUDECT_SEMILLA="$2" DUDECT_CBC="$3" "$BIN" $QUE $N 2>&1 | tr -d '\r'); fi
        [ "$(veredicto "$todo")" = "FUGA" ] && f=$((f + 1))
    done
    echo "VARIANTE $QUE · $CPU · $1: FUGA $f de $VECES"
}
k=0
while read -r datos; do
    [ -z "$datos" ] && continue
    [ "$VECES" = "0" ] && break
    k=$((k + 1)); [ $k -gt 2 ] && break
    semilla=$(printf '%s\n' "$datos" | sed -n 's/.* semilla=\([^ ]*\).*/\1/p')
    cbc=$(printf '%s\n' "$datos" | sed -n 's/.* cbc=\([^ ]*\).*/\1/p')
    variante igual "$semilla" "$cbc" 1
    variante otro-orden "" "$cbc" 1
    [ "$QUE" = "cbc" ] && variante otro-dato "$semilla" "" 1
    variante sin-recol "$semilla" "$cbc" 0
done < fugas.txt
if [ "${DUDECT_CONTROL:-0}" = "1" ]; then
    for q in $QUE hmac; do
        o=0; f=0; r=0; j=0
        while [ $j -lt 10 ]; do
            j=$((j + 1))
            v=$(veredicto "$(python tests/seguridad/dudect/control_externo.py $q 2>&1 | tr -d '\r')")
            case "$v" in OK) o=$((o + 1)) ;; FUGA) f=$((f + 1)) ;; *) r=$((r + 1)) ;; esac
        done
        echo "CONTROL OpenSSL $q · $CPU · 10 repeticiones: OK $o · FUGA $f · otros $r"
    done
fi
exit 0

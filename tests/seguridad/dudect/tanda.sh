#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Una tanda de mediciones repetidas en una máquina, con varios ejecutables
# del mismo arnés (versiones y armados distintos). El registro dice solo si
# todo pasó; el detalle queda sellado (sellar.sh). Tanda 6.
#   sh tanda.sh carpeta-de-ejecutables sufijo repeticiones [x86|arm]
D="$1"; SUF="$2"; REPS="${3:-2}"; MODO="${4:-x86}"
AQUI="$(dirname "$0")"
DET="$(mktemp 2>/dev/null || echo /tmp/tanda.$$)"
CPU=$(grep -m1 "model name" /proc/cpuinfo 2>/dev/null | sed 's/.*: //')
[ -z "$CPU" ] && CPU=$(lscpu 2>/dev/null | grep -m1 "Model name" | sed 's/.*: *//')
[ -z "$CPU" ] && CPU=$(sysctl -n machdep.cpu.brand_string 2>/dev/null)
[ -z "$CPU" ] && CPU="$PROCESSOR_IDENTIFIER"
# macOS no trae timeout
command -v timeout >/dev/null 2>&1 || timeout() { shift; "$@"; }
echo "procesador: $CPU" > "$DET"
mal=0
una() {   # etiqueta, ejecutable, qué, [n]
    [ -f "$2" ] || return 0
    i=1
    while [ "$i" -le "$REPS" ]; do
        todo=$(timeout 1500 "$2" $3 $4 2>&1 | tr -d '\r')
        linea=$(printf '%s\n' "$todo" | tail -n 1)
        echo "$1 · $3 · $linea" >> "$DET"
        case "$linea" in "[OK]"*) ;; *) mal=1; printf '%s\n' "$todo" | grep '^datos: ' | head -n 1 >> "$DET" ;; esac
        i=$((i + 1))
    done
}
if [ "$TANDA" = "comparar" ]; then
    # La versión publicada (V) y el candidato (C), con tres armados (a normal,
    # b --release, c corrido), y OpenSSL, en la misma máquina y con las mismas
    # muestras: dos datos fijos (f2), el mismo dato (fi) y fijo contra azar
    # (fa). Cada vuelta mide todo una vez, para que lo que cambie en la
    # máquina con el tiempo les toque a todos por igual.
    # TANDA_VERSIONES y TANDA_MODELOS eligen otras; con TANDA_CPU, solo mide si
    # el procesador es uno de esos.
    N="${TANDA_N:-20000}"
    if [ -n "$TANDA_CPU" ] && ! printf '%s' "$CPU" | grep -qE "$TANDA_CPU"; then
        echo "tanda: este procesador no es de los pedidos"; rm -f "$DET"; exit 0
    fi
    QUE="${TANDA_QUE:-sha512 hmac512 chacha poly1305}"
    VUELTAS="$REPS"; REPS=1; vuelta=1
    while [ "$vuelta" -le "$VUELTAS" ]; do
        for m in ${TANDA_MODELOS:-f2 fi fa}; do
            DUDECT_MODELO="$m"; [ "$m" = "fa" ] && DUDECT_MODELO=""
            export DUDECT_MODELO
            for q in $QUE; do
                for v in ${TANDA_VERSIONES:-V-a C-a V-b C-b V-c C-c}; do una "$v·$m" "$D/dudect-$v$SUF" $q "$N"; done
                if [ -n "$TANDA_OPENSSL" ] && [ "$q" != "xchacha" ] && [ "$q" != "rsa-e" ]; then
                    linea=$(timeout 1500 python3 "$AQUI/control_externo.py" $q "$N" 2>&1 | tr -d '\r' | tail -n 1)
                    echo "openssl·$m · $q · $linea" >> "$DET"
                fi
            done
        done
        vuelta=$((vuelta + 1))
    done
elif [ "$MODO" = "arm" ]; then
    for b in "$D"/dudect-*; do
        una "$(basename "$b" | sed 's/^dudect-//')" "$b" rsa
    done
else
    TODAS="aes hmac copia sha gcm gcm-etiqueta comparar base64 hex pem chacha sha512 hmac512 pbkdf2 blake3 argon2 hkdf"
    for v in a b c; do
        for q in $TODAS; do una "F-$v" "$D/dudect-F-$v$SUF" $q; done
        una "F-$v" "$D/dudect-F-$v$SUF" cbc-heredado 60000
        una "F-$v" "$D/dudect-F-$v$SUF" cbc-relleno 60000
    done
    for q in $TODAS; do una "6.29.0" "$D/dudect-v6290$SUF" $q; done
    una "6.29.0" "$D/dudect-v6290$SUF" cbc-heredado 60000
    una "6.29.0" "$D/dudect-v6290$SUF" cbc-relleno 60000
    # En el modelo que quedó por repetir: más corridas de aes con los tres armados.
    case "$CPU" in *8370C*)
        REPS=6
        for v in a b c; do una "F-$v-extra" "$D/dudect-F-$v$SUF" aes; done
        REPS=2 ;;
    esac
    if [ -n "$TANDA_OPENSSL" ]; then
        veces=4
        case "$CPU" in *8370C*) veces=10 ;; esac
        i=1
        while [ "$i" -le "$veces" ]; do
            linea=$(timeout 900 python3 "$AQUI/control_externo.py" aes 2>&1 | tail -n 1)
            echo "openssl · aes · $linea" >> "$DET"
            i=$((i + 1))
        done
    fi
    [ -n "$TANDA_LARGA" ] && { REPS=1; una "F-a-600k" "$D/dudect-F-a$SUF" cbc-heredado 600000; }
fi
if [ "$mal" = "0" ]; then echo "tanda: pasó"; else echo "tanda: no pasó"; fi
if [ -n "$CI" ]; then sh "$AQUI/sellar.sh" "$DET"; else cat "$DET"; fi
rm -f "$DET"
exit 0

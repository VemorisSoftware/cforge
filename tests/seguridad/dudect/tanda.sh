#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Una tanda de mediciones repetidas en una máquina, con varios ejecutables
# del mismo arnés (versiones y armados distintos). El registro dice solo si
# todo pasó; el detalle queda sellado (sellar.sh). Tanda 5.
#   sh tanda.sh carpeta-de-ejecutables sufijo repeticiones [x86|arm]
D="$1"; SUF="$2"; REPS="${3:-2}"; MODO="${4:-x86}"
AQUI="$(dirname "$0")"
DET="$(mktemp 2>/dev/null || echo /tmp/tanda.$$)"
CPU=$(grep -m1 "model name" /proc/cpuinfo 2>/dev/null | sed 's/.*: //')
[ -z "$CPU" ] && CPU=$(lscpu 2>/dev/null | grep -m1 "Model name" | sed 's/.*: *//')
[ -z "$CPU" ] && CPU="$PROCESSOR_IDENTIFIER"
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
if [ "$MODO" = "arm" ]; then
    for b in "$D"/dudect-*; do
        una "$(basename "$b" | sed 's/^dudect-//')" "$b" rsa
    done
else
    TODAS="aes hmac copia sha gcm gcm-etiqueta comparar base64 hex pem chacha sha512 hmac512 pbkdf2 blake3 argon2"
    for v in a b c; do
        for q in $TODAS; do una "A-$v" "$D/dudect-A-$v$SUF" $q; done
        una "A-$v" "$D/dudect-A-$v$SUF" cbc-heredado 60000
        una "A-$v" "$D/dudect-A-$v$SUF" cbc-relleno 60000
        una "A-$v" "$D/dudect-A-$v$SUF" cbc-relleno 60000
        for q in base64 pem; do una "B-$v" "$D/dudect-B-$v$SUF" $q; done
    done
    for q in $TODAS; do una "6.29.0" "$D/dudect-v6290$SUF" $q; done
    una "6.29.0" "$D/dudect-v6290$SUF" cbc-heredado 60000
    una "6.29.0" "$D/dudect-v6290$SUF" cbc-relleno 60000
    if [ -n "$TANDA_OPENSSL" ]; then
        i=1
        while [ "$i" -le 4 ]; do
            linea=$(timeout 900 python3 "$AQUI/control_externo.py" aes 2>&1 | tail -n 1)
            echo "openssl · aes · $linea" >> "$DET"
            i=$((i + 1))
        done
    fi
fi
if [ "$mal" = "0" ]; then echo "tanda: pasó"; else echo "tanda: no pasó"; fi
if [ -n "$CI" ]; then sh "$AQUI/sellar.sh" "$DET"; else cat "$DET"; fi
rm -f "$DET"
exit 0

#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Una tanda de mediciones repetidas en una máquina, con varios ejecutables
# del mismo arnés armados de forma distinta. El registro dice solo si todo
# pasó; el detalle queda sellado (sellar.sh). Tanda 4.
#   sh tanda.sh carpeta-de-ejecutables sufijo repeticiones
D="$1"; SUF="$2"; REPS="${3:-3}"
AQUI="$(dirname "$0")"
DET="$(mktemp 2>/dev/null || echo /tmp/tanda.$$)"
CPU=$(grep -m1 "model name" /proc/cpuinfo 2>/dev/null | sed 's/.*: //')
[ -z "$CPU" ] && CPU="$PROCESSOR_IDENTIFIER"
echo "procesador: $CPU" > "$DET"
mal=0
una() {   # etiqueta, ejecutable, qué, [n]
    i=1
    while [ "$i" -le "$REPS" ]; do
        todo=$(timeout 1200 $PREFIJO "$2" $3 $4 2>&1 | tr -d '\r')
        linea=$(printf '%s\n' "$todo" | tail -n 1)
        echo "$1 · $3 · $linea" >> "$DET"
        case "$linea" in "[OK]"*) ;; *) mal=1; printf '%s\n' "$todo" | grep '^datos: ' | head -n 1 >> "$DET" ;; esac
        i=$((i + 1))
    done
}
PREFIJO=""
for v in a b c; do
    for q in aes hmac copia sha gcm; do una "principal-$v" "$D/dudect-$v$SUF" $q; done
    una "principal-$v" "$D/dudect-$v$SUF" cbc-heredado 60000
    una "principal-$v" "$D/dudect-$v$SUF" cbc-relleno 60000
    for q in gcm-etiqueta comparar base64 hex pem chacha sha512 hmac512 pbkdf2 blake3 argon2; do una "principal-$v" "$D/dudect-$v$SUF" $q; done
done
export DUDECT_RESPALDO=1
for q in aes sha hmac; do una "respaldo-a" "$D/dudect-a$SUF" $q; done
if [ -n "$TANDA_SIN_REENVIO" ]; then
    PREFIJO="python3 $AQUI/sin_reenvio.py"
    for q in aes sha hmac; do una "respaldo-a-sin-reenvio" "$D/dudect-a$SUF" $q; done
    unset DUDECT_RESPALDO
    for q in hmac copia; do una "principal-a-sin-reenvio" "$D/dudect-a$SUF" $q; done
    PREFIJO=""
fi
unset DUDECT_RESPALDO
una "principal-a" "$D/dudect-a$SUF" ecdsa
[ -n "$TANDA_LARGA" ] && { REPS=1; una "principal-a-600k" "$D/dudect-a$SUF" cbc-heredado 600000; }
if [ "$mal" = "0" ]; then echo "tanda: pasó"; else echo "tanda: no pasó"; fi
if [ -n "$CI" ]; then sh "$AQUI/sellar.sh" "$DET"; else cat "$DET"; fi
rm -f "$DET"
exit 0

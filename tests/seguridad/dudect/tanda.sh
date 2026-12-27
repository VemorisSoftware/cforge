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
if [ "$TANDA" = "piezas" ] && [ "$MODO" != "arm" ]; then
    # SHA-512 por piezas (p1 lectura · p2 expansión · p3 rondas · p4 suma final
    # · p5 escritura) y entero, con dos datos fijos sin ceros (f2) y con el
    # mismo dato en las dos clases (fi). Después, con los mismos dos modelos,
    # las funciones que se recomiendan en los procesadores con diferencia.
    for m in f2 fi; do
        DUDECT_MODELO="$m"; export DUDECT_MODELO
        for q in p1 p2 p3 p4 p5 sha512; do
            for v in a b c; do una "F-$v·$m" "$D/dudect-F-$v$SUF" $q 3000; done
        done
        for q in aes gcm sha hmac hkdf pbkdf2 chacha hmac512; do
            una "F-a·$m" "$D/dudect-F-a$SUF" $q
        done
        if [ -n "$TANDA_OPENSSL" ]; then
            i=1
            while [ "$i" -le 6 ]; do
                linea=$(timeout 900 python3 "$AQUI/control_externo.py" sha512 2>&1 | tail -n 1)
                echo "openssl·$m · sha512 · $linea" >> "$DET"
                i=$((i + 1))
            done
        fi
    done
    DUDECT_MODELO=""; export DUDECT_MODELO
elif [ "$TANDA" = "controles" ] && [ "$MODO" != "arm" ]; then
    # Controles: las mismas clases con operaciones que no son criptografía
    # (nada, copia), y los modelos «fi» (mismo dato) y «f2» (dos fijos sin ceros).
    for m in ff fi f2; do
        DUDECT_MODELO="$m"; export DUDECT_MODELO
        for q in nada copia sha sha512 hmac512 chacha; do
            una "F-a·$m" "$D/dudect-F-a$SUF" $q
            una "6.29.0·$m" "$D/dudect-v6290$SUF" $q
        done
    done
elif [ "$TANDA" = "modelos" ] && [ "$MODO" != "arm" ]; then
    # Tres funciones con los tres modelos de clases, en la versión de esta
    # rama (tres armados) y en la 6.29.0.
    for m in "" ff fz; do
        DUDECT_MODELO="$m"; export DUDECT_MODELO
        for q in sha512 hmac512 chacha; do
            for v in a b c; do una "F-$v·${m:-fa}" "$D/dudect-F-$v$SUF" $q; done
            una "6.29.0·${m:-fa}" "$D/dudect-v6290$SUF" $q
        done
    done
    DUDECT_MODELO=""; export DUDECT_MODELO
    REPS=6
    una "F-a·fa·más" "$D/dudect-F-a$SUF" hmac512
    una "6.29.0·fa·más" "$D/dudect-v6290$SUF" hmac512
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

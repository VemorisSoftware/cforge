#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Corre todas las mediciones de dudect con un ejecutable ya compilado de
# tests/seguridad/dudect/dudect.cfv.
#   sh tests/seguridad/dudect/correr.sh ./dudect [archivo-de-resultados]
# [RUIDO] (la prueba nula no dio limpia) se repite hasta 2 veces más; si
# sigue, cuenta como falla: una medición que no vale no aprueba nada.
# Antes corre el control positivo: si el arnés no detecta una diferencia
# puesta a propósito, nada de lo demás vale.
# Termina con 1 si alguna medición no pasa.
# En CI (variable CI) el registro dice solo si pasó o no; el detalle queda
# sellado (sellar.sh). Fuera de CI se muestra completo.
BIN="$1"
SALIDA="${2:-/dev/null}"
LIMITE="${DUDECT_LIMITE:-2400}"
DETALLE="$(mktemp 2>/dev/null || echo /tmp/dudect-detalle.$$)"
DUDECT_PLATAFORMA="${DUDECT_PLATAFORMA:-$(uname -sm 2>/dev/null | tr ' ' '-')}"
export DUDECT_PLATAFORMA
CPU=$(grep -m1 "model name" /proc/cpuinfo 2>/dev/null | sed 's/.*: //')
[ -z "$CPU" ] && CPU=$(sysctl -n machdep.cpu.brand_string 2>/dev/null)
[ -z "$CPU" ] && CPU=$(lscpu 2>/dev/null | grep -m1 "Model name" | sed 's/.*: *//')
[ -z "$CPU" ] && CPU="$PROCESSOR_IDENTIFIER"
echo "procesador: $CPU · $DUDECT_PLATAFORMA" > "$DETALLE"
mal=0
npend=0
anotar() { echo "$1" >> "$DETALLE"; [ -z "$CI" ] && echo "$1"; return 0; }
# Control positivo.
linea=$("$BIN" control 2>&1 | tr -d '\r' | tail -n 1)
case "$linea" in
    "[FUGA]"*) anotar "[OK] control: el arnés detecta una diferencia puesta a propósito" ;;
    *) anotar "[FALLA] control: el arnés no detectó la diferencia puesta a propósito: $linea"; mal=1 ;;
esac
for q in ${DUDECT_QUE:-aes gcm gcm-etiqueta cbc cbc-heredado cbc-relleno hmac hmac512 sha512 comparar hkdf pbkdf2 argon2 blake3 chacha xchacha poly1305 sha384 base64 hex pem ecdsa p256 p384 secp256k1 rsa x25519 ed25519}; do
    n=""
    case "$q" in cbc*) n="${DUDECT_CBC_N:-100000}" ;; esac
    intento=1
    while :; do
        if command -v timeout >/dev/null 2>&1; then
            todo=$(timeout "$LIMITE" "$BIN" $q $n 2>&1 | tr -d '\r')
        else
            todo=$("$BIN" $q $n 2>&1 | tr -d '\r')
        fi
        linea=$(printf '%s\n' "$todo" | tail -n 1)
        datos=$(printf '%s\n' "$todo" | grep '^datos: ' | head -n 1)
        case "$linea" in
            "[OK]"*) break ;;
            "[RUIDO]"*) [ "$intento" -ge 3 ] && { mal=1; break; }; anotar "  (repito $q: $linea)"; intento=$((intento + 1)) ;;
            *)  # ¿está en la lista de pendientes para este procesador? Se informa y no bloquea.
                pendiente=0
                while read pq pcpu; do
                    case "$pq" in "#"*|"") continue ;; esac
                    if [ "$pq" = "$q" ]; then case "$CPU" in *"$pcpu"*) pendiente=1 ;; esac; fi
                done < "$(dirname "$0")/pendientes.txt"
                if [ "$pendiente" = "1" ]; then anotar "  (pendiente conocido, no bloquea: $q)"; npend=$((npend + 1)); else mal=1; fi
                break ;;
        esac
    done
    anotar "$linea"
    case "$linea" in "[OK]"*) ;; *) anotar "  $datos" ;; esac
done
cp "$DETALLE" "$SALIDA" 2>/dev/null
if [ -n "$CI" ]; then
    if [ "$mal" = "0" ]; then echo "dudect: pasó (pendientes conocidos: $npend)"; else echo "dudect: no pasó"; fi
    sh "$(dirname "$0")/sellar.sh" "$DETALLE"
fi
rm -f "$DETALLE"
exit $mal

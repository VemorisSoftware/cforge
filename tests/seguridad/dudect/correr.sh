#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Corre todas las mediciones de dudect con un ejecutable ya compilado de
# tests/seguridad/dudect/dudect.cfv y deja una línea por medición.
#   sh tests/seguridad/dudect/correr.sh ./dudect [archivo-de-resultados]
# [RUIDO] (la prueba nula no dio limpia) se repite hasta 2 veces más; si
# sigue, cuenta como falla: una medición que no vale no aprueba nada.
# Antes corre el control positivo: si el arnés no detecta una fuga puesta a
# propósito, nada de lo demás vale.
# Termina con 1 si alguna medición da [FUGA] o queda en [RUIDO].
BIN="$1"
SALIDA="${2:-/dev/null}"
LIMITE="${DUDECT_LIMITE:-2400}"
: > "$SALIDA" 2>/dev/null
mal=0
# Control positivo: una operación que filtra a propósito tiene que dar [FUGA].
linea=$("$BIN" control 2>&1 | tr -d '\r' | tail -n 1)
case "$linea" in
    "[FUGA]"*) echo "[OK] control: el arnés detecta una fuga puesta a propósito" ;;
    *) echo "[FALLA] control: el arnés no detectó la fuga puesta a propósito: $linea"; mal=1 ;;
esac
echo "control → $linea" >> "$SALIDA" 2>/dev/null
for q in aes gcm cbc hmac hkdf p256 p384 secp256k1 rsa x25519 ed25519; do
    n=""
    [ "$q" = "cbc" ] && n="${DUDECT_CBC:-100000}"
    intento=1
    while :; do
        if command -v timeout >/dev/null 2>&1; then
            linea=$(timeout "$LIMITE" "$BIN" $q $n 2>&1 | tr -d '\r' | tail -n 1)
        else
            linea=$("$BIN" $q $n 2>&1 | tr -d '\r' | tail -n 1)
        fi
        case "$linea" in
            "[OK]"*) break ;;
            "[RUIDO]"*) [ "$intento" -ge 3 ] && { mal=1; break; }; echo "  (repito $q: $linea)"; intento=$((intento + 1)) ;;
            *) mal=1; break ;;
        esac
    done
    echo "$linea"
    echo "$linea" >> "$SALIDA" 2>/dev/null
done
exit $mal

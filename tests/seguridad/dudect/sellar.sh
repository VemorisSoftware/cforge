#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Deja el detalle de una medición en el registro sin que se pueda leer:
# lo cifra para la llave pública detalle.pub.pem (la privada no está en el
# repositorio). Uso: sh sellar.sh archivo
d="$(dirname "$0")"
[ -s "$1" ] || exit 0
command -v openssl >/dev/null 2>&1 || { echo "(sin openssl: el detalle no se guarda)"; exit 0; }
k=$(openssl rand -hex 32)
echo "-----DETALLE-----"
printf '%s' "$k" | openssl pkeyutl -encrypt -pubin -inkey "$d/detalle.pub.pem" -pkeyopt rsa_padding_mode:oaep | openssl base64 -A
echo
echo "-----"
openssl enc -aes-256-ctr -pbkdf2 -pass "pass:$k" -in "$1" | openssl base64 -A
echo
echo "-----FIN-----"

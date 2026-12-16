#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# herramientas/firma/poner-llave.sh LLAVE_PUBLICA.pem [CARPETA]
# Pone la llave PÚBLICA de C-Forge en install.sh (PEM), en install.ps1
# (módulo y exponente en base64) y en herramientas/ordenes/actualizar.cfv
# (módulo en hex, para cforge actualizar). Nunca recibe ni lee la llave privada.
#
# La llave privada la crea el dueño del repositorio, en su equipo:
#   openssl genrsa -out cforge-firma.pem 4096
#   gh secret set CFORGE_LLAVE_FIRMA --repo VemorisSoftware/cforge < cforge-firma.pem
#   openssl rsa -in cforge-firma.pem -pubout -out cforge-firma-publica.pem
# y guarda cforge-firma.pem fuera de línea (o la borra: el secreto de GitHub
# no se puede volver a leer). Solo la pública entra al repositorio.
set -eu
PUB=$1
RAIZ=${2:-$(cd "$(dirname "$0")/../.." && pwd)}
grep -q "BEGIN PUBLIC KEY" "$PUB" || { echo "✗ $PUB no es una llave pública PEM (BEGIN PUBLIC KEY)"; exit 1; }
if grep -q "PRIVATE KEY" "$PUB"; then echo "✗ ese archivo es una llave PRIVADA: no se usa aquí ni se sube"; exit 1; fi
bits=$(openssl rsa -pubin -in "$PUB" -noout -text 2>/dev/null | sed -n 's/.*(\([0-9]*\) bit).*/\1/p' | head -1)
[ "${bits:-0}" -ge 3072 ] || { echo "✗ la llave tiene que ser RSA de 3072 bits o más (tiene ${bits:-?})"; exit 1; }
openssl rsa -pubin -in "$PUB" -noout -text 2>/dev/null | grep -q "Exponent: 65537" || { echo "✗ se espera el exponente 65537"; exit 1; }
MODULO=$(openssl rsa -pubin -in "$PUB" -noout -modulus | sed 's/^Modulus=//' | perl -e '$h = <STDIN>; chomp $h; print pack("H*", $h)' | openssl base64 -A)
PEM=$(openssl rsa -pubin -in "$PUB" -pubout 2>/dev/null)
PEM="$PEM" perl -0pi -e 's/(# >>> llave pública\n).*?(# <<< llave pública)/$1 . "LLAVE_PUBLICA=\x27" . $ENV{PEM} . "\x27\n" . $2/se' "$RAIZ/install.sh"
MODULO="$MODULO" perl -0pi -e 's/(# >>> llave publica\n).*?(# <<< llave publica)/$1 . "\$LlaveModulo = \x27" . $ENV{MODULO} . "\x27\n\$LlaveExponente = \x27AQAB\x27\n" . $2/se' "$RAIZ/install.ps1"
HEX=$(openssl rsa -pubin -in "$PUB" -noout -modulus | sed 's/^Modulus=//' | tr 'A-F' 'a-f')
HEX="$HEX" perl -0pi -e 's/(\/\/ >>> llave pública\n).*?(\/\/ <<< llave pública)/$1 . "sea LLAVE_N = \"" . $ENV{HEX} . "\"\nsea LLAVE_E = \"010001\"\n" . $2/se' "$RAIZ/herramientas/ordenes/actualizar.cfv" "$RAIZ/herramientas/ordenes/auditar.cfv"
grep -q "BEGIN PUBLIC KEY" "$RAIZ/install.sh" && grep -q "LlaveModulo = '$(printf '%s' "$MODULO" | cut -c1-24)" "$RAIZ/install.ps1" && grep -q "LLAVE_N = \"$(printf '%s' "$HEX" | cut -c1-24)" "$RAIZ/herramientas/ordenes/actualizar.cfv" && grep -q "LLAVE_N = \"$(printf '%s' "$HEX" | cut -c1-24)" "$RAIZ/herramientas/ordenes/auditar.cfv" || { echo "✗ no se pudo poner la llave"; exit 1; }
echo "✓ llave pública RSA-$bits puesta en install.sh, install.ps1, actualizar.cfv y auditar.cfv (huella SHA-256: $(openssl rsa -pubin -in "$PUB" -outform DER 2>/dev/null | openssl dgst -sha256 | sed 's/.*= //'))"

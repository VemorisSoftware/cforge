#!/bin/sh
# Aviso de funciones obsoletas (aes_cifrar, aes_descifrar y
# crypto_descifrar_heredado, que se quitan en la 7.0): sale en «cforge check» y «cforge build», con archivo y línea, en
# español o en inglés, y no sale con funciones propias, con las nuevas ni
# con CFORGE_AVISOS_OBSOLETAS=0.
#   sh tests/obsoletas/prueba.sh ./cforge
set -eu
C=$1
case "$C" in /*) ;; *) C="$(pwd)/$C" ;; esac
cd "$(dirname "$0")"
export CFORGE_AVISOS_7=0
unset CFORGE_AVISOS_OBSOLETAS CFORGE_IDIOMA 2>/dev/null || true
falla() { echo "  ✗ tests/obsoletas: $1"; exit 1; }
s=$("$C" check usa_cbc.cfv 2>&1)
echo "$s" | grep -q "aviso: usa_cbc.cfv:1: aes_cifrar está obsoleta y se quita en la 7.0" || falla "falta el aviso de aes_cifrar"
echo "$s" | grep -q "aviso: usa_cbc.cfv:2: aes_descifrar está obsoleta.*aes_descifrar_autenticado.*(2 usos)" || falla "falta el aviso de aes_descifrar"
echo "$s" | grep -q "sin errores" || falla "el aviso no debe impedir compilar"
s=$(CFORGE_IDIOMA=en "$C" check usa_cbc.cfv 2>&1)
echo "$s" | grep -q "warning: usa_cbc.cfv:1: aes_cifrar is deprecated and will be removed in 7.0" || falla "falta el aviso en inglés"
s=$(CFORGE_AVISOS_OBSOLETAS=0 "$C" check usa_cbc.cfv 2>&1)
if echo "$s" | grep -q "obsoleta"; then falla "CFORGE_AVISOS_OBSOLETAS=0 no apaga el aviso"; fi
s=$("$C" check heredado.cfv 2>&1)
echo "$s" | grep -q "aviso: heredado.cfv:2: crypto_descifrar_heredado está obsoleta y se quita en la 7.0.*crypto_cifrar" || falla "falta el aviso de crypto_descifrar_heredado"
for f in propia nueva; do
    s=$("$C" check $f.cfv 2>&1)
    if echo "$s" | grep -q "obsoleta"; then falla "$f.cfv no debe dar aviso"; fi
done
# al ejecutar no hay aviso: no se mezcla con la salida del programa
s=$("$C" usa_cbc.cfv 2>&1)
[ "$s" = "hola
hola" ] || falla "al ejecutar no debe salir el aviso"
echo "  ✓ aviso de funciones obsoletas (aes_cifrar, aes_descifrar, crypto_descifrar_heredado): español, inglés, sin falsos avisos"

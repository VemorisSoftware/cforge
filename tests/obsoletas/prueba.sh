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
echo "$s" | grep -q "sin errores" || falla "el aviso no debe impedir compilar"
s=$(CFORGE_IDIOMA=en "$C" check usa_cbc.cfv 2>&1)
echo "$s" | grep -q "warning: usa_cbc.cfv:1: aes_cifrar is deprecated and will be removed in 7.0" || falla "falta el aviso en inglés"
s=$(CFORGE_AVISOS_OBSOLETAS=0 "$C" check usa_cbc.cfv 2>&1)
if echo "$s" | grep -q "obsoleta"; then falla "CFORGE_AVISOS_OBSOLETAS=0 no apaga el aviso"; fi
# Retiradas en la 6.29.1: usarlas es un error al compilar, con el reemplazo.
for orden in check build ""; do
    s=$("$C" $orden retirada_aes.cfv 2>&1 || true)
    echo "$s" | grep -q "retirada_aes.cfv:2.*aes_descifrar se retiró en la 6.28.4 y la 6.29.1" || falla "aes_descifrar tiene que ser un error ($orden)"
    echo "$s" | grep -q "aes_descifrar_heredado" || falla "el error de aes_descifrar no dice el reemplazo ($orden)"
    if echo "$s" | grep -q "^hola"; then falla "aes_descifrar no debe compilar ni ejecutarse ($orden)"; fi
done
s=$("$C" check heredado.cfv 2>&1 || true)
echo "$s" | grep -q "heredado.cfv:2.*crypto_descifrar_heredado se retiró en la 6.28.4 y la 6.29.1" || falla "crypto_descifrar_heredado tiene que ser un error"
s=$(CFORGE_IDIOMA=en "$C" check retirada_aes.cfv 2>&1 || true)
echo "$s" | grep -q "aes_descifrar was retired in 6.28.4 and 6.29.1" || falla "falta el error en inglés"
# El interruptor de las pruebas de C-Forge no compila en un programa.
s=$("$C" interna.cfv 2>&1 || true)
echo "$s" | grep -q "cripto_respaldo_para_pruebas es solo para las pruebas de C-Forge" || falla "cripto_respaldo_para_pruebas tiene que ser un error fuera de las pruebas"
if echo "$s" | grep -q "ba7816bf"; then falla "cripto_respaldo_para_pruebas no debe ejecutarse"; fi
s=$(CFORGE_PRUEBAS_INTERNAS=1 "$C" interna.cfv 2>&1)
echo "$s" | grep -q "ba7816bf" || falla "con CFORGE_PRUEBAS_INTERNAS=1 las pruebas sí pueden usarla"
for f in propia nueva; do
    s=$("$C" check $f.cfv 2>&1)
    if echo "$s" | grep -q "obsoleta"; then falla "$f.cfv no debe dar aviso"; fi
done
# al ejecutar no hay aviso: no se mezcla con la salida del programa
s=$("$C" usa_cbc.cfv 2>&1)
[ "$s" = "hola
hola" ] || falla "al ejecutar no debe salir el aviso"
echo "  ✓ aviso de aes_cifrar y error de las retiradas (aes_descifrar, crypto_descifrar_heredado): español, inglés, sin falsos avisos"

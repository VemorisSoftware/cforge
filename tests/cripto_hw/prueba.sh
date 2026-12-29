#!/bin/sh
# Los dos caminos de AES y SHA-256 (instrucciones del procesador y respaldo)
# deben dar exactamente la salida guardada. Uso: sh tests/cripto_hw/prueba.sh [cforge]
CF="${1:-./cforge}"
d="$(dirname "$0")"
case "$CF" in /*) CF_ABS="$CF" ;; *) CF_ABS="$(pwd)/$CF" ;; esac
export CFORGE_PRUEBAS_INTERNAS=1 CFORGE_AVISOS_7=0 CFORGE_AVISOS_OBSOLETAS=0 CFORGE_STDLIB="${CFORGE_STDLIB:-stdlib}"
case "$CFORGE_STDLIB" in /*) ;; *) CFORGE_STDLIB="$(pwd)/$CFORGE_STDLIB"; export CFORGE_STDLIB ;; esac
timeout 120 "$CF" "$d/prueba.cfv" | tr -d '\r' | diff -u "$d/prueba.salida" - || { echo "  ✗ cripto: camino principal"; exit 1; }
timeout 120 "$CF" "$d/prueba.cfv" respaldo | tr -d '\r' | diff -u "$d/prueba.salida" - || { echo "  ✗ cripto: camino de respaldo"; exit 1; }
timeout 240 "$CF" "$d/largos.cfv" | tr -d '\r' | diff -u "$d/largos.salida" - || { echo "  ✗ cripto: todos los largos"; exit 1; }
timeout 240 "$CF" "$d/largos.cfv" respaldo | tr -d '\r' | diff -u "$d/largos.salida" - || { echo "  ✗ cripto: todos los largos (respaldo)"; exit 1; }
timeout 120 "$CF" "$d/rsa.cfv" > /dev/null || { echo "  ✗ cripto: potencias RSA"; exit 1; }
if command -v as >/dev/null 2>&1 && command -v objdump >/dev/null 2>&1 && [ "$(uname -sm)" = "Linux x86_64" ]; then
    timeout 60 python3 "$d/codigo.py" || exit 1
    timeout 60 python3 "$d/registros.py" || exit 1
fi
(cd "$d" && timeout 120 "$CF_ABS" datos_viejos.cfv >/dev/null) || { echo "  ✗ cripto: datos de versiones anteriores"; exit 1; }
echo "  ✓ cripto: aes_descifrar_heredado abre los datos de versiones anteriores (6.11.5 a 6.29.0)"
echo "  ✓ cripto: potencias RSA de 2 a 256 bytes, con y sin exponente público"
echo "  ✓ cripto: SHA-512, SHA-384, HMAC, ChaCha20 y Poly1305 con todos los largos de 0 a 300 bytes y textos grandes"
echo "  ✓ cripto: los dos caminos de AES y SHA-256 dan la misma salida"

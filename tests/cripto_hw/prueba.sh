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
(cd "$d" && timeout 120 "$CF_ABS" datos_viejos.cfv >/dev/null) || { echo "  ✗ cripto: datos de versiones anteriores"; exit 1; }
echo "  ✓ cripto: aes_descifrar_heredado abre los datos de versiones anteriores (6.11.5 a 6.29.0)"
echo "  ✓ cripto: los dos caminos de AES y SHA-256 dan la misma salida"

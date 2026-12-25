#!/bin/sh
# Los dos caminos de AES y SHA-256 (instrucciones del procesador y respaldo)
# deben dar exactamente la salida guardada. Uso: sh tests/cripto_hw/prueba.sh [cforge]
CF="${1:-./cforge}"
d="$(dirname "$0")"
export CFORGE_AVISOS_7=0 CFORGE_AVISOS_OBSOLETAS=0 CFORGE_STDLIB="${CFORGE_STDLIB:-stdlib}"
timeout 120 "$CF" "$d/prueba.cfv" | tr -d '\r' | diff -u "$d/prueba.salida" - || { echo "  ✗ cripto: camino principal"; exit 1; }
timeout 120 "$CF" "$d/prueba.cfv" respaldo | tr -d '\r' | diff -u "$d/prueba.salida" - || { echo "  ✗ cripto: camino de respaldo"; exit 1; }
echo "  ✓ cripto: los dos caminos de AES y SHA-256 dan la misma salida"

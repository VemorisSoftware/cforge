#!/bin/bash
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Vistas: C-Forge contra Rust (-O). Mediana de 10 corridas, tiempo de CPU con
# el arranque incluido, como benchmarks/comparativa/medir.sh.
#   bash benchmarks/vistas/medir.sh
#   bash benchmarks/vistas/medir.sh es    (texto en español, con tildes y ñ)
# Con un compilador que tenga --propiedad, mide también *_propiedad.cfv.
set -e
V=vistas; [ "${1:-}" = es ] && V=vistas_es
DIR=$(cd "$(dirname "$0")" && pwd); RAIZ="$DIR/../.."; OUT="${TMPDIR:-/tmp}/cforge-vistas"; mkdir -p "$OUT"
ms() {
  ts=""
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    TIMEFORMAT='%3U %3S'; t=$( { time "$@" > "$OUT/salida" 2>&1; } 2>&1 )
    ts="$ts $(echo "$t" | awk '{printf "%d", ($1 + $2) * 1000}')"
  done
  echo $ts | tr ' ' '\n' | sort -n | awk '{v[NR] = $1} END {print (NR % 2 ? v[(NR + 1) / 2] : int((v[NR / 2] + v[NR / 2 + 1]) / 2))}'; }
CFORGE_STDLIB="$RAIZ/stdlib" "$RAIZ/cforge" build --release "$DIR/$V.cfv" -o "$OUT/hoy" > /dev/null
rustc -O -o "$OUT/rs" "$DIR/$V.rs"
a=$(ms "$OUT/hoy"); ra=$(cat "$OUT/salida")
c=$(ms "$OUT/rs"); rc=$(cat "$OUT/salida")
p="sin --propiedad"; rp="—"
if CFORGE_STDLIB="$RAIZ/stdlib" "$RAIZ/cforge" build --release --propiedad "$DIR/${V}_propiedad.cfv" -o "$OUT/vistas" > /dev/null 2>&1; then
  p=$(ms "$OUT/vistas"); rp=$(cat "$OUT/salida")
fi
case "$p" in *[!0-9]*) ;; *) p="$p ms" ;; esac
printf "%-22s %10s\n" "C-Forge (copia, 6.x)" "$a ms" "C-Forge (vistas)" "$p" "Rust" "$c ms"
echo "salidas: $ra | $rp | $rc"
[ "$ra" = "$rc" ] || { echo "las salidas no coinciden"; exit 1; }

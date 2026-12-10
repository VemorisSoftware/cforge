#!/bin/bash
# Compara C-Forge con C++ (g++ -O2) y Rust (-O) en los mismos programas.
# Uso: bash benchmarks/comparativa/medir.sh [prueba...]   (desde la raíz del repo)
set -e
DIR=$(cd "$(dirname "$0")" && pwd); RAIZ="$DIR/../.."; OUT="${TMPDIR:-/tmp}/cforge-comparativa"; mkdir -p "$OUT"
PRUEBAS="${*:-arboles textos mapas nbody cierres objetos tareas json}"
# json usa las bibliotecas de JSON habituales de cada lenguaje, que no vienen
# con el compilador: JSON_HPP=carpeta con json.hpp (nlohmann/json) y
# JSON_CARGO=proyecto de cargo con serde_json (su src/main.rs se reemplaza
# por json.rs). Sin ellas, esa columna queda "sin medir".
ms() { # mejor de 5 ejecuciones, tiempo de CPU (usuario + sistema) en ms
  mejor=999999
  for _ in 1 2 3 4 5; do
    TIMEFORMAT='%3U %3S'; t=$( { time "$@" > "$OUT/salida" 2>&1; } 2>&1 )
    t=$(echo "$t" | awk '{printf "%d", ($1 + $2) * 1000}'); [ "$t" -lt "$mejor" ] && mejor=$t
  done; echo $mejor; }
printf "%-10s %10s %10s %10s\n" prueba C-Forge "C++" Rust
for p in $PRUEBAS; do
  CFORGE_STDLIB="$RAIZ/stdlib" "$RAIZ/cforge" build --release "$DIR/$p.cfv" -o "$OUT/$p-cf" > /dev/null
  rm -f "$OUT/$p-cpp" "$OUT/$p-rs"
  if [ "$p" = json ]; then
    [ -n "${JSON_HPP:-}" ] && g++ -O2 -I"$JSON_HPP" -x c++ -o "$OUT/$p-cpp" "$DIR/$p.cpp.txt"
    if [ -n "${JSON_CARGO:-}" ]; then cp "$DIR/json.rs" "$JSON_CARGO/src/main.rs"; (cd "$JSON_CARGO" && cargo build --release -q 2>/dev/null && cp "$(ls -t target/release/* | grep -v '\.d$' | head -1)" "$OUT/$p-rs"); fi
  else
    g++ -O2 -pthread -x c++ -o "$OUT/$p-cpp" "$DIR/$p.cpp.txt"   # .cpp.txt: el repositorio es 100 % C-Forge
    rustc -O -o "$OUT/$p-rs" "$DIR/$p.rs" 2>/dev/null
  fi
  a=$(ms "$OUT/$p-cf"); ra=$(cat "$OUT/salida")
  b="sin medir"; rb="—"; [ -x "$OUT/$p-cpp" ] && { b=$(ms "$OUT/$p-cpp"); rb=$(cat "$OUT/salida"); }
  c="sin medir"; rc="—"; [ -x "$OUT/$p-rs" ] && { c=$(ms "$OUT/$p-rs"); rc=$(cat "$OUT/salida"); }
  printf "%-10s %10s %10s %10s   %s | %s | %s\n" "$p" "$a" "$b" "$c" "$ra" "$rb" "$rc"
done

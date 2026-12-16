#!/bin/bash
# Compara C-Forge con C++ (g++ -O2 y clang++ -O2) y Rust (-O) en los mismos
# programas: mediana de 10 corridas, tiempo de CPU con el arranque incluido.
# Uso: bash benchmarks/comparativa/medir.sh [prueba...]   (desde la raíz del repo)
set -e
DIR=$(cd "$(dirname "$0")" && pwd); RAIZ="$DIR/../.."; OUT="${TMPDIR:-/tmp}/cforge-comparativa"; mkdir -p "$OUT"
PRUEBAS="${*:-arboles textos mapas nbody cierres objetos tareas json}"
# json usa las bibliotecas de JSON habituales de cada lenguaje, que no vienen
# con el compilador: JSON_HPP=carpeta con json.hpp (nlohmann/json) y
# JSON_CARGO=proyecto de cargo con serde_json (su src/main.rs se reemplaza
# por json.rs). Sin ellas, esa columna queda "sin medir".
ms() { # mediana de 10 ejecuciones, tiempo de CPU (usuario + sistema) en ms, arranque incluido
  ts=""
  for _ in 1 2 3 4 5 6 7 8 9 10; do
    TIMEFORMAT='%3U %3S'; t=$( { time "$@" > "$OUT/salida" 2>&1; } 2>&1 )
    ts="$ts $(echo "$t" | awk '{printf "%d", ($1 + $2) * 1000}')"
  done
  echo $ts | tr ' ' '\n' | sort -n | awk '{v[NR] = $1} END {print (NR % 2 ? v[(NR + 1) / 2] : int((v[NR / 2] + v[NR / 2 + 1]) / 2))}'; }
printf "%-10s %10s %10s %12s %10s\n" prueba C-Forge "C++ g++" "C++ clang++" Rust
for p in $PRUEBAS; do
  CFORGE_STDLIB="$RAIZ/stdlib" "$RAIZ/cforge" build --release "$DIR/$p.cfv" -o "$OUT/$p-cf" > /dev/null
  rm -f "$OUT/$p-cpp" "$OUT/$p-cppc" "$OUT/$p-rs"
  if [ "$p" = json ]; then
    [ -n "${JSON_HPP:-}" ] && g++ -O2 -I"$JSON_HPP" -x c++ -o "$OUT/$p-cpp" "$DIR/$p.cpp.txt"
    [ -n "${JSON_HPP:-}" ] && command -v clang++ >/dev/null && clang++ -O2 -I"$JSON_HPP" -x c++ -o "$OUT/$p-cppc" "$DIR/$p.cpp.txt"
    if [ -n "${JSON_CARGO:-}" ]; then cp "$DIR/json.rs" "$JSON_CARGO/src/main.rs"; (cd "$JSON_CARGO" && cargo build --release -q 2>/dev/null && cp "$(ls -t target/release/* | grep -v '\.d$' | head -1)" "$OUT/$p-rs"); fi
  else
    g++ -O2 -pthread -x c++ -o "$OUT/$p-cpp" "$DIR/$p.cpp.txt"   # .cpp.txt: el repositorio es 100 % C-Forge
    command -v clang++ >/dev/null && clang++ -O2 -pthread -x c++ -o "$OUT/$p-cppc" "$DIR/$p.cpp.txt"
    rustc -O -o "$OUT/$p-rs" "$DIR/$p.rs" 2>/dev/null
  fi
  a=$(ms "$OUT/$p-cf"); ra=$(cat "$OUT/salida")
  b="sin medir"; rb="—"; [ -x "$OUT/$p-cpp" ] && { b=$(ms "$OUT/$p-cpp"); rb=$(cat "$OUT/salida"); }
  bc="sin medir"; rbc="—"; [ -x "$OUT/$p-cppc" ] && { bc=$(ms "$OUT/$p-cppc"); rbc=$(cat "$OUT/salida"); }
  c="sin medir"; rc="—"; [ -x "$OUT/$p-rs" ] && { c=$(ms "$OUT/$p-rs"); rc=$(cat "$OUT/salida"); }
  printf "%-10s %10s %10s %12s %10s   %s | %s | %s | %s\n" "$p" "$a" "$b" "$bc" "$c" "$ra" "$rb" "$rbc" "$rc"
done

#!/bin/sh
# benchmarks/nativo_vs/medir.sh [CFORGE] — compila bench.cfv (--release),
# bench.c (gcc -O2), bench.cpp (g++ -O2) y bench.rs (rustc -C opt-level=3)
# y muestra una tabla en milisegundos con C-Forge / Rust. Comprueba que los
# cuatro den el mismo resultado.
set -e
C=$(cd "$(dirname "${1:-./cforge}")" && pwd)/$(basename "${1:-./cforge}")
D=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d)
"$C" build "$D/bench.cfv" --release -o "$T/cf" >/dev/null
gcc -O2 -o "$T/c" "$D/bench.c"
g++ -O2 -o "$T/cpp" "$D/bench.cpp"
rustc -C opt-level=3 -o "$T/rs" "$D/bench.rs" 2>/dev/null
for x in cf c cpp rs; do "$T/$x" > "$T/$x.txt"; done
echo "$(uname -sm) · gcc $(gcc -dumpversion) · rustc $(rustc --version | cut -d' ' -f2) · $("$C" --version | cut -d' ' -f1-2)"
echo
echo "| Prueba | C-Forge | C | C++ | Rust | C-Forge / Rust |"
echo "|---|---:|---:|---:|---:|---:|"
for p in fib primos adler bucle_suma ordenar; do
  v() { grep "^BENCH $p " "$T/$1.txt" | cut -d' ' -f$2; }
  for x in c cpp rs; do [ "$(v $x 4)" = "$(v cf 4)" ] || { echo "✗ $p: $x da $(v $x 4) y C-Forge $(v cf 4)"; exit 1; }; done
  awk -v p="$p" -v a="$(v cf 3)" -v b="$(v c 3)" -v c="$(v cpp 3)" -v d="$(v rs 3)" 'BEGIN { printf "| %s | %d | %d | %d | %d | %.2f× |\n", p, a, b, c, d, (d > 0 ? a / d : 0) }'
done
rm -rf "$T"

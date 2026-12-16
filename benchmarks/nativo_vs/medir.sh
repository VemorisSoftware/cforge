#!/bin/sh
# benchmarks/nativo_vs/medir.sh [CFORGE] — compila las mismas 5 pruebas en
# C-Forge (--release), C (gcc -O2 y clang -O2), Rust (-C opt-level=3) y, con
# BENCH_CPP=ruta/bench.cpp, C++ (g++ -O2 y clang++ -O2). Todas usan enteros
# de 64 bits y el mismo algoritmo (ordenar usa el ordenamiento de la
# biblioteca de cada lenguaje: qsort en C, std::sort en C++, sort_unstable en
# Rust). Corre cada programa 10 veces (cada corrida mide su mejor de 3) y
# muestra la mediana, en milisegundos, con C-Forge frente al más rápido de
# los otros. Comprueba que todos den el mismo resultado. El repositorio no
# lleva C++ (100 % C-Forge): la versión en C++ está en Fuzz Lab
# (objetivos/cforge/lenguajes/nativo_vs.cpp).
set -e
C=$(cd "$(dirname "${1:-./cforge}")" && pwd)/$(basename "${1:-./cforge}")
D=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d)
VECES=${BENCH_VECES:-10}
"$C" build "$D/bench.cfv" --release -o "$T/cf" >/dev/null
gcc -O2 -o "$T/c_gcc" "$D/bench.c"
L="cf c_gcc"
if command -v clang >/dev/null 2>&1; then clang -O2 -o "$T/c_clang" "$D/bench.c"; L="$L c_clang"; fi
if [ -n "${BENCH_CPP:-}" ]; then
  g++ -O2 -o "$T/cpp_gcc" "$BENCH_CPP"; L="$L cpp_gcc"
  if command -v clang++ >/dev/null 2>&1; then clang++ -O2 -o "$T/cpp_clang" "$BENCH_CPP"; L="$L cpp_clang"; fi
fi
rustc -C opt-level=3 -o "$T/rs" "$D/bench.rs" 2>/dev/null
L="$L rs"
for x in $L; do
  i=0; : > "$T/$x.txt"
  while [ $i -lt "$VECES" ]; do "$T/$x" >> "$T/$x.txt"; i=$((i + 1)); done
done
version() { "$1" --version 2>/dev/null | head -1 | sed 's/.*version //; s/ .*//'; }
echo "$(uname -sm) · gcc $(gcc -dumpversion) · clang $(version clang) · rustc $(rustc --version | cut -d' ' -f2) · $("$C" --version | cut -d' ' -f1-2) · mediana de $VECES corridas"
echo
cab="| Prueba |"; sep="|---|"
for x in $L; do
  case $x in cf) n="C-Forge";; c_gcc) n="C gcc";; c_clang) n="C clang";; cpp_gcc) n="C++ g++";; cpp_clang) n="C++ clang++";; rs) n="Rust";; esac
  cab="$cab $n |"; sep="$sep---:|"
done
echo "$cab C-Forge / el más rápido |"; echo "$sep---:|"
for p in fib primos adler bucle_suma ordenar; do
  ref=$(grep "^BENCH $p " "$T/cf.txt" | head -1 | cut -d' ' -f4)
  fila="| $p |"; mejor=999999999; cf=0
  for x in $L; do
    r=$(grep "^BENCH $p " "$T/$x.txt" | cut -d' ' -f4 | sort -u)
    [ "$r" = "$ref" ] || { echo "✗ $p: $x da $r y C-Forge $ref"; exit 1; }
    m=$(grep "^BENCH $p " "$T/$x.txt" | cut -d' ' -f3 | sort -n | awk '{v[NR] = $1} END {print (NR % 2 ? v[(NR + 1) / 2] : (v[NR / 2] + v[NR / 2 + 1]) / 2)}')
    fila="$fila $m |"
    if [ "$x" = cf ]; then cf=$m; elif awk -v a="$m" -v b="$mejor" 'BEGIN { exit !(a < b) }'; then mejor=$m; fi
  done
  echo "$fila $(awk -v a="$cf" -v b="$mejor" 'BEGIN { printf "%.2f×", (b > 0 ? a / b : 0) }') |"
done
rm -rf "$T"

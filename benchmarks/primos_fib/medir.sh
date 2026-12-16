#!/bin/sh
# benchmarks/primos_fib/medir.sh [CFORGE] — primos hasta 200 000 + fib(30) en
# C-Forge (--release, dentro de funciones y suelto en el nivel superior), C y
# C++ (gcc/g++ y clang/clang++, -O2 y -O3 -march=native), Rust (-C
# opt-level=3) y Java. Todos con enteros de 64 bits y el mismo algoritmo.
# Cada programa corre 10 veces con posix_spawn (crono.c) y se muestra la
# mediana del tiempo de pared, con el arranque del proceso incluido en todos.
set -e
C=$(cd "$(dirname "${1:-./cforge}")" && pwd)/$(basename "${1:-./cforge}")
D=$(cd "$(dirname "$0")" && pwd)
R=$(cd "$D/../.." && pwd)
T=$(mktemp -d)
gcc -O2 -o "$T/crono" "$D/crono.c"
"$C" build "$D/primos_fib.cfv" --release -o "$T/cf" > /dev/null
"$C" build "$R/benchmarks/07_enteros_primos_fib.cfv" --release -o "$T/cf_nivel" > /dev/null
gcc -O2 -o "$T/c_gcc" "$D/primos_fib.c"
gcc -O3 -march=native -o "$T/c_gcc3" "$D/primos_fib.c"
g++ -O2 -x c++ -o "$T/cpp_gcc" "$D/primos_fib.cpp.txt"
L="cf cf_nivel c_gcc c_gcc3 cpp_gcc"
if command -v clang >/dev/null 2>&1; then
  clang -O2 -o "$T/c_clang" "$D/primos_fib.c"; clang -O3 -march=native -o "$T/c_clang3" "$D/primos_fib.c" 2>/dev/null
  clang++ -O2 -x c++ -o "$T/cpp_clang" "$D/primos_fib.cpp.txt"; L="$L c_clang c_clang3 cpp_clang"
fi
rustc -C opt-level=3 -o "$T/rs" "$D/primos_fib.rs" 2>/dev/null; L="$L rs"
if command -v javac >/dev/null 2>&1; then javac -d "$T" "$D/PrimosFib.java"; L="$L java"; fi
esperado="$("$T/cf")"
for x in $L; do
  case $x in
    cf) n="C-Forge --release (en funciones)";; cf_nivel) n="C-Forge --release (nivel superior)";;
    c_gcc) n="C gcc -O2";; c_gcc3) n="C gcc -O3 -march=native";; cpp_gcc) n="C++ g++ -O2";;
    c_clang) n="C clang -O2";; c_clang3) n="C clang -O3 -march=native";; cpp_clang) n="C++ clang++ -O2";;
    rs) n="Rust -C opt-level=3";; java) n="Java";;
  esac
  if [ "$x" = java ]; then cmd="java -cp $T PrimosFib"; else cmd="$T/$x"; fi
  [ "$($cmd 2>/dev/null)" = "$esperado" ] || { echo "✗ $n da otro resultado"; exit 1; }
  printf "%-36s %s\n" "$n" "$("$T/crono" 10 $cmd 2>/dev/null)"
done
rm -rf "$T"

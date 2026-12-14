#!/bin/sh
# benchmarks/tiempo_compilacion/medir.sh CFORGE [FUNCIONES] — tiempo de
# compilación del mismo proyecto en C-Forge, C++ (g++ o clang++) y Rust
# (rustc). Cada compilador: la mejor de 3 corridas, en esta máquina. Los
# tres ejecutables tienen que imprimir lo mismo.
set -e
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
N=${2:-2000}
D=$(cd "$(dirname "$0")" && pwd)
T=$(mktemp -d)
"$C" "$D/generar.cfv" "$T" "$N"
cd "$T"
CXX=${CXX:-g++}
command -v "$CXX" >/dev/null 2>&1 || CXX=clang++
ms() { a=$(date +%s%N); "$@" >/dev/null 2>&1; b=$(date +%s%N); echo $(( (b - a) / 1000000 )); }
mejor() { m=999999999; for v in 1 2 3; do t=$(ms "$@"); [ "$t" -lt "$m" ] && m=$t; done; echo "$m"; }
echo "compilador: $("$C" --version | head -1) · $($CXX --version | head -1) · $(rustc --version)"
echo "| Compilador y modo | ms (mejor de 3) | Resultado |"
echo "|---|---:|---|"
fila() { nombre=$1; salida=$2; shift 2; t=$(mejor "$@"); r=$(./$salida 2>&1 | tail -1); echo "| $nombre | $t | $r |"; }
fila "C-Forge (cforge build)" p_cf "$C" build proyecto.cfv -o p_cf
fila "C-Forge (cforge build --release)" p_cfr "$C" build proyecto.cfv --release -o p_cfr
fila "C++ ($CXX -O0)" p_cpp0 $CXX -O0 proyecto.cpp -o p_cpp0
fila "C++ ($CXX -O2)" p_cpp2 $CXX -O2 proyecto.cpp -o p_cpp2
fila "Rust (rustc, sin optimizar)" p_rs0 rustc proyecto.rs -o p_rs0
fila "Rust (rustc -C opt-level=3)" p_rs3 rustc -C opt-level=3 proyecto.rs -o p_rs3
cd /
rm -rf "$T"

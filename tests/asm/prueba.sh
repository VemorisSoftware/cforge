#!/bin/sh
# tests/asm/prueba.sh CFORGE — cforge asm: el código máquina de una función,
# desensamblado (x86-64 y ARM64 con la stdlib desarma; RISC-V en palabras).
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-asm.XXXXXX)
trap 'rm -rf "$T"' EXIT
export CFORGE_STDLIB="$R/stdlib"
fallas=0
bien() { echo "  ✓ asm: $1"; }
mal() { echo "  ✗ asm: $1"; fallas=$((fallas + 1)); }
printf 'funcion doble(x) { retornar x * 2 }\nfuncion triple(x) { retornar x * 3 }\nmostrar(doble(21) + triple(1))\n' > "$T/app.cfv"
cd "$T"
limite 120 "$C" asm app.cfv --release --target linux > a.txt 2>&1; c=$?   # x86-64 en cualquier máquina
[ $c = 0 ] && grep -q "^\[C-Forge\] doble  (app.cfv, [0-9]* bytes, x86_64)" a.txt && grep -q "^\[C-Forge\] triple " a.txt \
  && grep -Eq "^  0x[0-9a-f]+:  55 +push rbp$" a.txt && grep -Eq "ret$" a.txt && bien "x86-64: las funciones del programa, sintaxis Intel" || mal "x86-64 ($c): $(head -5 a.txt)"
grep -Eq "call 0x[0-9a-f]+  ; [a-z_]+" a.txt && bien "las llamadas llevan el nombre de la función" || mal "sin nombres en las llamadas: $(grep call a.txt | head -3)"
grep -q "\.byte" a.txt && mal "instrucciones sin decodificar: $(grep -c '\.byte' a.txt)" || bien "ninguna instrucción sin decodificar"
limite 120 "$C" asm app.cfv triple --target linux-arm64 > b.txt 2>&1; c=$?
[ $c = 0 ] && grep -q "triple  (app.cfv, [0-9]* bytes, arm64)" b.txt && ! grep -q "doble  (" b.txt && grep -Eq "bl #0x[0-9a-f]+  ; " b.txt \
  && bien "ARM64 con --target, solo la función pedida" || mal "arm64 ($c): $(head -5 b.txt)"
limite 120 "$C" asm app.cfv doble --target linux-riscv64 --en > d.txt 2>&1; c=$?
[ $c = 0 ] && grep -q "raw words shown" d.txt && bien "RISC-V en palabras, mensaje en inglés" || mal "riscv ($c): $(tail -2 d.txt)"
limite 120 "$C" asm app.cfv no_existe > e.txt 2>&1; c=$?
[ $c = 1 ] && grep -q "no hay ninguna función con ese nombre: no_existe" e.txt && bien "función inexistente: error claro y código 1" || mal "no_existe ($c): $(cat e.txt)"
ls /tmp | grep -q "^cforge-asm-" && [ -n "$(find /tmp -maxdepth 1 -name 'cforge-asm-*' -newer app.cfv 2>/dev/null)" ] && mal "dejó el volcado en /tmp" || bien "no deja archivos temporales"
[ $fallas = 0 ]

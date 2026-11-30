#!/bin/sh
# tests/depurar/gdb.sh CFORGE [gdb]: cforge build -g y una sesión de gdb con
# puntos de parada, la pila y las variables (Windows con MinGW gdb, Linux).
set -e
C="$1"; G="${2:-gdb}"
cd "$(dirname "$0")"
dir=$(mktemp -d 2>/dev/null || echo /tmp/cforge-gdb.$$)
mkdir -p "$dir"
salida="$dir/p"
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) salida="$dir/p.exe" ;; esac
"$C" build -g programa.cfv -o "$salida" >/dev/null
test "$("$salida" | tr -d '\r')" = "30"
"$G" -q -batch -ex "source ../../herramientas/gdb/cforge_gdb.py" -ex "break area" -ex "break programa.cfv:19" -ex run -ex "bt 2" -ex next -ex next -ex "info locals" -ex continue -ex "p suma" -ex "delete" -ex continue "$salida" > "$dir/sesion.txt" 2>&1 || true
cat "$dir/sesion.txt"
for esperado in "area (f=Forma.Circulo(0), escala=2)" "programa.cfv:5" "sumar ()" 'nombres = ["a", "b"]' "programa.cfv:19"; do
  grep -qF "$esperado" "$dir/sesion.txt" || { echo "✗ gdb: falta $esperado"; exit 1; }
done
echo "✓ gdb: puntos de parada, pila y variables"

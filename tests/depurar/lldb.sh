#!/bin/sh
# tests/depurar/lldb.sh CFORGE [lldb]: cforge build -g y una sesión de lldb
# con puntos de parada, la pila y las variables (macOS, Windows, Linux).
set -e
C="$1"; L="${2:-lldb}"
cd "$(dirname "$0")"
dir=$(mktemp -d 2>/dev/null || echo /tmp/cforge-lldb.$$)
mkdir -p "$dir"
salida="$dir/p"
case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) salida="$dir/p.exe" ;; esac
"$C" build -g programa.cfv -o "$salida" >/dev/null
test "$("$salida" | tr -d '\r')" = "30"
"$L" -b -o "command script import ../../herramientas/gdb/cforge_lldb.py" -o "b area" -o "b programa.cfv:19" -o run -o bt -o "frame variable" -o continue -o "frame variable suma" -o kill -- "$salida" > "$dir/sesion.txt" 2>&1 || true
cat "$dir/sesion.txt"
for esperado in "area" "programa.cfv:5" "sumar" "programa.cfv:19" "escala"; do
  grep -q "$esperado" "$dir/sesion.txt" || { echo "✗ lldb: falta $esperado"; exit 1; }
done
echo "✓ lldb: puntos de parada, pila y variables"

#!/bin/sh
# tests/expandir/prueba.sh CFORGE — cforge expandir / expand: el programa con
# comptime evaluado, el inglés traducido y los alias de módulos resueltos.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-expandir.XXXXXX)
trap 'rm -rf "$T"' EXIT
export CFORGE_STDLIB="$R/stdlib"
fallas=0
bien() { echo "  ✓ expandir: $1"; }
mal() { echo "  ✗ expandir: $1"; fallas=$((fallas + 1)); }
cd "$T"
cat > app.cfv <<'FIN'
importar "json" como j
function cube(n) { return n * n * n }
sea t = comptime(cube(3) + 1)
sea nombre = "Ana\tB"
si (t > 10) { mostrar(j.json_serializar({"t": t, "n": nombre})) }
coincidir (t) { 28 => mostrar("veintiocho"), _ => mostrar("otro") }
FIN
limite 60 "$C" expandir app.cfv > e.txt 2>&1; c=$?
[ $c = 0 ] && [ "$(head -1 e.txt)" = "// ── app.cfv ──" ] && bien "encabezado con el archivo" || mal "($c): $(head -3 e.txt)"
grep -q "^sea t = (28)$" e.txt && bien "comptime evaluado: sea t = (28)" || mal "comptime: $(grep 'sea t' e.txt)"
grep -q "^funcion cube(n) { retornar n \* n \* n }$" e.txt && bien "el inglés queda en el dialecto que compila" || mal "inglés: $(grep cube e.txt)"
grep -q "mostrar(json_serializar(" e.txt && ! grep -q "j\.json" e.txt && bien "alias de módulo resuelto" || mal "alias: $(grep json e.txt)"
grep -q '28 => mostrar' e.txt && grep -q '"Ana\\tB"' e.txt && bien "=> y los textos como en la fuente" || mal "tokens: $(cat e.txt)"
! grep -q "mem_reservar\|^// ── runtime" e.txt && bien "solo el código del programa (sin runtime ni stdlib)" || mal "trae el runtime"
tail -n +2 e.txt > expandido.cfv
limite 60 "$C" app.cfv > a.txt 2>&1
limite 60 "$C" expandido.cfv > b.txt 2>&1
[ -s a.txt ] && cmp -s a.txt b.txt && bien "lo expandido corre igual que el original" || mal "salidas distintas: $(cat a.txt) / $(cat b.txt)"
limite 60 "$C" expand app.cfv > f.txt 2>&1; c=$?
[ $c = 0 ] && cmp -s e.txt f.txt && bien "expand (inglés) da lo mismo" || mal "expand ($c)"
[ $fallas = 0 ]

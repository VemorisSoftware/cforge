#!/bin/sh
# tests/vigilar/prueba.sh CFORGE — cforge vigilar / watch: recompila al
# cambiar un .cfv (también de una subcarpeta), detiene el programa que sigue
# corriendo antes de lanzar el nuevo y sigue después de un error al
# compilar. CFORGE_VIGILAR_CICLOS hace que termine solo.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-vigilar.XXXXXX)
trap 'rm -rf "$T"' EXIT
export CFORGE_STDLIB="$R/stdlib"
fallas=0
bien() { echo "  ✓ vigilar: $1"; }
mal() { echo "  ✗ vigilar: $1"; fallas=$((fallas + 1)); }
esperar_texto() {   # archivo texto segundos
  i=0; while ! grep -q "$2" "$1" 2>/dev/null; do i=$((i + 1)); [ $i -gt $(($3 * 10)) ] && return 1; sleep 0.1; done; return 0
}

mkdir -p "$T/app/lib"
cd "$T/app"
# 1) v1 corre sin terminar; al cambiar lib/marca.cfv se detiene y corre v2, que termina.
printf 'importar "lib/marca"\nmostrar(marca())\nsi (marca() == "v1") { mientras (verdadero) { dormir(50) } }\n' > principal.cfv
printf 'funcion marca() { retornar "v1" }\n' > lib/marca.cfv
CFORGE_VIGILAR_CICLOS=3 limite 120 "$C" vigilar principal.cfv > "$T/salida.txt" 2>&1 &
V=$!
esperar_texto "$T/salida.txt" "^v1" 60 && bien "compila y ejecuta" || mal "no ejecutó v1: $(cat "$T/salida.txt")"
sleep 1
printf 'funcion marca() { retornar "v2" \n' > lib/marca.cfv
esperar_texto "$T/salida.txt" "esperando cambios" 60 && bien "un error al compilar no lo detiene" || mal "error al compilar: $(cat "$T/salida.txt")"
sleep 1
printf 'funcion marca() { retornar "v2" }\n' > lib/marca.cfv
esperar_texto "$T/salida.txt" "^v2" 60 && bien "recompila al cambiar un .cfv de una subcarpeta" || mal "no ejecutó v2: $(cat "$T/salida.txt")"
wait $V; c=$?
[ $c = 0 ] && bien "termina solo con CFORGE_VIGILAR_CICLOS" || mal "código $c: $(cat "$T/salida.txt")"
n=$(grep -c "^v1" "$T/salida.txt")
[ "$n" = 1 ] && grep -q "cambió lib/marca.cfv" "$T/salida.txt" && bien "v1 se detuvo antes de lanzar v2" || mal "salida: $(cat "$T/salida.txt")"
sleep 0.5
if command -v pgrep >/dev/null && pgrep -f "cforge-vigilar-" >/dev/null; then mal "quedó un programa vivo"; else bien "no queda ningún programa vivo"; fi

# 1b) Un archivo que se guarda en dos tiempos (se vacía y después se
# escribe, como hacen muchos editores) cuenta como un solo cambio.
printf 'importar "lib/paso"\nmostrar(paso())\n' > dos.cfv
printf 'funcion paso() { retornar "uno" }\n' > lib/paso.cfv
CFORGE_VIGILAR_CICLOS=2 limite 120 "$C" vigilar dos.cfv > "$T/dos.txt" 2>&1 &
V=$!
esperar_texto "$T/dos.txt" "^uno" 60 || mal "no ejecutó la primera vez: $(cat "$T/dos.txt")"
sleep 1
: > lib/paso.cfv
sleep 0.05
printf 'funcion paso() { retornar "dos" }\n' > lib/paso.cfv
wait $V; c=$?
n=$(grep -c "recompilando" "$T/dos.txt")
[ $c = 0 ] && [ "$n" = 1 ] && grep -q "^dos" "$T/dos.txt" && bien "un guardado en dos tiempos recompila una sola vez" || mal "guardado en dos tiempos (código $c, $n recompilaciones): $(cat "$T/dos.txt")"

# 2) En inglés.
printf 'mostrar("listo")\n' > "$T/app/solo.cfv"
salida=$(CFORGE_VIGILAR_CICLOS=1 limite 60 "$C" watch solo.cfv 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "watching solo.cfv" && echo "$salida" | grep -q "exited with code 0" && bien "watch en inglés" || mal "watch (código $c): $salida"

[ $fallas = 0 ]

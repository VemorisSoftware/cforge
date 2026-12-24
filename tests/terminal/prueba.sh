#!/bin/sh
# Lo que cforge escribe en la terminal (bootstrap/nativo/terminal.cfv):
#   1. sin terminal (CI, tuberías, "> archivo") la salida es la de siempre,
#      byte por byte: sin colores, sin "\r" y sin barra;
#   2. en una seudoterminal hay verbos alineados, barra de progreso y resumen,
#      todo en stderr, y se respetan NO_COLOR, CLICOLOR_FORCE, --color,
#      --quiet, --verbose, --lang y el ancho.
#   sh tests/terminal/prueba.sh ./cforge
set -eu
C=$1
case "$C" in /*) ;; *) C="$(pwd)/$C" ;; esac
AQUI=$(cd "$(dirname "$0")" && pwd)
export CFORGE_AVISOS_7=0
unset NO_COLOR CLICOLOR_FORCE CFORGE_IDIOMA CFORGE_ANCHO LC_ALL LC_MESSAGES LC_CTYPE 2>/dev/null || true
export LANG=es_CL.UTF-8
TMP=$(mktemp -d)
trap 'cd /; rm -rf "$TMP"' EXIT
T=$TMP
# todo con rutas relativas, dentro de una carpeta temporal
cp "$AQUI/hola.cfv" "$AQUI/error.cfv" "$AQUI/../obsoletas/usa_cbc.cfv" "$T/"
cd "$T"
T=.
WINDOWS=0
case "$(uname -s 2>/dev/null || echo otro)" in MINGW*|MSYS*|CYGWIN*) WINDOWS=1 ;; esac
falla() { echo "  ✗ tests/terminal: $1"; exit 1; }
ESC=$(printf '\033')
CR=$(printf '\r')
sin_control() {
    if grep -q "$ESC" "$1"; then falla "$2: hay colores sin terminal"; fi
    # (en Windows los saltos de línea pueden venir con retorno de carro)
    if [ "$WINDOWS" = 0 ] && grep -q "$CR" "$1"; then falla "$2: hay retornos de carro sin terminal"; fi
}
# archivo sin retornos de carro (para comparar en Windows)
limpio() { tr -d '\r' < "$1"; }

# ── 1. Sin terminal: la salida de siempre ────────────────────────────────
"$C" build hola.cfv -o "$T/hola" --bytes > "$T/o" 2> "$T/e" || falla "build"
n=$(wc -c < "$T/hola" | tr -d ' ')
[ "$(limpio "$T/o")" = "✓ $T/hola ($n bytes)" ] || falla "build sin terminal cambió: $(cat "$T/o")"
[ ! -s "$T/e" ] || falla "build sin terminal escribió en stderr: $(cat "$T/e")"
"$C" build hola.cfv -o "$T/hola" > "$T/o" 2>&1
limpio "$T/o" | grep -q "^✓ $T/hola · .* · nativo$" || falla "build (tamaño legible) cambió: $(cat "$T/o")"
[ "$(wc -l < "$T/o" | tr -d ' ')" = 1 ] || falla "build escribe más de una línea"
sin_control "$T/o" "build"
"$C" check hola.cfv > "$T/o" 2>&1
[ "$(limpio "$T/o")" = "✓ sin errores: hola.cfv" ] || falla "check cambió: $(cat "$T/o")"
if "$C" build error.cfv -o "$T/x" > "$T/o" 2> "$T/e"; then falla "el error debe fallar"; fi
[ ! -s "$T/o" ] || falla "el error escribió en stdout"
cat > "$T/esperado" <<'FIN'
[C-Forge] error.cfv:2:9: variable desconocida y
    2 | mostrar(y)
      |         ^ ¿quisiste decir «x»?
      = más información: cforge explicar E0033
FIN
limpio "$T/e" > "$T/e2"
cmp -s "$T/e2" "$T/esperado" || falla "el error sin terminal cambió: $(cat "$T/e")"
[ "$("$C" hola.cfv 2>&1 | tr -d '\r')" = "hola" ] || falla "ejecutar"
[ "$("$C" run hola.cfv 2>&1 | tr -d '\r')" = "hola" ] || falla "run"
# LANG en inglés no cambia la salida sin terminal
[ "$(LANG=en_US.UTF-8 "$C" check hola.cfv 2>&1 | tr -d '\r')" = "✓ sin errores: hola.cfv" ] || falla "LANG cambió la salida sin terminal"
# --quiet: sin la línea de estado; el error sigue saliendo
[ -z "$("$C" build hola.cfv -o "$T/hola" --quiet 2>&1)" ] || falla "--quiet"
if "$C" build error.cfv -o "$T/x" --quiet > /dev/null 2> "$T/e"; then falla "--quiet y error"; fi
limpio "$T/e" > "$T/e2"
cmp -s "$T/e2" "$T/esperado" || falla "--quiet no debe callar el error"
# --color=never y NO_COLOR, sin terminal: igual que sin nada
"$C" build hola.cfv -o "$T/hola" --color=never > "$T/o" 2>&1; sin_control "$T/o" "--color=never"
grep -q "^✓ " "$T/o" || falla "--color=never cambió el formato"
# color forzado sin terminal: colores sí, barra y "\r" no
"$C" build hola.cfv -o "$T/hola" --color=always > "$T/o" 2> "$T/e"
[ ! -s "$T/o" ] || falla "con estilo, el estado va a stderr"
grep -q "$ESC\[1;32mTerminado$ESC\[0m" "$T/e" || falla "--color=always sin terminal: falta el color"
if grep -q "$CR  " "$T/e" || grep -q "%" "$T/e"; then falla "--color=always sin terminal: no debe haber barra"; fi
CLICOLOR_FORCE=1 "$C" build hola.cfv -o "$T/hola" > "$T/o" 2> "$T/e"
grep -q "$ESC\[1;32mCompilando$ESC\[0m hola (hola.cfv)" "$T/e" || falla "CLICOLOR_FORCE"
NO_COLOR=1 CLICOLOR_FORCE=1 "$C" build hola.cfv -o "$T/hola" > "$T/o" 2>&1; sin_control "$T/o" "NO_COLOR gana a CLICOLOR_FORCE"
# --json: solo JSON
"$C" build hola.cfv -o "$T/hola" --json --color=always > "$T/o" 2> "$T/e"
[ ! -s "$T/e" ] || falla "--json escribió en stderr"
grep -q '^{"salida": ' "$T/o" || falla "--json"
echo "  ✓ terminal: sin terminal, la salida de siempre (sin colores, sin retorno de carro, sin barra)"

# ── 2. En una seudoterminal ──────────────────────────────────────────────
[ "$WINDOWS" = 0 ] || { echo "  - terminal: en Windows no hay seudoterminal; se probó la salida sin terminal"; exit 0; }
command -v python3 >/dev/null 2>&1 || { echo "  - terminal: sin python3, se omite la prueba con seudoterminal"; exit 0; }
P="python3 $AQUI/seudoterminal.py"
$P --ancho 100 -- "$C" build hola.cfv -o "$T/hola" > "$T/t" || falla "build en la terminal"
grep -q "^  $ESC\[1;32mCompilando$ESC\[0m hola (hola.cfv)" "$T/t" || falla "falta «Compilando» alineado y en verde"
grep -q "$CR  $ESC\[1;32mCompilando$ESC\[0m \[[=> ]*\] *[0-9]*,[0-9][0-9] %  *[0-9]*/[0-9]* módulos · " "$T/t" || falla "falta la barra con porcentaje, cuenta y módulo"
grep -q "$CR$ESC\[K   $ESC\[1;32mTerminado$ESC\[0m $T/hola · .* · nativo · [0-9]* módulos en [0-9]*,[0-9][0-9] s" "$T/t" || falla "falta el resumen final"
# la barra se borra: la última línea es el resumen
tail -1 "$T/t" | grep -q "Terminado" || falla "la barra debe borrarse antes del resumen"
# el verbo siempre termina en la columna 12
python3 - "$T/t" <<'PY' || falla "el verbo no queda en 12 columnas o una línea pasa del ancho"
import re, sys
t = open(sys.argv[1], "rb").read().decode("utf-8")
t = re.sub(r"\x1b\[[0-9;]*[mK]", "", t)
n = 0
for linea in re.split(r"[\r\n]+", t):
    if not linea.strip():
        continue
    n += 1
    m = re.match(r"^( *)(\S+) ", linea)
    assert m and len(m.group(1)) + len(m.group(2)) == 12, repr(linea)
    assert len(linea) <= 99, repr(linea)
assert n >= 3
PY
# anchos: nunca se pasa (la terminal no hace salto de línea)
for ancho in 80 60 40 24; do
    $P --ancho $ancho -- "$C" build hola.cfv -o "$T/hola" --release > "$T/t" || falla "ancho $ancho"
    python3 - "$T/t" $ancho <<'PY' || falla "con $ancho columnas la barra se pasa del ancho"
import re, sys
t = open(sys.argv[1], "rb").read().decode("utf-8")
t = re.sub(r"\x1b\[[0-9;]*[mK]", "", t)
ancho = int(sys.argv[2])
for bloque in t.split("\n"):
    partes = bloque.split("\r")
    for i, linea in enumerate(partes):
        barra = "%" in linea and "/" in linea
        if barra:
            assert len(linea) <= ancho - 1, (ancho, linea)
PY
done
# la salida del programa no se mezcla: stdout a una tubería, stderr a la terminal
$P --stdout-tubo "$T/salida" -- "$C" run hola.cfv > "$T/t" || falla "run en la terminal"
[ "$(cat "$T/salida")" = "hola" ] || falla "la salida del programa cambió: $(cat "$T/salida")"
sin_control "$T/salida" "stdout del programa"
# error: rojo, y la barra borrada antes
if $P -- "$C" build error.cfv -o "$T/x" > "$T/t"; then falla "el error debe fallar en la terminal"; fi
grep -q "$CR$ESC\[K$ESC\[1;31merror$ESC\[0m: error.cfv:2:9: variable desconocida y" "$T/t" || falla "error en rojo"
grep -q "$ESC\[1;36m= más información: cforge explicar E0033$ESC\[0m" "$T/t" || falla "nota en cian"
# aviso: amarillo
$P -- "$C" check usa_cbc.cfv > "$T/t" || falla "check con avisos"
grep -q "$ESC\[1;33maviso$ESC\[0m: usa_cbc.cfv:1: aes_cifrar está obsoleta" "$T/t" || falla "aviso en amarillo"
# NO_COLOR: barra sí, colores no
NO_COLOR=1 $P -- "$C" build hola.cfv -o "$T/hola" > "$T/t"
if grep -q "$ESC\[1" "$T/t"; then falla "NO_COLOR: no debe haber colores"; fi
grep -q "$CR  Compilando \[" "$T/t" || falla "NO_COLOR: la barra sigue"
$P -- "$C" build hola.cfv -o "$T/hola" --color=never > "$T/t"
if grep -q "$ESC\[1" "$T/t"; then falla "--color=never: no debe haber colores"; fi
# TERM=dumb: como sin terminal
TERM=dumb $P -- "$C" build hola.cfv -o "$T/hola" > "$T/t"
grep -q "^✓ " "$T/t" || falla "TERM=dumb"
if grep -q "$ESC" "$T/t" || grep -q "%" "$T/t"; then falla "TERM=dumb: no debe haber colores ni barra"; fi
# --quiet: nada
$P -- "$C" build hola.cfv -o "$T/hola" --quiet > "$T/t"
[ ! -s "$T/t" ] || falla "--quiet en la terminal debe callar: $(cat "$T/t")"
# --verbose: una línea por módulo
$P -- "$C" build hola.cfv -o "$T/hola" --verbose > "$T/t"
grep -q "Compilando$ESC\[0m runtime/mem.cfv" "$T/t" || falla "--verbose: falta la lista de módulos"
# inglés: --lang, LANG y CFORGE_IDIOMA
$P -- "$C" build hola.cfv -o "$T/hola" --lang en > "$T/t"
grep -q "Compiling$ESC\[0m hola (hola.cfv)" "$T/t" || falla "--lang en"
grep -q "Finished$ESC\[0m $T/hola · [0-9]*\.[0-9] [KM]B · native · [0-9]* modules in [0-9]*\.[0-9][0-9] s" "$T/t" || falla "--lang en: el resumen entero en inglés y con punto decimal"
LANG=en_US.UTF-8 $P -- "$C" check hola.cfv > "$T/t"
grep -q "Checking$ESC\[0m hola.cfv" "$T/t" || falla "LANG=en_US"
LANG=en_US.UTF-8 $P -- "$C" check hola.cfv --lang es > "$T/t"
grep -q "Verificando$ESC\[0m hola.cfv" "$T/t" || falla "--lang es gana a LANG"
# sin UTF-8 en la terminal: solo ASCII en la barra
LC_ALL=C $P -- "$C" build hola.cfv -o "$T/hola" --release > "$T/t"
grep -q "módulos - " "$T/t" || falla "LC_ALL=C: separador ASCII"
echo "  ✓ terminal: verbos alineados, barra, colores, resumen, --quiet, --verbose, --lang, NO_COLOR y anchos (seudoterminal)"

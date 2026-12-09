#!/bin/sh
# tests/herramientas/prueba.sh COMPILADOR — cforge test --coverage y cforge doc.
set -e
C=$1
D=$(dirname "$0")
T=$(mktemp -d)
salida=$(CFORGE_STDLIB=stdlib "$C" test "$D/cubierto.cfv" --coverage | tr -d '\r')
echo "$salida" | grep -q '^\[OK\]'
echo "$salida" | grep -q 'cubierto.cfv: 7/10 líneas (70.0 %)'
echo "$salida" | grep -q 'sin ejecutar: 7, 11, 13'
# Una prueba que falla también informa la cobertura (y conserva el código).
printf 'afirmar(1 == 2, "adrede")\nmostrar("no")\n' > "$T/falla.cfv"
if CFORGE_STDLIB=stdlib "$C" test "$T/falla.cfv" --coverage > "$T/f.txt" 2>&1; then exit 1; fi
grep -q '1/2 líneas' "$T/f.txt"
"$C" doc "$D/cubierto.cfv" > "$T/doc.md"
grep -q '^## `funcion signo(x)`' "$T/doc.md"
grep -q '^Signo de x como texto.' "$T/doc.md"
grep -q '^## `async funcion doble(x)`' "$T/doc.md"
! grep -q '_privada' "$T/doc.md"
"$C" doc stdlib -o "$T/doc.html" >/dev/null
grep -q '<h2><code>funcion db_abrir(ruta)</code></h2>' "$T/doc.html"
# cforge bindgen: cabecera con macros, extern "C", enum, typedef, include
# local, variádica, float e inline.
CFORGE_STDLIB=stdlib "$C" bindgen "$D/ejemplo.cabecera" --lib c -o "$T/ej.cfv" | grep -q '6 funciones, 7 constantes; 2 omitidas'
grep -q 'extern "c" funcion strlen(s_: texto): largo' "$T/ej.cfv"
grep -q 'extern "c" funcion ej_media(v_: puntero, n_: largo): numero' "$T/ej.cfv"
grep -q 'extern "c" funcion ej_registrar(ctx_: puntero, cb_: puntero, dato_: puntero): entero' "$T/ej.cfv"
grep -q '^sea EJ_AZUL = 6' "$T/ej.cfv"
grep -q '^sea EJ_DESPLAZADO = 16' "$T/ej.cfv"
grep -q 'ej_imprimir: argumentos variables' "$T/ej.cfv"
! grep -q 'ej_doble' "$T/ej.cfv"
# TypeScript (.d.ts) → extern "npm:…".
CFORGE_STDLIB=stdlib "$C" bindgen "$D/ejemplo.tipos.d.ts" --lib demo -o "$T/demo.cfv" | grep -q '6 funciones; 3 omitidas'
grep -q 'extern "npm:demo" funcion saludar(nombre_: texto, veces_: numero): texto' "$T/demo.cfv"
grep -q 'extern "npm:demo" funcion activo(): booleano' "$T/demo.cfv"
grep -q 'extern "npm:demo" funcion registrar(mensaje_: texto)$' "$T/demo.cfv"
grep -q 'extern "npm:demo" funcion opcional(texto__: texto): texto' "$T/demo.cfv"
grep -q 'extern "npm:demo" funcion principal(x_: texto): texto como "default"' "$T/demo.cfv"
grep -q 'identidad: función genérica' "$T/demo.cfv"
grep -q 'juntar: parámetro variable' "$T/demo.cfv"
if [ "$(uname -s)" = Linux ]; then
    printf 'importar "ej"\nmostrar(strlen("hola mundo"))\nmostrar(abs(0 - 42))\n' > "$T/uso.cfv"
    [ "$(cd "$T" && CFORGE_STDLIB="$OLDPWD/stdlib" "$OLDPWD/$C" uso.cfv | tr '\n' ' ')" = "10 42 " ]
fi
# cforge nuevo = cforge new = cforge init (mismo proyecto).
CA=$(cd "$(dirname "$C")" && pwd)/$(basename "$C")
(cd "$T" && mkdir a b && (cd a && "$CA" nuevo saludo >/dev/null) && (cd b && "$CA" new saludo >/dev/null) && diff -r a b)
# Mensaje de cforge build: "✓ salida · N,N KB · tipo"; --bytes y --json.
printf 'mostrar("Hola desde C-Forge")\n' > "$T/hola.cfv"
"$C" build "$T/hola.cfv" --release -o "$T/hola" | tr -d '\r' > "$T/msg.txt"
grep -Eq "^✓ .*hola · [0-9]+,[0-9] KB · nativo\$" "$T/msg.txt"
# El tamaño del mensaje es el real (KB decimales, redondeado a una décima).
bytes=$(wc -c < "$T/hola" | tr -d ' ')
esperado="$((bytes / 1000)),$(( (bytes % 1000 + 50) / 100 ))"
[ $(( (bytes % 1000 + 50) / 100 )) -eq 10 ] && esperado="$((bytes / 1000 + 1)),0"
grep -q " $esperado KB " "$T/msg.txt" || { echo "✗ tamaño: $(cat "$T/msg.txt") (archivo: $bytes bytes, esperaba $esperado KB)"; exit 1; }
"$C" build "$T/hola.cfv" --release -o "$T/hola" --bytes | tr -d '\r' | grep -Eq "^✓ .*hola \([0-9]+ bytes\)\$"
"$C" build "$T/hola.cfv" --release -o "$T/hola" --json | tr -d '\r' | grep -Eq '^\{"salida": ".*", "bytes": [0-9]+, "tipo": "nativo"\}$'
"$C" build "$T/hola.cfv" --release --target windows -o "$T/hola.exe" | tr -d '\r' | grep -q " · Windows x86-64\$"
[ "$(uname -s)" != Linux ] || [ "$("$T/hola")" = "Hola desde C-Forge" ]
# Tamaño de "hola" con --release en Linux x86-64: hasta 45 KB (46 080 bytes; 34 KB hasta la 6.23, antes de la tabla de la pila de llamadas).
"$C" build "$T/hola.cfv" --release --target linux -o "$T/hola_linux" >/dev/null
[ "$(wc -c < "$T/hola_linux")" -le 46080 ] || { echo "hola --release pesa $(wc -c < "$T/hola_linux") bytes (máximo 46080)"; exit 1; }
rm -rf "$T"
echo "  ✓ herramientas: cforge test --coverage (también si falla) y cforge doc (Markdown y HTML) y cforge bindgen"

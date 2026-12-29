#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# tests/migrar/prueba.sh — «cforge migrar --revisar» sobre un proyecto de
# prueba: el informe en español, en inglés y en JSON, el código de salida y
# que no toque ningún archivo. Uso: sh tests/migrar/prueba.sh [ruta/a/cforge]
set -eu
# macOS no trae el comando timeout: sin él, se corre sin límite
command -v timeout > /dev/null 2>&1 || timeout() { shift; "$@"; }
CFORGE=${1:-$(dirname "$0")/../../cforge}
case "$CFORGE" in /*) ;; *) CFORGE="$(pwd)/$CFORGE" ;; esac
cd "$(dirname "$0")"
T=${TMPDIR:-/tmp}/cforge-migrar-prueba.$$
mkdir -p "$T"
trap 'rm -rf "$T"' EXIT
fallar() { echo "  ✗ migrar: $1"; exit 1; }
suma() { cat proyecto/principal.cfv proyecto/lib/pila.cfv | cksum; }
antes=$(suma)

set +e
timeout 120 "$CFORGE" migrar --revisar proyecto --detalle > "$T/es.txt" 2>&1; c1=$?
timeout 120 "$CFORGE" migrate --check proyecto --details > "$T/en.txt" 2>&1; c2=$?
timeout 120 "$CFORGE" migrar --revisar proyecto --json > "$T/json.txt" 2>&1; c3=$?
timeout 120 "$CFORGE" migrar --revisar limpio > "$T/limpio.txt" 2>&1; c4=$?
timeout 120 "$CFORGE" migrar proyecto > "$T/sin.txt" 2>&1; c5=$?
set -e
[ "$c1" = 2 ] && [ "$c2" = 2 ] && [ "$c3" = 2 ] || fallar "con casos a mano tiene que salir con 2 (salió $c1, $c2, $c3)"
[ "$c4" = 0 ] || fallar "un programa que ya pasa el revisor tiene que salir con 0 (salió $c4)"
[ "$c5" = 2 ] || fallar "un proyecto que no compila sin --propiedad no se puede comparar: no se escribe y sale con 2 (salió $c5)"
grep -q "no se escribió nada: no se pudo comparar" "$T/sin.txt" || fallar "falta el motivo por el que no se escribió"
diff -u esperado.es.txt "$T/es.txt" || fallar "el informe en español cambió"
diff -u esperado.en.txt "$T/en.txt" || fallar "el informe en inglés cambió"
diff -u esperado.json "$T/json.txt" || fallar "el informe en JSON cambió"
grep -q "nada que cambiar" "$T/limpio.txt" || fallar "el proyecto limpio no dice «nada que cambiar»"
[ "$antes" = "$(suma)" ] || fallar "--revisar cambió un archivo"
# Escribir (6.29): sobre copias, para no tocar los casos. La salida de los
# programas se captura en Linux, macOS y Windows.
if true; then
    cp -r escribir "$T/esc"; cp -r alias "$T/alias"
    esperada=$(cd "$T/esc" && timeout 60 "$CFORGE" principal.cfv)
    (cd "$T/esc" && timeout 120 "$CFORGE" migrar --diff . > "$T/diff.txt" 2>&1) || true
    grep -q "^+ funcion anotar(&mut lista, x) {" "$T/diff.txt" || fallar "--diff no muestra las líneas nuevas"
    cmp -s escribir/principal.cfv "$T/esc/principal.cfv" || fallar "--diff escribió"
    (cd "$T/esc" && timeout 180 "$CFORGE" migrar . > "$T/esc.txt" 2>&1) || fallar "migrar tenía que escribir y salir con 0: $(tail -2 "$T/esc.txt")"
    grep -q "la misma salida antes y después" "$T/esc.txt" || fallar "migrar no dice que comparó la salida"
    grep -q "pila_apilar(&mut p, \"ñandú\")" "$T/esc/principal.cfv" || fallar "migrar no escribió las marcas en principal.cfv"
    grep -q "funcion pila_apilar(&mut pila, x)" "$T/esc/lib/pila.cfv" || fallar "migrar no escribió las marcas en lib/pila.cfv"
    real=$(cd "$T/esc" && timeout 60 "$CFORGE" --propiedad principal.cfv) || fallar "el programa migrado no pasa el revisor"
    [ "$esperada" = "$real" ] || fallar "el programa migrado no da la misma salida"
    (cd "$T/esc" && timeout 120 "$CFORGE" migrar --revisar . > "$T/esc2.txt" 2>&1) || fallar "después de migrar no tiene que quedar nada"
    grep -q "nada que cambiar" "$T/esc2.txt" || fallar "después de migrar, --revisar tiene que decir «nada que cambiar»"
    set +e; (cd "$T/alias" && timeout 180 "$CFORGE" migrar . > "$T/alias.txt" 2>&1); ca=$?; set -e
    [ "$ca" = 2 ] || fallar "si la salida cambia, migrar tiene que salir con 2 (salió $ca)"
    grep -q "no da la misma salida" "$T/alias.txt" || fallar "migrar no avisa que la salida cambia"
    cmp -s alias/principal.cfv "$T/alias/principal.cfv" || fallar "migrar escribió aunque la salida cambia"
    (cd "$T/alias" && timeout 180 "$CFORGE" migrar . --sin-comparar > "$T/alias2.txt" 2>&1) || true
    grep -q "// migrar: copia nueva" "$T/alias/principal.cfv" || fallar "con --sin-comparar tiene que escribir, con el comentario junto al copiar"
    echo "  ✓ migrar: escribe los cambios si la salida no cambia, se niega si cambia, y --diff solo muestra"
fi
# El aviso de la 7.0: en build y check de un programa que necesita cambios,
# por stderr y solo si compila; no sale si ya pasa el revisor ni con
# CFORGE_AVISOS_7=0.
cat > "$T/viejo.cfv" <<'FIN'
funcion anotar(lista, x) { lista.agregar(x) }
sea datos = [1]
anotar(datos, 2)
mostrar(longitud(datos))
FIN
printf 'funcion f(lista) { lista.agregar(1) }\nmostrar(desconocida)\n' > "$T/roto.cfv"
CFORGE_AVISOS_7=1 timeout 60 "$CFORGE" check "$T/viejo.cfv" > "$T/a1.txt" 2> "$T/a1.err" || fallar "el aviso no puede hacer fallar check"
grep -q "aviso: en la 7.0 la propiedad" "$T/a1.err" || fallar "falta el aviso de la 7.0 en check"
grep -q "al menos 1 cambio (1 automático)" "$T/a1.err" || fallar "el aviso no cuenta los cambios"
grep -q "aviso" "$T/a1.txt" && fallar "el aviso tiene que ir por stderr"
CFORGE_AVISOS_7=1 CFORGE_IDIOMA=en timeout 60 "$CFORGE" build "$T/viejo.cfv" -o "$T/viejo" > /dev/null 2> "$T/a2.err" || fallar "el aviso no puede hacer fallar build"
grep -q "warning: in 7.0 ownership" "$T/a2.err" || fallar "falta el aviso en inglés en build"
[ "$("$T/viejo")" = 2 ] || fallar "el programa con aviso no corre igual"
CFORGE_AVISOS_7=0 timeout 60 "$CFORGE" check "$T/viejo.cfv" > /dev/null 2> "$T/a3.err"
grep -qF "en la 7.0" "$T/a3.err" && fallar "CFORGE_AVISOS_7=0 no apaga el aviso"
CFORGE_AVISOS_7=1 timeout 60 "$CFORGE" check limpio/principal.cfv --propiedad > /dev/null 2> "$T/a4.err"
grep -qF "en la 7.0" "$T/a4.err" && fallar "con --propiedad no hay aviso"
CFORGE_AVISOS_7=1 timeout 60 "$CFORGE" "$T/viejo.cfv" > /dev/null 2> "$T/a5.err"
grep -qF "en la 7.0" "$T/a5.err" && fallar "al ejecutar un programa no hay aviso (solo en build y check)"
CFORGE_AVISOS_7=1 timeout 60 "$CFORGE" check "$T/roto.cfv" > "$T/a6.txt" 2>&1 && fallar "un programa con un error tiene que fallar"
grep -qF "en la 7.0" "$T/a6.txt" && fallar "con un error de compilación sale solo el error, sin el aviso"
echo "  ✓ migrar: el aviso de la 7.0 sale en build y check (español e inglés), por stderr, y se apaga con CFORGE_AVISOS_7=0"
# «cforge migrar --retiradas»: cambia las funciones retiradas en la 6.29.1,
# agrega la comprobación de nulo donde puede y lista lo demás.
cp -r retiradas "$T/ret"
set +e
CFORGE_AVISOS_OBSOLETAS=0 timeout 120 "$CFORGE" migrar --retiradas "$T/ret" > "$T/ret.txt" 2>&1; r1=$?
CFORGE_AVISOS_OBSOLETAS=0 timeout 120 "$CFORGE" migrate --retired "$T/ret" > "$T/ret2.txt" 2>&1; r2=$?
set -e
[ "$r1" = 2 ] || fallar "--retiradas con un uso a mano tiene que salir con 2 (salió $r1)"
grep -q "2 archivos, 4 cambios" "$T/ret.txt" || fallar "--retiradas no hizo los 4 cambios"
grep -q "a.cfv:11" "$T/ret.txt" || fallar "--retiradas no listó el uso que hay que revisar"
[ "$r2" = 0 ] && grep -q "nothing to change" "$T/ret2.txt" || fallar "la segunda pasada no debe cambiar nada"
grep -q 'si (x == nulo) { lanzar' "$T/ret/a.cfv" || fallar "falta la comprobación de nulo"
grep -q 'if (x == null) { throw' "$T/ret/sub/b.cfv" || fallar "falta la comprobación de nulo en inglés"
grep -q '^// aes_descifrar(no tocar)' "$T/ret/a.cfv" || fallar "no debe tocar comentarios"
[ "$(CFORGE_AVISOS_7=0 CFORGE_AVISOS_OBSOLETAS=0 timeout 60 "$CFORGE" "$T/ret/a.cfv" 2>&1 | tr -d '\r' | tr '\n' ' ')" = "hola hola hola " ] || fallar "el programa migrado no da lo mismo"
[ "$(CFORGE_AVISOS_7=0 CFORGE_AVISOS_OBSOLETAS=0 timeout 60 "$CFORGE" "$T/ret/sub/b.cfv" 2>&1 | tr -d '\r')" = "hi" ] || fallar "el programa migrado en inglés no da lo mismo"
echo "  ✓ migrar: --revisar da el informe en español, inglés y JSON, por vueltas, sin tocar archivos"

#!/bin/sh
# tests/paquetes/registro.sh COMPILADOR — registro de paquetes de punta a
# punta, con repos git locales: el servidor del registro (escrito en
# C-Forge) lee las versiones de los tags; cforge publish lo registra y
# cforge install nombre[@versión] lo agrega y lo usa.
set -e
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
T=$(mktemp -d)
git_c() { git -c user.name=cforge -c user.email=ci@c-forge.org -c init.defaultBranch=main "$@"; }
PUERTO=$((20000 + $$ % 20000))

mkdir -p "$T/repos/vemoris/saludos"
cd "$T/repos/vemoris/saludos"
printf '[paquete]\nnombre = "saludos"\nrepo = "vemoris/saludos"\ndescripcion = "Saludos"\nprincipal = "saludos.cfv"\n' > cforge.toml
printf 'funcion saludar(n) { retornar "hola " + n }\n' > saludos.cfv
git_c init -q && git_c add -A && git_c commit -qm v1 && git_c tag v0.1.0
printf 'funcion saludar(n) { retornar "¡hola, " + n + "!" }\n' > saludos.cfv
git_c commit -qam v2 && git_c tag v0.2.0

export CFORGE_GIT_BASE="file://$T/repos/"
export CFORGE_HOME="$T/home"
export CFORGE_STDLIB="$R/stdlib"
export CFORGE_REGISTRO="http://127.0.0.1:$PUERTO"
REGISTRO_MAX=6 REGISTRO_DATOS="$T/registro.json" REGISTRO_PUERTO=$PUERTO "$C" "$R/herramientas/registro/registro.cfv" > "$T/registro.log" 2>&1 &
SRV=$!
trap 'kill $SRV 2>/dev/null || true; rm -rf "$T"' EXIT
i=0; until curl -s "$CFORGE_REGISTRO/api/paquetes" >/dev/null 2>&1; do i=$((i+1)); [ $i -lt 50 ] || { echo "  ✗ el registro no levantó"; cat "$T/registro.log"; exit 1; }; sleep 0.2; done

cd "$T/repos/vemoris/saludos"
"$C" publish | grep -q '"ultima":"v0.2.0"'
cd "$T"
"$C" init app >/dev/null
cd app
"$C" install saludos >/dev/null
grep -q '^saludos = "vemoris/saludos@v0.2.0"' cforge.toml
printf 'importar "saludos"\nmostrar(saludar("mundo"))\n' > principal.cfv
[ "$("$C" run | tr -d '\r')" = "¡hola, mundo!" ]
"$C" install saludos@0.1.0 >/dev/null
grep -q '^saludos = "vemoris/saludos@v0.1.0"' cforge.toml
[ "$("$C" run | tr -d '\r')" = "hola mundo" ]
if "$C" install no_existe >/dev/null 2>&1; then echo "  ✗ instaló un paquete que no existe"; exit 1; fi
curl -s "$CFORGE_REGISTRO/api/paquetes/saludos" | grep -q '"versiones":\["v0.1.0","v0.2.0"\]'
echo "  ✓ registro: servidor en C-Forge, cforge publish, cforge install nombre[@versión] y tags como versiones"

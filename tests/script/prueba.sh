#!/bin/sh
# tests/script/prueba.sh CFORGE — cforge script: un archivo suelto con sus
# dependencias en la cabecera (//! [dependencias]), con un repositorio git
# local (CFORGE_GIT_BASE=file://...). También "#!" en la primera línea y un
# cforge.toml de una carpeta superior que el script no debe usar.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-script.XXXXXX)
trap 'rm -rf "$T"' EXIT
nativa() { if command -v cygpath >/dev/null 2>&1; then cygpath -m "$1"; else echo "$1"; fi; }
git_c() { git -c user.name=cforge -c user.email=ci@c-forge.org -c init.defaultBranch=main "$@"; }
fallas=0
bien() { echo "  ✓ script: $1"; }
mal() { echo "  ✗ script: $1"; fallas=$((fallas + 1)); }

mkdir -p "$T/repos/vemoris/textos"
(cd "$T/repos/vemoris/textos" && printf 'funcion gritar(s) { retornar texto_mayusculas(s) + "!" }\n' > textos.cfv && git_c init -q && git_c add -A && git_c commit -qm v1 && git_c tag v1.0.0)
export CFORGE_GIT_BASE="file:///$(nativa "$T/repos" | sed 's#^/##')/"
export CFORGE_HOME="$(nativa "$T/home")"
export CFORGE_STDLIB="$(nativa "$R/stdlib")"

# Un proyecto arriba, con otra dependencia: el script no debe usarlo.
mkdir -p "$T/proyecto/herramientas"
printf '[paquete]\nnombre = "otro"\nprincipal = "principal.cfv"\n\n[dependencias]\nnada = "vemoris/no-existe"\n' > "$T/proyecto/cforge.toml"
cat > "$T/proyecto/herramientas/saludar.cfv" <<'EOF'
#!/usr/bin/env -S cforge script
//! Saluda fuerte.
//! [dependencias]
//! textos = "vemoris/textos@v1.0.0"
importar "textos"
mostrar(gritar("hola " + argumentos()[0]))
EOF
cd "$T/proyecto/herramientas"
# si tarda, deja qué procesos siguen vivos y el rastro de git (para diagnosticar)
( sleep 45; ps -ax -o pid,ppid,stat,etime,command 2>/dev/null | grep -E "cforge|git|herramienta" | grep -v grep ) > "$T/diag.txt" 2>&1 &
VIGIA=$!
(GIT_TRACE="$(nativa "$T/git.trace")"; export GIT_TRACE; limite 120 "$C" script saludar.cfv mundo > "$T/out.txt" 2>"$T/err.txt"); c=$?; salida=$(tr -d '\r' < "$T/out.txt")
kill $VIGIA 2>/dev/null; wait $VIGIA 2>/dev/null
[ $c = 0 ] && [ "$salida" = "HOLA MUNDO!" ] && bien "dependencia de la cabecera, con argumentos" || {
  mal "primera vez (código $c): $salida / $(cat "$T/err.txt")"
  echo "--- procesos a los 45 s:"; cat "$T/diag.txt" 2>/dev/null
  echo "--- últimas líneas de GIT_TRACE:"; tail -15 "$T/git.trace" 2>/dev/null
}
grep -q "vemoris/textos" "$T/err.txt" && bien "la descarga se informa por la salida de errores, no se mezcla con la del script" || mal "mensajes de descarga: $(cat "$T/err.txt")"
lock=$(ls "$CFORGE_HOME"/scripts/*/cforge.lock 2>/dev/null | head -1)
[ -n "$lock" ] && grep -Eq '^textos = "vemoris/textos@v1.0.0#[0-9a-f]{40}#sha256:[0-9a-f]{64}' "$lock" && bien "cforge.lock propio en la caché del script" || mal "sin cforge.lock en la caché: $(ls -R "$CFORGE_HOME" 2>&1 | head -5)"

# Segunda vez, sin el repositorio: usa la caché.
mv "$T/repos" "$T/repos.fuera"
limite 120 "$C" script saludar.cfv otra > "$T/out.txt" 2>&1; c=$?; salida=$(tr -d '\r' < "$T/out.txt")
[ $c = 0 ] && [ "$salida" = "HOLA OTRA!" ] && bien "segunda vez sin red: usa la caché" || mal "segunda vez (código $c): $salida"
mv "$T/repos.fuera" "$T/repos"

# Sin cabecera: igual que cforge archivo.cfv.
printf '#!/usr/bin/env -S cforge script\nmostrar(1 + 2)\n' > "$T/simple.cfv"
limite 60 "$C" script "$T/simple.cfv" > "$T/out.txt" 2>&1; c=$?; salida=$(tr -d '\r' < "$T/out.txt")
[ $c = 0 ] && [ "$salida" = "3" ] && bien "sin dependencias y con #!" || mal "sin dependencias (código $c): $salida"

# Ejecutable directo con #! (Linux y macOS).
if [ "$(uname -s)" != "${uname_windows:-x}" ] && command -v env >/dev/null; then
  mkdir -p "$T/bin"; ln -sf "$C" "$T/bin/cforge"; chmod +x "$T/simple.cfv"
  PATH="$T/bin:$PATH" limite 60 "$T/simple.cfv" > "$T/out.txt" 2>&1; c=$?; salida=$(tr -d '\r' < "$T/out.txt")
  case "$(uname -s)" in MINGW*|MSYS*|CYGWIN*) bien "#! directo: no aplica en Windows" ;;
    *) [ $c = 0 ] && [ "$salida" = "3" ] && bien "./archivo.cfv directo con #!" || mal "#! directo (código $c): $salida" ;; esac
fi

# Una línea con error: el número de línea no cambia por el #!.
printf '#!/usr/bin/env -S cforge script\nsea a = 1\nmostrar(b)\n' > "$T/error.cfv"
salida=$(limite 60 "$C" script "$T/error.cfv" 2>&1); c=$?
[ $c != 0 ] && echo "$salida" | grep -q "error.cfv:3:" && bien "errores con la línea correcta" || mal "línea del error (código $c): $salida"

[ $fallas = 0 ]

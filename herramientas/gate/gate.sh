#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# herramientas/gate/gate.sh — corre las comprobaciones de release-check en
# paralelo (todos los núcleos) y se salta las que ya pasaron con las mismas
# entradas (caché en .cache-gate/).
#
#   sh herramientas/gate/gate.sh COMPROBACIÓN…        (lo llama make release-check)
#
# Variables: GATE_TRABAJOS (por defecto, los núcleos), GATE_SIN_CACHE=1,
# GATE_TIEMPO (límite por comprobación en segundos; 1500), MAKE.
#
# La clave de caché de una comprobación es el SHA-256 de: el binario
# ./cforge, el Makefile, este archivo y el contenido (según git, con lo que
# esté sin confirmar) de las carpetas que su receta nombra. Si la receta no
# nombra ninguna, entra todo el repositorio. Una comprobación que falla o
# pasa su límite de tiempo nunca queda en caché.
set -u
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
cd "$RAIZ"
MAKE=${MAKE:-make}
TRABAJOS=${GATE_TRABAJOS:-$(nproc 2>/dev/null || sysctl -n hw.ncpu 2>/dev/null || echo 2)}
LIMITE=${GATE_TIEMPO:-1500}
CACHE="$RAIZ/.cache-gate"
SALIDA=$(mktemp -d /tmp/cforge-gate.XXXXXX)
mkdir -p "$CACHE"
suma() { if command -v sha256sum >/dev/null 2>&1; then sha256sum | cut -d' ' -f1; else shasum -a 256 | cut -d' ' -f1; fi; }
BINARIO=$(suma < ./cforge)

# Carpetas y archivos que nombra la receta de una comprobación.
entradas() {
    awk -v t="$1:" '$1 == t { dentro = 1; next } dentro && /^[^\t#]/ && !/^$/ { dentro = 0 } dentro { print }' Makefile |
        grep -oE '(tests/[a-z_]+|ejemplos|benchmarks|site|docs|herramientas/[a-z_-]+|registry|runtime|bootstrap|packaging|completions|capabilities\.json|main\.cfv|README\.md|install\.sh|install\.ps1|CHANGELOG\.md)' | sort -u
}

clave() {
    rutas=$(entradas "$1")
    [ -n "$rutas" ] && rutas="$rutas stdlib" || rutas="."
    {
        echo "$1 $BINARIO"
        suma < Makefile
        suma < herramientas/gate/gate.sh
        # shellcheck disable=SC2086
        git ls-files -s -- $rutas 2>/dev/null
        git status --porcelain -- $rutas 2>/dev/null
        git diff -- $rutas 2>/dev/null
    } | suma
}

uno() {
    t=$1
    k=$(clave "$t")
    if [ -z "${GATE_SIN_CACHE:-}" ] && [ -f "$CACHE/$t" ] && [ "$(sed -n 1p "$CACHE/$t")" = "$k" ]; then
        sed -n '2,$p' "$CACHE/$t" > "$SALIDA/$t.log"
        echo "cache 0" > "$SALIDA/$t.estado"
        return 0
    fi
    inicio=$(date +%s)
    GATE_YA_COMPILADO=1 timeout "$LIMITE" "$MAKE" --no-print-directory "$t" > "$SALIDA/$t.log" 2>&1
    codigo=$?
    echo "$codigo $(( $(date +%s) - inicio ))" > "$SALIDA/$t.estado"
    if [ "$codigo" = 0 ]; then { echo "$k"; grep '✓' "$SALIDA/$t.log" | grep -v 'cforge compilado por la semilla'; } > "$CACHE/$t"; else rm -f "$CACHE/$t"; fi
    return 0
}

if [ "${1:-}" = "--uno" ]; then SALIDA=$3; uno "$2"; exit 0; fi

inicio_total=$(date +%s)
printf '%s\n' "$@" | GATE_TRABAJOS="$TRABAJOS" xargs -P "$TRABAJOS" -I{} sh "$0" --uno {} "$SALIDA"
fallas=0; de_cache=0; corridas=0
for t in "$@"; do
    estado=$(cat "$SALIDA/$t.estado" 2>/dev/null || echo "99 0")
    case "$estado" in
        cache*) de_cache=$((de_cache + 1)); sed 's/$/  (caché)/' "$SALIDA/$t.log" ;;
        0\ *) corridas=$((corridas + 1)); grep '✓\|^  - ' "$SALIDA/$t.log" | grep -v 'cforge compilado por la semilla' | sed "s/\$/  (${estado#0 } s)/" ;;
        124\ *) fallas=$((fallas + 1)); echo "  ✗ $t: pasó el límite de $LIMITE s (se trata como falla)"; tail -5 "$SALIDA/$t.log" ;;
        *) fallas=$((fallas + 1)); echo "  ✗ $t (código ${estado%% *})"; tail -25 "$SALIDA/$t.log" ;;
    esac
done
echo ""
echo "  $# comprobaciones · $corridas corridas · $de_cache de caché · $fallas fallas · $(( $(date +%s) - inicio_total )) s con $TRABAJOS trabajos"
rm -rf "$SALIDA"
[ "$fallas" = 0 ]

#!/bin/sh
# tests/publicar/latest_json.sh — el latest.json que arma la publicación
# (herramientas/publicar/latest_json.py) y las reglas de release.yml sobre él.
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
L="python3 $RAIZ/herramientas/publicar/latest_json.py"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
F=2026-12-27T10:00:00Z
fallas=0
mal() { echo "  ✗ latest.json: $1"; fallas=$((fallas + 1)); }
campo() { python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); [d := d.get(k) if isinstance(d, dict) else None for k in sys.argv[2].split(".")]; print(d if d is not None else "")' "$1" "$2"; }

# una versión que continúa la serie: como siempre
$L nuevo 6.29.2 $F > "$T/a.json" || mal "nuevo 6.29.2 falló"
[ "$(campo "$T/a.json" version)" = 6.29.2 ] && [ -z "$(campo "$T/a.json" actual)" ] && grep -q 'v6.29.2/release-manifest.json' "$T/a.json" || mal "nuevo sin serie anterior: $(cat "$T/a.json")"
head -2 "$T/a.json" | tail -1 | grep -q '^  "version": "6.29.2",$' || mal "«version» tiene que ser el primer campo (install.sh lo lee de ahí)"

# una versión que abre una serie: «version» queda en la serie anterior
$L nuevo 6.30.0 $F --anterior 6.29.5 --fecha-anterior 2026-12-20T00:00:00Z > "$T/b.json" || mal "nuevo 6.30.0 falló"
[ "$(campo "$T/b.json" version)" = 6.29.5 ] && [ "$(campo "$T/b.json" actual.version)" = 6.30.0 ] && grep -q 'v6.29.5/release-manifest.json' "$T/b.json" \
  && [ -n "$(campo "$T/b.json" actual.aviso_es)" ] && [ -n "$(campo "$T/b.json" actual.aviso_en)" ] && [ "$(campo "$T/b.json" released_at)" = 2026-12-20T00:00:00Z ] || mal "nuevo con serie anterior: $(cat "$T/b.json")"
head -2 "$T/b.json" | tail -1 | grep -q '^  "version": "6.29.5",$' || mal "con serie anterior, «version» tiene que ser el primer campo"
# la misma lectura que hace install.sh
una=$(tr -d '\n\r' < "$T/b.json")
[ "$(printf '%s' "$una" | sed -n 's/^[[:space:]]*{[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)".*/\1/p')" = 6.29.5 ] \
  && [ "$(printf '%s' "$una" | sed -n 's/.*"actual"[[:space:]]*:[[:space:]]*{[[:space:]]*"version"[[:space:]]*:[[:space:]]*"\([0-9][0-9]*\.[0-9][0-9]*\.[0-9][0-9]*\)".*/\1/p')" = 6.30.0 ] || mal "install.sh no leería bien el archivo"
if $L nuevo 6.30.0 $F --anterior 6.30.0 --fecha-anterior $F > /dev/null 2>&1; then mal "aceptó una serie anterior que no es anterior"; fi
if $L nuevo 6.30.0 $F --anterior 6.31.0 --fecha-anterior $F > /dev/null 2>&1; then mal "aceptó una serie anterior posterior"; fi
if $L nuevo "6.30.0; rm" $F > /dev/null 2>&1; then mal "aceptó una versión inválida"; fi
if $L nuevo 6.30.0 ayer > /dev/null 2>&1; then mal "aceptó una fecha inválida"; fi

# mantenimiento: sale la 6.29.6 con la 6.30.0 como Latest
$L mantenimiento "$T/b.json" 6.29.6 $F > "$T/c.json" || mal "mantenimiento 6.29.6 falló"
[ "$(campo "$T/c.json" version)" = 6.29.6 ] && [ "$(campo "$T/c.json" released_at)" = $F ] && grep -q 'v6.29.6/release-manifest.json' "$T/c.json" \
  && [ "$(campo "$T/c.json" actual.version)" = 6.30.0 ] && [ "$(campo "$T/c.json" actual.aviso_es)" = "$(campo "$T/b.json" actual.aviso_es)" ] || mal "mantenimiento: $(cat "$T/c.json")"
# nunca baja, repite ni cambia de serie
for v in 6.29.5 6.29.4 6.28.9 6.30.1 6.31.0; do
  if $L mantenimiento "$T/b.json" $v $F > "$T/no.json" 2>/dev/null; then mal "mantenimiento aceptó la $v sobre la 6.29.5"; fi
  [ -s "$T/no.json" ] && mal "mantenimiento escribió algo al rechazar la $v"
done
# la Latest no abre una serie: nada que cambiar (código 10)
$L mantenimiento "$T/a.json" 6.29.3 $F > "$T/no.json" 2>/dev/null; [ $? = 10 ] && [ ! -s "$T/no.json" ] || mal "sin «actual» tenía que salir con 10 y sin escribir"
# archivos dañados
for malo in 'no es json' '[]' '{"version": "6.29.5", "actual": 7}' '{"version": "6.29.5", "actual": {"version": "x"}}' '{"version": 5, "actual": {"version": "6.30.0"}}'; do
  printf '%s' "$malo" > "$T/m.json"
  $L mantenimiento "$T/m.json" 6.29.6 $F > "$T/no.json" 2>/dev/null; c=$?
  { [ $c = 1 ] && [ ! -s "$T/no.json" ]; } || mal "archivo dañado ($malo): código $c"
done

# es-ultima
[ "$($L es-ultima 6.29.2 v6.29.1)" = si ] && [ "$($L es-ultima 6.29.3 v6.30.0)" = no ] && [ "$($L es-ultima 6.30.0 6.30.0)" = no ] && [ "$($L es-ultima 6.30.1 6.30.0)" = si ] || mal "es-ultima"

# release.yml: latest.json queda fuera de la firma Sigstore y de SHA256SUMS
# a propósito. Cambia después de publicado (cuando sale un mantenimiento de
# la serie anterior) y una firma de procedencia vale para un contenido fijo.
# No protege nada por sí solo: «cforge actualizar» comprueba la firma de
# SHA256SUMS de la versión que latest.json nombra y no baja de versión.
Y="$RAIZ/.github/workflows/release.yml"
firmados=$(awk '/uses: actions\/attest-/ { f = 1 } f && /subject-path:/ { p = 1; next } p && /^ +release-assets\// { print; next } p { p = 0; f = 0 }' "$Y")
[ -n "$firmados" ] || mal "no se encontraron los archivos que firma release.yml"
if echo "$firmados" | grep -q 'latest\.json\|release-manifest\|release-assets/\*$'; then mal "release.yml firma latest.json con Sigstore: no debe (cambia después de publicado)"; fi
grep -q 'latest_json.py nuevo' "$Y" || mal "release.yml no arma latest.json con herramientas/publicar/latest_json.py"
grep -q 'latest_json.py mantenimiento' "$Y" || mal "release.yml no actualiza el latest.json de la Latest al publicar un mantenimiento"
[ $fallas = 0 ] && echo "  ✓ latest.json: serie nueva, mantenimiento sin bajar ni cambiar de serie, y fuera de Sigstore a propósito" || exit 1

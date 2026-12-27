#!/bin/sh
# tests/actualizar/prueba.sh CFORGE — cforge actualizar/update y
# desinstalar/uninstall en Linux y macOS, contra los archivos reales y
# firmados de la 6.25.0 (servidos desde 127.0.0.1, sin tocar la red salvo
# para bajarlos la primera vez a .cache-pruebas/).
#
# Comprueba: la última versión ya instalada; actualizar instala el binario
# oficial idéntico byte por byte; SHA256SUMS o paquete alterados se
# rechazan sin tocar nada ni dejar temporales; versiones sin firma se
# rechazan; mensajes en inglés con "update"; un cforge que no está
# instalado no se toca; desinstalar sin --si solo lista y con --si --todo
# borra todo.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
. "$RAIZ/tests/limite.sh"
V=6.25.0
case "$(uname -s)-$(uname -m)" in
  Linux-x86_64) P=linux-x64 ;;
  Linux-aarch64|Linux-arm64) P=linux-arm64 ;;
  Darwin-arm64) P=macos-arm64 ;;
  Darwin-x86_64) P=macos-x64 ;;
  *) echo "  · actualizar: sin paquete para $(uname -s)-$(uname -m), omitido"; exit 0 ;;
esac
# En Rosetta 2 el binario x86-64 corre en un Mac ARM64: el paquete es el del binario.
case "$(file "$C" 2>/dev/null)" in *x86_64*) [ "$P" = macos-arm64 ] && P=macos-x64 ;; esac
PAQ="cforge-$V-$P.tar.gz"
CACHE="$RAIZ/.cache-pruebas/v$V"
mkdir -p "$CACHE"
for f in SHA256SUMS SHA256SUMS.sig "$PAQ"; do
  [ -s "$CACHE/$f" ] || limite 120 curl -fsSL --retry 3 -o "$CACHE/$f" "https://github.com/VemorisSoftware/cforge/releases/download/v$V/$f" \
    || { echo "  ✗ actualizar: no se pudo bajar $f de la 6.25.0"; exit 1; }
done

T=$(mktemp -d /tmp/cforge-prueba-actualizar.XXXXXX)
D="$T/srv/releases/download/v$V"
mkdir -p "$D" "$T/srv/releases/latest/download"
cp "$CACHE/SHA256SUMS" "$CACHE/SHA256SUMS.sig" "$CACHE/$PAQ" "$D/"
printf '{"version": "%s"}\n' "$V" > "$T/srv/releases/latest/download/latest.json"
PUERTO=$((18000 + $$ % 2000))
python3 -m http.server "$PUERTO" --bind 127.0.0.1 --directory "$T/srv" > "$T/srv.log" 2>&1 &
SRV=$!
trap 'kill $SRV 2>/dev/null; rm -rf "$T"' EXIT
i=0; while ! curl -fs "http://127.0.0.1:$PUERTO/releases/latest/download/latest.json" >/dev/null 2>&1; do i=$((i + 1)); [ $i -gt 50 ] && { echo "  ✗ actualizar: el servidor local no arrancó"; exit 1; }; sleep 0.1; done

export CFORGE_GITHUB_URL="http://127.0.0.1:$PUERTO" NO_PROXY=127.0.0.1 no_proxy=127.0.0.1
export HOME="$T/casa" XDG_DATA_HOME="$T/casa/.local/share" TMPDIR="$T/tmp"
mkdir -p "$TMPDIR" "$HOME/.cforge/paquetes"
unset CFORGE_STDLIB CFORGE_HOME
fallas=0
mal() { echo "  ✗ actualizar: $1"; fallas=$((fallas + 1)); }
bien() { echo "  ✓ actualizar: $1"; }
instalar_prueba() {
  rm -rf "$T/pre"; mkdir -p "$T/pre/bin" "$T/pre/lib/cforge"
  cp "$C" "$T/pre/bin/cforge"; cp -R "$RAIZ/stdlib" "$T/pre/lib/cforge/stdlib"
  ln -sf cforge "$T/pre/bin/c-forge"
}
CF="$T/pre/bin/cforge"
sumar() { if command -v sha256sum >/dev/null; then sha256sum "$1" | cut -c1-64; else shasum -a 256 "$1" | cut -c1-64; fi; }

instalar_prueba
# la versión de este cforge, como si fuera la última publicada
ESTA=$("$C" --version | sed -n 's/^C-Forge \([0-9][0-9.]*\).*/\1/p')
printf '{"version": "%s"}\n' "$ESTA" > "$T/srv/releases/latest/download/latest.json"
salida=$(limite 120 "$CF" actualizar 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "ya tienes la última versión: $ESTA" && bien "ya es la última" || mal "ya es la última (código $c): $salida"

salida=$(limite 120 "$CF" update 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "you already have the latest version: $ESTA" && bien "update en inglés" || mal "update en inglés (código $c): $salida"

# latest.json con una versión nueva que no continúa la serie («actual»):
# sin --si se explica y se queda en la serie; con --si va a la nueva.
printf '{"version": "%s", "actual": {"version": "99.0.0", "aviso_es": "AVISO\\u001b[31m DE PRUEBA", "aviso_en": "TEST NOTICE"}}\n' "$ESTA" > "$T/srv/releases/latest/download/latest.json"
antes=$(sumar "$CF")
salida=$(limite 120 "$CF" actualizar 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "hay una versión nueva, la 99.0.0" && echo "$salida" | grep -q "cforge migrar --revisar" \
  && echo "$salida" | grep -q "cforge actualizar --si" && echo "$salida" | grep -q "AVISO .31m DE PRUEBA" \
  && echo "$salida" | grep -q "ya tienes la última versión: $ESTA" && [ "$(sumar "$CF")" = "$antes" ] \
  && bien "versión de otra serie: explica, ofrece revisar y se queda en la serie" || mal "versión de otra serie sin --si (código $c): $salida"
if printf '%s' "$salida" | grep -q "$(printf '\033')"; then mal "el aviso de la red llegó con caracteres de control"; else bien "el aviso de la red se muestra sin caracteres de control"; fi
salida=$(limite 120 "$CF" update 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "there is a new version, 99.0.0" && echo "$salida" | grep -q "TEST NOTICE" && echo "$salida" | grep -q "cforge update --yes" \
  && bien "versión de otra serie, en inglés" || mal "versión de otra serie, en inglés (código $c): $salida"
salida=$(limite 120 "$CF" actualizar --si 2>&1); c=$?
[ $c = 1 ] && echo "$salida" | grep -q "99.0.0" && [ "$(sumar "$CF")" = "$antes" ] \
  && bien "con --si va a la versión nueva (aquí no existe: falla sin tocar nada)" || mal "versión de otra serie con --si (código $c): $salida"
# quien ya está en la serie nueva sigue en ella aunque «version» diga la anterior
printf '{"version": "%s", "actual": {"version": "%s"}}\n' "$V" "$ESTA" > "$T/srv/releases/latest/download/latest.json"
salida=$(limite 120 "$CF" actualizar 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "ya tienes la última versión: $ESTA" && ! echo "$salida" | grep -q "hay una versión nueva" \
  && bien "en la serie nueva: sigue en ella" || mal "en la serie nueva (código $c): $salida"
# «actual» dañado o con una versión que no es una versión: se ignora y manda «version»
n=0
for roto in '"actual": "99.0.0"' '"actual": 7' '"actual": null' '"actual": []' '"actual": {}' '"actual": {"version": 99}' \
    '"actual": {"version": null}' '"actual": {"version": "99"}' '"actual": {"version": "99.0.0; rm -rf ~"}' \
    '"actual": {"version": "../../99.0.0"}' '"actual": {"version": ""}' '"actual": {"version": "99.0.0", "aviso_es": 5, "aviso_en": ["x"]}'; do
  printf '{"version": "%s", %s}\n' "$ESTA" "$roto" > "$T/srv/releases/latest/download/latest.json"
  antes=$(sumar "$CF")
  salida=$(limite 120 "$CF" actualizar 2>&1); c=$?
  if [ $c = 0 ] && echo "$salida" | grep -q "ya tienes la última versión: $ESTA" && [ "$(sumar "$CF")" = "$antes" ]; then n=$((n + 1)); else mal "«actual» dañado ($roto) (código $c): $salida"; fi
  case "$roto" in *aviso_es*) echo "$salida" | grep -q "hay una versión nueva, la 99.0.0" || mal "aviso que no es texto: tenía que anunciar la versión igual: $salida" ;;
    *) if echo "$salida" | grep -q "hay una versión nueva"; then mal "«actual» dañado ($roto): no tenía que anunciar nada: $salida"; fi ;; esac
done
[ $n = 12 ] && bien "«actual» dañado o con versión inválida: se ignora (12 formas)"
# con --si y una versión inválida tampoco se sale de «version»
printf '{"version": "%s", "actual": {"version": "99.0.0; rm -rf ~"}}\n' "$ESTA" > "$T/srv/releases/latest/download/latest.json"
salida=$(limite 120 "$CF" actualizar --si 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "ya tienes la última versión: $ESTA" && bien "versión inválida con --si: se ignora" || mal "versión inválida con --si (código $c): $salida"
# sin el campo «actual»: como siempre
printf '{"version": "%s"}\n' "$ESTA" > "$T/srv/releases/latest/download/latest.json"
salida=$(limite 120 "$CF" actualizar 2>&1); c=$?
[ $c = 0 ] && echo "$salida" | grep -q "ya tienes la última versión: $ESTA" && ! echo "$salida" | grep -q "hay una versión nueva" \
  && bien "latest.json sin «actual»: como siempre" || mal "sin «actual» (código $c): $salida"
printf '{"version": "%s"}\n' "$V" > "$T/srv/releases/latest/download/latest.json"

# más nueva que la publicada: no se baja de versión sin pedirlo
if [ "$ESTA" != "$V" ]; then
  antes=$(sumar "$CF")
  salida=$(limite 120 "$CF" actualizar 2>&1); c=$?
  [ $c = 0 ] && echo "$salida" | grep -q "tienes la $ESTA y la última publicada es la $V: no se cambia" && [ "$(sumar "$CF")" = "$antes" ] \
    && bien "más nueva que la publicada: no la cambia" || mal "más nueva (código $c): $salida"
fi

echo "# alterado" >> "$D/SHA256SUMS"
antes=$(sumar "$CF")
salida=$(limite 120 "$CF" actualizar --forzar 2>&1); c=$?
[ $c = 1 ] && echo "$salida" | grep -q "la firma de SHA256SUMS no corresponde" && [ "$(sumar "$CF")" = "$antes" ] && bien "SHA256SUMS alterado: rechazado, nada cambió" || mal "SHA256SUMS alterado (código $c): $salida"
cp "$CACHE/SHA256SUMS" "$D/SHA256SUMS"

printf 'x' >> "$D/$PAQ"
salida=$(limite 120 "$CF" actualizar --forzar 2>&1); c=$?
[ $c = 1 ] && echo "$salida" | grep -q "no coincide con SHA256SUMS" && [ "$(sumar "$CF")" = "$antes" ] && bien "paquete alterado: rechazado, nada cambió" || mal "paquete alterado (código $c): $salida"
cp "$CACHE/$PAQ" "$D/$PAQ"
[ -z "$(ls -A "$TMPDIR")" ] && bien "sin temporales después de fallar" || mal "quedaron temporales: $(ls "$TMPDIR")"

salida=$(limite 120 "$CF" actualizar --version 6.24.2 2>&1); c=$?
[ $c = 1 ] && echo "$salida" | grep -q "anterior a las firmas" && bien "versión sin firma: rechazada" || mal "versión sin firma (código $c): $salida"

salida=$(limite 120 "$C" actualizar 2>&1); c=$?
[ $c = 1 ] && echo "$salida" | grep -q "no está instalado con install.sh" && bien "cforge sin instalar: no se toca" || mal "cforge sin instalar (código $c): $salida"

salida=$(limite 300 "$CF" actualizar --forzar 2>&1); c=$?
oficial=$(cd "$T" && tar -xzf "$CACHE/$PAQ" "cforge-$V-$P/cforge" && sumar "$T/cforge-$V-$P/cforge")
[ $c = 0 ] && echo "$salida" | grep -q "firma verificada" && [ "$(sumar "$CF")" = "$oficial" ] && [ -L "$T/pre/bin/c-forge" ] \
  && [ -f "$T/pre/lib/cforge/stdlib/json.cfv" ] && [ ! -e "$T/pre/lib/cforge/stdlib.viejo" ] \
  && bien "actualizar instala el binario oficial de la $V (idéntico byte por byte)" || mal "actualizar --forzar (código $c): $salida"

instalar_prueba
# Lo que registra el instalador para el ícono de los .cfv: en Linux, el tipo
# MIME; en macOS, ~/Applications/C-Forge.app.
if [ "$(uname -s)" = Darwin ]; then REGISTRO="$HOME/Applications/C-Forge.app"; mkdir -p "$REGISTRO/Contents"
else REGISTRO="$XDG_DATA_HOME/mime/packages/cforge.xml"; mkdir -p "$(dirname "$REGISTRO")"; touch "$REGISTRO"; fi
salida=$(limite 60 "$CF" desinstalar 2>&1); c=$?
[ $c = 2 ] && echo "$salida" | grep -q "cforge desinstalar --si" && [ -x "$CF" ] && bien "desinstalar sin --si: solo lista" || mal "desinstalar sin --si (código $c): $salida"

salida=$(limite 60 "$CF" uninstall --yes --all 2>&1); c=$?
[ $c = 0 ] && [ -z "$(ls -A "$T/pre/bin")" ] && [ ! -e "$T/pre/lib/cforge" ] && [ ! -e "$REGISTRO" ] && [ ! -e "$HOME/.cforge" ] \
  && bien "uninstall --yes --all: borra binario, enlace, biblioteca, tipos de archivo y caché" || mal "uninstall --yes --all (código $c): $salida"

[ $fallas = 0 ]

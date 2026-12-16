#!/bin/sh
# tests/auditar/prueba.sh CFORGE — cforge auditar / audit con una base de
# avisos firmada por una llave de prueba (servidor local), la firma alterada,
# la caché sin red y --ignorar.
set -u
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
. "$R/tests/limite.sh"
T=$(mktemp -d /tmp/cforge-prueba-auditar.XXXXXX)
fallas=0
bien() { echo "  ✓ auditar: $1"; }
mal() { echo "  ✗ auditar: $1"; fallas=$((fallas + 1)); }
PY=python3; command -v python3 >/dev/null 2>&1 || PY=python
PUERTO=$((20000 + $$ % 20000))
mkdir -p "$T/web" "$T/proyecto" "$T/casa"
cd "$T/web"
"$PY" -m http.server "$PUERTO" --bind 127.0.0.1 > /dev/null 2>&1 &
SERVIDOR=$!
trap 'kill $SERVIDOR 2>/dev/null; rm -rf "$T"' EXIT
openssl genrsa -out llave.pem 2048 > /dev/null 2>&1
N=$(openssl rsa -in llave.pem -noout -modulus 2>/dev/null | sed 's/^Modulus=//' | tr 'A-F' 'a-f')
cat > avisos.json <<'FIN'
{
  "format": 1,
  "avisos": [
    {"id": "CFSA-2026-0001", "paquete": "vemoris/textos", "vulnerables": ">=1.0.0, <1.2.0", "corregida": "1.2.0", "gravedad": "alta",
     "titulo": "Lectura fuera del texto en partir()", "titulo_en": "Out-of-bounds read in split()", "url": "https://example.org/CFSA-2026-0001"},
    {"id": "CFSA-2026-0002", "paquete": "vemoris/json", "vulnerables": "<0.5.0", "corregida": "0.5.0", "gravedad": "media", "titulo": "No afecta a 0.9"},
    {"id": "CFSA-2026-0003", "paquete": "otro/cosa", "vulnerables": "*", "gravedad": "baja", "titulo": "No es dependencia"}
  ]
}
FIN
openssl dgst -sha256 -sign llave.pem -out avisos.json.sig avisos.json
cd "$T/proyecto"
cat > cforge.lock <<'FIN'
textos = "vemoris/textos@^1.0.0#0123456789abcdef0123456789abcdef01234567#sha256:0000000000000000000000000000000000000000000000000000000000000000#v1.1.3"
json = "vemoris/json@v0.9.0#0123456789abcdef0123456789abcdef01234567#sha256:0000000000000000000000000000000000000000000000000000000000000000#v0.9.0"
FIN
export CFORGE_HOME="$T/casa" CFORGE_AVISOS_URL="http://127.0.0.1:$PUERTO/avisos.json" CFORGE_AVISOS_LLAVE_N="$N" CFORGE_STDLIB="$R/stdlib"
i=0; while [ $i -lt 30 ] && ! curl -fs "$CFORGE_AVISOS_URL" > /dev/null 2>&1; do sleep 0.2; i=$((i + 1)); done
limite 120 "$C" auditar > a.txt 2>&1; c=$?
[ $c = 1 ] && grep -q "CFSA-2026-0001  \[alta\]  vemoris/textos 1.1.3" a.txt && grep -q "corregido en 1.2.0: cforge renovar textos" a.txt \
  && ! grep -q "CFSA-2026-0002\|CFSA-2026-0003" a.txt && grep -q "2 dependencia(s), 3 aviso(s) en la base: 1 afectada(s)" a.txt \
  && bien "encuentra el aviso que corresponde por versión (y solo ese); código 1" || mal "auditar ($c): $(cat a.txt)"
grep -q "firma verificada" a.txt && grep -q "ADVERTENCIA: se usa una llave de avisos de prueba" a.txt && bien "firma verificada; la llave de prueba se avisa" || mal "firma: $(head -3 a.txt)"
limite 120 "$C" audit --ignore CFSA-2026-0001 > b.txt 2>&1; c=$?
[ $c = 0 ] && grep -q "none affected (1 ignored)" b.txt && bien "audit --ignore, en inglés: código 0" || mal "--ignore ($c): $(cat b.txt)"
# en una subshell: una asignación delante de una función de sh puede quedar puesta (sh de macOS)
(CFORGE_AVISOS_URL="http://127.0.0.1:1/nada.json"; export CFORGE_AVISOS_URL; limite 120 "$C" auditar > c.txt 2>&1); c=$?
[ $c = 1 ] && grep -q "se usa la última verificada" c.txt && grep -q "CFSA-2026-0001" c.txt && bien "sin red: usa la caché verificada" || mal "caché ($c): $(cat c.txt)"
printf ' ' >> "$T/web/avisos.json"
limite 120 "$C" auditar > d.txt 2>&1; c=$?
[ $c = 2 ] && grep -q "la firma de la base de avisos no es válida: no se usa" d.txt && ! grep -q "CFSA" d.txt && bien "base alterada: no la usa (código 2)" || mal "alterada ($c): $(cat d.txt)"
printf 'x' >> "$T/casa/avisos/avisos.json"
limite 120 "$C" auditar --sin-red > e.txt 2>&1; c=$?
[ $c = 2 ] && grep -q "la base de avisos en caché no tiene firma válida" e.txt && bien "caché alterada: no la usa" || mal "caché alterada ($c): $(cat e.txt)"
mkdir -p "$T/vacio" && cd "$T/vacio"
limite 120 "$C" auditar > f.txt 2>&1; c=$?
[ $c = 0 ] && grep -q "no tiene dependencias en cforge.lock" f.txt && bien "sin dependencias: nada que auditar" || mal "vacío ($c): $(cat f.txt)"
[ $fallas = 0 ]

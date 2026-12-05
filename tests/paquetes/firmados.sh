#!/bin/sh
# tests/paquetes/firmados.sh COMPILADOR — paquetes firmados (formato 2) de
# punta a punta con HTTPS real (CA de prueba de tests/red): cforge pkg
# keygen/build/sign, cforge install nombre y los rechazos (hash, firma,
# clave no autorizada, http, revocación, campos faltantes, rutas inseguras).
set -e
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
R=$(cd "$(dirname "$0")/../.." && pwd)
T=$(mktemp -d)
PUERTO=$((40000 + $$ % 20000))
export CFORGE_STDLIB="$R/stdlib" SSL_CERT_FILE="$R/tests/red/certs/ca.pem" CFORGE_HOME="$T/home"
export CFORGE_INDICE="https://localhost:$PUERTO/index.json"
unset CFORGE_REGISTRO
mkdir -p "$T/web" "$T/saludos"

cat > "$T/https.py" <<'EOF'
import http.server, ssl, sys, os
os.chdir(sys.argv[2])
class H(http.server.SimpleHTTPRequestHandler):
    def log_message(self, *a): pass
s = http.server.HTTPServer(("127.0.0.1", int(sys.argv[1])), H)
c = ssl.SSLContext(ssl.PROTOCOL_TLS_SERVER); c.load_cert_chain(sys.argv[3] + "/servidor.pem", sys.argv[3] + "/servidor.key")
s.socket = c.wrap_socket(s.socket, server_side=True); s.serve_forever()
EOF
python3 "$T/https.py" $PUERTO "$T/web" "$R/tests/red/certs" &
SRV=$!
trap 'kill $SRV 2>/dev/null || true; rm -rf "$T"' EXIT

# Paquete, clave, build reproducible y firma.
cd "$T/saludos"
printf '[paquete]\nnombre = "saludos"\nversion = "1.0.0"\nprincipal = "saludos.cfv"\n' > cforge.toml
printf 'funcion saludar(n) { retornar "¡hola, " + n + "!" }\n' > saludos.cfv
"$C" pkg keygen "$T/clave.pem" > "$T/keygen.txt"
"$C" pkg keygen "$T/otra.pem" > /dev/null
if "$C" pkg keygen "$T/clave.pem" > /dev/null 2>&1; then echo "  ✗ sobrescribió una clave"; exit 1; fi
"$C" pkg build -o "$T/web/saludos-1.0.0.tar.gz" > /dev/null
"$C" pkg build -o "$T/otro.tar.gz" > /dev/null
cmp -s "$T/web/saludos-1.0.0.tar.gz" "$T/otro.tar.gz" || { echo "  ✗ build no reproducible"; exit 1; }
"$C" pkg sign "$T/web/saludos-1.0.0.tar.gz" "$T/clave.pem" saludos 1.0.0 --url "https://localhost:$PUERTO/saludos-1.0.0.tar.gz" > /dev/null
# La clave es PKCS#8 estándar: OpenSSL obtiene la misma clave pública.
if command -v openssl > /dev/null 2>&1; then
    pub=$(openssl pkey -in "$T/clave.pem" -pubout -outform DER | tail -c 32 | od -An -tx1 | tr -d ' \n')
    grep -q "$pub" "$T/keygen.txt" || { echo "  ✗ la clave no coincide con OpenSSL"; exit 1; }
fi

# Índices: el bueno y variantes manipuladas.
python3 - "$T" $PUERTO <<'EOF'
import json, sys, copy, io, tarfile, gzip, subprocess
T, P = sys.argv[1], sys.argv[2]
v = json.load(open(T + "/web/saludos-1.0.0.tar.gz.firma.json"))
def indice(version, clave_pub=None, estado="active", revocar=None):
    claves = {v["key_id"]: v["clave_publica"]} if clave_pub is None else clave_pub
    return {"format": 2, "registry": "prueba", "url": "https://localhost:" + P,
            "publishers": {"vemoris": {"nombre": "Vemoris Software", "github": "VemorisSoftware", "estado": estado, "claves": claves}},
            "revocations": revocar or [], "packages": {"saludos": {"descripcion": "Saludos", "publisher": "vemoris", "licencia": "uso libre", "versiones": {"1.0.0": version}}}}
def escribir(n, d): json.dump(d, open(T + "/web/" + n, "w"))
escribir("index.json", indice(v))
m = copy.deepcopy(v); m["firma"] = ("0" if m["firma"][0] != "0" else "1") + m["firma"][1:]
escribir("firma.json", indice(m))
m = copy.deepcopy(v); m["url"] = m["url"].replace("saludos-1.0.0", "alterado")
escribir("hash.json", indice(m))
escribir("no_autorizada.json", indice(v, clave_pub={}))
escribir("inactivo.json", indice(v, estado="suspended"))
escribir("revocada.json", indice(v, revocar=[{"paquete": "saludos", "version": "1.0.0"}]))
m = copy.deepcopy(v); m["url"] = m["url"].replace("https://", "http://")
escribir("http.json", indice(m))
m = copy.deepcopy(v); del m["firma"]
escribir("sin_firma.json", indice(m))
# Archivo alterado: mismo nombre de paquete, un byte distinto.
datos = bytearray(open(T + "/web/saludos-1.0.0.tar.gz", "rb").read()); datos[-9] ^= 1
open(T + "/web/alterado.tar.gz", "wb").write(bytes(datos))
EOF
cp "$R/tests/paquetes/indice_antiguo.json" "$T/web/viejo.json"

# Instalación correcta en un proyecto.
cd "$T"
"$C" init app > /dev/null
cd app
"$C" install saludos > "$T/install.txt"
grep -q '✓ firma Ed25519 válida' "$T/install.txt"
grep -q '^saludos = "pkg:saludos@1.0.0"' cforge.toml
grep -q '^saludos = "pkg:saludos@1.0.0#registro#sha256:' cforge.lock
printf 'importar "saludos"\nmostrar(saludar("mundo"))\n' > principal.cfv
[ "$("$C" run | tr -d '\r')" = "¡hola, mundo!" ]

# Rechazos: nada se instala.
rechaza() {
    if CFORGE_INDICE="https://localhost:$PUERTO/$1" CFORGE_HOME="$T/vacio" "$C" pkg install saludos > "$T/r.txt" 2>&1; then
        echo "  ✗ aceptó el índice $1"; cat "$T/r.txt"; exit 1
    fi
    grep -qE "$2" "$T/r.txt" || { echo "  ✗ $1: se esperaba «$2»"; cat "$T/r.txt"; exit 1; }
    [ ! -d "$T/vacio/paquetes/registro/saludos" ] || [ ! -f "$T/vacio/paquetes/registro/saludos/1.0.0/.cforge-registro" ] || { echo "  ✗ $1 dejó un paquete instalado"; exit 1; }
}
rechaza firma.json "firma Ed25519 no es válida"
rechaza hash.json "SHA-256 distinto"
rechaza no_autorizada.json "no está autorizada"
rechaza inactivo.json "no está activo"
rechaza revocada.json "revocado|versiones instalables"
if CFORGE_INDICE="https://localhost:$PUERTO/revocada.json" CFORGE_HOME="$T/vacio" "$C" pkg install saludos@1.0.0 > "$T/r.txt" 2>&1; then echo "  ✗ instaló una versión revocada"; exit 1; fi
grep -q "está revocado" "$T/r.txt"
rechaza http.json "no es https"
rechaza sin_firma.json "falta el campo firma"
if [ -f "$T/web/viejo.json" ]; then
    if CFORGE_INDICE="$T/web/viejo.json" CFORGE_HOME="$T/vacio" "$C" pkg install json > /dev/null 2>&1; then echo "  ✗ registry/index.json tiene un paquete instalable sin verificar"; exit 1; fi
fi

# Ruta insegura dentro de un .tar.gz bien firmado: se rechaza al extraer.
mkdir -p "$T/malo"
python3 - "$T" <<'EOF'
import io, tarfile, gzip, sys
T = sys.argv[1]
b = io.BytesIO()
with tarfile.open(fileobj=b, mode="w") as t:
    for nombre, datos in [("cforge.toml", b'[paquete]\nnombre = "malo"\nversion = "1.0.0"\n'), ("../escape.cfv", b"x")]:
        i = tarfile.TarInfo(nombre); i.size = len(datos); t.addfile(i, io.BytesIO(datos))
open(T + "/web/malo-1.0.0.tar.gz", "wb").write(gzip.compress(b.getvalue()))
EOF
"$C" pkg sign "$T/web/malo-1.0.0.tar.gz" "$T/clave.pem" malo 1.0.0 --url "https://localhost:$PUERTO/malo-1.0.0.tar.gz" > /dev/null
python3 - "$T" <<'EOF'
import json, sys
T = sys.argv[1]
d = json.load(open(T + "/web/index.json"))
d["packages"]["malo"] = {"descripcion": "x", "publisher": "vemoris", "licencia": "x", "versiones": {"1.0.0": json.load(open(T + "/web/malo-1.0.0.tar.gz.firma.json"))}}
json.dump(d, open(T + "/web/malo.json", "w"))
EOF
if CFORGE_INDICE="https://localhost:$PUERTO/malo.json" CFORGE_HOME="$T/vacio" "$C" pkg install malo > "$T/r.txt" 2>&1; then echo "  ✗ extrajo una ruta insegura"; exit 1; fi
grep -q "ruta insegura" "$T/r.txt"
[ ! -f "$T/vacio/paquetes/registro/escape.cfv" ] && [ ! -f "$T/vacio/paquetes/registro/malo/escape.cfv" ]

# registry/index.json real: formato 2, sin contadores, y toda versión listada completa.
python3 - "$R/registry/index.json" <<'EOF2'
import json, sys
d = json.load(open(sys.argv[1]))
assert d["format"] == 2, "registry/index.json no es formato 2"
assert "descargas" not in json.dumps(d), "registry/index.json trae descargas"
for n, p in d["packages"].items():
    assert p.get("publisher") in d["publishers"], n + ": publicador desconocido"
    assert p.get("versiones"), n + ": sin versiones"
    for v, e in p["versiones"].items():
        for c in ("url", "sha256", "key_id", "clave_publica", "firma"):
            assert isinstance(e.get(c), str) and e[c], n + " " + v + ": falta " + c
        assert e["url"].startswith("https://"), n + " " + v + ": url sin https"
EOF2
echo "  ✓ paquetes firmados: pkg keygen/build/sign, install por HTTPS con sha256 y Ed25519, y 10 rechazos"

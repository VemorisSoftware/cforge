#!/bin/sh
# Órdenes de proyecto de la 6.29: nuevo --lib, dependencias por ruta,
# --locked / --offline / --frozen, arbol (tree), metadatos (metadata),
# run --example, limpiar (clean) y doc --open. Sin red.
#   sh tests/proyecto/prueba.sh ./cforge
set -eu
C=$1
case "$C" in /*) ;; *) C="$(pwd)/$C" ;; esac
export CFORGE_AVISOS_7=0
unset CFORGE_IDIOMA CFORGE_REGISTRO NO_COLOR CLICOLOR_FORCE 2>/dev/null || true
T=$(mktemp -d)
trap 'rm -rf "$T"' EXIT
export CFORGE_HOME="$T/casa"
falla() { echo "  ✗ tests/proyecto: $1"; exit 1; }
cd "$T"

# ── nuevo --lib: una biblioteca con su prueba y su ejemplo ───────────────
"$C" nuevo saludo --lib > o 2>&1 || falla "nuevo --lib: $(cat o)"
grep -q "^✓ biblioteca creada: saludo/cforge.toml" o || falla "nuevo --lib: mensaje"
[ -f saludo/saludo.cfv ] && [ -f saludo/tests/prueba.cfv ] && [ -f saludo/ejemplos/uso.cfv ] || falla "nuevo --lib: faltan archivos"
[ ! -e ./--lib ] || falla "nuevo --lib no debe crear la carpeta --lib"
grep -q '^tipo = "biblioteca"' saludo/cforge.toml || falla "nuevo --lib: tipo"
(cd saludo && [ "$("$C" test tests/prueba.cfv 2>&1)" = "[OK] saludo" ]) || falla "la prueba de la plantilla no pasa"
"$C" nuevo --lib antes > o 2>&1 && [ -f antes/antes.cfv ] || falla "nuevo --lib nombre (opción primero)"
# el programa de siempre no cambia
"$C" nuevo app > o 2>&1 || falla "nuevo"
[ "$(head -1 o)" = "✓ proyecto creado: app/cforge.toml" ] || falla "nuevo: mensaje"
[ "$(cd app && "$C" run 2>&1)" = "¡Hola desde app!" ] || falla "nuevo: run"

# ── run --example ────────────────────────────────────────────────────────
[ "$(cd saludo && "$C" run --example uso 2>&1)" = "¡Hola, mundo!" ] || falla "run --example"
[ "$(cd saludo && "$C" run --ejemplo uso.cfv 2>&1)" = "¡Hola, mundo!" ] || falla "run --ejemplo"
if (cd saludo && "$C" run --example nada > ../o 2>&1); then falla "un ejemplo que no existe debe fallar"; fi
grep -q "no existe el ejemplo nada. Ejemplos: uso" o || falla "run --example: lista de ejemplos"
if (cd saludo && "$C" run --example > ../o 2>&1); then falla "run --example sin nombre lista y sale con error"; fi
grep -q "Ejemplos: uso" o || falla "run --example sin nombre"
mkdir -p app/ejemplos
printf 'mostrar(argumentos())\n' > app/ejemplos/cuenta.cfv
(cd app && "$C" run --example cuenta a b --quiet > ../o 2>&1) || falla "run --example con argumentos: $(cat o)"
(cd app && "$C" build --example cuenta -o "$T/cuenta" > ../o 2>&1) || falla "build --example: $(cat o)"
[ -x "$T/cuenta" ] || falla "build --example no dejó el ejecutable"

# ── dependencias por ruta ────────────────────────────────────────────────
(cd app && "$C" add ruta:../saludo > ../o 2>&1) || falla "add ruta: $(cat o)"
grep -q '^saludo = "ruta:../saludo"' app/cforge.toml || falla "add ruta: cforge.toml"
grep -q '^saludo = "ruta:../saludo#local"' app/cforge.lock || falla "add ruta: cforge.lock"
printf 'importar "saludo"\nmostrar(saludo_saludar("ruta"))\n' > app/principal.cfv
[ "$(cd app && "$C" run 2>&1)" = "¡Hola, ruta!" ] || falla "importar una dependencia por ruta"
# un cambio en la carpeta se ve sin reinstalar
sed -i.bak 's/¡Hola, /¡Buenas, /' saludo/saludo.cfv
[ "$(cd app && "$C" run 2>&1)" = "¡Buenas, ruta!" ] || falla "la dependencia por ruta debe leerse de su carpeta"
(cd app && "$C" add path:../antes --como otra > ../o 2>&1) || falla "add path: --como"
grep -q '^otra = "path:../antes"' app/cforge.toml || falla "add path: alias"
if (cd app && "$C" add ruta:../no-existe > ../o 2>&1); then falla "add ruta: a una carpeta que no existe debe fallar"; fi
grep -q "no existe la carpeta" o || falla "add ruta: mensaje"

# ── arbol / tree ─────────────────────────────────────────────────────────
(cd app && "$C" arbol > ../o 2>&1) || falla "arbol"
printf 'app v0.1.0\n├── saludo = ruta:../saludo\n└── otra = path:../antes\n' > esperado
cmp -s o esperado || falla "arbol: $(cat o)"
(cd app && "$C" tree --ascii > ../o 2>&1) || falla "tree"
grep -q '^`-- otra = path:../antes$' o || falla "tree --ascii"
[ "$(cd saludo && "$C" tree 2>&1 | tail -1)" = "(no dependencies)" ] || falla "tree sin dependencias"

# ── metadatos / metadata ─────────────────────────────────────────────────
(cd app && "$C" metadatos > ../m.json 2> ../e) || falla "metadatos: $(cat e)"
[ ! -s e ] || falla "metadatos escribió en stderr"
if command -v python3 >/dev/null 2>&1; then
python3 - m.json "$T" <<'PY' || falla "metadatos: el JSON no es el esperado"
import json, os, sys
d = json.load(open(sys.argv[1], encoding="utf-8"))
raiz = os.path.realpath(sys.argv[2])
assert d["formato"] == 1 and d["cforge"]
p = d["paquete"]
assert p["nombre"] == "app" and p["version"] == "0.1.0" and p["tipo"] == "programa"
assert os.path.realpath(p["raiz"]) == os.path.join(raiz, "app")
assert p["principal"].endswith("app/principal.cfv") and p["candado"].endswith("cforge.lock")
assert p["dependencias"] == ["saludo", "otra"]
assert [e["nombre"] for e in d["ejemplos"]] == ["cuenta"]
q = {x["alias"]: x for x in d["paquetes"]}
assert set(q) == {"saludo", "otra"}
s = q["saludo"]
assert s["origen"] == "ruta" and s["descargado"] is True and s["principal"] == "saludo.cfv"
assert s["especificacion"] == "ruta:../saludo" and s["commit"] == "local" and s["dependencias"] == []
PY
fi

# ── --locked / --offline / --frozen ──────────────────────────────────────
(cd app && "$C" build --locked -o "$T/app1" > ../o 2>&1) || falla "build --locked con el lock al día: $(cat o)"
(cd app && "$C" install --frozen > ../o 2>&1) || falla "install --frozen con el lock al día: $(cat o)"
(cd app && "$C" install --lang en > ../o 2>&1) || falla "install --lang en no debe tomar «en» por un paquete: $(cat o)"
cp app/cforge.lock lock.antes
printf 'falta = "usuario/no-existe@1.0.0"\n' >> app/cforge.toml
if (cd app && "$C" build --locked -o "$T/app2" > ../o 2>&1); then falla "--locked debe fallar si falta una dependencia en el lock"; fi
grep -q "cforge.lock no está al día (--locked): falta falta" o || falla "--locked: mensaje: $(cat o)"
if (cd app && "$C" install --locked > ../o 2>&1); then falla "install --locked debe fallar"; fi
cmp -s app/cforge.lock lock.antes || falla "--locked no debe tocar cforge.lock"
if (cd app && "$C" build --offline -o "$T/app2" > ../o 2>&1); then falla "--offline debe fallar si el paquete no está en la caché"; fi
grep -q "sin red (--offline): usuario/no-existe no está en la caché" o || falla "--offline: mensaje: $(cat o)"
if (cd app && "$C" check --frozen > ../o 2>&1); then falla "--frozen debe fallar"; fi
if (cd app && "$C" run --offline > ../o 2>&1); then falla "run --offline debe fallar"; fi
sed -i.bak '/^falta = /d' app/cforge.toml
# un rango sin resolver no se puede resolver sin red
printf 'rango = "usuario/no-existe@^1.0.0"\n' >> app/cforge.toml
if (cd app && "$C" build --offline -o "$T/app2" > ../o 2>&1); then falla "--offline con un rango sin resolver debe fallar"; fi
grep -q "sin red (--offline): el rango de no-existe no está resuelto" o || falla "--offline y rangos: $(cat o)"
sed -i.bak '/^rango = /d' app/cforge.toml
rm -f app/*.bak saludo/*.bak
# un lock con una entrada de más también cuenta como desactualizado
printf 'sobra = "ruta:../x#local"\n' >> app/cforge.lock
if (cd app && "$C" install --locked > ../o 2>&1); then falla "install --locked con el lock distinto debe fallar"; fi
grep -q "cforge.lock no está al día (--locked)" o || falla "install --locked: mensaje"
(cd app && "$C" install > ../o 2>&1) || falla "install"
cmp -s app/cforge.lock lock.antes || falla "install debe dejar el lock como antes"
# las opciones de cforge después del archivo son del programa
printf 'mostrar(argumentos())\n' > args.cfv
"$C" run args.cfv --offline --quiet > o 2>&1 || falla "argumentos del programa"
grep -q -- "--offline" o || falla "run archivo.cfv --offline: el argumento es del programa"

# ── limpiar / clean ──────────────────────────────────────────────────────
(cd app && "$C" build > ../o 2>&1 && "$C" build --example cuenta > ../o 2>&1) || falla "build antes de limpiar: $(cat o)"
[ -f app/principal ] && [ -f app/ejemplos/cuenta ] || falla "build no dejó los ejecutables"
(cd app && "$C" limpiar --simular > ../o 2>&1) || falla "limpiar --simular"
grep -q "^✓ 2 archivos se borrarían, .* por liberar$" o || falla "limpiar --simular: $(cat o)"
[ -f app/principal ] || falla "limpiar --simular no debe borrar"
(cd app && "$C" clean > ../o 2>&1) || falla "clean"
grep -q "^✓ 2 files removed, [0-9]*\.[0-9] [KM]B freed$" o || falla "clean: $(cat o)"
[ ! -e app/principal ] && [ ! -e app/ejemplos/cuenta ] || falla "clean no borró los ejecutables"
[ -f app/principal.cfv ] && [ -f app/ejemplos/cuenta.cfv ] && [ -f app/cforge.toml ] && [ -f app/cforge.lock ] || falla "clean borró algo que no es suyo"
(cd app && "$C" limpiar > ../o 2>&1) || falla "limpiar sin nada"
grep -q "^✓ 0 archivos borrados, 0 B liberados$" o || falla "limpiar sin nada: $(cat o)"
# una carpeta con el nombre del fuente no se toca
mkdir app/ejemplos/otro && printf 'mostrar(1)\n' > app/ejemplos/otro.cfv
(cd app && "$C" limpiar > ../o 2>&1) || falla "limpiar con una carpeta"
[ -d app/ejemplos/otro ] || falla "limpiar no debe borrar carpetas"

# ── doc --open ───────────────────────────────────────────────────────────
mkdir bin
for n in xdg-open open; do
    printf '#!/bin/sh\necho "$1" > "%s/abierto"\n' "$T" > bin/$n
    chmod +x bin/$n
done
(cd saludo && PATH="$T/bin:$PATH" "$C" doc saludo.cfv -o "$T/doc.html" --open > ../o 2>&1) || falla "doc --open: $(cat o)"
[ "$(cat abierto)" = "$T/doc.html" ] || falla "doc --open no abrió la página"
grep -q "saludo_saludar" doc.html || falla "doc --open: la página no tiene la función"
rm -f abierto
(cd saludo && PATH="$T/bin:$PATH" "$C" doc saludo.cfv --abrir > ../o 2>&1) || falla "doc --abrir sin -o: $(cat o)"
case "$(cat abierto)" in *cforge-doc-saludo.html) ;; *) falla "doc --abrir sin -o: $(cat abierto)" ;; esac
rm -f "$(cat abierto)"
if (cd saludo && "$C" doc saludo.cfv -o x.md --open > ../o 2>&1); then falla "doc --open a .md debe fallar"; fi
# sin --open, como antes
(cd saludo && "$C" doc saludo.cfv -o "$T/d.md" > ../o 2>&1) || falla "doc -o"
grep -q "→ $T/d.md" o || falla "doc -o: mensaje"
echo "  ✓ proyecto: nuevo --lib, dependencias por ruta, --locked/--offline/--frozen, arbol, metadatos, run --example, limpiar y doc --open"

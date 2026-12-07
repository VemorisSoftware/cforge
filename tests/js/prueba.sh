#!/bin/sh
# tests/js/prueba.sh COMPILADOR — C-Forge desde JavaScript y TypeScript:
#   · cforge build --wasm: frontera.mjs (textos, bytes, números, errores y
#     recolector) con y sin --release;
#   · cforge build --npm: el paquete de ejemplos/typescript instalado con
#     npm, el ejemplo de Node.js en TypeScript (tsc --strict) y su salida;
#   · los tipos .d.mts: tsc rechaza argumentos de tipo equivocado.
# El navegador (Chromium) lo prueba navegador.py.
set -e
C=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
T=$(mktemp -d)
export CFORGE_STDLIB="$RAIZ/stdlib"
cd "$T"
"$C" build "$RAIZ/tests/js/frontera.cfv" --wasm -o f >/dev/null
node "$RAIZ/tests/js/frontera.mjs" f.mjs
"$C" build "$RAIZ/tests/js/frontera.cfv" --wasm --release -o fr >/dev/null
node "$RAIZ/tests/js/frontera.mjs" fr.mjs >/dev/null
[ -f fr.d.mts ] && [ -f fr.d.ts ]
grep -q 'eco_bytes(b: Uint8Array | ArrayBuffer | number\[\]): Uint8Array;' fr.d.mts
grep -q 'unir(a: string, n: number | bigint, x: number, b: boolean, d: Uint8Array | ArrayBuffer | number\[\]): string;' fr.d.mts
grep -q 'nada(): void;' fr.d.mts

# Paquete npm + ejemplo de Node.js en TypeScript
TSC=""
if command -v tsc >/dev/null 2>&1; then TSC=tsc; else npm install --silent --no-audit --no-fund --prefix "$T/ts" typescript@5 >/dev/null 2>&1 && TSC="$T/ts/node_modules/.bin/tsc"; fi
cp -r "$RAIZ/ejemplos/typescript" ej
cd ej/node
"$C" build ../texto.cfv --npm --release -o texto-cfv > npm.txt
grep -q 'paquete npm en texto-cfv/ (5 funciones exportadas)' npm.txt
grep -q '"name": "texto-cfv"' texto-cfv/package.json
[ -f texto-cfv/texto.wasm ] && [ -f texto-cfv/index.mjs ] && [ -f texto-cfv/index.d.mts ]
npm install --silent --no-audit --no-fund >/dev/null 2>&1
if [ -n "$TSC" ]; then
  "$TSC" -p .
  esperado="3
Hola Desde C-forge
ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad
Uint8Array(3) [ 255, 127, 0 ]
12.5
error de C-Forge: el total no puede ser cero"
  [ "$(node main.js)" = "$esperado" ]
  # los tipos rechazan un argumento equivocado
  mkdir malo
  printf 'import { iniciar } from "texto-cfv";\nconst cf = await iniciar();\ncf.titulo(5);\n' > malo/malo.ts
  sed 's/"main.ts"/"malo.ts"/' tsconfig.json > malo/tsconfig.json
  if "$TSC" -p malo --noEmit > malo.txt 2>&1; then exit 1; fi
  grep -q "not assignable to parameter of type 'string'" malo.txt
  # navegador: el ejemplo compila contra el paquete (tsc, lib DOM)
  cd ../navegador
  cp -r ../node/texto-cfv .
  "$TSC" -p .
  [ -f main.js ]
  echo "  ✓ npm: paquete con .wasm, index.mjs e index.d.mts; ejemplos de TypeScript (Node.js y navegador) con tsc --strict"
else
  echo "  - TypeScript: sin tsc ni npm, se omiten los ejemplos"
fi
cd /; rm -rf "$T"

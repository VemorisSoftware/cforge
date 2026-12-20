#!/bin/sh
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# tests/propiedad/prueba.sh — pruebas del revisor de préstamos (C-Forge 7.0,
# docs/PROPIEDAD.md). Formato de cada caso: ver README.md.
#
#   sh tests/propiedad/prueba.sh [./cforge]
#
set -u
RAIZ=$(cd "$(dirname "$0")/../.." && pwd)
cd "$RAIZ"
CF=${1:-./cforge}
D=tests/propiedad
export CFORGE_STDLIB=${CFORGE_STDLIB:-./stdlib}
SAL=$(mktemp -d /tmp/cforge-propiedad.XXXXXX)
trap 'rm -rf "$SAL"' EXIT

campo() { sed -n "s|^// $2: ||p" "$1"; }

n_c=$(ls $D/compila/*.cfv | wc -l); n_f=$(ls $D/falla/*.cfv | wc -l)
fallas=0
for f in $D/compila/*.cfv; do
    if ! timeout 60 "$CF" check --propiedad "$f" > "$SAL/o" 2>&1; then
        echo "  ✗ $f: tenía que compilar"; sed -n 1,5p "$SAL/o"; fallas=$((fallas + 1)); continue
    fi
    campo "$f" salida > "$SAL/esperada"
    if [ -s "$SAL/esperada" ]; then
        timeout 60 "$CF" --propiedad "$f" > "$SAL/real" 2>&1
        diff -u "$SAL/esperada" "$SAL/real" > "$SAL/d" || { echo "  ✗ $f: salida distinta"; sed -n 1,12p "$SAL/d"; fallas=$((fallas + 1)); }
    fi
done
for f in $D/falla/*.cfv; do
    codigo=$(campo "$f" espera); linea=$(campo "$f" línea)
    for idioma in es en; do
        esperado=$(campo "$f" $idioma)
        if CFORGE_IDIOMA=$idioma timeout 60 "$CF" check --propiedad "$f" > "$SAL/o" 2>&1; then
            echo "  ✗ $f: tenía que fallar con $codigo"; fallas=$((fallas + 1)); break
        fi
        if ! grep -qF -- "$esperado" "$SAL/o" || ! grep -q -- ":$linea:" "$SAL/o" || ! grep -qF -- "$codigo" "$SAL/o"; then
            echo "  ✗ $f ($idioma): se esperaba «$esperado» ($codigo, línea $linea)"; sed -n 1,6p "$SAL/o"; fallas=$((fallas + 1))
        fi
    done
done
# Sin --propiedad: la sintaxis nueva que vale igual (copiando) y la que no.
for f in $D/sin_propiedad/*.cfv; do
    codigo=$(campo "$f" espera)
    if [ "$codigo" = compila ]; then
        campo "$f" salida > "$SAL/esperada"
        timeout 60 "$CF" "$f" > "$SAL/real" 2>&1
        diff -u "$SAL/esperada" "$SAL/real" > "$SAL/d" || { echo "  ✗ $f: salida distinta"; sed -n 1,12p "$SAL/d"; fallas=$((fallas + 1)); }
        continue
    fi
    linea=$(campo "$f" línea)
    for idioma in es en; do
        esperado=$(campo "$f" $idioma)
        CFORGE_IDIOMA=$idioma timeout 60 "$CF" check "$f" > "$SAL/o" 2>&1
        if ! grep -qF -- "$esperado" "$SAL/o" || ! grep -q -- ":$linea:" "$SAL/o" || ! grep -qF -- "$codigo" "$SAL/o"; then
            echo "  ✗ $f ($idioma): se esperaba «$esperado» ($codigo, línea $linea)"; sed -n 1,6p "$SAL/o"; fallas=$((fallas + 1))
        fi
    done
done
# Lo de tipo desconocido es un dueño (PROPIEDAD.md §9): el caso falla con
# su mensaje; con --tolerante (CFORGE_PROPIEDAD_ESTRICTO=0) no se sigue,
# como en la 6.27, y da su salida.
for f in $D/tolerante/*.cfv; do
    codigo=$(campo "$f" espera); linea=$(campo "$f" línea)
    campo "$f" salida > "$SAL/esperada"
    CFORGE_PROPIEDAD_ESTRICTO=0 timeout 60 "$CF" --propiedad "$f" > "$SAL/real" 2>&1
    diff -u "$SAL/esperada" "$SAL/real" > "$SAL/d" || { echo "  ✗ $f: con --tolerante tenía que correr"; sed -n 1,12p "$SAL/d"; fallas=$((fallas + 1)); }
    timeout 60 "$CF" check --propiedad --tolerante "$f" > "$SAL/o" 2>&1 || { echo "  ✗ $f: con --tolerante tenía que compilar"; sed -n 1,5p "$SAL/o"; fallas=$((fallas + 1)); }
    for idioma in es en; do
        esperado=$(campo "$f" $idioma)
        if CFORGE_IDIOMA=$idioma timeout 60 "$CF" check --propiedad "$f" > "$SAL/o" 2>&1; then
            echo "  ✗ $f: tenía que fallar con $codigo"; fallas=$((fallas + 1)); break
        fi
        if ! grep -qF -- "$esperado" "$SAL/o" || ! grep -q -- ":$linea:" "$SAL/o" || ! grep -qF -- "$codigo" "$SAL/o"; then
            echo "  ✗ $f ($idioma): se esperaba «$esperado» ($codigo, línea $linea)"; sed -n 1,6p "$SAL/o"; fallas=$((fallas + 1))
        fi
    done
done
# --todos: no para en el primer error y cada uno trae su arreglo.
for f in $D/todos/*.cfv; do
    timeout 60 "$CF" check --propiedad --todos "$f" > "$SAL/o" 2>&1 && { echo "  ✗ $f: con --todos tenía que salir con 1"; fallas=$((fallas + 1)); }
    n=$(grep -cE ": E[0-9]{4}: " "$SAL/o")
    [ "$n" = "$(campo "$f" errores)" ] || { echo "  ✗ $f: --todos dio $n errores y se esperaban $(campo "$f" errores)"; sed -n 1,12p "$SAL/o"; fallas=$((fallas + 1)); }
    campo "$f" arreglo > "$SAL/arreglos"
    while IFS= read -r a; do
        grep -qF -- "=> $D/todos/$a" "$SAL/o" || { echo "  ✗ $f: falta el arreglo «$a»"; sed -n 1,12p "$SAL/o"; fallas=$((fallas + 1)); }
    done < "$SAL/arreglos"
done
[ "$fallas" -eq 0 ] || exit 1
# La stdlib: el núcleo pasa completo y el resto no empeora.
if [ "${CFORGE_PROPIEDAD_SIN_STDLIB:-0}" != 1 ]; then
    python3 herramientas/propiedad/portar_stdlib.py --comprobar || exit 1
fi
echo "  ✓ propiedad: $n_c compilan y $n_f fallan con su mensaje en español e inglés; $(ls $D/sin_propiedad/*.cfv | wc -l) casos sin --propiedad, $(ls $D/tolerante/*.cfv | wc -l) con --tolerante y $(ls $D/todos/*.cfv | wc -l) con --todos"

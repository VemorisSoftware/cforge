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
[ "$fallas" -eq 0 ] || exit 1
echo "  ✓ propiedad: $n_c compilan y $n_f fallan con su mensaje en español e inglés; $(ls $D/sin_propiedad/*.cfv | wc -l) casos sin --propiedad"

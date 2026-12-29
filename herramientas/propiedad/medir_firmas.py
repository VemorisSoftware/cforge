#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Cuántas funciones de la stdlib tendrían que escribir de dónde viene su
retorno («de x»), según lo que el revisor deduce hoy.

    python3 herramientas/propiedad/medir_firmas.py

Corre «cforge check --propiedad» con CFORGE_PROPIEDAD_FIRMAS=1 sobre cada
módulo y cuenta las funciones de módulo que retornan un préstamo de sus
parámetros. Los métodos no se cuentan: su regla es «el retorno viene de
esto» y el revisor de hoy no deduce su retorno.
"""
import glob, os, re, subprocess, sys
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
FUNC = re.compile(r"^funcion ([A-Za-z_][A-Za-z_0-9]*)\((.*)$")

def parametros(resto):
    nivel, actual, lista = 0, "", []
    for ch in resto:
        if ch in "([{": nivel += 1
        if ch in ")]}":
            if nivel == 0: break
            nivel -= 1
        if ch == "," and nivel == 0:
            lista.append(actual.strip()); actual = ""
        else: actual += ch
    if actual.strip(): lista.append(actual.strip())
    return lista

fuente = {}
for ruta in sorted(glob.glob(os.path.join(RAIZ, "stdlib", "*.cfv"))):
    mod = os.path.basename(ruta)[:-4]
    for linea in open(ruta, encoding="utf-8"):
        m = FUNC.match(linea)
        if m: fuente.setdefault(m.group(1), (mod, parametros(m.group(2))))
vistas = {}
env = dict(os.environ, CFORGE_PROPIEDAD_FIRMAS="1", CFORGE_PROPIEDAD_STDLIB="1", CFORGE_AVISOS_7="0", CFORGE_STDLIB=os.path.join(RAIZ, "stdlib"))
for ruta in sorted(glob.glob(os.path.join(RAIZ, "stdlib", "*.cfv"))):
    try:
        r = subprocess.run([os.path.join(RAIZ, "cforge"), "check", "--propiedad", "--todos", ruta], env=env, capture_output=True, text=True, timeout=60)
    except subprocess.TimeoutExpired:
        print("límite de tiempo:", ruta); sys.exit(1)
    for linea in r.stderr.splitlines():
        p = linea.split()
        if len(p) == 6 and p[0] == "firma" and p[1] in fuente and p[2] == "0":
            vistas.setdefault(p[1], (int(p[3]), int(p[4]), int(p[5])))
total = len(vistas)
prestan = {n: v for n, v in vistas.items() if v[0] == 4}
def es_texto_o_numero(p):
    t = p.split(":", 1)[1].strip() if ":" in p else ""
    return t.lstrip("&?").split("=")[0].strip() in ("texto", "numero", "entero", "booleano", "decimal")
una, varias_origen, elision_falla = [], [], []
for n, (clase, mascara, _) in sorted(prestan.items()):
    mod, ps = fuente[n]
    candidatos = [p for p in ps if not es_texto_o_numero(p)]
    bits = bin(mascara).count("1")
    if bits >= 2: varias_origen.append((mod, n))
    elif len(candidatos) >= 2: elision_falla.append((mod, n))
    else: una.append((mod, n))
print("funciones de módulo de la stdlib vistas: %d" % total)
print("retornan un préstamo de sus parámetros: %d" % len(prestan))
print("  con un solo parámetro que puede ser el origen (regla automática, no se escribe nada): %d" % len(una))
print("  con un origen pero varios parámetros candidatos (hoy sin tipo): %d" % len(elision_falla))
print("  con dos orígenes o más (se escribe «de x, y» sí o sí): %d" % len(varias_origen))
if "--lista" in sys.argv:
    for mod, n in varias_origen: print("    de varios:", mod, n)
    for mod, n in elision_falla: print("    varios candidatos:", mod, n)

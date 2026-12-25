#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Cuenta las «uniones de líneas» del repositorio: lugares donde una línea
continúa la sentencia de la línea anterior fuera de paréntesis y corchetes
(docs/DISENO-REVISOR-ARBOL.md §10 y el cambio 8 de la 7.0 en
docs/COMPATIBILIDAD.md).

    python3 herramientas/propiedad/uniones.py [--lista]

Clases: 1 «[» índice · 2 «(» llamada · 3 valor de «retornar» en la línea
siguiente · 4 «-» · 5 otro operador al principio de la línea · 6 «.»
"""
import collections, concurrent.futures, os, subprocess, sys
try: sys.stdout.reconfigure(encoding="utf-8")
except Exception: pass
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
NOMBRES = {1: "«[» en la línea siguiente (índice)", 2: "«(» en la línea siguiente (llamada)", 3: "valor de «retornar» en la línea siguiente", 4: "«-» al principio de la línea", 5: "otro operador al principio de la línea", 6: "«.» al principio de la línea (cadena de métodos)"}

def uno(ruta):
    env = dict(os.environ, CFORGE_ARBOL="uniones", CFORGE_AVISOS_7="0", CFORGE_STDLIB=os.path.join(RAIZ, "stdlib"))
    try:
        r = subprocess.run([os.path.join(RAIZ, "cforge"), "check", ruta], cwd=RAIZ, env=env, capture_output=True, text=True, errors="replace", timeout=120)
    except subprocess.TimeoutExpired:
        return []
    sal = []
    for l in r.stderr.splitlines():
        if l.startswith("arbol: union "):
            p = l.split(" ", 3)
            archivo, _, linea = p[3].rpartition(":")
            sal.append((int(p[2]), os.path.relpath(os.path.abspath(os.path.join(RAIZ, archivo)), RAIZ), int(linea)))
    return sal

def main():
    lista = [a for a in subprocess.run(["git", "ls-files", "*.cfv"], cwd=RAIZ, capture_output=True, text=True, timeout=120).stdout.split("\n") if a]
    vistos = set()
    with concurrent.futures.ThreadPoolExecutor(max_workers=2) as ex:
        for sal in ex.map(uno, lista): vistos.update(sal)
    def area(a):
        for pre in ("stdlib/", "ejemplos/", "tests/", "runtime/", "bootstrap/", "benchmarks/", "site/", "herramientas/"):
            if a.startswith(pre): return pre[:-1]
        return "otros"
    tabla = collections.Counter((area(a), k) for k, a, _ in vistos)
    areas = sorted(set(a for a, _ in tabla))
    print("%-48s %s" % ("", "  ".join("%-12s" % a for a in areas)))
    for k in sorted(NOMBRES):
        print("%-48s %s" % (NOMBRES[k], "  ".join("%-12d" % tabla.get((a, k), 0) for a in areas)))
    if "--lista" in sys.argv:
        for k, a, l in sorted(vistos): print("%d %s:%d" % (k, a, l))
main()

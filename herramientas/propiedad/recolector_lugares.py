#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Dónde existe hoy el recolector de memoria: archivo, función y líneas.

    python3 herramientas/propiedad/recolector_lugares.py [--check] [--md]

Busca en el compilador (bootstrap/nativo), el runtime y la biblioteca
estándar las líneas que nombran al recolector, y aparte cuenta los
documentos, páginas y pruebas que lo mencionan. La lista tiene que llegar a
cero para quitarlo por completo; --check termina con 1 mientras quede algo.
"""
import os, re, subprocess, sys
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
PATRON = re.compile(r"recolect|\bgc_|\bGC\b|garbage.collect", re.I)
FUNCION = re.compile(r"^\s*(?:publico\s+|privado\s+|estatico\s+)*funcion\s+([A-Za-z_][A-Za-z_0-9]*)")
CODIGO = ("bootstrap/nativo/", "runtime/", "stdlib/")
GENERADOS = ("bootstrap/nativo/embebido.cfv",)
# Se llaman parecido y no son el recolector de memoria: módulos de registros
# y de rastreo web, y «contenido GC» de bioinformática.
OTRA_COSA = ("stdlib/recolector.cfv", "stdlib/logpipe.cfv", "stdlib/recolecta.cfv", "stdlib/crawler.cfv", "stdlib/genoma.cfv")

def archivos():
    r = subprocess.run(["git", "ls-files"], cwd=RAIZ, capture_output=True, text=True, timeout=60)
    return r.stdout.split("\n")

def main():
    codigo, otros = [], {}
    yo = "herramientas/propiedad/recolector_lugares.py"
    for a in archivos():
        if not a or a == yo or a in GENERADOS or a in OTRA_COSA or a.startswith("bootstrap/semilla/"): continue
        ruta = os.path.join(RAIZ, a)
        try: lineas = open(ruta, encoding="utf-8").read().split("\n")
        except Exception: continue
        en_codigo = a.startswith(CODIGO) and a.endswith(".cfv")
        funcion, por_funcion = "(fuera de una función)", {}
        cuantas = 0
        for n, l in enumerate(lineas, 1):
            m = FUNCION.match(l)
            if m and not l.startswith((" ", "\t")): funcion = m.group(1)
            if PATRON.search(l):
                cuantas += 1
                por_funcion.setdefault(funcion, []).append(n)
        if not cuantas: continue
        if en_codigo:
            for f, ns in por_funcion.items(): codigo.append((a, f, ns))
        else:
            grupo = "pruebas" if a.startswith("tests/") else "documentos y web" if a.endswith((".md", ".html", ".json", ".txt")) or a.startswith(("docs/", "site/")) else "herramientas y CI"
            otros.setdefault(grupo, []).append((a, cuantas))
    total = len(codigo)
    if "--md" in sys.argv:
        print("| Archivo | Función | Líneas |\n|---|---|---|")
        for a, f, ns in codigo: print("| `%s` | `%s` | %s |" % (a, f, ", ".join(map(str, ns[:12])) + (" …" if len(ns) > 12 else "")))
        for g, v in sorted(otros.items()):
            print("\n**%s** (%d archivos):" % (g, len(v)))
            for a, c in v: print("- `%s` (%d líneas)" % (a, c))
    arch = len({a for a, _, _ in codigo})
    print(("\n" if "--md" in sys.argv else "") + "recolector: %d lugares (archivo y función) en %d archivos de código · %s" % (
        total, arch, " · ".join("%s: %d archivos" % (g, len(v)) for g, v in sorted(otros.items()))))
    return 1 if "--check" in sys.argv and (total or otros) else 0

if __name__ == "__main__": sys.exit(main())

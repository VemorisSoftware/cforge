#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Qué devuelve cada función pública del runtime, para el revisor de préstamos.

El runtime (runtime/dyn.cfv, biblioteca.cfv, cripto.cfv, medios.cfv) está
escrito en el dialecto nativo, que el revisor no recorre. Este script mira los
«retornar» de cada función y deduce la clase del resultado:
    1  no se mueve (entero, decimal, booleano, nulo)
    2  texto
    3  dueño (una lista o un mapa nuevo)
y deja la tabla en bootstrap/nativo/cforge_self.cfv (p_tabla_runtime), entre
las marcas «// >>> tabla del runtime» y «// <<< tabla del runtime».
Lo que no se puede deducir no entra en la tabla (queda de tipo desconocido).

    python3 herramientas/propiedad/tabla_runtime.py [--check]
"""
import os, re, sys

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
ARCHIVOS = ["runtime/dyn.cfv", "runtime/biblioteca.cfv", "runtime/cripto.cfv", "runtime/medios.cfv"]
DESTINO = os.path.join(RAIZ, "bootstrap/nativo/cforge_self.cfv")
# Las que retornan una variable (el script no las ve) y se sabe qué dan.
A_MANO = {"valores": 3, "listar_carpeta": 3, "tipo": 2, "texto_unir": 2, "unir": 2, "cociente": 1, "entero": 1, "a_texto": 2, "a_numero": 1}
FUNC = re.compile(r"^funcion ([A-Za-z_][A-Za-z_0-9]*)\(")
RET = re.compile(r"\bretornar\b[ \t]*([^\n}]*)")

def sin_comentarios(linea):
    en_texto, i = False, 0
    while i < len(linea):
        c = linea[i]
        if c == "\\" and en_texto: i += 2; continue
        if c == '"': en_texto = not en_texto
        if not en_texto and linea.startswith("//", i): return linea[:i]
        i += 1
    return linea

def funciones():
    todas = {}
    for a in ARCHIVOS:
        nombre, cuerpo = None, []
        for linea in open(os.path.join(RAIZ, a), encoding="utf-8").read().split("\n"):
            m = FUNC.match(linea)
            if m:
                if nombre: todas[nombre] = "\n".join(cuerpo)
                nombre, cuerpo = m.group(1), []
            if nombre: cuerpo.append(sin_comentarios(linea))
        if nombre: todas[nombre] = "\n".join(cuerpo)
    return todas

def hoja(expr, clases):
    e = expr.strip()
    if e == "": return 1
    if re.fullmatch(r"-?\d+", e) or re.fullmatch(r"0 - \d+", e): return 1
    m = re.match(r"([A-Za-z_][A-Za-z_0-9]*)\(", e)
    if not m: return 8
    f = m.group(1)
    # la llamada tiene que ser toda la expresión
    nivel = 0
    for i, c in enumerate(e):
        if c == "(": nivel += 1
        if c == ")":
            nivel -= 1
            if nivel == 0:
                if e[i + 1:].strip() != "": return 8
                break
    if f in ("dyn_entero", "dyn_bool", "dyn_desde_f64", "dyn_float", "dyn_numero"): return 1
    if f == "dyn_texto": return 2
    if f == "dyn_caja":
        if re.match(r"dyn_caja\(\s*[23]\s*,", e): return 3
        if re.match(r"dyn_caja\(\s*1\s*,", e): return 2
        if re.match(r"dyn_caja\(\s*4\s*,", e): return 1
        if re.match(r"dyn_caja\(\s*13\s*,", e): return 3
        return 8
    return clases.get(f, 0)

def mezcla(a, b):
    if a == 0: return b
    if b == 0 or a == b: return a
    if {a, b} == {1, 2}: return 1
    return 8

def deducir():
    cuerpos = funciones()
    clases = {}
    for _ in range(8):
        cambio = False
        for nombre, cuerpo in cuerpos.items():
            c = 0
            for m in RET.finditer(cuerpo):
                c = mezcla(c, hoja(m.group(1), clases))
            if c == 0 and "retornar" not in cuerpo: c = 1
            if clases.get(nombre, 0) != c:
                clases[nombre] = c
                cambio = True
        if not cambio: break
    publicas = {}
    for nombre, c in clases.items():
        if c not in (1, 2, 3): continue
        if nombre.startswith(("_", "dyn_", "rt_", "sys_", "str_", "vec_", "map_", "mem_", "gc_", "txt_")): continue
        publicas[nombre] = c
    publicas.update(A_MANO)
    return publicas

def main():
    tabla = deducir()
    lineas = "\\n".join("%s:%d" % (n, tabla[n]) for n in sorted(tabla))
    bloque = ("// >>> tabla del runtime (generada: herramientas/propiedad/tabla_runtime.py)\n"
              "funcion p_tabla_runtime() {\n    retornar \"" + lineas + "\"\n}\n"
              "// <<< tabla del runtime\n")
    fuente = open(DESTINO, encoding="utf-8").read()
    patron = re.compile(r"// >>> tabla del runtime.*?// <<< tabla del runtime\n", re.S)
    if not patron.search(fuente):
        print("falta el bloque «// >>> tabla del runtime» en cforge_self.cfv"); return 1
    nueva = patron.sub(lambda m: bloque, fuente)
    if "--check" in sys.argv:
        if nueva != fuente:
            print("  ✗ la tabla del runtime del revisor está vieja: python3 herramientas/propiedad/tabla_runtime.py"); return 1
        print("  ✓ tabla del runtime del revisor al día (%d funciones)" % len(tabla)); return 0
    open(DESTINO, "w", encoding="utf-8").write(nueva)
    por = {1: 0, 2: 0, 3: 0}
    for c in tabla.values(): por[c] += 1
    print("tabla del runtime: %d funciones (no se mueven %d · texto %d · dueños %d)" % (len(tabla), por[1], por[2], por[3]))
    return 0

if __name__ == "__main__":
    sys.exit(main())

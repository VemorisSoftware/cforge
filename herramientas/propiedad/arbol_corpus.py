#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Prueba de cierre de la etapa 1 del revisor «Flujo»: el árbol de cada
archivo .cfv del repositorio, y su ida y vuelta.

    python3 herramientas/propiedad/arbol_corpus.py [--check] [--lista] [--cforge RUTA] [carpetas…]

Además compila las fuentes del propio compilador (las listas del Makefile
para Linux, Windows y macOS) con CFORGE_ARBOL=1: bootstrap/nativo/ y
runtime/ no son programas sueltos y solo se analizan así.

Para cada archivo corre «cforge check» con CFORGE_ARBOL=1: el compilador
arma el árbol de todo el programa (el archivo, lo que importa y el runtime),
lo vuelve a escribir desde el árbol y compara palabra por palabra.

  ok         el árbol se armó y la ida y vuelta es idéntica
  rechazado  el analizador no aceptó el archivo
  distinto   lo que se escribe desde el árbol no es igual al original
  generador  el generador de código agrupa alguna sentencia o expresión de
             otra forma que el árbol
  nombres    la pasada de nombres no terminó, o el generador resuelve algún
             nombre de otra forma, o queda alguno sin cotejar
  flujo      la bajada a Flujo no terminó o dejó algo «SIN BAJAR»
  detenido   hubo árbol pero falta la comparación con el generador, y el
             archivo sí compila sin CFORGE_ARBOL
  no compila el archivo tiene un error de compilación de verdad (las pruebas
             de errores): hay árbol y no hay nada más que comparar
  sin árbol  el compilador se detuvo antes de armar el árbol (el archivo no
             es un programa: le falta algo que el propio «cforge» exige)

Un archivo «rechazado» que el compilador tampoco acepta (las pruebas de
errores de sintaxis) no cuenta como falla. --check termina con 1 si hay
alguno rechazado que el compilador sí acepta, o alguno distinto.
"""
import concurrent.futures, os, re, subprocess, sys
try: sys.stdout.reconfigure(encoding="utf-8")      # la consola de Windows no es UTF-8
except Exception: pass
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CFORGE = os.path.join(RAIZ, "cforge.exe" if os.name == "nt" else "cforge")
if "--cforge" in sys.argv:
    CFORGE = os.path.abspath(sys.argv[sys.argv.index("--cforge") + 1])

def variables_makefile():
    """Las listas de fuentes del Makefile, con sus $(VARIABLES) resueltas."""
    import re
    texto = open(os.path.join(RAIZ, "Makefile"), encoding="utf-8").read().replace("\\\n", " ")
    v = {}
    for m in re.finditer(r"^([A-Z_0-9]+) *:= *(.*)$", texto, re.M): v.setdefault(m.group(1), m.group(2))
    def resolver(t, n=0):
        return re.sub(r"\$\(([A-Z_0-9]+)\)", lambda m: resolver(v.get(m.group(1), ""), n + 1) if n < 8 else "", t)
    return {k: resolver(x).split() for k, x in v.items()}

def fuentes_del_compilador():
    """[(nombre, estado, línea)] de compilar el compilador con CFORGE_ARBOL=1 para cada plataforma."""
    import tempfile
    v = variables_makefile()
    r = []
    # Cada lista se compila para su sistema, también la de Linux: sin
    # «--target» el compilador arma para la máquina donde corre, y en Windows
    # las fuentes de Linux no pasan de la pasada de nombres.
    for nombre, var, destino in (("compilador para Linux", "FUENTES_CFORGE", "linux"), ("compilador para Windows", "FUENTES_CFORGE_WINDOWS", "windows"), ("compilador para macOS", "FUENTES_CFORGE_MACOS", "macos")):
        lista = [a for a in v.get(var, []) if a.endswith(".cfv") or a.startswith("--")]
        if not lista:
            r.append((nombre, "sin lista", var)); continue
        with tempfile.TemporaryDirectory() as t:
            orden = [CFORGE, "-o", os.path.join(t, "salida")] + (["--target", destino] if destino else []) + lista
            env = dict(os.environ, CFORGE_ARBOL="1", CFORGE_AVISOS_7="0", CFORGE_STDLIB=os.path.join(RAIZ, "stdlib"))
            try:
                p = subprocess.run(orden, cwd=RAIZ, env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=600)
            except subprocess.TimeoutExpired:
                r.append((nombre, "límite de tiempo", "")); continue
        lineas = [l for l in p.stderr.splitlines() if l.startswith("arbol: ") or l.startswith("nombres: generador") or l.startswith("nombres: línea") or l.startswith("nombres: sin cotejar")]
        malas = [l for l in lineas if not (l.startswith("arbol: ok") or l.startswith("arbol: generador ok") or l.startswith("nombres: generador ok"))]
        if not malas and lineas and not any(l.startswith("nombres: generador ok") for l in lineas): malas = ["la pasada de nombres no terminó"]
        if malas: r.append((nombre, "falla", malas[0]))
        elif not lineas: r.append((nombre, "sin árbol", (p.stderr.strip().splitlines() or [""])[0][:160]))
        else: r.append((nombre, "ok", " · ".join(l.split(": ", 1)[1] for l in lineas)))
    return r

def archivos(carpetas):
    sal = subprocess.run(["git", "ls-files", "*.cfv"] , cwd=RAIZ, capture_output=True, text=True, timeout=120).stdout.split("\n")
    r = [a for a in sal if a]
    if carpetas: r = [a for a in r if any(a.startswith(c) for c in carpetas)]
    return sorted(r)

NOMBRES = [0, 0]   # iguales al generador, sin pareja
FLUJO = [0]        # sentencias bajadas a Flujo

def uno(ruta):
    """Un archivo. Si solo no llega al generador, se intenta con el revisor
    de préstamos encendido (los que usan &mut lo piden) y, si es un módulo de
    stdlib/, importándolo desde un programa de una línea: así el generador
    compila sus funciones y se comparan igual."""
    r = uno_con(ruta, ruta, {})
    if not r[1].startswith("no compila"): return r
    r2 = uno_con(ruta, ruta, {"CFORGE_PROPIEDAD": "1"})
    if r2[1] in ("ok", "distinto", "generador", "nombres", "detenido"): return r2
    rel = os.path.relpath(os.path.abspath(ruta), RAIZ).replace(os.sep, "/")
    if rel.startswith("stdlib/") and rel.count("/") == 1:
        import tempfile
        with tempfile.TemporaryDirectory() as d:
            puente = os.path.join(d, "puente.cfv")
            open(puente, "w", encoding="utf-8").write('importar "%s"\n' % os.path.basename(rel)[:-4])
            r3 = uno_con(ruta, puente, {})
        if r3[1] == "ok": IMPORTADOS[0] += 1
        return r3
    return r

IMPORTADOS = [0]   # módulos de stdlib/ comparados importándolos

def uno_con(ruta, programa, extra):
    env = dict(os.environ, CFORGE_ARBOL="1", CFORGE_AVISOS_7="0", CFORGE_STDLIB=os.path.join(RAIZ, "stdlib"))
    env.update(extra)
    try:
        r = subprocess.run([CFORGE, "check", programa], cwd=RAIZ, env=env, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=120)
    except subprocess.TimeoutExpired:
        return ruta, "límite de tiempo", "", 1, 0, 0
    lineas = [l for l in r.stderr.splitlines() if l.startswith("arbol: ")]
    for l in lineas:
        if l.startswith("arbol: error"): return ruta, "rechazado", l, r.returncode, 0, 0
    for l in lineas:
        if l.startswith("arbol: distinto"): return ruta, "distinto", l, r.returncode, 0, 0
    for l in lineas:
        if l.startswith("arbol: el generador") or l.startswith("arbol: generador distinto"): return ruta, "generador", l, r.returncode, 0, 0
    if any(l.startswith("arbol: sin comparar") for l in lineas):
        return ruta, "reescrito", "el generador trabajó sobre otras palabras que las del árbol", r.returncode, 0, 0
    # etapa 2: cada nombre que resuelve el generador, cotejado con nombres.cfv
    # si hubo árbol, la pasada de nombres tiene que haber terminado
    if any(l.startswith("arbol: ok") for l in lineas) and not any(l.startswith("nombres: ok") for l in r.stderr.splitlines()):
        return ruta, "nombres", "la pasada de nombres no terminó: " + (r.stderr.strip().splitlines() or [""])[-1][:120], r.returncode, 0, 0
    # etapa 3: todo el programa tiene que bajar a Flujo, sin nada «SIN BAJAR»
    if any(l.startswith("nombres: ok") for l in r.stderr.splitlines()):
        fl = [l for l in r.stderr.splitlines() if l.startswith("flujo: ok")]
        if not fl: return ruta, "flujo", "la bajada a Flujo no terminó: " + (r.stderr.strip().splitlines() or [""])[-1][:120], r.returncode, 0, 0
        if not fl[-1].rstrip().endswith("sin bajar 0"): return ruta, "flujo", fl[-1], r.returncode, 0, 0
        FLUJO[0] += int(fl[-1].split("sentencias bajadas ")[1].split()[0])
    for l in r.stderr.splitlines():
        if l.startswith("nombres: generador distinto") or l.startswith("nombres: línea") or l.startswith("nombres: sin cotejar"): return ruta, "nombres", l, r.returncode, 0, 0
    for l in r.stderr.splitlines():
        if l.startswith("nombres: generador ok"):
            # los números, por su etiqueta y no por su lugar en la línea (en
            # Windows el punto medio llegaba mal leído y corría las palabras)
            m = re.search(r"distintos \d+\D+iguales (\d+)\D+sin pareja (\d+)", l)
            if m is None: return ruta, "nombres", "no se pudo leer: " + l[:120], r.returncode, 0, 0
            NOMBRES[0] += int(m.group(1)); NOMBRES[1] += int(m.group(2))
    if lineas:
        s_, e_ = 0, 0
        for l in lineas:
            p = l.split()
            if l.startswith("arbol: generador ok"): s_ += int(p[3]); e_ += int(p[5])
        # Hubo árbol pero falta la comparación con el generador: solo vale si
        # el archivo tampoco compila sin CFORGE_ARBOL (un error de compilación
        # de verdad). Si sin él compila, algo de estas pasadas detuvo al
        # compilador, y eso es una falla.
        if not any(l.startswith("arbol: generador ok") for l in lineas) or not any(l.startswith("nombres: generador ok") for l in r.stderr.splitlines()):
            env2 = dict(env); env2.pop("CFORGE_ARBOL")
            try: r2 = subprocess.run([CFORGE, "check", programa], cwd=RAIZ, env=env2, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=120)
            except subprocess.TimeoutExpired: return ruta, "límite de tiempo", "", 1, 0, 0
            if r2.returncode == 0:
                return ruta, "detenido", "se detuvo antes de la comparación con el generador: " + (r.stderr.strip().splitlines() or [""])[-1][:120], r.returncode, 0, 0
            return ruta, "no compila (árbol ok, sin comparar)", lineas[-1], r.returncode, 0, 0
        return ruta, "ok", lineas[-1], r.returncode, s_, e_
    return ruta, "sin árbol", (r.stderr.strip().splitlines() or [""])[0][:160], r.returncode, 0, 0

def main():
    args = [a for i, a in enumerate(sys.argv[1:], 1) if not a.startswith("--") and sys.argv[i - 1] != "--cforge"]
    lista = archivos(args)
    cuenta, mal, detalle = {}, [], []
    sent = expr = 0
    with concurrent.futures.ThreadPoolExecutor(max_workers=int(os.environ.get("ARBOL_TRABAJOS", "2"))) as ex:
        for ruta, estado, linea, rc, ns, ne in ex.map(uno, lista):
            sent += ns; expr += ne
            if estado == "rechazado" and rc != 0 and "--estricto" not in sys.argv: estado = "rechazado (el compilador tampoco lo acepta)"
            cuenta[estado] = cuenta.get(estado, 0) + 1
            if estado in ("rechazado", "distinto", "generador", "nombres", "flujo", "detenido", "reescrito", "límite de tiempo"): mal.append((ruta, estado, linea))
            if estado != "ok": detalle.append((ruta, estado, linea))
    if "--lista" in sys.argv:
        for ruta, estado, linea in detalle: print("%-12s %s  %s" % (estado[:12], ruta, linea))
    resumen = " · ".join("%s: %d" % (k, v) for k, v in sorted(cuenta.items()))
    if not args:
        for nombre, estado, linea in fuentes_del_compilador():
            if estado == "ok": print("  ✓ árbol, %s: %s" % (nombre, linea))
            else:
                print("  ✗ árbol, %s: %s  %s" % (nombre, estado, linea))
                mal.append((nombre, estado, linea))
    if mal:
        for ruta, estado, linea in mal[:40]: print("  ✗ %s: %s  %s" % (estado, ruta, linea))
        print("  ✗ árbol: %d archivos · %s" % (len(lista), resumen))
        return 1 if "--check" in sys.argv else 0
    print("  ✓ árbol: %d archivos · %s · comparado con el generador: %d sentencias y %d expresiones, todas iguales · nombres resueltos igual que el generador: %d (sin cotejar: %d) · módulos de stdlib comparados al importarlos: %d · sentencias bajadas a Flujo: %d, sin bajar: 0" % (len(lista), resumen, sent, expr, NOMBRES[0], NOMBRES[1], IMPORTADOS[0], FLUJO[0]))
    return 0
sys.exit(main())

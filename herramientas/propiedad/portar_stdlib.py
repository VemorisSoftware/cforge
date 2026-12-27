#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Porta la stdlib al modelo de propiedad con los arreglos del revisor.

Corre el revisor (cforge check --propiedad, juntando todos los errores) sobre
cada módulo de stdlib/ y aplica los arreglos que no cambian lo que hace el
programa: las marcas «&mut » en el parámetro y en la llamada. Repite hasta que
no quedan (marcar una función obliga a marcar a las que la llaman).
Lo demás (copiar, préstamos que chocan) queda en la lista para verlo a mano.

    python3 herramientas/propiedad/portar_stdlib.py [--aplicar] [--salida errores.txt]
        --comprobar   falla si la stdlib empeoró (make propiedad-check)
        --anotar      escribe tests/propiedad/stdlib_pendientes.txt
        --doc         actualiza el estado en docs/PROPIEDAD-STDLIB.md
"""
import os, re, subprocess, sys, collections

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CFORGE = os.path.join(RAIZ, "cforge")
ERR = re.compile(r"^(\S+?):(\d+):(\d+): (E\d{4}): (.*)$")
ARR = re.compile(r"^\t=> (\S+?):(\d+):(\d+)\t(.*)$")

REVISOR = "viejo"

def revisar(modulo):
    # CFORGE_REVISOR=viejo: solo el revisor de hoy (la lista de pendientes de
    # siempre). «ambos»: además lo que encuentra el revisor nuevo sobre Flujo;
    # el compilador no repite un error que los dos dan en la misma línea.
    env = dict(os.environ, CFORGE_PROPIEDAD_TODOS="1", CFORGE_PROPIEDAD_STDLIB="1", CFORGE_IDIOMA="es", CFORGE_REVISOR=REVISOR)
    try:
        r = subprocess.run([CFORGE, "check", "--propiedad", modulo], cwd=RAIZ, env=env, capture_output=True, text=True, timeout=60)
    except subprocess.TimeoutExpired:
        return [("%s" % modulo, 0, 0, "TIEMPO", "pasó de 60 s", [])]
    errores, actual = [], None
    for linea in r.stderr.split("\n"):
        m = ERR.match(linea)
        if m:
            actual = (ruta(m.group(1)), int(m.group(2)), int(m.group(3)), m.group(4), m.group(5), [])
            errores.append(actual)
            continue
        m = ARR.match(linea)
        if m and actual:
            actual[5].append((ruta(m.group(1)), int(m.group(2)), int(m.group(3)), m.group(4)))
    if r.returncode != 0 and not errores:
        errores.append((modulo, 0, 0, "OTRO", (r.stderr + r.stdout).strip().replace("\n", " ")[:200], []))
    return errores

def ruta(nombre):
    i = nombre.find("stdlib/")
    return nombre[i:] if i >= 0 else nombre

def vuelta(revisor="viejo"):
    global REVISOR
    REVISOR = revisor
    from concurrent.futures import ThreadPoolExecutor
    modulos = ["stdlib/" + f for f in sorted(os.listdir(os.path.join(RAIZ, "stdlib"))) if f.endswith(".cfv")]
    todos = {}
    with ThreadPoolExecutor(max_workers=os.cpu_count() or 2) as pool:
        for errores in pool.map(revisar, modulos):
            for e in errores:
                todos[(e[0], e[1], e[2], e[3], e[4])] = e
    return list(todos.values())

def aplicar(errores, textos=("&mut ", "&")):
    por_archivo = collections.defaultdict(set)
    for e in errores:
        for (a, l, c, t) in e[5]:
            if t in textos and a.startswith("stdlib/"): por_archivo[a].add((l, c, t))
    n = 0
    for a, cambios in por_archivo.items():
        p = os.path.join(RAIZ, a)
        lineas = open(p, "rb").read().split(b"\n")
        for (l, c, t) in sorted(cambios, reverse=True):
            s = lineas[l - 1]                       # las columnas del compilador cuentan bytes
            b = t.encode("utf-8")
            if s[c - 1:c - 1 + len(b)] == b or s[max(0, c - 1 - len(b)):c - 1] == b: continue
            lineas[l - 1] = s[:c - 1] + b + s[c - 1:]
            n += 1
        open(p, "wb").write(b"\n".join(lineas))
    return n

# El núcleo que la 6.28 deja sin errores (memoria, texto, colecciones, E/S,
# hilos y red; la memoria en sí vive en el runtime).
NUCLEO = {
    "memoria": ["caja", "cache", "sin_copia"],
    "texto": ["unicode", "unicode_en", "regex", "formatos", "plantilla", "json", "csv", "numero", "fecha", "errores", "errors"],
    "colecciones": ["colecciones", "lista", "mapa", "algoritmos", "tabla"],
    "E/S": ["io", "sistema", "anillo", "iouring", "orden", "cli", "bitacora", "logger"],
    "hilos": ["concurrencia", "enjambre", "parallel", "marea", "asyncrt", "latido", "eventloop", "cola", "queue"],
    "red": ["red", "tls", "web", "cartero", "httpclient", "transporte", "libcurl", "proxy"],
}
PENDIENTES = "tests/propiedad/stdlib_pendientes.txt"
DOC = "docs/PROPIEDAD-STDLIB.md"

def por_modulo(errores):
    c = collections.Counter()
    for e in errores:
        if e[0].startswith("stdlib/"): c[e[0][7:-4]] += 1
    return c

def leer_pendientes():
    d = {}
    ruta = os.path.join(RAIZ, PENDIENTES)
    if os.path.exists(ruta):
        for linea in open(ruta, encoding="utf-8"):
            linea = linea.split("#")[0].split()
            if len(linea) == 2: d[linea[0]] = int(linea[1])
    return d

def anotar(errores):
    c = por_modulo(errores)
    with open(os.path.join(RAIZ, PENDIENTES), "w", encoding="utf-8") as f:
        f.write("# Módulos de la stdlib que todavía no pasan el revisor de préstamos y cuántos\n"
                "# errores les quedan (python3 herramientas/propiedad/portar_stdlib.py --anotar).\n"
                "# «make propiedad-check» falla si un módulo que no está aquí da un error o si\n"
                "# uno de estos da más que los anotados: el número solo puede bajar.\n")
        for m in sorted(c): f.write("%s %d\n" % (m, c[m]))

# Lo que encuentra el revisor nuevo y el de hoy no: lista aparte, con su propia
# base. La lista de siempre (PENDIENTES) no se toca por esto y solo puede bajar.
NUEVO = "tests/propiedad/stdlib_revisor_nuevo.txt"

def solo_nuevo(viejos, ambos):
    ya = set((e[0], e[1], e[3]) for e in viejos)
    return [e for e in ambos if (e[0], e[1], e[3]) not in ya and e[3] not in ("OTRO", "TIEMPO")]

def leer_nuevo():
    d = {}
    ruta = os.path.join(RAIZ, NUEVO)
    if not os.path.exists(ruta): return None
    for linea in open(ruta, encoding="utf-8"):
        linea = linea.split("#")[0].split()
        if len(linea) == 2: d[linea[0]] = int(linea[1])
    return d

def anotar_nuevo(nuevos, total_viejo):
    c = por_modulo(nuevos)
    with open(os.path.join(RAIZ, NUEVO), "w", encoding="utf-8") as f:
        f.write("# Errores de la stdlib que encuentra el revisor nuevo (sobre Flujo) y el revisor\n"
                "# de hoy no, por módulo (python3 herramientas/propiedad/portar_stdlib.py --anotar-nuevo).\n"
                "# Base PROVISIONAL (aprobada el 27-12-2026): mientras falten etapas el revisor\n"
                "# nuevo encontrará más, y cada subida se anota con su causa y sus casos. La\n"
                "# base definitiva se fija al cerrar la etapa 5 y desde ahí solo puede bajar.\n"
                "# Total único al anotar: %d del revisor de hoy + %d solo del nuevo = %d.\n"
                % (total_viejo, len(nuevos), total_viejo + len(nuevos)))
        for m in sorted(c): f.write("%s %d\n" % (m, c[m]))

def comprobar_nuevo(nuevos):
    tope = leer_nuevo()
    if tope is None:
        print("  · stdlib, revisor nuevo: %d errores más en %d módulos (sin base aprobada todavía: %s no existe)"
              % (len(nuevos), len(por_modulo(nuevos)), NUEVO))
        return 0
    c, mal = por_modulo(nuevos), []
    for m in sorted(c):
        if m not in tope: mal.append("%s no tenía errores del revisor nuevo y ahora da %d" % (m, c[m]))
        elif c[m] > tope[m]: mal.append("%s da %d errores del revisor nuevo (tenía %d)" % (m, c[m], tope[m]))
    if mal:
        for m in mal[:20]: print("  ✗ stdlib, revisor nuevo: " + m)
        return 1
    print("  ✓ stdlib, revisor nuevo: %d errores más en %d módulos, ninguno por encima de la base" % (len(nuevos), len(c)))
    return 0

def comprobar(errores):
    c, tope, mal = por_modulo(errores), leer_pendientes(), []
    nucleo = [m for g in NUCLEO.values() for m in g]
    for m in sorted(c):
        if m not in tope: mal.append("%s pasaba el revisor y ahora da %d errores" % (m, c[m]))
        elif c[m] > tope[m]: mal.append("%s da %d errores (tenía %d)" % (m, c[m], tope[m]))
    otros = [e for e in errores if e[3] in ("OTRO", "TIEMPO")]
    for e in otros: mal.append("%s: %s" % (e[0], e[4]))
    total = len([f for f in os.listdir(os.path.join(RAIZ, "stdlib")) if f.endswith(".cfv")])
    if mal:
        for m in mal[:20]: print("  ✗ stdlib con --propiedad: " + m)
        return 1
    limpios = len([m for m in nucleo if m not in c])
    print("  ✓ stdlib con --propiedad: %d de %d módulos pasan el revisor (del núcleo, %d de %d); quedan %d errores en %d módulos, ninguno nuevo"
          % (total - len(c), total, limpios, len(nucleo), sum(c.values()), len(c)))
    return 0

def documento(errores):
    c = por_modulo(errores)
    cod = collections.Counter(e[3] for e in errores)
    total = len([f for f in os.listdir(os.path.join(RAIZ, "stdlib")) if f.endswith(".cfv")])
    marcas = 0
    for f in os.listdir(os.path.join(RAIZ, "stdlib")):
        if f.endswith(".cfv"): marcas += open(os.path.join(RAIZ, "stdlib", f), encoding="utf-8").read().count("&mut ")
    que = {"E0026": "uso después de mover (`sea b = a`, `l.agregar(x)`, `m[k] = x` y después se lee el original)",
           "E0041": "mover dentro de un bucle",
           "E0036": "modificar algo mientras está prestado (casi siempre: mientras un `para` lo recorre)",
           "E0037": "modificar un parámetro prestado a través de otra variable (sin arreglo automático)",
           "E0038": "retornar un préstamo de una variable local",
           "E0039": "guardar un préstamo donde vive más que su dueño",
           "E0040": "cruzar de hilo algo que no puede",
           "E0043": "`sea x = l[i]` con un elemento que no es un escalar"}
    b = ["<!-- >>> estado (generado: python3 herramientas/propiedad/portar_stdlib.py --doc) -->",
         "## Estado real con el revisor (6.29 en curso: ya sigue `l[i]`, `o.campo` y `m[\"clave\"]`)",
         "",
         "Desde la 6.28 esto ya no es una estimación: el revisor de préstamos corre sobre cada módulo "
         "(`CFORGE_PROPIEDAD_STDLIB=1 cforge check --propiedad --todos stdlib/x.cfv`) y junta todos los errores.",
         "",
         "| | |",
         "|---|---:|",
         "| Módulos | %d |" % total,
         "| Pasan el revisor | **%d** |" % (total - len(c)),
         "| Todavía con errores | %d |" % len(c),
         "| Errores que quedan | %d |" % sum(c.values()),
         "| Marcas `&mut` agregadas (definiciones y llamadas) | %d |" % marcas,
         "",
         "**El núcleo** (%d módulos; pasan %d): " % (sum(len(g) for g in NUCLEO.values()), len([m for g in NUCLEO.values() for m in g if m not in c]))
         + "; ".join("%s: %s" % (g, ", ".join("`%s`" % m for m in ms)) for g, ms in NUCLEO.items()) + ".",
         "",
         "Lo que queda, por error:",
         "",
         "| Error | Cantidad | Qué es |",
         "|---|---:|---|"]
    for k in sorted(cod):
        b.append("| %s | %d | %s |" % (k, cod[k], que.get(k, "")))
    b += ["",
          "Ninguno de estos se arregla solo sin cambiar lo que hace el módulo (`copiar` cambia el costo y a veces el "
          "resultado, porque el código viejo cuenta con que dos variables apuntan a lo mismo): se ven uno por uno. "
          "`make propiedad-check` no deja que el número suba (`tests/propiedad/stdlib_pendientes.txt`).",
          "",
          "<details><summary>Módulos con errores (%d)</summary>" % len(c),
          "",
          "| Módulo | Errores |",
          "|---|---:|"]
    for m, n in sorted(c.items(), key=lambda x: (-x[1], x[0])):
        b.append("| `%s` | %d |" % (m, n))
    b += ["", "</details>", "",
          "**Límites de esta cuenta** (ver `PROPIEDAD.md` §15): el revisor no revisa lo que hacen los métodos con `esto` "
          "ni las closures por dentro, supone que `l[i]` y `o.campo` dan un escalar salvo que sepa lo contrario, "
          "y el runtime (escrito en el dialecto nativo) no se revisa. «Pasa el revisor» quiere decir «pasa el revisor de hoy».",
          "",
          "*English: since 6.28 these are real borrow-checker results, not estimates: %d of %d stdlib modules pass (the whole core), "
          "%d errors remain in %d modules, and the gate does not let that number go up.*" % (total - len(c), total, sum(c.values()), len(c)),
          "<!-- <<< estado -->", ""]
    ruta = os.path.join(RAIZ, DOC)
    texto = open(ruta, encoding="utf-8").read()
    patron = re.compile(r"<!-- >>> estado.*?<!-- <<< estado -->\n", re.S)
    bloque = "\n".join(b)
    if patron.search(texto): texto = patron.sub(lambda m: bloque, texto)
    else:
        marca = "(English summary at the end.)\n"
        texto = texto.replace(marca, marca + "\n" + bloque, 1)
    open(ruta, "w", encoding="utf-8").write(texto)

def main():
    salida = None
    if "--salida" in sys.argv: salida = sys.argv[sys.argv.index("--salida") + 1]
    errores = vuelta()
    if "--comprobar" in sys.argv:
        rc = comprobar(errores)
        return rc or comprobar_nuevo(solo_nuevo(errores, vuelta("ambos")))
    if "--total" in sys.argv or "--anotar-nuevo" in sys.argv:
        ambos = vuelta("ambos")
        nuevos = solo_nuevo(errores, ambos)
        cn = collections.Counter(e[3] for e in nuevos)
        print("revisor de hoy: %d errores en %d módulos" % (len(errores), len(por_modulo(errores))))
        print("solo el revisor nuevo: %d errores %s en %d módulos" % (len(nuevos), dict(cn), len(por_modulo(nuevos))))
        juntos = set(por_modulo(errores)) | set(por_modulo(nuevos))
        print("total único: %d errores en %d módulos" % (len(errores) + len(nuevos), len(juntos)))
        if "--anotar-nuevo" in sys.argv: anotar_nuevo(nuevos, len(errores))
        if salida:
            with open(salida, "w", encoding="utf-8") as f:
                for e in sorted(nuevos): f.write("%s:%d:%d: %s: %s\n" % e[:5])
        return 0
    if "--aplicar" in sys.argv:
        for i in range(30):
            n = aplicar(errores)
            print("vuelta %d: %d errores, %d marcas &mut agregadas" % (i + 1, len(errores), n), flush=True)
            if n == 0: break
            errores = vuelta()
    if "--anotar" in sys.argv: anotar(errores)
    if "--doc" in sys.argv: documento(errores)
    cuenta = collections.Counter(e[3] for e in errores)
    modulos = collections.Counter(e[0] for e in errores)
    print("errores:", len(errores), dict(cuenta), "módulos con errores:", len(modulos))
    if salida:
        with open(salida, "w", encoding="utf-8") as f:
            for e in sorted(errores):
                f.write("%s:%d:%d: %s: %s\n" % e[:5])
    return 0

if __name__ == "__main__":
    sys.exit(main())

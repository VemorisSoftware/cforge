#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Tipos de retorno de la stdlib: observar, proponer, confirmar.

El revisor de préstamos no puede saber si lo que devuelve una función es un
número o un texto (que se copian) o una lista (que se presta o se mueve)
cuando el valor sale de un mapa o de otra función. Este script:

  1. OBSERVA. Copia stdlib/ a una carpeta temporal y envuelve cada
     «retornar X» de las funciones de módulo en __obs("modulo.funcion", X),
     que anota el tipo que tuvo X. Corre con esa copia las pruebas de
     tests/bibliotecas y los ejemplos.
  2. PROPONE. Una función cuyas corridas dieron siempre números, siempre
     textos o siempre booleanos (con o sin nulo) recibe la propuesta
     «: numero», «: texto» o «: booleano» (con «?» si dio nulo).
  3. CONFIRMA. La propuesta no se acepta a ciegas:
       · el revisor no puede contradecirla: ningún «retornar» de la función
         puede ser, para él, una lista, un mapa, un objeto o un préstamo;
       · el módulo tiene que compilar con el tipo escrito (el compilador
         rechaza un «retornar» literal de otro tipo);
       · y el tipo declarado se comprueba al ejecutar: las pruebas tienen
         que seguir pasando (make stdlib-check).
     Lo que no se confirma no se escribe.
  4. Las funciones que ninguna prueba ejercitó NO reciben tipo: quedan en
     tests/propiedad/stdlib_sin_observar.txt, para revisarlas a mano o
     agregarles una prueba.

    python3 herramientas/propiedad/observar_tipos.py --observar /tmp/obs
    python3 herramientas/propiedad/observar_tipos.py --proponer /tmp/obs [--aplicar]
    python3 herramientas/propiedad/observar_tipos.py --api [--check]     docs/STDLIB-TIPOS.md
"""
import collections, os, re, shutil, subprocess, sys

RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CFORGE = os.path.join(RAIZ, "cforge")
SIN_OBSERVAR = "tests/propiedad/stdlib_sin_observar.txt"
FUNC = re.compile(r"^funcion ([A-Za-z_][A-Za-z_0-9]*)\(")

OBS = '''// (copia instrumentada: herramientas/propiedad/observar_tipos.py)
sea _OBS_VISTOS = {}
sea _OBS_RUTA = ""
funcion __obs(nombre, v) {
    intentar {
        sea clave = nombre + "\\t" + tipo(v)
        si (tiene_clave(_OBS_VISTOS, clave) == falso) {
            _OBS_VISTOS[clave] = verdadero
            si (_OBS_RUTA == "") { _OBS_RUTA = (variable_entorno("CFORGE_OBS") ?? "/tmp/obs") + "-" + tiempo_ms() + "-" + aleatorio_entero(0, 999999) + ".tsv" }
            escribir_archivo(_OBS_RUTA, texto_unir(claves(_OBS_VISTOS), "\\n") + "\\n")
        }
    } capturar (e) { }
    retornar v
}
'''

def fin_de_expresion(s, i):
    """Desde i (tras «retornar »), dónde termina la expresión."""
    nivel, n = 0, len(s)
    while i < n:
        c = s[i]
        if c == '"':
            i += 1
            while i < n and s[i] != '"':
                if s[i] == "\\": i += 1
                i += 1
        elif c in "([{": nivel += 1
        elif c in ")]}":
            if nivel == 0: return i
            nivel -= 1
        elif c == "\n" and nivel == 0: return i
        elif s.startswith("//", i) and nivel == 0: return i
        i += 1
    return n

def funciones_de(texto):
    """[(nombre, inicio, fin)] de las funciones de módulo (columna 0)."""
    r, lineas, pos = [], texto.split("\n"), 0
    actual = None
    for l in lineas:
        m = FUNC.match(l)
        if m:
            if actual: r.append((actual[0], actual[1], pos))
            actual = (m.group(1), pos)
        elif actual and l.startswith("}"):
            r.append((actual[0], actual[1], pos + len(l)))
            actual = None
        elif actual and l[:1] not in (" ", "\t", "", "}", "/") and not l.startswith(("funcion ", ")")):
            r.append((actual[0], actual[1], pos))
            actual = None
        pos += len(l) + 1
    if actual: r.append((actual[0], actual[1], pos))
    return r

def instrumentar(texto, modulo):
    salida, ultimo = [], 0
    for nombre, a, b in funciones_de(texto):
        cuerpo = texto[a:b]
        nuevo, i = [], 0
        for m in re.finditer(r"\bretornar[ \t]+(?=[^\s}])", cuerpo):
            if m.start() < i: continue
            # no dentro de un texto ni de un comentario de la línea
            ini_linea = cuerpo.rfind("\n", 0, m.start()) + 1
            previo = cuerpo[ini_linea:m.start()]
            if previo.count('"') % 2 == 1 or "//" in previo: continue
            f = fin_de_expresion(cuerpo, m.end())
            expr = cuerpo[m.end():f].rstrip()
            if not expr: continue
            nuevo.append(cuerpo[i:m.end()] + '__obs("%s.%s", %s)' % (modulo, nombre, expr))
            i = m.end() + len(expr)
        nuevo.append(cuerpo[i:])
        salida.append(texto[ultimo:a] + "".join(nuevo))
        ultimo = b
    salida.append(texto[ultimo:])
    return 'importar "_observar"\n' + "".join(salida)

def compila(stdlib, modulo):
    r = subprocess.run([CFORGE, "check", os.path.join(stdlib, modulo + ".cfv")], cwd=RAIZ, capture_output=True, text=True,
                       env=dict(os.environ, CFORGE_STDLIB=stdlib, CFORGE_AVISOS_7="0"), timeout=120)
    return r.returncode == 0

def observar(destino):
    stdlib = destino + "-stdlib"
    shutil.rmtree(stdlib, ignore_errors=True)
    shutil.copytree(os.path.join(RAIZ, "stdlib"), stdlib)
    open(os.path.join(stdlib, "_observar.cfv"), "w", encoding="utf-8").write(OBS)
    sin = []
    for f in sorted(os.listdir(stdlib)):
        if not f.endswith(".cfv") or f == "_observar.cfv": continue
        ruta = os.path.join(stdlib, f)
        original = open(ruta, encoding="utf-8").read()
        open(ruta, "w", encoding="utf-8").write(instrumentar(original, f[:-4]))
    # un módulo que no compila instrumentado vuelve a su original (queda sin observar)
    for f in sorted(os.listdir(stdlib)):
        if not f.endswith(".cfv") or f == "_observar.cfv": continue
        try: ok = compila(stdlib, f[:-4])
        except subprocess.TimeoutExpired: ok = False
        if not ok:
            shutil.copy(os.path.join(RAIZ, "stdlib", f), os.path.join(stdlib, f))
            sin.append(f[:-4])
    print("instrumentados: %d módulos; %d no se pudieron instrumentar: %s" % (len(os.listdir(stdlib)) - 1 - len(sin), len(sin), " ".join(sin)), flush=True)
    correr_pruebas(stdlib, destino)

def correr_pruebas(stdlib, destino):
    pruebas = []
    for carpeta in ("tests/bibliotecas", "ejemplos"):
        for f in sorted(os.listdir(os.path.join(RAIZ, carpeta))):
            if f.endswith(".cfv"): pruebas.append(os.path.join(carpeta, f))
    env = dict(os.environ, CFORGE_STDLIB=stdlib, CFORGE_OBS=destino + "/o", CFORGE_AVISOS_7="0")
    os.makedirs(destino, exist_ok=True)
    def correr(p):
        try:
            r = subprocess.run([CFORGE, p], cwd=RAIZ, env=env, capture_output=True, text=True, timeout=120)
            return (p, r.returncode)
        except subprocess.TimeoutExpired:
            return (p, 124)
    from concurrent.futures import ThreadPoolExecutor
    mal = 0
    with ThreadPoolExecutor(max_workers=os.cpu_count() or 2) as pool:
        for p, rc in pool.map(correr, pruebas):
            if rc != 0: mal += 1
    print("corridas: %d pruebas y ejemplos (%d terminaron con error o tiempo)" % (len(pruebas), mal))

def leer_observaciones(destino):
    vistos = collections.defaultdict(set)
    for f in os.listdir(destino):
        if not f.endswith(".tsv"): continue
        for linea in open(os.path.join(destino, f), encoding="utf-8", errors="replace"):
            p = linea.rstrip("\n").split("\t")
            if len(p) == 2: vistos[p[0]].add(p[1])
    return vistos

NUMEROS = {"entero", "decimal", "numero", "número"}
def propuesta(tipos):
    t = set(tipos)
    opcional = "nulo" in t
    t.discard("nulo")
    if not t: return None                       # solo nulo: nada que declarar
    if t <= NUMEROS: base = "numero"
    elif t == {"texto"}: base = "texto"
    elif t == {"booleano"}: base = "booleano"
    else: return None
    return base + ("?" if opcional else "")

def firmas(modulo):
    """nombre → (índice de línea, línea) de las funciones de módulo sin tipo de retorno."""
    r = {}
    lineas = open(os.path.join(RAIZ, "stdlib", modulo + ".cfv"), encoding="utf-8").read().split("\n")
    for i, l in enumerate(lineas):
        m = FUNC.match(l)
        if m: r[m.group(1)] = (i, l)
    return r, lineas

def cierre_parametros(linea):
    i, nivel = linea.index("("), 0
    while i < len(linea):
        if linea[i] == "(": nivel += 1
        if linea[i] == ")":
            nivel -= 1
            if nivel == 0: return i
        i += 1
    return -1

def proponer(destino, aplicar):
    vistos = leer_observaciones(destino)
    por_modulo = collections.defaultdict(dict)
    for clave, tipos in vistos.items():
        modulo, _, nombre = clave.partition(".")
        por_modulo[modulo][nombre] = tipos
    escritos, mixtos, sin_obs, ya, no_confirmados = 0, 0, [], 0, []
    for f in sorted(os.listdir(os.path.join(RAIZ, "stdlib"))):
        if not f.endswith(".cfv"): continue
        modulo = f[:-4]
        fs, lineas = firmas(modulo)
        original = "\n".join(lineas)
        cambios = []
        for nombre, (i, l) in fs.items():
            c = cierre_parametros(l)
            if c < 0: continue
            tras = l[c + 1:].lstrip()
            if tras.startswith(":"): ya += 1; continue
            if not re.search(r"\bretornar[ \t]+[^\s}]", cuerpo_de(lineas, i)): continue      # no devuelve nada
            tipos = por_modulo.get(modulo, {}).get(nombre)
            if not tipos: sin_obs.append("%s.%s" % (modulo, nombre)); continue
            p = propuesta(tipos)
            if not p: mixtos += 1; continue
            cambios.append((i, c, p, nombre))
        if not aplicar or not cambios:
            escritos += len(cambios) if not aplicar else 0
            continue
        # confirmar: primero todas juntas; lo que el revisor contradice (E0044) se
        # quita, y si el módulo no compila se prueban de a una
        ruta = os.path.join(RAIZ, "stdlib", f)
        previas = {i: lineas[i] for (i, c, p, nombre) in cambios}
        def poner(lista):
            for i in previas: lineas[i] = previas[i]
            for (i, c, p, nombre) in lista: lineas[i] = previas[i][:c + 1] + ": " + p + previas[i][c + 1:]
            open(ruta, "w", encoding="utf-8").write("\n".join(lineas))
        poner(cambios)
        compila_bien, contradichas = revisar_modulo(modulo)
        if compila_bien:
            buenas = [x for x in cambios if x[3] not in contradichas]
            if len(buenas) != len(cambios):
                poner(buenas)
                compila_bien, contradichas = revisar_modulo(modulo)
                buenas = [x for x in buenas if x[3] not in contradichas] if compila_bien else []
        else:
            buenas = []
            for x in cambios:
                poner(buenas + [x])
                ok, contra = revisar_modulo(modulo)
                if ok and x[3] not in contra: buenas.append(x)
        poner(buenas)
        escritos += len(buenas)
        nombres_buenos = set(x[3] for x in buenas)
        no_confirmados += ["%s.%s (%s)" % (modulo, x[3], x[2]) for x in cambios if x[3] not in nombres_buenos]
    with open(os.path.join(RAIZ, SIN_OBSERVAR), "w", encoding="utf-8") as fo:
        fo.write("# Funciones de la stdlib que devuelven algo y que ninguna prueba ejercitó al\n"
                 "# observar los tipos (herramientas/propiedad/observar_tipos.py). No tienen tipo\n"
                 "# de retorno declarado: hay que revisarlas a mano o agregarles una prueba.\n")
        for s in sorted(sin_obs): fo.write(s + "\n")
    print("tipos %s: %d · ya declarados: %d · devuelven listas, mapas, objetos o varios tipos: %d · sin observar: %d · no confirmados: %d"
          % ("escritos" if aplicar else "propuestos", escritos, ya, mixtos, len(sin_obs), len(no_confirmados)))
    if no_confirmados: print("no confirmados: " + ", ".join(no_confirmados[:40]))

def cuerpo_de(lineas, i):
    r = [lineas[i]]
    j = i + 1
    while j < len(lineas) and not lineas[j].startswith("}") and not FUNC.match(lineas[j]):
        r.append(lineas[j]); j += 1
    return "\n".join(r)

def revisar_modulo(modulo):
    """(compila, funciones cuyo tipo declarado contradice el revisor)."""
    env = dict(os.environ, CFORGE_AVISOS_7="0")
    try:
        # como lo carga un programa: importándolo (así la stdlib no cuenta como código del usuario)
        carga = "/tmp/cforge-tipos-%s-%d.cfv" % (modulo, os.getpid())
        open(carga, "w", encoding="utf-8").write('importar "%s"\n' % modulo)
        r = subprocess.run([CFORGE, "check", carga], cwd=RAIZ, env=dict(env, CFORGE_STDLIB="./stdlib"), capture_output=True, text=True, timeout=120)
        os.remove(carga)
        if r.returncode != 0: return (False, set())
        r = subprocess.run([CFORGE, "check", "--propiedad", "stdlib/%s.cfv" % modulo], cwd=RAIZ, capture_output=True, text=True, timeout=120,
                           env=dict(env, CFORGE_PROPIEDAD_TODOS="1", CFORGE_PROPIEDAD_STDLIB="1", CFORGE_PROPIEDAD_CONFIRMAR="1"))
    except subprocess.TimeoutExpired:
        return (False, set())
    return (True, set(re.findall(r"E0044: «([^»]+)» declara", r.stderr)))

API = "docs/STDLIB-TIPOS.md"

def api():
    """Los tipos de retorno declarados de la stdlib: son parte de su API."""
    b = ["# Tipos de retorno de la biblioteca estándar",
         "",
         "*English below.*",
         "",
         "Estos son los tipos de retorno que declaran las funciones de la stdlib. **Son parte de su API:** el compilador",
         "los comprueba al ejecutar (devolver otra cosa es un error de tipos) y el revisor de préstamos cuenta con",
         "ellos para saber que el resultado se copia (un número, un texto o un booleano) en vez de prestarse o moverse.",
         "",
         "- Un tipo con `?` puede ser `nulo`.",
         "- Cambiar o quitar uno es un cambio de API: va en el `CHANGELOG` y hay que regenerar este archivo",
         "  (`python3 herramientas/propiedad/observar_tipos.py --api`). `make propiedad-check` falla si no coinciden.",
         "- Los tipos se propusieron observando qué devuelve cada función en las pruebas y se confirmaron con el",
         "  compilador y el revisor (`herramientas/propiedad/observar_tipos.py`). Las funciones que ninguna prueba",
         "  ejercita no tienen tipo: están en `tests/propiedad/stdlib_sin_observar.txt`.",
         "",
         "*These are the return types declared by stdlib functions. **They are part of its API:** the compiler checks",
         "them at run time (returning anything else is a type error) and the borrow checker relies on them to know the",
         "result is copied (a number, a string or a boolean) instead of borrowed or moved. A type ending in `?` may be",
         "`nulo`. Changing or removing one is an API change: it goes in the `CHANGELOG` and this file must be",
         "regenerated; `make propiedad-check` fails if they differ. Types were proposed by observing what each function",
         "returns under the tests and confirmed by the compiler and the checker. Functions no test exercises have no",
         "type: see `tests/propiedad/stdlib_sin_observar.txt`.*",
         ""]
    total = 0
    for f in sorted(os.listdir(os.path.join(RAIZ, "stdlib"))):
        if not f.endswith(".cfv"): continue
        filas = []
        for l in open(os.path.join(RAIZ, "stdlib", f), encoding="utf-8"):
            m = FUNC.match(l)
            if not m or m.group(1).startswith("_"): continue
            c = cierre_parametros(l)
            if c < 0: continue
            t = re.match(r"\s*:\s*([A-Za-z_áéíóúñ][A-Za-z_0-9áéíóúñ]*\??)", l[c + 1:])
            if t: filas.append("| `%s%s` | `%s` |" % (m.group(1), l[l.index("("):c + 1].replace("|", "\\|"), t.group(1)))
        if filas:
            b += ["## `%s`" % f[:-4], "", "| Función | Devuelve |", "|---|---|"] + filas + [""]
            total += len(filas)
    texto = "\n".join(b)
    ruta = os.path.join(RAIZ, API)
    if "--check" in sys.argv:
        if not os.path.exists(ruta) or open(ruta, encoding="utf-8").read() != texto:
            print("  ✗ los tipos de retorno de la stdlib cambiaron: son parte de la API. Anótalo en el CHANGELOG y regenera docs/STDLIB-TIPOS.md (python3 herramientas/propiedad/observar_tipos.py --api)")
            return 1
        print("  ✓ tipos de retorno de la stdlib (%d funciones públicas): iguales a docs/STDLIB-TIPOS.md" % total)
        return 0
    open(ruta, "w", encoding="utf-8").write(texto)
    print("docs/STDLIB-TIPOS.md: %d funciones públicas con tipo de retorno" % total)
    return 0

def reconfirmar():
    """Quita los tipos (todavía sin confirmar en git) que el revisor no confirma."""
    quitados = 0
    for f in sorted(os.listdir(os.path.join(RAIZ, "stdlib"))):
        if not f.endswith(".cfv"): continue
        modulo, ruta = f[:-4], os.path.join(RAIZ, "stdlib", f)
        viejo = subprocess.run(["git", "show", "HEAD:stdlib/" + f], cwd=RAIZ, capture_output=True, text=True, timeout=60)
        if viejo.returncode != 0: continue
        viejas = {}
        for l in viejo.stdout.split("\n"):
            m = FUNC.match(l)
            if m: viejas[m.group(1)] = l
        for _ in range(4):
            lineas = open(ruta, encoding="utf-8").read().split("\n")
            nuevas = [i for i, l in enumerate(lineas) if FUNC.match(l) and viejas.get(FUNC.match(l).group(1)) not in (None, l)]
            if not nuevas: break
            ok, contra = revisar_modulo(modulo)
            cambio = False
            for i in nuevas:
                nombre = FUNC.match(lineas[i]).group(1)
                if (not ok) or nombre in contra:
                    lineas[i] = viejas[nombre]; quitados += 1; cambio = True
            if not cambio: break
            open(ruta, "w", encoding="utf-8").write("\n".join(lineas))
    print("tipos quitados por no confirmarse: %d" % quitados)

# ── Variables locales que nacen de un elemento o un campo ────────────────
# «sea s = p["s"]»: si no se sabe qué guarda la clave, s queda como un
# préstamo de p y el revisor no deja modificar p mientras s se use. Donde eso
# da un error, se observa qué tipo tuvo el valor y, si siempre fue un número,
# un texto o un booleano, se propone declararlo: «sea s: texto = p["s"]». El
# tipo declarado de una variable se comprueba al ejecutar, igual que el de
# retorno: las pruebas tienen que seguir pasando.
SEA = re.compile(r'^(\s*)sea ([A-Za-z_][A-Za-z_0-9]*) = ([A-Za-z_][A-Za-z_0-9]*(?:\([^()]*\))?(?:\[[^\[\]]*\]|\.[A-Za-z_][A-Za-z_0-9]*)+)\s*$')

def sitios_con_error():
    """(archivo, línea) de las declaraciones cuyo préstamo choca después (E0036, E0038)."""
    sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
    import portar_stdlib
    sitios = set()
    for e in portar_stdlib.vuelta():
        if e[3] not in ("E0036", "E0038"): continue
        for m in re.finditer(r"en la línea (\d+)", e[4]): sitios.add((e[0], int(m.group(1))))
        if e[3] == "E0038": sitios.add((e[0], e[1]))
    return sitios

def observar_locales(destino):
    sitios = sitios_con_error()
    stdlib = destino + "-stdlib"
    shutil.rmtree(stdlib, ignore_errors=True)
    shutil.copytree(os.path.join(RAIZ, "stdlib"), stdlib)
    open(os.path.join(stdlib, "_observar.cfv"), "w", encoding="utf-8").write(OBS)
    por_archivo = collections.defaultdict(list)
    for (a, l) in sitios: por_archivo[a].append(l)
    n = 0
    for a, ls in por_archivo.items():
        ruta = os.path.join(stdlib, os.path.basename(a))
        lineas = open(ruta, encoding="utf-8").read().split("\n")
        original = list(lineas)
        for l in ls:
            if l < 1 or l > len(lineas): continue
            m = SEA.match(lineas[l - 1])
            if not m: continue
            lineas[l - 1] = '%ssea %s = __obs("L:%s:%d", %s)' % (m.group(1), m.group(2), os.path.basename(a)[:-4], l, m.group(3))
            n += 1
        # el importar va al final para no mover los números de línea
        open(ruta, "w", encoding="utf-8").write("\n".join(lineas) + '\nimportar "_observar"\n')
        try: ok = compila(stdlib, os.path.basename(a)[:-4])
        except subprocess.TimeoutExpired: ok = False
        if not ok: open(ruta, "w", encoding="utf-8").write("\n".join(original))
    print("declaraciones instrumentadas: %d (de %d sitios con error)" % (n, len(sitios)), flush=True)
    correr_pruebas(stdlib, destino)

def proponer_locales(destino):
    vistos = leer_observaciones(destino)
    por_archivo = collections.defaultdict(list)
    sin_tipo = 0
    for clave, tipos in vistos.items():
        if not clave.startswith("L:"): continue
        _, modulo, linea = clave.split(":")
        p = propuesta(tipos)
        if p: por_archivo[modulo].append((int(linea), p))
        else: sin_tipo += 1
    escritos = quitados = 0
    for modulo, cambios in sorted(por_archivo.items()):
        ruta = os.path.join(RAIZ, "stdlib", modulo + ".cfv")
        lineas = open(ruta, encoding="utf-8").read().split("\n")
        previas = {}
        for (l, p) in cambios:
            m = SEA.match(lineas[l - 1])
            if not m: continue
            previas[l] = lineas[l - 1]
            lineas[l - 1] = "%ssea %s: %s = %s" % (m.group(1), m.group(2), p, m.group(3))
        open(ruta, "w", encoding="utf-8").write("\n".join(lineas))
        ok, _ = revisar_modulo(modulo)
        if not ok:
            for l in previas: lineas[l - 1] = previas[l]
            open(ruta, "w", encoding="utf-8").write("\n".join(lineas))
            quitados += len(previas)
        else: escritos += len(previas)
    print("variables con tipo declarado: %d · sin tipo único: %d · quitadas porque el módulo no compila: %d" % (escritos, sin_tipo, quitados))

def main():
    if "--observar-locales" in sys.argv: observar_locales(sys.argv[sys.argv.index("--observar-locales") + 1]); return 0
    if "--proponer-locales" in sys.argv: proponer_locales(sys.argv[sys.argv.index("--proponer-locales") + 1]); return 0
    if "--reconfirmar" in sys.argv: reconfirmar(); return 0
    if "--api" in sys.argv: return api()
    if "--observar" in sys.argv: observar(sys.argv[sys.argv.index("--observar") + 1]); return 0
    if "--proponer" in sys.argv: proponer(sys.argv[sys.argv.index("--proponer") + 1], "--aplicar" in sys.argv); return 0
    print(__doc__); return 1

if __name__ == "__main__":
    sys.exit(main())

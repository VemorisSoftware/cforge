#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Inventario de la stdlib para pasarla al modelo de propiedad (C-Forge 7.0).

Cuenta, módulo por módulo, lo que va a dar trabajo cuando no haya recolector
(docs/PROPIEDAD.md). Es una estimación por patrones de texto, no un análisis
del compilador: sirve para ordenar el trabajo, y `cforge migrar --revisar`
la reemplaza cuando exista.

    python3 herramientas/propiedad/inventario_stdlib.py [stdlib] > docs/PROPIEDAD-STDLIB.md
"""
import os, re, sys, collections

RAIZ = sys.argv[1] if len(sys.argv) > 1 else os.path.join(os.path.dirname(__file__), '..', '..', 'stdlib')
MUTADORES = r'(agregar|quitar|insertar|limpiar|ordenar|fijar|poner|eliminar|extender|invertir|borrar|vaciar|apilar|desapilar|encolar|desencolar)'
HILOS = re.compile(r'\b(tarea|hilo|canal|protegido|con_bloqueo|congelar|ambito|paralelo|paralelo_mapa)\s*\(')
FFI = re.compile(r'\b(extern|inseguro|c_llamar|c_puntero|c_compartido|puntero_c|biblioteca_c)\b')
FUNC = re.compile(r'^(\s*)(?:mut\s+|estatica\s+|privada\s+)*funcion\s+(\w+)\s*\(([^)]*)\)')
ANON = re.compile(r'funcion\s*\(')
GUARDA_ANON = re.compile(r'(esto\.\w+\s*=\s*funcion\s*\(|\.agregar\(\s*funcion\s*\(|\]\s*=\s*funcion\s*\(|tarea\(\s*funcion\s*\()')
_ATRAS = r'(padre|parent|anterior|previo|prev|dueno|owner)'
# Un objeto guardado en otro que apunta hacia atrás: campo, clave de mapa o
# literal de mapa con un nombre (no un literal ni una llamada), una closure
# que devuelve el padre (para esquivar el ciclo), o «esto» guardado afuera.
RETRO = re.compile(r'(\.' + _ATRAS + r'\s*=\s*(?!nulo\b)[A-Za-z_]\w*\s*$'
                   r'|\["' + _ATRAS + r'"\]\s*=\s*(?!nulo\b)[A-Za-z_]\w*\s*$'
                   r'|"' + _ATRAS + r'"\s*:\s*(?!nulo\b)[A-Za-z_]\w*\s*[,}]'
                   r'|"' + _ATRAS + r'"\s*:\s*funcion\s*\(\s*\)\s*\{\s*retornar\s+\w+\s*\}'
                   r'|\.agregar\(\s*esto\s*\)|\w\.\w+\s*=\s*esto\s*$|\]\s*=\s*esto\s*$)')

def params(txt):
    r = []
    for p in txt.split(','):
        p = p.strip().split('=')[0].split(':')[0].strip()
        p = re.sub(r'^(mover|&mut|&)\s*', '', p)
        if re.fullmatch(r'[A-Za-z_áéíóúñ]\w*', p or ''): r.append(p)
    return r

def analizar(ruta):
    m = collections.Counter()
    m['nombre'] = os.path.basename(ruta)[:-4]
    lineas = open(ruta, encoding='utf-8', errors='replace').read().split('\n')
    globales = set()
    for l in lineas:
        g = re.match(r'^sea\s+(\w+)\s*=', l)
        if g: globales.add(g.group(1))
    actuales = []
    m['imports'] = set()
    for l in lineas:
        s = l.split('//')[0]
        if not s.strip(): continue
        m['lineas'] += 1
        im = re.search(r'importar\s+"([^"]+)"', s)
        if im: m['imports'].add(im.group(1)); continue
        f = FUNC.match(s)
        if f:
            m['funciones'] += 1
            actuales = params(f.group(3))
            continue
        if re.match(r'^\s*clase\s+\w+', s): m['clases'] += 1
        for p in actuales:
            if re.search(r'\b%s\.%s\(' % (re.escape(p), MUTADORES), s) or re.search(r'\b%s(\[[^\]]*\]|\.\w+)\s*=(?!=)' % re.escape(p), s):
                m['param_modificado'] += 1
            if re.search(r'(esto\.\w+\s*=\s*%s\b(?!\s*[\.\[(])|\.agregar\(\s*%s\s*\)|\]\s*=\s*%s\b(?!\s*[\.\[(]))' % ((re.escape(p),) * 3), s):
                m['param_guardado'] += 1
        m['closures'] += len(ANON.findall(s))
        m['closures_guardadas'] += len(GUARDA_ANON.findall(s))
        m['retro'] += len(RETRO.findall(s))
        m['hilos'] += len(HILOS.findall(s))
        m['ffi'] += len(FFI.findall(s))
        if l.startswith((' ', '\t')):
            for g in globales:
                if re.search(r'^\s*%s(\[[^\]]*\]|\.\w+)?\s*=(?!=)|\b%s\.%s\(' % (re.escape(g), re.escape(g), MUTADORES), s):
                    m['global_modificada'] += 1
    return m

# Revisados a mano el 17 de diciembre de 2026: los módulos que el patrón marcó
# con referencias hacia atrás. True = de verdad guardan un objeto que apunta
# hacia atrás; False = falso positivo (el «padre» es un número, un texto o un
# dato), y se cuentan sin esa referencia.
REVISADOS = {
    'analitica': (True, 'cada ámbito de una consulta con CTE guarda el ámbito padre (`"padre": db`)'),
    'cosecha': (True, 'cada nodo del HTML guarda una closure que devuelve el padre, para que el ciclo no se vea al mostrarlo'),
    'ensayo': (True, 'los grupos de pruebas guardan el grupo padre y se recorre hacia arriba (`x = x["padre"]`)'),
    'nodos': (True, 'árbol de escena: `hijo["padre"] = padre` y el padre guarda a sus hijos'),
    'auditoria': (False, '«anterior» es el valor previo de un dato'),
    'esqueleto': (False, '«padre» es el índice del hueso padre (un número)'),
    'robotica': (False, '«padre» es el id del cuerpo padre (un número)'),
    'traza': (False, '«padre» es el id del span padre (un texto)'),
}

def nivel(m):
    if m['retro'] > 0 and REVISADOS.get(m['nombre'], (True,))[0]: return 'rediseño'
    if m['closures_guardadas'] or m['hilos'] or m['global_modificada'] or m['ffi']: return 'revisión'
    return 'automático'

# Horas: estimación gruesa para ordenar el trabajo, no un compromiso.
def horas(m):
    h = 0.05 * m['lineas'] / 100 * 2                  # leer lo que cambió migrar: ~6 min por 100 líneas
    h += 0.25 * m['closures_guardadas'] + 0.25 * m['hilos'] + 0.25 * m['global_modificada'] + 0.1 * m['ffi']
    if REVISADOS.get(m['nombre'], (True,))[0]:
        h += 1.0 * m['retro']                         # compartido + debil, a mano
    return h

mods = {}
for n in sorted(os.listdir(RAIZ)):
    if n.endswith('.cfv'): mods[n[:-4]] = analizar(os.path.join(RAIZ, n))

# Orden: primero los que no importan otros módulos de la stdlib.
prof = {}
def profundidad(n, vistos=()):
    if n in prof: return prof[n]
    if n in vistos or n not in mods: return 0
    deps = [d for d in mods[n]['imports'] if d in mods and d != n]
    prof[n] = 0 if not deps else 1 + max(profundidad(d, vistos + (n,)) for d in deps)
    return prof[n]
for n in mods: profundidad(n)

tot = collections.Counter(); por_nivel = collections.Counter(); h_nivel = collections.Counter(); l_nivel = collections.Counter()
for n, m in mods.items():
    for k, v in m.items():
        if k not in ('imports', 'nombre'): tot[k] += v
    por_nivel[nivel(m)] += 1; h_nivel[nivel(m)] += horas(m); l_nivel[nivel(m)] += m['lineas']

w = sys.stdout.write
w('# La stdlib sin recolector: inventario\n\n')
w('(English summary at the end.)\n\n')
w('Generado por `herramientas/propiedad/inventario_stdlib.py` sobre `stdlib/` (%d módulos, %d líneas de código sin comentarios). '
  'Cuenta patrones de texto: es una **estimación para ordenar el trabajo**, no un análisis del compilador. Cuando exista, '
  '`cforge migrar --revisar` da los números exactos.\n\n' % (len(mods), tot['lineas']))
w('**Supuestos:** las decisiones de `PROPIEDAD.md` §14 como las recomendé el 17 de diciembre (1 aprobada; 2A, 3A, 4A y 5B; falta que Vemoris apruebe 2 a 5). '
  'Con 5A (textos que se mueven) habría que agregar `copiar()` donde un texto se usa después de pasarlo, y eso no se cuenta aquí. '
  'Tampoco se cuenta el runtime (`runtime/`), donde vive el recolector: eso es el punto 3 de la hoja de ruta, aparte.\n\n')
w('## Qué depende del recolector\n\n')
w('**Todos los módulos:** en la 6.x cada texto, lista, mapa, objeto y closure se libera con el recolector. '
  'Lo que cambia de un módulo a otro es cuánto trabajo cuesta pasarlo a dueños y préstamos:\n\n')
w('| Nivel | Qué hace falta | Módulos | Líneas | Horas (estimadas) |\n|---|---|---:|---:|---:|\n')
desc = {'automático': 'solo las marcas que agrega `cforge migrar` (`&mut`, `mover`) y revisar el cambio',
        'revisión': 'además, closures guardadas, tareas/hilos, globales que se modifican o código de C: decidir a mano `mover`, `protegido` o `destruir`',
        'rediseño': 'referencias hacia atrás (padre ↔ hijo, `esto` guardado en otro objeto): pasar a `compartido` + `debil`'}
for k in ('automático', 'revisión', 'rediseño'):
    w('| %s | %s | %d | %d | %.0f |\n' % (k, desc[k], por_nivel[k], l_nivel[k], h_nivel[k]))
w('| **Total** | | **%d** | **%d** | **%.0f** |\n\n' % (len(mods), tot['lineas'], sum(h_nivel.values())))
w('Horas: ~6 min por cada 100 líneas para revisar lo que cambió `migrar`, 15 min por closure guardada, tarea o global '
  'modificada, 6 min por uso de C y 1 h por referencia hacia atrás. Son para comparar módulos entre sí, no un plazo.\n\n')
w('## Totales\n\n| Patrón | Cantidad | Qué pasa en la 7.0 |\n|---|---:|---|\n')
filas = [('param_modificado', 'parámetros que se modifican', '`&mut` en la definición y en la llamada (lo agrega `migrar`)'),
         ('param_guardado', 'parámetros que se guardan', '`mover` en la definición y en la llamada (lo agrega `migrar`)'),
         ('closures', 'closures', 'capturan por préstamo; casi todas siguen igual'),
         ('closures_guardadas', 'closures guardadas o en tareas', '`mover funcion` y revisar qué se llevan'),
         ('hilos', 'tareas, hilos, canales, `protegido`, `congelar`', 'lo que cruza de hilo tiene que ser dueño, congelado o protegido'),
         ('global_modificada', 'globales que se modifican', '`protegido` si hay hilos; si no, `celda`'),
         ('ffi', 'usos de C (`extern`, `inseguro`)', 'memoria manual: ya no dependen del recolector, pero necesitan `destruir`'),
         ('retro', 'referencias hacia atrás (según el patrón, antes de revisar)', '`compartido` + `debil` (a mano)')]
for k, a, b in filas: w('| %s | %d | %s |\n' % (a, tot[k], b))
w('\n## Referencias hacia atrás, revisadas a mano\n\n| Módulo | ¿De verdad? | Qué guarda |\n|---|---|---|\n')
for n, (real, nota) in sorted(REVISADOS.items(), key=lambda x: (not x[1][0], x[0])):
    w('| `%s` | %s | %s |\n' % (n, 'sí: `compartido` + `debil`' if real else 'no (falso positivo)', nota))
w('\n## Orden\n\nPrimero los módulos que no importan otros de la stdlib (profundidad 0), después los que dependen de ellos. '
  'Dentro de cada profundidad, de menos a más trabajo.\n\n')
w('| Profundidad | Módulos | automático | revisión | rediseño |\n|---:|---:|---:|---:|---:|\n')
for d in sorted(set(prof.values())):
    ns = [n for n in mods if prof[n] == d]; c = collections.Counter(nivel(mods[n]) for n in ns)
    w('| %d | %d | %d | %d | %d |\n' % (d, len(ns), c['automático'], c['revisión'], c['rediseño']))
w('\n## Los que más trabajo dan\n\n| Módulo | Nivel | Líneas | Horas | Hacia atrás | Closures guardadas | Hilos | Globales | C |\n|---|---|---:|---:|---:|---:|---:|---:|---:|\n')
for n, m in sorted(mods.items(), key=lambda x: -horas(x[1]))[:30]:
    w('| `%s` | %s | %d | %.1f | %d | %d | %d | %d | %d |\n' % (n, nivel(m), m['lineas'], horas(m), m['retro'], m['closures_guardadas'], m['hilos'], m['global_modificada'], m['ffi']))
w('\n## Todos los módulos\n\n<details><summary>%d módulos</summary>\n\n| Módulo | Nivel | Profundidad | Líneas | Horas |\n|---|---|---:|---:|---:|\n' % len(mods))
for n, m in sorted(mods.items(), key=lambda x: (prof[x[0]], horas(x[1]))):
    w('| `%s` | %s | %d | %d | %.1f |\n' % (n, nivel(m), prof[n], m['lineas'], horas(m)))
w('\n</details>\n\n## English\n\nAll %d stdlib modules (%d lines) rely on the garbage collector in 6.x. By estimated effort: '
  '%d need only the marks `cforge migrar` adds (`&mut`, `mover`), %d need manual review (stored closures, threads, mutable '
  'globals, C code), and %d need a redesign with `compartido` + `debil` (back references). Rough total: %.0f hours. '
  'Generated by `herramientas/propiedad/inventario_stdlib.py`; text-pattern estimates, to be replaced by `cforge migrar --revisar`.\n'
  % (len(mods), tot['lineas'], por_nivel['automático'], por_nivel['revisión'], por_nivel['rediseño'], sum(h_nivel.values())))

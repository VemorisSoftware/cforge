#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Auditoría del revisor de préstamos (docs/AUDITORIA-REVISOR.md).

Cada caso de tests/propiedad/auditoria/ es una forma en que un valor puede
quedar en dos lugares o sobrevivir a su dueño. Tiene dos programas:

    ID.mal.cfv    debe fallar con --propiedad (si compila, es un hueco)
    ID.bien.cfv   el arreglo: debe compilar con --propiedad y ejecutarse

    python3 herramientas/propiedad/auditoria.py            # tabla en pantalla
    python3 herramientas/propiedad/auditoria.py --check    # gate: nada cerrado se reabre
    python3 herramientas/propiedad/auditoria.py --anotar   # reescribe estado.txt
    python3 herramientas/propiedad/auditoria.py --doc      # tablas de docs/AUDITORIA-REVISOR.md

Un hueco es «abierto» mientras el programa que debe fallar compile. El
recolector no se quita mientras quede uno abierto.
"""
import os, re, subprocess, sys

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
D = os.path.join(RAIZ, 'tests', 'propiedad', 'auditoria')
LIBRO = os.path.join(D, 'estado.txt')
DOC = os.path.join(RAIZ, 'docs', 'AUDITORIA-REVISOR.md')
CF = os.environ.get('CFORGE', os.path.join(RAIZ, 'cforge'))
PROP = re.compile(r'E00(26|27|3[6-9]|4[0-9])')
GRUPOS = [
    ('asignacion', 'Asignaciones', 'Assignments'), ('indice', 'Índices: l[i] y m["k"]', 'Indexing: l[i] and m["k"]'),
    ('campo', 'Campos: o.campo y esto.x', 'Fields: o.campo and esto.x'), ('funcion', 'Parámetros y retornos', 'Parameters and returns'),
    ('metodo', 'Métodos y constructores', 'Methods and constructors'), ('closure', 'Closures: captura y cuerpo', 'Closures: capture and body'),
    ('literal', 'Listas y mapas literales', 'List and map literals'), ('para', 'para / en', 'para / en (for loops)'),
    ('coincidir', 'coincidir, enums y Resultado', 'coincidir (match), enums and Result'), ('excepcion', 'lanzar / capturar', 'lanzar / capturar (throw / catch)'),
    ('hilos', 'Tareas, hilos y funciones asíncronas', 'Tasks, threads and async functions'), ('canal', 'Canales', 'Channels'),
    ('dinamico', 'Funciones como valores y llamadas dinámicas (§9)', 'Functions as values and dynamic calls (§9)'),
    ('clases', 'Herencia, interfaces y genéricos', 'Inheritance, interfaces and generics'), ('destruir', 'Destructores', 'Destructors'),
    ('global', 'Globales y nivel superior', 'Globals and top level'), ('vista', 'Vistas e iteradores', 'Views and iterators'),
    ('prestamo', 'Préstamos explícitos (& y &mut)', 'Explicit borrows (& and &mut)'), ('ciclo', 'Ciclos y autorreferencias', 'Cycles and self-references'),
    ('compartido', 'compartido, celda y comptime', 'compartido, celda and comptime'), ('modulo', 'Módulos y funciones de la biblioteca', 'Modules and library functions'),
    ('expresion', 'Expresiones', 'Expressions'),
    ('ffi', 'FFI: memoria de C', 'FFI: C memory'), ('inseguro', 'Punteros de inseguro { }', 'inseguro { } pointers'),
    ('simd', 'simd', 'simd'), ('wasm', 'WebAssembly', 'WebAssembly'), ('lib', 'Bibliotecas --lib (C llama a C-Forge)', '--lib libraries (C calling C-Forge)'),
]
# Qué pasaría al liberar sin recolector si el caso compilara.
RIESGO = {'E03': 'regla', 'F09': 'regla', 'S01': 'regla', 'Q02': 'destructor dos veces', 'O01': 'uso después de liberar (C)', 'O02': 'doble liberación (C)',
          'E04': 'iterador inválido', 'F04': 'iterador inválido', 'R03': 'iterador inválido', 'H02': 'iterador inválido', 'T01': 'iterador inválido'}

def casos():
    r = []
    for n in sorted(os.listdir(D)):
        if not n.endswith('.mal.cfv'): continue
        i = n[:-8]
        lineas = open(os.path.join(D, n), encoding='utf-8').read().split('\n')
        cab = lineas[:4]
        g = re.search(r'\((\w+)\)', cab[0]).group(1)
        c = dict(id=i, grupo=g, es=cab[1][7:], en=cab[2][7:], rust=cab[3][9:], comando=None, error=None)
        for l in lineas[4:8]:
            if l.startswith('// comando: '): c['comando'] = l[12:].split()
            if l.startswith('// error: '): c['error'] = l[10:]
        r.append(c)
    return r

def correr(args):
    env = dict(os.environ, CFORGE_AVISOS_7='0', CFORGE_STDLIB=os.path.join(RAIZ, 'stdlib'))
    env.pop('CFORGE_IDIOMA', None)
    try:
        p = subprocess.run([CF] + args, cwd=D, env=env, capture_output=True, text=True, timeout=60)
        return p.returncode, p.stdout + p.stderr
    except subprocess.TimeoutExpired:
        return 124, 'TIEMPO'

def medir_comando(c):
    # un caso que se compila de otra forma (--target wasm, --lib): falla si el
    # compilador lo rechaza con el mensaje esperado
    import tempfile
    with tempfile.TemporaryDirectory() as t:
        rc, o = correr(c['comando'] + [c['id'] + '.mal.cfv', '-o', os.path.join(t, 'libsal.so' if '--lib' in c['comando'] else 'sal')])
        # «a | b»: el programa se rechaza con cualquiera de esos errores
        if rc != 0 and c['error'] and any(x.strip() in o for x in c['error'].split(' | ')): c['estado'] = 'cerrado'; c['codigos'] = 'al-compilar'
        elif rc == 0: c['estado'] = 'abierto'; c['codigos'] = '-'
        else: c['estado'] = 'invalido'; c['codigos'] = o.strip().split('\n')[0][:100]
        rc, o = correr(c['comando'] + [c['id'] + '.bien.cfv', '-o', os.path.join(t, 'libsal2.so' if '--lib' in c['comando'] else 'sal2')])
        c['bien'] = 'ok' if rc == 0 else 'rechazado'
    return c

def medir(c):
    if c['comando']: return medir_comando(c)
    rc, o = correr(['check', '--propiedad', '--todos', c['id'] + '.mal.cfv'])
    if PROP.search(o):
        c['estado'] = 'cerrado'; c['codigos'] = ','.join(sorted(set(re.findall(r'E00\d\d', o))))
    elif 'sin errores' in o:
        c['estado'] = 'abierto'; c['codigos'] = '-'
    else:
        c['estado'] = 'invalido'; c['codigos'] = o.strip().split('\n')[0][:100]
    rc, o = correr(['check', '--propiedad', '--todos', c['id'] + '.bien.cfv'])
    c['bien'] = 'ok' if ('sin errores' in o and not PROP.search(o)) else ('rechazado' if PROP.search(o) else 'invalido')
    if c['bien'] == 'ok':
        rc, o = correr(['--propiedad', c['id'] + '.bien.cfv'])
        if rc != 0: c['bien'] = 'no-ejecuta'
    return c

def libro():
    r = {}
    for l in open(LIBRO, encoding='utf-8'):
        if l.startswith('#') or not l.strip(): continue
        i, e, cod, b = l.split()
        r[i] = (e, cod, b)
    return r

def anotar(cs):
    with open(LIBRO, 'w', encoding='utf-8') as f:
        f.write("# Estado de cada caso de la auditoría del revisor (docs/AUDITORIA-REVISOR.md).\n"
                "# id  estado del caso que debe fallar  códigos  estado del caso que debe compilar\n"
                "# Lo actualiza: python3 herramientas/propiedad/auditoria.py --anotar\n")
        for c in cs: f.write("%s %s %s %s\n" % (c['id'], c['estado'], c['codigos'] if c['estado'] != 'invalido' else '-', c['bien']))

def riesgo(c, ingles):
    r = RIESGO.get(c['id'], 'uso después de liberar o doble liberación')
    if not ingles: return r
    return {'regla': 'rule', 'destructor dos veces': 'destructor runs twice', 'iterador inválido': 'invalid iterator',
            'uso después de liberar (C)': 'use after free (C)', 'doble liberación (C)': 'double free (C)',
            'uso después de liberar o doble liberación': 'use after free or double free'}[r]

def tablas(cs, ingles):
    b = []
    por = {}
    for c in cs: por.setdefault(c['grupo'], []).append(c)
    ab = [c for c in cs if c['estado'] == 'abierto']
    b.append(("| Group | Cases | Closed | Open |" if ingles else "| Grupo | Casos | Cerrados | Abiertos |"))
    b.append("|---|---:|---:|---:|")
    for g, es, en in GRUPOS:
        l = por.get(g, [])
        if not l: continue
        b.append("| %s | %d | %d | %d |" % (en if ingles else es, len(l), len([c for c in l if c['estado'] == 'cerrado']), len([c for c in l if c['estado'] == 'abierto'])))
    b.append("| **Total** | **%d** | **%d** | **%d** |" % (len(cs), len(cs) - len(ab), len(ab)))
    b.append("")
    for g, es, en in GRUPOS:
        l = por.get(g, [])
        if not l: continue
        b.append("### " + (en if ingles else es)); b.append("")
        b.append("| Case | What it does | State | If it compiled | Rust | Test |" if ingles else "| Caso | Qué hace | Estado | Si compilara | Rust | Prueba |")
        b.append("|---|---|---|---|---|---|")
        for c in l:
            if c['estado'] == 'cerrado': e = ("closed (%s)" if ingles else "cerrado (%s)") % c['codigos'].replace(',', ', ').replace('al-compilar', 'compile error' if ingles else 'error al compilar')
            else: e = "**open**" if ingles else "**abierto**"
            if c['bien'] != 'ok': e += (" · the valid program is rejected" if ingles else " · el programa válido se rechaza")
            b.append("| %s | %s | %s | %s | %s | `%s.mal.cfv` |" % (c['id'], (c['en'] if ingles else c['es']).replace('|', '\\|'), e, riesgo(c, ingles), c['rust'].replace('|', '\\|'), c['id']))
        b.append("")
    return "\n".join(b)

def doc(cs):
    t = open(DOC, encoding='utf-8').read()
    for marca, ingles in (('tabla-es', False), ('tabla-en', True)):
        pat = re.compile(r"<!-- >>> %s -->.*?<!-- <<< %s -->" % (marca, marca), re.S)
        assert pat.search(t), marca
        t = pat.sub(lambda m: "<!-- >>> %s -->\n%s\n<!-- <<< %s -->" % (marca, tablas(cs, ingles), marca), t)
    open(DOC, 'w', encoding='utf-8').write(t)

def main():
    cs = [medir(c) for c in casos()]
    ab = [c for c in cs if c['estado'] == 'abierto']
    if '--anotar' in sys.argv: anotar(cs)
    if '--doc' in sys.argv: doc(cs)
    if '--check' in sys.argv:
        lb = libro(); mal = []
        for c in cs:
            antes = lb.get(c['id'])
            if antes is None: mal.append("%s no está en estado.txt (--anotar)" % c['id']); continue
            if c['estado'] == 'invalido': mal.append("%s: el caso ya no es válido: %s" % (c['id'], c['codigos']))
            elif antes[0] == 'cerrado' and c['estado'] == 'abierto': mal.append("%s: estaba cerrado y ahora compila (hueco reabierto)" % c['id'])
            elif antes[0] == 'abierto' and c['estado'] == 'cerrado': mal.append("%s: ahora está cerrado; actualiza estado.txt y el documento (--anotar --doc)" % c['id'])
            if antes[2] == 'ok' and c['bien'] != 'ok': mal.append("%s: el programa válido ya no pasa (%s)" % (c['id'], c['bien']))
        for m in mal: print("  ✗ auditoría del revisor: " + m)
        if mal: return 1
        print("  ✓ auditoría del revisor: %d casos, %d cerrados y %d abiertos, ninguno reabierto" % (len(cs), len(cs) - len(ab), len(ab)))
        return 0
    if '--anotar' not in sys.argv and '--doc' not in sys.argv:
        for c in cs: print("%s %-8s %-14s %s  %s" % (c['id'], c['estado'], c['codigos'][:14], c['bien'], c['es']))
    print("%d casos: %d cerrados, %d abiertos" % (len(cs), len(cs) - len(ab), len(ab)))
    return 0

if __name__ == '__main__':
    sys.exit(main())

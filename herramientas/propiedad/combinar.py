#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Combinaciones: cada error de propiedad, dentro de cada lugar del lenguaje.

La auditoría (auditoria.py) prueba cada forma por separado. Una forma que
el revisor rechaza suelta puede pasar dentro de una closure, de un método o
de un «capturar». Este script escribe cada NÚCLEO (un error de propiedad
que el revisor ya rechaza) dentro de cada CONTEXTO, y exige que siga
fallando. Es un oráculo estático: no necesita ejecutar nada.

    python3 herramientas/propiedad/combinar.py            # tabla
    python3 herramientas/propiedad/combinar.py --check    # gate
    python3 herramientas/propiedad/combinar.py --anotar   # reescribe el libro
    python3 herramientas/propiedad/combinar.py --ver N C  # muestra un programa

Una combinación que compila es un hueco: queda anotada en
tests/propiedad/combinaciones.txt y el gate no deja que aparezcan nuevas ni
que una cerrada se reabra.
"""
import os, re, subprocess, sys, tempfile

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
LIBRO = os.path.join(RAIZ, 'tests', 'propiedad', 'combinaciones.txt')
CF = os.environ.get('CFORGE', os.path.join(RAIZ, 'cforge'))
PROP = re.compile(r'E00(26|27|3[6-9]|4[0-9])')

# Cada núcleo es un error de propiedad que, suelto, el revisor rechaza.
NUCLEOS = {
    'mover_y_usar': 'sea a = [1]\nsea b = a\nagregar(a, 2)\nmostrar(b)',
    'mover_explicito': 'sea a = [1]\nsea b = mover a\nagregar(a, 2)\nmostrar(b)',
    'modificar_al_recorrer': 'sea a = [1, 2]\npara x en a { agregar(a, x) }\nmostrar(a)',
    'prestamo_y_modificar': 'sea a = [[1]]\nsea r = &a[0]\nagregar(a, [2])\nmostrar(r)',
    'mut_y_leer': 'sea a = [1]\nsea r = &mut a\nagregar(a, 2)\nagregar(r, 3)\nmostrar(a)',
    'canal_y_usar': 'sea c = canal_nuevo()\nsea a = [1]\ncanal_enviar(c, a)\nagregar(a, 2)\nmostrar(canal_recibir(c))',
    'closure_mover_y_usar': 'sea a = [1]\nsea f = mover funcion() { retornar longitud(a) }\nagregar(a, 2)\nmostrar(f())',
    'vista_y_modificar': 'sea a = [1, 2, 3]\nsea v = a[0..2]\nagregar(a, 4)\nmostrar(longitud(v))',
    'guardar_en_mapa_y_usar': 'sea m = {}\nsea a = [1]\nm["k"] = a\nagregar(a, 2)\nmostrar(m)',
    'guardar_en_lista_y_usar': 'sea l = [nulo]\nsea a = [1]\nl[0] = a\nagregar(a, 2)\nmostrar(l)',
    'elemento_y_reemplazo': 'sea a = [[1], [2]]\nsea x = a[0]\na[0] = [9]\nmostrar(x)',
    'agregar_y_usar': 'sea l = []\nsea a = [1]\nagregar(l, a)\nagregar(a, 2)\nmostrar(l)',
    'tarea_y_usar': 'sea a = [1]\nsea t = tarea(mover funcion() { retornar longitud(a) })\nagregar(a, 2)\nmostrar(esperar(t))',
    'closure_dos_veces': 'sea a = [1]\nsea f = mover funcion() { retornar a }\nsea p = f()\nsea q = f()\nmostrar(q)',
}

def sangrar(t, n=4):
    return '\n'.join(' ' * n + l for l in t.split('\n'))

# Cada contexto recibe el núcleo y devuelve un programa completo.
CONTEXTOS = {
    'nivel_superior': lambda k: k,
    'funcion': lambda k: 'funcion f() {\n%s\n}\nf()' % sangrar(k),
    'funcion_anidada': lambda k: 'funcion f() {\n    funcion g() {\n%s\n    }\n    g()\n}\nf()' % sangrar(k, 8),
    'metodo': lambda k: 'clase C {\n    sea n = 0\n    funcion m() {\n%s\n    }\n}\nsea o1 = C()\no1.m()' % sangrar(k, 8),
    'metodo_mut': lambda k: 'clase C {\n    sea n = 0\n    mut funcion m() {\n%s\n    }\n}\nsea o1 = C()\no1.m()' % sangrar(k, 8),
    'constructor': lambda k: 'clase C {\n    sea n = 0\n    funcion constructor() {\n%s\n    }\n}\nsea o1 = C()' % sangrar(k, 8),
    'destruir': lambda k: 'clase C {\n    sea n = 0\n    funcion destruir() {\n%s\n    }\n}\nfuncion f() { sea o1 = C() }\nf()' % sangrar(k, 8),
    'closure': lambda k: 'sea h = funcion() {\n%s\n}\nh()' % sangrar(k),
    'closure_en_funcion': lambda k: 'funcion f() {\n    sea h = funcion() {\n%s\n    }\n    h()\n}\nf()' % sangrar(k, 8),
    'closure_como_argumento': lambda k: 'funcion correr(g) { g() }\ncorrer(funcion() {\n%s\n})' % sangrar(k),
    'closure_en_metodo': lambda k: 'clase C {\n    sea n = 0\n    funcion m() {\n        sea h = funcion() {\n%s\n        }\n        h()\n    }\n}\nsea o1 = C()\no1.m()' % sangrar(k, 12),
    'si': lambda k: 'sea cond = verdadero\nsi (cond) {\n%s\n}' % sangrar(k),
    'sino': lambda k: 'sea cond = falso\nsi (cond) { mostrar(0) } sino {\n%s\n}' % sangrar(k),
    'mientras': lambda k: 'sea vueltas = 0\nmientras (vueltas < 1) {\n    vueltas = vueltas + 1\n%s\n}' % sangrar(k),
    'para': lambda k: 'para vuelta en rango(0, 1) {\n%s\n}' % sangrar(k),
    'intentar': lambda k: 'intentar {\n%s\n} capturar (err) { mostrar(err) }' % sangrar(k),
    'capturar': lambda k: 'intentar { lanzar "x" } capturar (err) {\n%s\n}' % sangrar(k),
    'finalmente': lambda k: 'funcion f() {\n    intentar { mostrar(0) } finalmente {\n%s\n    }\n}\nf()' % sangrar(k, 8),
    'tarea': lambda k: 'sea tt = tarea(funcion() {\n%s\n})\nesperar(tt)' % sangrar(k),
    'asincrona': lambda k: 'asincrona funcion f() {\n%s\n}\naguardar f()' % sangrar(k),
    'bloque_en_funcion_en_si': lambda k: 'funcion f(cond) {\n    si (cond) {\n        para vuelta en rango(0, 1) {\n%s\n        }\n    }\n}\nf(verdadero)' % sangrar(k, 12),
    'inseguro': lambda k: 'inseguro {\n%s\n}' % sangrar(k),
}

def correr(programa, con_propiedad=True):
    env = dict(os.environ, CFORGE_AVISOS_7='0', CFORGE_STDLIB=os.path.join(RAIZ, 'stdlib'))
    env.pop('CFORGE_IDIOMA', None)
    with tempfile.TemporaryDirectory() as t:
        f = os.path.join(t, 'c.cfv')
        open(f, 'w', encoding='utf-8').write(programa + '\n')
        args = [CF, 'check'] + (['--propiedad', '--todos'] if con_propiedad else []) + ['c.cfv']
        try:
            p = subprocess.run(args, cwd=t, env=env, capture_output=True, text=True, timeout=60)
            return p.stdout + p.stderr
        except subprocess.TimeoutExpired:
            return 'TIEMPO'

def medir():
    r = {}
    for n, k in NUCLEOS.items():
        for c, f in CONTEXTOS.items():
            o = correr(f(k))
            if PROP.search(o): e = 'cerrado'
            elif 'sin errores' in o: e = 'abierto'
            else: e = 'invalido:' + o.strip().split('\n')[0][:90].replace(' ', '_')
            r[(n, c)] = e
    return r

def libro():
    r = {}
    if not os.path.exists(LIBRO): return r
    for l in open(LIBRO, encoding='utf-8'):
        if l.startswith('#') or not l.strip(): continue
        n, c, e = l.split()
        r[(n, c)] = e
    return r

def main():
    if '--ver' in sys.argv:
        i = sys.argv.index('--ver')
        print(CONTEXTOS[sys.argv[i + 2]](NUCLEOS[sys.argv[i + 1]])); return 0
    r = medir()
    ab = sorted(k for k, e in r.items() if e == 'abierto')
    inv = sorted(k for k, e in r.items() if e.startswith('invalido'))
    if '--anotar' in sys.argv:
        with open(LIBRO, 'w', encoding='utf-8') as f:
            f.write("# Combinaciones de un error de propiedad (núcleo) con un lugar del lenguaje (contexto).\n"
                    "# Las abiertas son huecos del revisor. Lo actualiza: python3 herramientas/propiedad/combinar.py --anotar\n"
                    "# núcleo  contexto  estado\n")
            for (n, c), e in sorted(r.items()):
                if e != 'cerrado': f.write("%s %s %s\n" % (n, c, e.split(':')[0]))
    if '--check' in sys.argv:
        lb = libro(); mal = []
        for k, e in sorted(r.items()):
            antes = lb.get(k, 'cerrado')
            e0 = e.split(':')[0]
            if e0 == 'abierto' and antes == 'cerrado': mal.append("%s en %s: estaba cerrada y ahora compila" % k)
            if e0 == 'cerrado' and antes == 'abierto': mal.append("%s en %s: ahora está cerrada; actualiza el libro (--anotar)" % k)
            if e0 == 'invalido' and antes != 'invalido': mal.append("%s en %s: el programa no es válido: %s" % (k[0], k[1], e))
        for m in mal: print("  ✗ combinaciones de propiedad: " + m)
        if mal: return 1
        print("  ✓ combinaciones de propiedad: %d (%d núcleos × %d contextos), %d cerradas y %d abiertas, ninguna reabierta"
              % (len(r), len(NUCLEOS), len(CONTEXTOS), len(r) - len(ab) - len(inv), len(ab)))
        return 0
    for k in ab: print("ABIERTA  %s en %s" % k)
    for k in inv: print("INVÁLIDA %s en %s: %s" % (k[0], k[1], r[k]))
    print("%d combinaciones: %d cerradas, %d abiertas, %d inválidas" % (len(r), len(r) - len(ab) - len(inv), len(ab), len(inv)))
    return 0

if __name__ == '__main__':
    sys.exit(main())

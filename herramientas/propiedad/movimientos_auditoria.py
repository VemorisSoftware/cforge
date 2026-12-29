#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Etapa 4 del revisor: corre el análisis de movimientos (sobre Flujo) en los
casos de la auditoría y lo compara con el revisor de hoy.

  python3 herramientas/propiedad/movimientos_auditoria.py            tabla
  python3 herramientas/propiedad/movimientos_auditoria.py --check    falla si
      un caso «bien» da error, o si un caso de la lista esperada deja de
      detectarse (tests/propiedad/auditoria/movimientos.txt)

El análisis no cambia qué compila: solo informa (CFORGE_ARBOL=1
CFORGE_MOVIMIENTOS=1). Un caso «mal» cuenta como detectado si da al menos un
error en el código del caso (no en la biblioteca)."""
import os, re, subprocess, sys, glob
from concurrent.futures import ThreadPoolExecutor
RAIZ = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
CF = os.path.join(RAIZ, 'cforge')
DIR = os.path.join(RAIZ, 'tests', 'propiedad', 'auditoria')
LISTA = os.path.join(DIR, 'movimientos.txt')
ERR = re.compile(r'^movimientos: (E00\d\d) línea (\d+) · (.*?) · «(.*?)»', re.M)

def correr(ruta):
    env = dict(os.environ, CFORGE_ARBOL='1', CFORGE_MOVIMIENTOS='1')
    env.pop('CFORGE_STDLIB', None)
    try:
        r = subprocess.run([CF, 'check', ruta], capture_output=True, text=True, errors='replace', env=env, timeout=120)
    except subprocess.TimeoutExpired:
        return None
    o = r.stdout + r.stderr
    if 'movimientos: ok' not in o: return None
    # solo lo del caso: su código suelto, sus funciones y sus métodos
    propias = set(re.findall(r'funcion\s+(\w+)', open(ruta, encoding='utf-8').read())) | {'(programa)', '(anónima)'}
    return set((c, f, n) for c, _l, f, n in ERR.findall(o) if f in propias)

def main():
    base = correr(os.path.join(DIR, '..', 'compila', sorted(os.listdir(os.path.join(DIR, '..', 'compila')))[0]))
    estado = {}
    for l in open(os.path.join(DIR, 'estado.txt'), encoding='utf-8'):
        p = l.split()
        if len(p) >= 2 and re.match(r'^[A-Z]\d\d$', p[0]): estado[p[0]] = p[1]
    casos = sorted(estado)
    def uno(c):
        mal = correr(os.path.join(DIR, c + '.mal.cfv'))
        bien = os.path.join(DIR, c + '.bien.cfv')
        b = correr(bien) if os.path.exists(bien) else set()
        return c, mal, b
    with ThreadPoolExecutor(2) as ex: res = list(ex.map(uno, casos))
    fallas = []; det = []; falsos = []
    for c, mal, b in res:
        if mal is None or b is None:
            fallas.append('%s: el análisis no terminó' % c); continue
        m = sorted(set(x[0] for x in mal))
        if m: det.append(c)
        if b: falsos.append('%s: el caso «bien» da %s' % (c, ', '.join(sorted(x[0] + ' «' + x[2] + '»' for x in b))))
        if '--check' not in sys.argv:
            print('%s %-8s nuevo: %-18s bien: %s' % (c, estado[c], ','.join(m) or '-', 'ok' if not b else 'ERROR'))
    abiertos = [c for c in casos if estado[c] == 'abierto']
    cierra = [c for c in det if estado[c] == 'abierto']
    pierde = [c for c in casos if estado[c] == 'cerrado' and c not in det]
    print('casos %d · detecta el análisis nuevo %d · de los %d abiertos detecta %d: %s' % (len(casos), len(det), len(abiertos), len(cierra), ' '.join(cierra)))
    print('cerrados hoy que el análisis nuevo todavía no detecta (son de otras etapas): %d' % len(pierde))
    print('errores en casos «bien»: %d · en la biblioteca que trae todo programa: %d' % (len(falsos), len(base or [])))
    for f in falsos + fallas: print('  ' + f)
    if '--escribir' in sys.argv:
        open(LISTA, 'w', encoding='utf-8').write('\n'.join(cierra) + '\n')
    if '--check' in sys.argv:
        esperados = open(LISTA, encoding='utf-8').read().split() if os.path.exists(LISTA) else []
        faltan = [c for c in esperados if c not in det]
        for c in faltan: print('  %s: dejó de detectarse' % c)
        if falsos or fallas or faltan or base: sys.exit(1)

if __name__ == '__main__': main()

#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""latest.json de una publicación (lo lee «cforge actualizar» e install.sh).

  latest_json.py nuevo VERSION FECHA [--anterior V --fecha-anterior F]
      El latest.json de la versión que se publica. Con --anterior, VERSION
      abre una serie nueva: «version» queda en V (la última de la serie
      anterior, la que instalan los actualizadores de antes) y la versión
      nueva va en «actual», con su explicación.

  latest_json.py mantenimiento ARCHIVO VERSION FECHA
      Sale una versión de mantenimiento de la serie anterior. ARCHIVO es el
      latest.json de la última versión publicada (la Latest). Escribe el
      mismo archivo con «version» en VERSION. Sale con 10, sin escribir
      nada, si no hay nada que cambiar (la Latest no trae «actual»).

  latest_json.py es-ultima VERSION ULTIMA
      Escribe «si» si VERSION es más nueva que ULTIMA (la Latest de hoy).

Todo lo que no cuadra termina con error y sin escribir nada: nunca se baja
«version», ni se cambia de serie, ni se toca «actual».
"""
import json
import re
import sys

BASE = 'https://github.com/VemorisSoftware/cforge/releases/download/v'
AVISO_ES = ('Esta versión quita el recolector de basura: la memoria se libera cuando el dueño de cada valor termina, '
            'y el compilador lo exige con las reglas de propiedad. Algunos programas tienen que cambiar. '
            'La serie anterior recibe arreglos solo para fallas graves de seguridad, '
            'hasta 6 meses después de la salida de esta versión.')
AVISO_EN = ('This version removes the garbage collector: memory is freed when the owner of each value ends, '
            'and the compiler enforces it with the ownership rules. Some programs have to change. '
            'The previous series receives fixes only for serious security flaws, '
            'until 6 months after this version was released.')


def fallar(m):
    sys.stderr.write('latest_json: ' + m + '\n')
    sys.exit(1)


def partes(v):
    if not isinstance(v, str) or not re.fullmatch(r'[0-9]+\.[0-9]+\.[0-9]+', v):
        fallar('versión inválida: %r' % (v,))
    return tuple(int(x) for x in v.split('.'))


def serie(v):
    return partes(v)[:2]


def fecha(f):
    if not isinstance(f, str) or not re.fullmatch(r'[0-9]{4}-[0-9]{2}-[0-9]{2}T[0-9]{2}:[0-9]{2}:[0-9]{2}Z', f):
        fallar('fecha inválida: %r' % (f,))
    return f


def manifiesto(v):
    return BASE + v + '/release-manifest.json'


def escribir(d):
    # «version» va primero: install.sh la lee de ahí
    sys.stdout.write(json.dumps(d, ensure_ascii=False, indent=2) + '\n')


def nuevo(args):
    anterior = fecha_anterior = None
    resto = []
    i = 0
    while i < len(args):
        if args[i] == '--anterior' and i + 1 < len(args):
            anterior = args[i + 1]; i += 2
        elif args[i] == '--fecha-anterior' and i + 1 < len(args):
            fecha_anterior = args[i + 1]; i += 2
        else:
            resto.append(args[i]); i += 1
    if len(resto) != 2:
        fallar('uso: nuevo VERSION FECHA [--anterior V --fecha-anterior F]')
    version, cuando = resto
    partes(version); fecha(cuando)
    if anterior is None:
        escribir({'version': version, 'released_at': cuando, 'manifest': manifiesto(version)})
        return
    if serie(anterior) >= serie(version):
        fallar('la serie anterior (%s) tiene que ser anterior a la de %s' % (anterior, version))
    escribir({
        'version': anterior,
        'released_at': fecha(fecha_anterior),
        'manifest': manifiesto(anterior),
        'actual': {
            'version': version,
            'released_at': cuando,
            'manifest': manifiesto(version),
            'aviso_es': AVISO_ES,
            'aviso_en': AVISO_EN,
        },
    })


def mantenimiento(args):
    if len(args) != 3:
        fallar('uso: mantenimiento ARCHIVO VERSION FECHA')
    archivo, version, cuando = args
    partes(version); fecha(cuando)
    try:
        with open(archivo, encoding='utf-8') as f:
            d = json.load(f)
    except (OSError, ValueError) as e:
        fallar('no se pudo leer %s: %s' % (archivo, e))
    if not isinstance(d, dict):
        fallar('%s no es un objeto' % archivo)
    if 'actual' not in d:
        # la Latest no abre una serie nueva: su latest.json no nombra a esta serie
        sys.stderr.write('latest_json: la última versión no trae «actual»: nada que cambiar\n')
        sys.exit(10)
    actual = d['actual']
    if not isinstance(actual, dict):
        fallar('«actual» no es un objeto')
    partes(actual.get('version'))
    if serie(d.get('version')) != serie(version):
        fallar('«version» es de la serie %s y se publica la %s: no se cambia de serie' % (d.get('version'), version))
    if partes(version) <= partes(d['version']):
        fallar('«version» ya es la %s: no se baja ni se repite con la %s' % (d['version'], version))
    if serie(actual['version']) <= serie(version):
        fallar('«actual» (%s) no es de una serie posterior a la %s' % (actual['version'], version))
    salida = {'version': version, 'released_at': cuando, 'manifest': manifiesto(version)}
    for k, v in d.items():
        if k not in salida:
            salida[k] = v
    escribir(salida)


def es_ultima(args):
    if len(args) != 2:
        fallar('uso: es-ultima VERSION ULTIMA')
    version, ultima = args[0], args[1].lstrip('v')
    sys.stdout.write('si\n' if partes(version) > partes(ultima) else 'no\n')


def main():
    if len(sys.argv) < 2:
        fallar('uso: latest_json.py nuevo|mantenimiento|es-ultima …')
    orden, args = sys.argv[1], sys.argv[2:]
    if orden == 'nuevo':
        nuevo(args)
    elif orden == 'mantenimiento':
        mantenimiento(args)
    elif orden == 'es-ultima':
        es_ultima(args)
    else:
        fallar('orden desconocida: ' + orden)


if __name__ == '__main__':
    main()

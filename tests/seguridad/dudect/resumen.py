#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Junta el detalle ya descifrado de una tanda de mediciones.

    python3 tests/seguridad/dudect/resumen.py detalle1.txt [detalle2.txt ...]

Por procesador, función, versión y modelo de clases: cuántas corridas
quedaron limpias, cuántas dieron [FUGA] y cuántas [RUIDO] (la prueba nula no
dio limpia: esa corrida no dice nada, ni a favor ni en contra), y la mediana
de |t| entre las clases y de la prueba nula. «dif ppm»: la mediana de la
diferencia entre las medias de las dos clases, en partes por millón. Lo que no terminó va aparte.

Un candidato está limpio si su mediana con dos datos fijos (f2) queda como la
del mismo dato (fi), no solo bajo 4,5: la última columna las compara con una
prueba de permutación (p chica = son distintas).
"""
import collections, random, re, statistics, sys

def leer(rutas):
    r = collections.defaultdict(list)
    for ruta in rutas:
        cpu = "?"
        for l in open(ruta, encoding="utf-8", errors="replace"):
            l = l.rstrip("\n")
            if l.startswith("procesador: "):
                cpu = l[12:].split(" · ")[0].strip() or "?"; continue
            m = re.match(r"(\S+) · (\S+) · (.*)$", l)
            if not m: continue
            version, _, modelo = m.group(1).partition("·")
            v = re.match(r"\[(OK|FUGA|RUIDO)\].*peor nula \|t\| = ([\d.]+) · peor medida \|t\| = ([\d.]+)(?: · medias en µs: ([\d.]+) / ([\d.]+))?", m.group(3))
            r[cpu, m.group(2), version, modelo or "fa"].append((v.group(1), float(v.group(2)), float(v.group(3)), (float(v.group(4)) / float(v.group(5)) - 1) * 1e6 if v.group(5) and float(v.group(5)) else None) if v else ("ERROR", None, None, None))
    return r

def permutacion(a, b, veces=4000):
    if len(a) < 3 or len(b) < 3: return None
    azar, juntos = random.Random(1), a + b
    real = statistics.median(a) - statistics.median(b)
    n = 0
    for _ in range(veces):
        azar.shuffle(juntos)
        n += statistics.median(juntos[:len(a)]) - statistics.median(juntos[len(a):]) >= real
    return (n + 1) / (veces + 1)

def main():
    datos = leer(sys.argv[1:])
    if not datos: print("sin mediciones"); sys.exit(2)
    fila = "%-34s %-9s %-9s %-3s %7s %6s %7s %6s %8s %8s %8s %8s"
    print(fila % ("procesador", "función", "versión", "mod", "limpias", "[FUGA]", "[RUIDO]", "error", "|t| med", "nula med", "p vs fi", "dif ppm"))
    for (cpu, q, v, m), xs in sorted(datos.items()):
        c = collections.Counter(x[0] for x in xs)
        t = [x[2] for x in xs if x[2] is not None]; n = [x[1] for x in xs if x[1] is not None]
        p = permutacion(t, [x[2] for x in datos.get((cpu, q, v, "fi"), []) if x[2] is not None]) if m != "fi" else None
        d = [x[3] for x in xs if x[3] is not None]
        med = lambda y: "%.2f" % statistics.median(y) if y else "-"
        print(fila % (cpu[:34], q, v, m, c["OK"], c["FUGA"], c["RUIDO"], c["ERROR"], med(t), med(n), "%.4f" % p if p is not None else "-",
            "%.0f" % statistics.median(d) if d else "-"))
main()

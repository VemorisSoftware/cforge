# tests/explicar/ejemplos.py CFORGE — cada ejemplo de cforge explicar es un
# programa completo: el que "falla" da ese código y el arreglo compila.
import json, os, re, subprocess, sys, tempfile
sys.stdout.reconfigure(encoding="utf-8")
C = sys.argv[1]
raiz = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
s = open(os.path.join(raiz, "herramientas", "ordenes", "explicar.cfv"), encoding="utf-8").read()
cuerpo = s[s.index("sea E = {"):s.index("funcion t(es, en)")]
d = tempfile.mkdtemp()
malos = []
total = 0
for m in re.finditer(r'"(E\d{4})": \[(.*?)\]\s*,?\s*(?="E\d{4}"|\})', cuerpo, re.S):
    codigo = m.group(1)
    textos = [json.loads('"' + x + '"') for x in re.findall(r'"((?:[^"\\]|\\.)*)"', m.group(2))]
    falla, arreglo = textos[4], textos[5]
    if not falla:
        continue
    total += 1
    for nombre, programa, espera in (("falla", falla, codigo), ("arreglo", arreglo, None)):
        ruta = os.path.join(d, "ejemplo.cfv")
        open(ruta, "w", encoding="utf-8").write(programa + "\n")
        # E0036 a E0044 son del revisor de préstamos: con --propiedad
        modo = ["--propiedad"] if "E0036" <= codigo <= "E0044" else []
        r = subprocess.run([C, "check"] + modo + [ruta], capture_output=True, text=True, timeout=60,
                           env=dict(os.environ, CFORGE_STDLIB=os.path.join(raiz, "stdlib")))
        salida = r.stdout + r.stderr
        h = re.search(r"explicar (E\d{4})", salida)
        if espera and (not h or h.group(1) != espera):
            malos.append(f"{codigo} {nombre}: esperaba {espera}, dio {h.group(1) if h else salida.strip()[:80]}")
        if not espera and r.returncode != 0:
            malos.append(f"{codigo} {nombre}: no compila: {salida.strip()[:80]}")
if malos:
    print("\n".join("  ✗ explicar: " + x for x in malos))
    sys.exit(1)
print(f"  ✓ explicar: los {total} ejemplos son programas completos (el que falla da su código y el arreglo compila)")

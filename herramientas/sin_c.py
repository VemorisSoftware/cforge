#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""La regla «C-Forge no contiene C», comprobada.

    python3 herramientas/sin_c.py            muestra el estado
    python3 herramientas/sin_c.py --check    gate: nada nuevo fuera de la regla
    python3 herramientas/sin_c.py --anotar   reescribe la lista de pendientes

1. Ningún archivo .c, .h, .cpp, .cc ni .hpp fuera de benchmarks/, tests/ y
   herramientas/videos/ (comparaciones y pruebas de que un usuario puede
   llamar a C; nada de eso se distribuye).
2. Ningún módulo de stdlib/ ni de runtime/ declara «extern» hacia una
   biblioteca que no sea la puerta del sistema.
3. Un programa compilado para Linux no pide libc: es un ELF estático, sin
   intérprete ni bibliotecas.

Lo que hoy no cumple el punto 2 está en tests/sin_c_pendientes.txt y se
quita después de la 6.30 (docs/INVENTARIO-C.md). El gate falla si aparece
un «extern» que no esté en esa lista, o si la lista tiene algo que ya no
existe (hay que anotarlo: python3 herramientas/sin_c.py --anotar).
"""
import glob, os, re, subprocess, sys, tempfile
try: sys.stdout.reconfigure(encoding="utf-8")      # la consola de Windows no es UTF-8
except Exception: pass
RAIZ = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
PENDIENTES = os.path.join(RAIZ, "tests", "sin_c_pendientes.txt")
# La puerta del sistema: la única interfaz estable que ofrecen macOS y
# Windows, y el anfitrión de WebAssembly. No son C que C-Forge traiga.
PUERTA = {"kernel32", "ws2_32", "user32", "advapi32", "shell32", "ole32", "ntdll", "bcrypt", "secur32",
          "navegador", "/usr/lib/libobjc.A.dylib",
          "/System/Library/Frameworks/Foundation.framework/Foundation",
          "/System/Library/Frameworks/ApplicationServices.framework/ApplicationServices"}
EXTERN = re.compile(r'^\s*extern "([^"]*)"', re.M)

def externos():
    r = set()
    for carpeta in ("stdlib", "runtime"):
        for ruta in sorted(glob.glob(os.path.join(RAIZ, carpeta, "*.cfv"))):
            texto = open(ruta, encoding="utf-8").read()
            for bib in sorted(set(EXTERN.findall(texto))):
                if bib not in PUERTA:
                    r.add("%s/%s %s" % (carpeta, os.path.basename(ruta), bib))
    return r

def archivos_c():
    sal = subprocess.run(["git", "ls-files"], cwd=RAIZ, capture_output=True, text=True, timeout=60).stdout.split("\n")
    return [a for a in sal if re.search(r"\.(c|h|cpp|cc|cxx|hpp)$", a)
            and not a.startswith(("benchmarks/", "tests/", "herramientas/videos/"))]

def linux_sin_libc():
    with tempfile.TemporaryDirectory() as t:
        fuente = os.path.join(t, "hola.cfv")
        open(fuente, "w", encoding="utf-8").write('mostrar("hola")\n')
        salida = os.path.join(t, "hola")
        env = dict(os.environ, CFORGE_AVISOS_7="0")
        r = subprocess.run([os.path.join(RAIZ, "cforge"), "build", fuente, "--target", "linux", "-o", salida],
                           env=env, capture_output=True, text=True, timeout=120)
        if r.returncode != 0 or not os.path.exists(salida):
            return "no se pudo compilar el programa de prueba: " + r.stderr.strip()[:200]
        d = open(salida, "rb").read()
        if d[:4] != b"\x7fELF": return "la salida no es un ELF"
        e_phoff = int.from_bytes(d[32:40], "little"); tam = int.from_bytes(d[54:56], "little"); n = int.from_bytes(d[56:58], "little")
        tipos = [int.from_bytes(d[e_phoff + i * tam:e_phoff + i * tam + 4], "little") for i in range(n)]
        if 3 in tipos: return "el ELF tiene intérprete (PT_INTERP): pide el cargador dinámico"
        if 2 in tipos: return "el ELF tiene sección dinámica (PT_DYNAMIC): pide bibliotecas"
        return ""

def main():
    hoy = externos()
    if "--anotar" in sys.argv:
        with open(PENDIENTES, "w", encoding="utf-8") as f:
            f.write("# «extern» de stdlib/ y runtime/ hacia bibliotecas que no son la puerta del sistema.\n")
            f.write("# Se quitan después de la 6.30 (docs/INVENTARIO-C.md). Generado por herramientas/sin_c.py --anotar.\n")
            for l in sorted(hoy): f.write(l + "\n")
    base = set(l.strip() for l in open(PENDIENTES, encoding="utf-8") if l.strip() and not l.startswith("#")) if os.path.exists(PENDIENTES) else set()
    mal = []
    c = archivos_c()
    if c: mal.append("archivos de C fuera de benchmarks/ y tests/: " + ", ".join(c))
    nuevos = sorted(hoy - base)
    if nuevos: mal.append("«extern» nuevos hacia bibliotecas que no son la puerta del sistema:\n    " + "\n    ".join(nuevos))
    sobran = sorted(base - hoy)
    if sobran: mal.append("ya no existen y siguen en la lista (python3 herramientas/sin_c.py --anotar):\n    " + "\n    ".join(sobran))
    elf = linux_sin_libc()
    if elf: mal.append("Linux: " + elf)
    modulos = len(set(l.split()[0] for l in hoy))
    if mal:
        for m in mal: print("  ✗ sin C: " + m)
        return 1 if "--check" in sys.argv else 0
    print("  ✓ sin C: 0 archivos de C distribuidos; el programa de Linux no pide libc; quedan %d «extern» en %d módulos por quitar, ninguno nuevo" % (len(hoy), modulos))
    return 0
sys.exit(main())

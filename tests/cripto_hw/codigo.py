# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Revisa el código máquina de las rutinas de herramientas/cripto_hw.

    python3 tests/cripto_hw/codigo.py [programa ...]

1. Ensambla cada .s y comprueba que son exactamente los bytes que lleva el
   compilador (cripto_hw_codigo). Con programas ya compilados para x86-64
   (Linux, macOS o Windows), también que las rutinas están dentro.
2. En sha512, chacha20 y poly1305 sigue los valores que salen de los datos
   por todos los caminos. Falla si hay una llamada, una división, push o pop,
   una instrucción que no está en la lista, un salto o una dirección que
   dependa de los datos, una rotación de cantidad variable, un valor que
   depende de los datos guardado en la pila, o si alguno queda en un
   registro al terminar.

Es una revisión de las rutinas, no de las funciones de C-Forge que las
llaman. Necesita as, objcopy y objdump.
"""
import os, re, subprocess, sys, tempfile
AQUI = os.path.dirname(os.path.abspath(__file__))
RAIZ = os.path.join(AQUI, "..", "..")
HW = os.path.join(RAIZ, "herramientas", "cripto_hw")
COMPILADOR = open(os.path.join(RAIZ, "bootstrap", "nativo", "cforge_self.cfv"), encoding="utf-8").read()
NOMBRES = {"cpu": "__cpu_x86", "aes_sub": "__aes_hw_sub", "aes_cifrar10": "__aes_hw_cifrar10",
           "aes_cifrar14": "__aes_hw_cifrar14", "aes_descifrar10": "__aes_hw_descifrar10",
           "aes_descifrar14": "__aes_hw_descifrar14", "sha256": "__sha256_hw", "sha512": "__sha512_hw",
           "chacha20": "__chacha20_hw", "poly1305": "__poly1305_hw"}
# Lecturas públicas de cada rutina: direcciones de los datos, cuentas y tablas.
PUBLICO = {"sha512": r"\[rsi\+0x(40|48)\]|\[rbx(\+0x[0-9a-f]+)?\]",
           "chacha20": r"\[rax\+0x(40|48)\]",
           "poly1305": r"\[rax\+0x(20|28)\]|\[rsi\+0x30\]"}
COPIAN = {"mov", "movabs", "movq", "movd", "movdqa", "movdqu", "pshufd", "pshuflw", "pshufhw"}
MEZCLAN = {"add", "sub", "and", "or", "xor", "adc", "sbb", "imul", "paddd", "paddq", "pxor",
           "punpcklqdq", "punpckhqdq", "shufpd"}
UNARIAS = {"bswap", "neg", "not", "inc", "dec", "ror", "rol", "shr", "shl", "psrlq", "psllq", "psrld", "pslld"}
BANDERAS = {"add", "sub", "and", "or", "xor", "adc", "sbb", "imul", "neg", "inc", "dec", "ror", "rol", "shr", "shl"}
SALTOS = {"je", "jne", "jmp"}
R32 = {"eax": "rax", "ebx": "rbx", "ecx": "rcx", "edx": "rdx", "esi": "rsi", "edi": "rdi", "ebp": "rbp"}
fallas = []

def reg(x):
    if x in R32: return R32[x]
    m = re.fullmatch(r"(r\d+)d?", x)
    if m: return m.group(1)
    return x if re.fullmatch(r"r[a-ds][xipi]|rbp|rsp|xmm\d+", x) else None

def revisar(nombre, objeto):
    texto = subprocess.run(["objdump", "-d", "-M", "intel", "--no-show-raw-insn", objeto],
                           capture_output=True, text=True, check=True).stdout
    ins, donde = [], {}
    for l in texto.splitlines():
        m = re.match(r"\s*([0-9a-f]+):\s+(\S+)\s*(.*)$", l)
        if not m: continue
        ops = re.sub(r"\s*(#|<).*$", "", m.group(3)).strip()
        donde[int(m.group(1), 16)] = len(ins)
        ins.append((m.group(1), m.group(2), [re.sub(r"^\w+ PTR ", "", o) for o in ops.split(",")] if ops else []))
    entrada, pendientes = {0: frozenset()}, [0]
    def mal(i, que): fallas.append("%s+0x%s: %s: %s %s" % (nombre, ins[i][0], que, ins[i][1], ",".join(ins[i][2])))
    marcadas = set()
    def una(i, que):
        if (i, que) not in marcadas: marcadas.add((i, que)); mal(i, que)
    while pendientes:
        i = pendientes.pop()
        if i == len(ins): continue
        s = set(entrada[i]); _, op, o = ins[i]
        def secreto(x):
            if "[" in x:
                return not (x.startswith("[rsp") or re.fullmatch(PUBLICO[nombre], x))
            return reg(x) in s if reg(x) else False
        for x in o:
            if "[" in x:
                for r in re.findall(r"[a-z]+\d*", x.strip("[]")):
                    if reg(r) in s: una(i, "la dirección depende de los datos")
            if x == "cl": una(i, "rotación de cantidad variable")
        siguientes = [i + 1]
        if op in SALTOS:
            if op != "jmp" and "banderas" in s: una(i, "el salto depende de los datos")
            siguientes = [donde.get(int(o[0], 16), len(ins))] + ([] if op == "jmp" else [i + 1])
        elif op in ("test", "cmp"):
            (s.add if any(map(secreto, o)) else s.discard)("banderas")
        elif op == "mul":
            v = "rax" in s or secreto(o[0])
            for r in ("rax", "rdx", "banderas"): (s.add if v else s.discard)(r)
        elif op in COPIAN or op in MEZCLAN or op in UNARIAS:
            v = secreto(o[1]) if op in COPIAN else any(map(secreto, o))
            if op in ("adc", "sbb") and "banderas" in s: v = True
            if op in ("xor", "pxor") and o[0] == o[1]: v = False
            if "[" in o[0]:
                if v and o[0].startswith("[rsp"): una(i, "guarda en la pila un valor que depende de los datos")
            else: (s.add if v else s.discard)(reg(o[0]))
            if op in BANDERAS: (s.add if v else s.discard)("banderas")
        else:
            una(i, "instrucción fuera de la lista"); 
        for j in siguientes:
            nuevo = entrada.get(j, None)
            junto = frozenset(s) | (nuevo or frozenset())
            if nuevo is None or junto != nuevo:
                entrada[j] = junto; pendientes.append(j)
    quedan = entrada.get(len(ins), frozenset())
    if quedan: fallas.append("%s: al terminar quedan valores de los datos en %s" % (nombre, ", ".join(sorted(quedan))))
    return len(ins)

programas = [(p, open(p, "rb").read()) for p in sys.argv[1:]]
with tempfile.TemporaryDirectory() as t:
    for nombre, interno in NOMBRES.items():
        o, b = os.path.join(t, "o"), os.path.join(t, "b")
        subprocess.run(["as", "--64", os.path.join(HW, nombre + ".s"), "-o", o], check=True)
        subprocess.run(["objcopy", "-O", "binary", "-j", ".text", o, b], check=True)
        codigo = open(b, "rb").read()
        m = re.search(r'str_igual\(nombre, "%s"\)\) \{ ar = \d  hex = "([0-9a-f]+)"' % interno, COMPILADOR)
        if not m or bytes.fromhex(m.group(1)) != codigo:
            fallas.append("%s: los bytes del compilador no son los de su fuente" % nombre)
        if nombre in PUBLICO:
            n = revisar(nombre, o)
            for p, datos in programas:
                if codigo not in datos: fallas.append("%s: no está en %s" % (nombre, p))
            print("  · %s: %d instrucciones, %d bytes" % (nombre, n, len(codigo)))
for f in fallas: print("  ✗ " + f)
if fallas: sys.exit(1)
print("  ✓ rutinas de criptografía: los bytes son los de su fuente; sin llamadas, divisiones, saltos ni direcciones que dependan de los datos, y nada de los datos en la pila")

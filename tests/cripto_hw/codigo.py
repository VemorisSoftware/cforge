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

3. En las funciones de C-Forge que las llaman (y en todas las que esas usan)
   falla si una lee o escribe de a un byte algo que puede ser secreto:
   str_byte, str_agregar_byte, __cargar8, o __guardar8 de un valor que no es
   una constante. Las excepciones están en POR_BYTES, con su motivo.

Necesita as, objcopy y objdump.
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
PUBLICO = {"sha512": r"\[rsi\+0x(40|48|50)\]|\[rbx(\+0x[0-9a-f]+)?\]",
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
            una(i, "instrucción fuera de la lista")
        for j in siguientes:
            nuevo = entrada.get(j, None)
            junto = frozenset(s) | (nuevo or frozenset())
            if nuevo is None or junto != nuevo:
                entrada[j] = junto; pendientes.append(j)
    quedan = entrada.get(len(ins), frozenset())
    if quedan: fallas.append("%s: al terminar quedan valores de los datos en %s" % (nombre, ", ".join(sorted(quedan))))
    return len(ins)

# ── Las funciones de C-Forge ──
ENTRADAS = ["sha512_crudo", "hmac_crudo", "aead_crudo", "poly1305_crudo", "hchacha20", "chacha20_xor",
            "chacha20_xor_hw", "poly1305_hw", "sha512_bloques", "etiqueta_distinta", "cr_copiar"]
OTRAS = "otra función: va en su propio cambio, después de medirla"
RESPALDO = "camino de respaldo: sin cambios mientras las mediciones de esas plataformas estén limpias"
PUBLICOS = "de a un byte: aquí solo con el nonce, un largo o una constante (se comprueba en cada llamada)"
# De a palabras en C-Forge normal tampoco: los datos los da vuelta el ensamblador.
SOLO_PUBLICO = [r"\ble(?:32|64)\((?!nonce\b|n16\b)", r"\bagregar_le(?:32|64)\(\w+, (?!0\)|str_largo\()",
                r"\bcr_voltear64\((?!n \* 8\)|v\) \{)"]
POR_BYTES = {
    "mem_borrar_seguro": "solo escribe ceros",
    "mem_copiar": "de a un byte solo con menos de 8: lo que puede ser secreto pasa por cr_copiar",
    "mem_copiar_lento": "igual que mem_copiar",
    "mem_llenar": "el mismo valor en todo el bloque (aquí, ceros)",
    "sha512_k": "constantes públicas", "cr_hex64": "constantes públicas",
    "relleno16": "ceros de relleno, según el largo",
    "sha256_nativo": OTRAS, "sha1_crudo_bytes": OTRAS, "sha1_crudo": OTRAS, "hash_relleno": OTRAS,
    "hex_a_bytes": OTRAS,
    "chacha20_xor": RESPALDO, "poly1305_crudo": RESPALDO, "hchacha20_respaldo": RESPALDO,
    "sha512_bloque_respaldo": RESPALDO, "sha512_escribir_respaldo": RESPALDO,
    "etiqueta_distinta_respaldo": RESPALDO,
    "le32": PUBLICOS, "le64": PUBLICOS, "agregar_le32": PUBLICOS, "agregar_le64": PUBLICOS,
}
# El runtime general (memoria, recolector, errores, sistema) no se recorre.
GENERAL = re.compile(r"^(mem_(?!copiar|borrar|llenar)|gc_|sys_|rt_|dyn_|str_|vec_|map_|cripto_hw$)")
def funciones():
    r = {}
    for a in ("mem", "str", "biblioteca", "cripto"):
        texto = open(os.path.join(RAIZ, "runtime", a + ".cfv"), encoding="utf-8").read()
        for m in re.finditer(r"^funcion (\w+)\([^\n]*?\) \{(?:[^\n]*\}$|\n.*?^\})", texto, re.M | re.S):
            r[m.group(1)] = re.sub(r'"(?:\\.|[^"\\])*"', '""', re.sub(r"//.*", "", m.group(0)))
    return r
def por_bytes(cuerpo):
    """Los accesos de a un byte con un valor que no es constante."""
    malas = []
    for l in cuerpo.splitlines()[0 if cuerpo.count("\n") == 0 else 1:]:
        l = l.strip()
        if re.search(r"\bstr_agregar_byte\(|\b__cargar8\(", l): malas.append(l)
        elif re.search(r"\bstr_byte\(", l) and not re.fullmatch(r"(si \([^{]*\) \{ )?str_byte\([^()]*\)( \})?", l): malas.append(l)
        elif "__guardar8(" in l and not re.search(r"__guardar8\(.*, \d+\)( \})?$", l): malas.append(l)
    return malas
def revisar_funciones(fs):
    fallan, vistas, cola = [], set(), list(ENTRADAS)
    while cola:
        f = cola.pop()
        if f in vistas: continue
        vistas.add(f)
        if f not in fs:
            fallan.append("%s: no está en el runtime (¿cambió de nombre?)" % f); continue
        if f not in POR_BYTES:
            fallan += ["%s: de a un byte: %s" % (f, l) for l in por_bytes(fs[f])]
            fallan += ["%s: con algo que no es público: %s" % (f, l.strip()) for l in fs[f].splitlines()
                       if any(re.search(x, l) for x in SOLO_PUBLICO)]
        elif POR_BYTES[f] in (OTRAS, RESPALDO, PUBLICOS):
            # los que tienen los dos caminos en la misma función siguen por su rutina
            if f in ("chacha20_xor", "poly1305_crudo"): cola += [f + "_hw" if f == "chacha20_xor" else "poly1305_hw"]
            continue
        cola += [g for g in re.findall(r"\b([a-z]\w*)\(", fs[f]) if g in fs and not GENERAL.match(g)]
    return fallan, vistas
fs = funciones()
malas, vistas = revisar_funciones(fs)
fallas += malas
# Control: con el bucle de escritura de antes, la revisión tiene que fallar.
dañada = dict(fs, sha512_bloques="funcion sha512_bloques(c) {\n    mientras (i < 64) {\n        str_agregar_byte(r, __y_bits(x, 255))\n    }\n}")
if not revisar_funciones(dañada)[0]: fallas.append("control: la revisión no ve un bucle de a un byte")
print("  · %d funciones de C-Forge revisadas" % len(vistas))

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
print("  ✓ rutinas de criptografía: los bytes son los de su fuente; sin llamadas, divisiones, saltos ni direcciones que dependan de los datos, y nada de los datos en la pila; las funciones que las llaman, de a palabras enteras")

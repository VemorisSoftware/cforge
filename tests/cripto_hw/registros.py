# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Las rutinas de criptografía conservan los registros de quien llama.

    python3 tests/cripto_hw/registros.py

Corre los bytes que lleva el compilador en el procesador y el sistema de esta
máquina (Linux, Windows o macOS): llena rbx, rbp, rsi, rdi, r8 a r15 y xmm6 a
xmm15 con valores conocidos, llama a cada rutina con datos al azar y compara.
Windows exige conservar xmm6 a xmm15, rbx, rbp, rsi, rdi y r12 a r15. Donde
hay «as» comprueba también que el código de la prueba es el de su fuente.
En Linux ARM64, lo mismo con las de RSA: x2 a x15 y x19 a x28.
"""
import ctypes, mmap, os, platform, re, shutil, subprocess, sys, tempfile
AQUI = os.path.dirname(os.path.abspath(__file__))
ARM = platform.system() == "Linux" and platform.machine() == "aarch64"
if platform.machine().lower() not in ("x86_64", "amd64") and not ARM:
    print("  · registros: solo x86-64 y Linux ARM64"); sys.exit(0)
COMPILADOR = open(os.path.join(AQUI, "..", "..", "bootstrap", "nativo", "cforge_self.cfv"), encoding="utf-8").read()
try: sys.stdout.reconfigure(encoding="utf-8")
except Exception: pass

def arm64():
    # x0 apunta a: [x0 de la rutina][24 registros de entrada][los mismos, a la salida]
    G = ["x%d" % i for i in list(range(2, 16)) + list(range(19, 29))]
    pre = "sub sp,sp,#112\n" + "".join("stp x%d,x%d,[sp,#%d]\n" % (i, i + 1, 8 * (i - 19)) for i in range(19, 31, 2)) + "str x0,[sp,#96]\n"
    pre += "".join("ldr %s,[x0,#%d]\n" % (r, 8 + 8 * i) for i, r in enumerate(G)) + "ldr x0,[x0]\n"
    post = "ldr x16,[sp,#96]\n" + "".join("str %s,[x16,#%d]\n" % (r, 200 + 8 * i) for i, r in enumerate(G))
    post += "".join("ldp x%d,x%d,[sp,#%d]\n" % (i, i + 1, 8 * (i - 19)) for i in range(19, 31, 2)) + "add sp,sp,#112\nret\n"
    HEX_PRE = "ffc301d1f35300a9f55b01a9f76302a9f96b03a9fb7304a9fd7b05a9e03300f9020440f9030840f9040c40f9051040f9061440f9071840f9081c40f9092040f90a2440f90b2840f90c2c40f90d3040f90e3440f90f3840f9133c40f9144040f9154440f9164840f9174c40f9185040f9195440f91a5840f91b5c40f91c6040f9000040f9"
    HEX_POST = "f03340f9026600f9036a00f9046e00f9057200f9067600f9077a00f9087e00f9098200f90a8600f90b8a00f90c8e00f90d9200f90e9600f90f9a00f9139e00f914a200f915a600f916aa00f917ae00f918b200f919b600f91aba00f91bbe00f91cc200f9f35340a9f55b41a9f76342a9f96b43a9fb7344a9fd7b45a9ffc30191c0035fd6"
    if shutil.which("as") and shutil.which("objcopy"):
        with tempfile.TemporaryDirectory() as t:
            for fuente, hexa in ((pre, HEX_PRE), (post, HEX_POST)):
                open(t + "/s", "w").write(".text\n" + fuente)
                subprocess.run(["as", t + "/s", "-o", t + "/o"], check=True)
                subprocess.run(["objcopy", "-O", "binary", "-j", ".text", t + "/o", t + "/b"], check=True)
                if open(t + "/b", "rb").read().hex() != hexa: sys.exit("  ✗ registros: el código de la prueba no es el de su fuente")
    vivos = []
    def preparar(codigo):
        p, m = ejecutable(bytes.fromhex(HEX_PRE) + codigo + bytes.fromhex(HEX_POST))
        vivos.append(m)
        return ctypes.CFUNCTYPE(None, ctypes.c_void_p)(p)
    def cambia(f, x0):
        entrada = os.urandom(24 * 8)
        ctx = ctypes.create_string_buffer(p64(x0) + entrada + bytes(24 * 8), 392)
        f(dir_(ctx))
        return [r for i, r in enumerate(G) if ctx.raw[200 + 8 * i:208 + 8 * i] != entrada[8 * i:8 * i + 8]]
    f = {q: preparar(rutina("__a64_rsa_" + q)) for q in ("mul", "tabla", "cegar", "voltear")}
    mal = 0
    a, b, r, t, tabla = bloque(600), bloque(600), bloque(600), bloque(600), bloque(16 * 600)
    for vuelta in range(200):
        k = 1 + vuelta % 40
        casos = {"mul": p64(dir_(r), dir_(a), dir_(b), dir_(a), 12345, k, dir_(t)), "tabla": p64(dir_(r), dir_(tabla), k, dir_(a), vuelta % 80),
                 "cegar": p64(dir_(r), dir_(a), k, 65537, vuelta * 0x123456789ABCDEF % 2**64), "voltear": p64(dir_(r), dir_(a), k)}
        for q, v in casos.items():
            c = ctypes.create_string_buffer(v, len(v))
            x = cambia(f[q], dir_(c))
            if x and not mal: print("  ✗ rsa_%s no conserva %s" % (q, ", ".join(x)))
            mal += bool(x)
    # Control: mov x5, xzr y mov x19, xzr
    if cambia(preparar(bytes.fromhex("e5031faaf3031faa")), 0) != ["x5", "x19"]: print("  ✗ registros: el control no se detecta"); mal += 1
    if mal: sys.exit(1)
    print("  ✓ rutinas de RSA para ARM64: conservan x2 a x15 y x19 a x28"); sys.exit(0)

# rax apunta a: [rax y rcx de la rutina][12 generales y 10 xmm de entrada]
# [los mismos, a la salida]
G=['rbx','rbp','rsi','rdi']+['r%d'%i for i in range(8,16)]
pre="push rbx\npush rbp\npush rsi\npush rdi\npush r12\npush r13\npush r14\npush r15\nsub rsp,184\n"
pre+="".join("movdqu [rsp+%d],xmm%d\n"%(16*(i-6),i) for i in range(6,16))
pre+="mov [rsp+160],rax\n"
pre+="".join("movdqu xmm%d,[rax+%d]\n"%(i,112+16*(i-6)) for i in range(6,16))
pre+="".join("mov %s,[rax+%d]\n"%(r,16+8*i) for i,r in enumerate(G))
pre+="mov rcx,[rax+8]\nmov rax,[rax]\n"
post="mov rax,[rsp+160]\n"
post+="".join("mov [rax+%d],%s\n"%(272+8*i,r) for i,r in enumerate(G))
post+="".join("movdqu [rax+%d],xmm%d\n"%(368+16*(i-6),i) for i in range(6,16))
post+="".join("movdqu xmm%d,[rsp+%d]\n"%(i,16*(i-6)) for i in range(6,16))
post+="add rsp,184\npop r15\npop r14\npop r13\npop r12\npop rdi\npop rsi\npop rbp\npop rbx\nret\n"
HEX_PRE = "5355565741544155415641574881ecb8000000f30f7f3424f30f7f7c2410f3440f7f442420f3440f7f4c2430f3440f7f542440f3440f7f5c2450f3440f7f642460f3440f7f6c2470f3440f7fb42480000000f3440f7fbc249000000048898424a0000000f30f6f7070f30f6fb880000000f3440f6f8090000000f3440f6f88a0000000f3440f6f90b0000000f3440f6f98c0000000f3440f6fa0d0000000f3440f6fa8e0000000f3440f6fb0f0000000f3440f6fb800010000488b5810488b6818488b7020488b78284c8b40304c8b48384c8b50404c8b58484c8b60504c8b68584c8b70604c8b7868488b4808488b00"
HEX_POST = "488b8424a0000000488998100100004889a8180100004889b0200100004889b8280100004c8980300100004c8988380100004c8990400100004c8998480100004c89a0500100004c89a8580100004c89b0600100004c89b868010000f30f7fb070010000f30f7fb880010000f3440f7f8090010000f3440f7f88a0010000f3440f7f90b0010000f3440f7f98c0010000f3440f7fa0d0010000f3440f7fa8e0010000f3440f7fb0f0010000f3440f7fb800020000f30f6f3424f30f6f7c2410f3440f6f442420f3440f6f4c2430f3440f6f542440f3440f6f5c2450f3440f6f642460f3440f6f6c2470f3440f6fb42480000000f3440f6fbc24900000004881c4b8000000415f415e415d415c5f5e5d5bc3"
if not ARM and platform.system() == "Linux" and shutil.which("as") and shutil.which("objcopy"):
    with tempfile.TemporaryDirectory() as t:
        for fuente, hexa in ((pre, HEX_PRE), (post, HEX_POST)):
            s, o, b = (os.path.join(t, x) for x in "sob")
            open(s, "w").write(".intel_syntax noprefix\n.text\n" + fuente)
            subprocess.run(["as", "--64", s, "-o", o], check=True)
            subprocess.run(["objcopy", "-O", "binary", "-j", ".text", o, b], check=True)
            if open(b, "rb").read().hex() != hexa: print("  ✗ registros: el código de la prueba no es el de su fuente"); sys.exit(1)

def ejecutable(codigo):
    if os.name == "nt":
        k = ctypes.WinDLL("kernel32")
        k.VirtualAlloc.restype = ctypes.c_void_p
        k.VirtualAlloc.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_uint32, ctypes.c_uint32]
        p = k.VirtualAlloc(None, len(codigo), 0x3000, 0x40)
        ctypes.memmove(p, codigo, len(codigo))
        return p, None
    m = mmap.mmap(-1, 16384, prot=mmap.PROT_READ | mmap.PROT_WRITE | mmap.PROT_EXEC)
    m.write(codigo)
    return ctypes.addressof(ctypes.c_char.from_buffer(m)), m

def bloque(n): return ctypes.create_string_buffer(os.urandom(n), n)
def dir_(b): return ctypes.addressof(b)
def p64(*v): return b"".join(x.to_bytes(8, "little") for x in v)

def probar(codigo, rax, rcx):
    """Los nombres de los registros que no volvieron con su valor."""
    entrada = os.urandom(12 * 8 + 10 * 16)
    ctx = ctypes.create_string_buffer(p64(rax, rcx) + entrada + bytes(256), 528)
    primero = bytes.fromhex("4889c8" if os.name == "nt" else "4889f8")     # mov rax, rcx | rdi
    p, vivo = ejecutable(primero + bytes.fromhex(HEX_PRE) + codigo + bytes.fromhex(HEX_POST))
    ctypes.CFUNCTYPE(None, ctypes.c_void_p)(p)(dir_(ctx))
    salida = ctx.raw[272:528]
    mal = [r for i, r in enumerate(G) if salida[8 * i:8 * i + 8] != entrada[8 * i:8 * i + 8]]
    return mal + ["xmm%d" % (i + 6) for i in range(10) if salida[96 + 16 * i:112 + 16 * i] != entrada[96 + 16 * i:112 + 16 * i]]

def rutina(nombre):
    return bytes.fromhex(re.search(r'str_igual\(nombre, "%s"\)\) \{ ar = \d  hex = "([0-9a-f]+)"' % nombre, COMPILADOR).group(1))

if ARM: arm64()
mal = 0
datos, salida, tabla = bloque(4096), bloque(4096), bloque(640)
for vuelta in range(200):
    n = vuelta % 9
    casos = [
        ("__sha512_hw", os.urandom(64) + p64(dir_(datos), n, dir_(salida) if vuelta % 2 else 0), dir_(tabla)),
        ("__chacha20_hw", os.urandom(64) + p64(dir_(datos), dir_(salida)), n),
        ("__poly1305_hw", os.urandom(32) + p64(dir_(datos), n, dir_(datos) if vuelta % 2 else 0), dir_(salida)),
    ]
    for nombre, control, rcx in casos:
        c = ctypes.create_string_buffer(control, len(control))
        r = probar(rutina(nombre), dir_(c), rcx)
        if r and not mal: print("  ✗ %s no conserva %s" % (nombre, ", ".join(r)))
        mal += bool(r)
# Control: una rutina que ensucia xmm6 (pxor xmm6,xmm6) y r12 tiene que verse.
if probar(bytes.fromhex("660feff64d31e4"), 0, 0) != ["r12", "xmm6"]: print("  ✗ registros: el control no se detecta"); mal += 1
if mal: sys.exit(1)
print("  ✓ rutinas de criptografía: conservan rbx, rbp, rsi, rdi, r8 a r15 y xmm6 a xmm15 (%s)" % platform.system())

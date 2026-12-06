# C-Forge como biblioteca compartida (.so, .dll o .dylib) desde Python
# (ctypes): python3 comprobar.py ruta/a/la/biblioteca
import ctypes, os, sys
ruta = os.path.abspath(sys.argv[1])
# --ocupar-base (Windows): reserva antes la dirección preferida de la .dll
# para que Windows tenga que cargarla en otra (reubicaciones).
if "--ocupar-base" in sys.argv:
    import struct
    d = open(ruta, "rb").read()
    pe = struct.unpack_from("<I", d, 0x3C)[0]
    base = struct.unpack_from("<Q", d, pe + 24 + 24)[0]
    tam = struct.unpack_from("<I", d, pe + 24 + 56)[0]
    k32 = ctypes.WinDLL("kernel32")
    k32.VirtualAlloc.restype = ctypes.c_void_p
    k32.VirtualAlloc.argtypes = [ctypes.c_void_p, ctypes.c_size_t, ctypes.c_uint32, ctypes.c_uint32]
    ocupado = k32.VirtualAlloc(base, tam, 0x2000, 1)        # MEM_RESERVE, PAGE_NOACCESS
    if ocupado != base:
        print("✗ no se pudo ocupar", hex(base))
        sys.exit(1)
m = ctypes.CDLL(ruta)
if "--ocupar-base" in sys.argv:
    if m._handle == base:
        print("✗ la .dll quedó en su dirección preferida")
        sys.exit(1)
    print("cargada en", hex(m._handle), "en vez de", hex(base))
m.sumar.restype = ctypes.c_int64
m.sumar.argtypes = [ctypes.c_int64, ctypes.c_int64]
m.hipotenusa.restype = ctypes.c_double
m.hipotenusa.argtypes = [ctypes.c_double, ctypes.c_double]
m.saludar.restype = ctypes.c_char_p
m.saludar.argtypes = [ctypes.c_char_p]
m.es_primo.restype = ctypes.c_bool
m.es_primo.argtypes = [ctypes.c_int64]
m.fib.restype = ctypes.c_int32
m.fib.argtypes = [ctypes.c_int32]
m.contar_palabras.restype = ctypes.c_int64
m.contar_palabras.argtypes = [ctypes.c_char_p]
m.dividir.restype = ctypes.c_int64
m.dividir.argtypes = [ctypes.c_int64, ctypes.c_int64]
m.mate_error.restype = ctypes.c_char_p
def igual(a, b):
    if a != b:
        print("✗", repr(a), "≠", repr(b))
        sys.exit(1)
igual(m.sumar(40, 2), 42)
igual(m.sumar(2**40, 1), 2**40 + 1)
igual(m.hipotenusa(3, 4), 5.0)
igual(m.saludar("Python".encode()).decode(), "Hola Python desde C-Forge (1)")
igual(m.es_primo(97), True)
igual(m.es_primo(91), False)
igual(m.fib(20), 6765)
igual(m.contar_palabras(b"uno dos tres cuatro"), 4)
igual(m.dividir(1, 0), 0)
igual(m.mate_error().decode(), "división por cero")
igual(m.dividir(9, 3), 3)
igual(m.mate_error().decode(), "")
t = 0
for i in range(200000):
    t += len(m.saludar(b"x"))
igual(t, 5688900)
print("OK")

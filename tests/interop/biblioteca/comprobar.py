# C-Forge como biblioteca compartida (.so, .dll o .dylib) desde Python
# (ctypes): python3 comprobar.py ruta/a/la/biblioteca
import ctypes, os, sys
m = ctypes.CDLL(os.path.abspath(sys.argv[1]))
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

# C-Forge como biblioteca de Python (ctypes).
import ctypes
m = ctypes.CDLL("./libmate.so")
m.hipotenusa.restype = ctypes.c_double
m.hipotenusa.argtypes = [ctypes.c_double, ctypes.c_double]
m.saludar.restype = ctypes.c_char_p
m.mate_error.restype = ctypes.c_char_p
m.es_primo.restype = ctypes.c_bool
print(m.sumar(40, 2), m.hipotenusa(3, 4), m.saludar(b"Python").decode(), m.es_primo(97), m.fib(20))
print(m.dividir(1, 0), m.mate_error().decode())

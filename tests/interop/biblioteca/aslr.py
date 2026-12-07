"""La .so reubicable (6.14): cada proceso la carga en otra dirección.
   python3 aslr.py libmate.so  →  imprime la dirección de sumar()."""
import ctypes, sys
lib = ctypes.CDLL(sys.argv[1])
lib.sumar.restype = ctypes.c_int64
lib.sumar.argtypes = [ctypes.c_int64, ctypes.c_int64]
assert lib.sumar(40, 2) == 42
print(hex(ctypes.cast(lib.sumar, ctypes.c_void_p).value))

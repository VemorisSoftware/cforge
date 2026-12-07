"""Contexto por hilo (6.12) desde Python: 16 hilos × N iteraciones con ctypes
(que suelta el GIL durante cada llamada, así que los hilos entran a la
biblioteca a la vez). Para los sistemas sin compilador de C en el CI.
   python hilos.py BIBLIOTECA [HILOS] [N]"""
import ctypes, os, sys, threading, time

lib = ctypes.CDLL(os.path.abspath(sys.argv[1]))
hilos = int(sys.argv[2]) if len(sys.argv) > 2 else 16
n = int(sys.argv[3]) if len(sys.argv) > 3 else 20000
lib.eco.restype = ctypes.c_char_p
lib.eco.argtypes = [ctypes.c_char_p, ctypes.c_int64]
lib.revisar.restype = ctypes.c_int64
lib.revisar.argtypes = [ctypes.c_int64]
lib.hilos_error.restype = ctypes.c_char_p
lib.largo.restype = ctypes.c_int64
lib.largo.argtypes = [ctypes.c_char_p]
lib.suma_lista.restype = ctypes.c_int64
lib.suma_lista.argtypes = [ctypes.c_int64]
lib.recolecciones.restype = ctypes.c_int64
malos = [0] * hilos

def trabajar(k):
    nombre = ("hilo%d" % k).encode()
    m = 0
    for i in range(n):
        if lib.eco(nombre, i) != b"%s#%d" % (nombre, i): m += 1
        if i % 16 == 0 and lib.suma_lista(20) != 190: m += 1
        v = lib.revisar(i)
        e = lib.hilos_error()
        if i % 7 == 0:
            if v != 0 or e.decode() != "múltiplo de 7: %d" % i: m += 1
        elif v != 2 * i or e != b"": m += 1
        if lib.largo(nombre) != len(nombre): m += 1
    malos[k] = m

t0 = time.time()
ts = [threading.Thread(target=trabajar, args=(k,)) for k in range(hilos)]
for t in ts: t.start()
for t in ts: t.join()
llamadas = hilos * (n * 4 + (n + 15) // 16)
print("%d hilos × %d iteraciones (Python): %d llamadas en %.2f s, %d recolecciones, %d errores" % (hilos, n, llamadas, time.time() - t0, lib.recolecciones(), sum(malos)))
sys.exit(1 if sum(malos) else 0)

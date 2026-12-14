# benchmarks/nativo_vs/bench.py — las mismas 5 pruebas que bench.cfv, escritas igual,
# para comparar con Python (CPython). Imprime "BENCH nombre ms resultado".
# Uso: python3 benchmarks/nativo_vs/bench.py
import time
def medir(nombre, f):
    mejor=-1; r=0
    for _ in range(3):
        a=time.perf_counter(); r=f(); t=int((time.perf_counter()-a)*1000)
        if mejor<0 or t<mejor: mejor=t
    print("BENCH", nombre, mejor, r, flush=True); return r
def fib(n): return n if n<2 else fib(n-1)+fib(n-2)
def primos(n):
    cantidad=0; c=2
    while c<=n:
        d=2; primo=True
        while d*d<=c and primo:
            if c%d==0: primo=False
            d+=1
        if primo: cantidad+=1
        c+=1
    return cantidad
def adler(datos):
    a=1; b=0
    for x in datos:
        a=(a+x)%65521; b=(b+a)%65521
    return b*65536+a
def bucle_suma(n):
    s=0; i=0
    while i<n:
        s=(s*31+i%7)%1000000007; i+=1
    return s
def ordenar_lcg(n):
    l=[]; x=12345
    for i in range(n):
        x=(x*1103515245+12345)%2147483648; l.append(x)
    o=sorted(l); return o[0]+o[n//2]+o[n-1]
datos=bytes((k*7+3)%256 for k in range(16777216))
medir("fib", lambda: fib(38)); medir("primos", lambda: primos(1000000)); medir("adler", lambda: adler(datos)); medir("bucle_suma", lambda: bucle_suma(100000000)); medir("ordenar", lambda: ordenar_lcg(1000000))

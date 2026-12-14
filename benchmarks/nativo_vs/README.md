# C-Forge nativo vs C, C++ y Rust

Las mismas 5 pruebas en `bench.cfv` (sin anotaciones de tipo), `bench.c`
y `bench.rs`. `medir.sh` compila todo (C-Forge `--release`, gcc `-O2`,
rustc `-C opt-level=3`), comprueba que todos den el mismo resultado y
muestra la tabla (mejor de 3 corridas, en ms). La versión en C++ vive en
Fuzz Lab (`objetivos/cforge/lenguajes/nativo_vs.cpp`), porque este
repositorio no lleva código C++. Con `BENCH_CPP=ruta` también se mide:

```sh
sh benchmarks/nativo_vs/medir.sh ./cforge
BENCH_CPP=../FuzzLab/objetivos/cforge/lenguajes/nativo_vs.cpp sh benchmarks/nativo_vs/medir.sh ./cforge
```

Lo corre el job `nativo-vs` de `.github/workflows/herramientas.yml`.


## Python

`bench.py` tiene las mismas 5 pruebas escritas igual en Python. Se mide a
mano (el CI no instala Python para esto):

```sh
./cforge build benchmarks/nativo_vs/bench.cfv --release -o /tmp/cf && /tmp/cf
python3 benchmarks/nativo_vs/bench.py
```

### 6.24.2 (Linux x86-64, Python 3.13.18, 14 de diciembre de 2026)

| Prueba | C-Forge | Python | Python / C-Forge |
|---|---:|---:|---:|
| fib(38) | 73 | 3 573 | 49× |
| primos(1 000 000) | 111 | 4 198 | 38× |
| adler (16 MiB) | 54 | 868 | 16× |
| bucle_suma (100 M) | 344 | 6 934 | 20× |
| ordenar (1 M) | 18 | 409 | 23× |

Los dos dan los mismos resultados. En `ordenar` Python usa `sorted` (escrito
en C). Son pruebas de cálculo puro: con bibliotecas de Python escritas en C
(NumPy, pandas) la diferencia es mucho menor.

## 6.21.0 (Linux x86-64, gcc 13, rustc 1.97)

| Prueba | C-Forge | C | C++ | Rust | C-Forge / Rust |
|---|---:|---:|---:|---:|---:|
| fib(38) | 61 | 56 | 60 | 87 | 0.70× |
| primos(1 000 000) | 107 | 172 | 176 | 105 | 1.02× |
| adler (16 MiB) | 52 | 57 | 59 | 64 | 0.81× |
| bucle_suma (100 M) | 329 | 368 | 364 | 392 | 0.84× |
| ordenar (1 M) | 13 | 113 | 59 | 16 | 0.81× |

Las 5 quedan bajo 1,2× de Rust. adler bajó de 161 a 52 ms: el modo turbo
ahora acepta textos y `bytes` como parámetro cuando solo se leen con
`byte_en` y `longitud` (sin copiarlos). `ordenar` varía entre corridas
(13–17 ms, 0,81–1,13×).

## 6.19.0 (Linux x86-64, gcc 13, rustc 1.97)

| Prueba | C-Forge | C | C++ | Rust | C-Forge / Rust |
|---|---:|---:|---:|---:|---:|
| fib(38) | 70 | 54 | 57 | 84 | 0.83× |
| primos(1 000 000) | 110 | 183 | 171 | 104 | 1.06× |
| adler (16 MiB) | 161 | 59 | 57 | 61 | 2.64× |
| bucle_suma (100 M) | 328 | 353 | 357 | 378 | 0.87× |
| ordenar (1 M) | 13 | 109 | 59 | 16 | 0.81× |

Meta: menos de 1,2× de Rust en todas. En la 6.19 faltaba adler: el modo
turbo todavía no aceptaba bytes ni textos como parámetro.

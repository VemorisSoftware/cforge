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

## 6.19.0 (Linux x86-64, gcc 13, rustc 1.97)

| Prueba | C-Forge | C | C++ | Rust | C-Forge / Rust |
|---|---:|---:|---:|---:|---:|
| fib(38) | 70 | 54 | 57 | 84 | 0.83× |
| primos(1 000 000) | 110 | 183 | 171 | 104 | 1.06× |
| adler (16 MiB) | 161 | 59 | 57 | 61 | 2.64× |
| bucle_suma (100 M) | 328 | 353 | 357 | 378 | 0.87× |
| ordenar (1 M) | 13 | 109 | 59 | 16 | 0.81× |

Meta: menos de 1,2× de Rust en todas. Falta adler: el modo turbo todavía
no acepta bytes ni textos como parámetro, así que esa función sigue
dinámica.

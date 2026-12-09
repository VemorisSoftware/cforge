# C-Forge wasm vs JavaScript vs Rust wasm

La misma función en tres versiones, llamada desde Node.js:

- `funciones.cfv` → `cforge build funciones.cfv --wasm --release` (funciones `#[Exportar]`)
- `funciones.mjs` → JavaScript puro
- `funciones.rs` → `rustc --target wasm32-unknown-unknown -C opt-level=3 --crate-type=cdylib` (sin wasm-bindgen; para `adler` los bytes se copian a la memoria del módulo en cada llamada)

```sh
node medir.mjs ruta/funciones.mjs [funciones_rs.wasm]
```

Cada caso: calentamiento (al menos 3 llamadas y 500 ms) y la mediana de 7 corridas. El resultado de las
tres versiones se compara antes de medir. Lo corre el job
`wasm-js-rust` de `.github/workflows/herramientas.yml`.

## Resultado 6.22.0 (CI, ubuntu-latest, Node 22.23.5, rustc 1.100.1)

Milisegundos; menos es mejor. Calentamiento de al menos 3 llamadas y 500 ms
(igual para las tres versiones) y la mediana de 7 corridas.

| Caso | C-Forge wasm | JavaScript | Rust wasm | C-Forge / JS | C-Forge / Rust |
|---|---:|---:|---:|---:|---:|
| fib(27) | 0.8 | 1.2 | 0.5 | 0.7× | 1.6× |
| primos(100000) | 4.2 | 3.8 | 4.6 | 1.1× | 0.9× |
| adler (1 MiB de bytes) | 2.7 | 2.4 | 2.8 | 1.1× | 1.0× |
| sumar × 100000 llamadas | 0.7 | 0.3 | 3.0 | 2.4× | 0.2× |
| mayusculas (300 KB de texto) | 1.4 | 0.1 | — | 13.1× | — |

Con la 6.18.0 era (CI): fib 2.1, primos 17.2, adler 61.2, sumar 30.6 ms
(3,4–19,5× de Rust).

## Lectura

- Las cuatro pruebas con Rust quedan bajo 2× de Rust wasm: desde la 6.22
  WebAssembly deja de ser experimental.
- Desde la 6.22 las funciones que entran al modo turbo son funciones wasm
  reales con enteros sin caja (mismo analizador que en nativo). `fib` usa
  un ciclo con acumulador para `retornar fib(n - 1) + fib(n - 2)`.
- `sumar` desde JavaScript va directo a la función wasm con números de
  JavaScript (sin el puente ni BigInt); Rust sin wasm-bindgen recibe `i64`,
  que en JavaScript es BigInt, y por eso es más lento aquí.
- `mayusculas` usa textos del runtime y corre en la máquina emulada: sigue
  13× más lenta que JavaScript (no hay versión en Rust de este caso). Lo
  mismo vale para el código con listas, decimales u objetos.
- V8 compila primero rápido y optimiza en segundo plano. El módulo de
  C-Forge es más grande que el de Rust y la versión optimizada llega más
  tarde: en las primeras ~150 ms una función de C-Forge puede tardar hasta
  2× más que después. Por eso el calentamiento.

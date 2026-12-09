# C-Forge wasm vs JavaScript vs Rust wasm

La misma función en tres versiones, llamada desde Node.js:

- `funciones.cfv` → `cforge build funciones.cfv --wasm --release` (funciones `#[Exportar]`)
- `funciones.mjs` → JavaScript puro
- `funciones.rs` → `rustc --target wasm32-unknown-unknown -C opt-level=3 --crate-type=cdylib` (sin wasm-bindgen; para `adler` los bytes se copian a la memoria del módulo en cada llamada)

```sh
node medir.mjs ruta/funciones.mjs [funciones_rs.wasm]
```

Cada caso: un calentamiento y la mediana de 5 corridas. El resultado de las
tres versiones se compara antes de medir. Lo corre el job
`wasm-js-rust` de `.github/workflows/herramientas.yml`.

## Resultado (CI, ubuntu-latest, Node 22.23.5, rustc 1.100.1, C-Forge 6.18.0)

Milisegundos; menos es mejor.

| Caso | C-Forge wasm | JavaScript | Rust wasm | C-Forge / JS | C-Forge / Rust |
|---|---:|---:|---:|---:|---:|
| fib(27) | 2.1 | 1.3 | 0.5 | 1.7× | 3.9× |
| primos(100000) | 17.2 | 4.2 | 5.0 | 4.1× | 3.4× |
| adler (1 MiB de bytes) | 61.2 | 2.4 | 3.1 | 25.0× | 19.5× |
| sumar × 100000 llamadas | 30.6 | 0.3 | 4.3 | 94.9× | 7.1× |
| mayusculas (300 KB de texto) | 3.3 | 0.1 | — | 27.4× | — |

Con la 6.17.0 era: fib 5.5, primos 26.2, adler 106.5, sumar 65.7.

## Lectura

- Sigue más lento que JavaScript y que Rust en todos los casos: de 3,4× a
  19,5× de Rust. WebAssembly sigue **experimental** hasta llegar a menos
  de 2× de Rust.
- El backend emula la máquina del compilador nativo. Hay trozos con un
  despacho por bloque, pila en la memoria lineal y un trampolín entre
  trozos. Para llegar a 2× hace falta un backend nuevo, con funciones wasm
  de verdad, control de flujo estructurado y enteros sin caja.
- Parte del costo es del lenguaje, no de wasm. El ejecutable nativo de
  C-Forge tarda 12 ms en primos y 10 ms en adler (local), también más de
  2× de Rust wasm.
- `adler` es lo más lento: cada `byte_en` es una llamada al runtime con
  comprobación de tipos e índice, y pasa por el trampolín.
- Cada llamada desde JavaScript cuesta ~0,3 µs, contra ~0,04 µs en Rust sin
  wasm-bindgen.
- `mayusculas` en C-Forge solo cambia letras ASCII (igual que en nativo);
  no hay versión en Rust de este caso.

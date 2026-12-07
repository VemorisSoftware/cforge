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

## Resultado (CI, ubuntu-latest, Node 22.23.5, rustc 1.100.1, C-Forge 6.16.0)

Milisegundos; menos es mejor.

| Caso | C-Forge wasm | JavaScript | Rust wasm | C-Forge / JS | C-Forge / Rust |
|---|---:|---:|---:|---:|---:|
| fib(27) | 5.5 | 1.9 | 0.7 | 2.9× | 7.7× |
| primos(100000) | 26.2 | 4.8 | 5.5 | 5.5× | 4.7× |
| adler (1 MiB de bytes) | 106.5 | 3.2 | 3.8 | 33.5× | 28.1× |
| sumar × 100000 llamadas | 65.7 | 0.5 | 5.9 | 140.8× | 11.1× |
| mayusculas (300 KB de texto) | 3.6 | 0.1 | — | 25.0× | — |

## Lectura

- C-Forge wasm es más lento que JavaScript y que Rust en todos los casos.
  Lo más cercano es el cálculo con enteros (fib, primos): 3–8× de Rust.
- Recorrer bytes uno por uno (`adler`) es lo peor: cada `byte_en` es una
  llamada al runtime con comprobación de tipos e índice.
- Cada llamada desde JavaScript cuesta ~0,6 µs (copiar argumentos, la
  envoltura con `intentar` y el regreso), contra ~0,06 µs de Rust sin
  wasm-bindgen. Conviene pocas llamadas con mucho trabajo, no muchas
  llamadas chicas.
- `mayusculas` en C-Forge solo cambia letras ASCII (igual que en nativo), por
  eso el texto de prueba es ASCII; no hay versión en Rust de este caso.
- Tamaño: el `.wasm` de C-Forge pesa 440 KB con `--release` (trae el
  runtime y el recolector). El de Rust no se compara: se compiló sin quitar
  símbolos.

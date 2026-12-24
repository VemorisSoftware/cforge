# Mediciones de librerías: línea base

[Español](MEDICIONES-LIBRERIAS.md) · [English](MEDICIONES-LIBRERIAS.en.md)

Primera medición de correctitud y velocidad de la stdlib **tal como está**
(C-Forge 6.28.1), según el método de [PLAN-LIBRERIAS.md](PLAN-LIBRERIAS.md)
§4. No se cambió la stdlib, el runtime ni el compilador. Los programas que
producen estos números están en `benchmarks/librerias/`.

> **Límite:** se midió en una máquina en la nube compartida (Intel Xeon
> 2,3 GHz, 2 vCPU, Linux 6.18). Sirve como línea base; los números que se
> anuncien se repiten en una máquina fija.

## 1. Correctitud: pasa N de M

| Módulo | Suite oficial (versión) | Pasa | De | % |
|---|---|---:|---:|---:|
| `json` | JSONTestSuite `y_` (deben aceptarse) — nst/JSONTestSuite `1ef36fa` | 95 | 95 | 100 % |
| `json` | JSONTestSuite `n_` (deben rechazarse) | 182 | 188 | 97 % |
| `unicode` | NormalizationTest 18.0 (NFC y NFD) | 16 482 | 20 171 | 82 % |
| `unicode` | GraphemeBreakTest 18.0 | 641 | 853 | 75 % |
| `regex` | Suite de `regex` de Rust (`rust-lang/regex` `fde4946`), casos aplicables | 179 | 484 | 37 % |
| `imagen` | PngSuite | — | — | sin medir (el sitio oficial no es accesible desde la máquina de medición) |
| `web` | h2spec | — | — | no aplica: C-Forge no tiene servidor HTTP/2 |

- **JSON:** acepta `-01`, `012` y textos con tabulador, salto de línea o
  caracteres de control sin escapar. En los 35 casos `i_` (libres según el
  estándar) acepta 31 y rechaza 4.
- **Unicode:** las fallas están en el orden canónico de marcas combinantes y
  en algunas composiciones; en grafemas, sobre todo retorno de carro seguido
  de marcas. NFKC, NFKD y la separación en palabras no se midieron: el
  módulo no los tiene.
- **Regex:** de 1 207 casos de la suite, 723 usan opciones que la API no
  ofrece (modo anclado, sin Unicode, varias regex a la vez, límites) y no se
  cuentan. De los 484 restantes, la mayoría de las fallas son sintaxis que
  falta: banderas en línea (`(?i)`, `(?m)`, `(?s)`, `(?U)`, `(?R)`), clases
  POSIX (`[:space:]`), `\pL` y `(?-u)`. Esas regex **no dan error: devuelven
  cero coincidencias**. Además, tras una coincidencia vacía se cuenta una de
  más (`b|` da `["", "b", "", ""]` en vez de `["", "b", ""]`).

## 2. Velocidad

Mediana de 3 repeticiones de al menos 1 s. MB/s: más es mejor. «×» = cuántas
veces más lenta es C-Forge que la mejor de ese lenguaje.

### JSON (leer a un árbol)

| Archivo | C-Forge | Rust: serde_json | Rust: simd-json | C++: simdjson | C++: nlohmann | × Rust | × C++ |
|---|---:|---:|---:|---:|---:|---:|---:|
| twitter.json (632 KB) | 135 | 250 | 356 | 4 495 | 202 | 2,6 | 33 |
| canada.json (2,2 MB) | **1,6** | 328 | 252 | 1 025 | 306 | 212 | 661 |
| citm_catalog.json (1,7 MB) | 82 | 380 | 437 | 4 096 | 397 | 5,4 | 50 |

`canada.json` es casi todo números con decimales: leer decimales es el punto
más débil de `json` hoy.

### Regex (`sherlock.txt` de rebar, 595 KB; todas las coincidencias)

| Patrón | Coincidencias | C-Forge | Rust: regex | C++: std::regex | C++: PCRE2 (JIT) | × Rust | × mejor C++ |
|---|---:|---:|---:|---:|---:|---:|---:|
| `Sherlock Holmes` | 91 | 4,8 | 29 876 | 85 | 25 931 | 6 276 | 5 448 |
| `Sherlock\|Holmes\|Watson\|Irene\|Adler` | 670 | 2,4 | 7 850 | 35 | 664 | 3 326 | 281 |
| `[a-zA-Z]+ing` | 2 824 | 3,0 | 557 | 22 | 304 | 186 | 101 |
| `\w+\s+Holmes` | 319 | 2,9 | 13 871 | 19 | 236 | 4 867 | 83 |
| `[0-9]+` | 253 | 4,7 | 21 993 | 96 | 3 134 | 4 699 | 670 |

Las cinco dan el mismo número de coincidencias en los cuatro motores. Esto
no es rebar completo: son 5 patrones de su corpus con su texto; rebar se
corre entero cuando haya una máquina fija.

### Compresión (3 archivos del corpus de Silesia)

| Tarea | Archivo | C-Forge | Rust | C++/C: zlib | × Rust | × zlib |
|---|---|---:|---:|---:|---:|---:|
| gzip nivel 6 (MB/s · razón) | dickens | 15,8 · 2,52 | 18,4 · 2,63 (flate2) | 36,0 · 2,65 | 1,2 | 2,3 |
| | xml | 31,0 · 7,08 | 50,7 · 7,90 | 121,9 · 7,81 | 1,6 | 3,9 |
| | x-ray | 14,8 · 1,42 | 25,6 · 1,41 | 63,8 · 1,36 | 1,7 | 4,3 |
| gunzip | dickens | 1,2 | 288 | 460 | 246 | 393 |
| | xml | 2,7 | 662 | 1 260 | 247 | 470 |
| | x-ray | 0,39 | 242 | 281 | 621 | 720 |
| LZ4, descomprimir | dickens | 9,6 | 1 935 (lz4_flex) | — | 201 | — |
| LZ4, comprimir (razón) | dickens | 2,3 (1,60) | 362 (1,59) | — | 159 | — |
| zstd, descomprimir | dickens | 3,3 | 717 (zstd) | — | 218 | — |
| zstd, comprimir (razón) | dickens | — (1,00) | 135 (2,77) | — | — | — |

gzip al comprimir es lo más cercano (1,2× de Rust). Descomprimir es entre
200 y 700 veces más lento. El compresor zstd de C-Forge no reduce el tamaño
(razón 1,00), como ya dice LIBRERIAS.md.

### Hash y cifrado (16 KiB)

| Tarea | C-Forge | Rust (RustCrypto) | C++/C: OpenSSL 3.0 | × Rust | × OpenSSL |
|---|---:|---:|---:|---:|---:|
| SHA-256 | 14,2 | 1 769 | 1 680 | 125 | 119 |
| ChaCha20-Poly1305 | 9,2 | 1 311 | 2 625 | 143 | 287 |

## Resumen

- **Correctitud:** JSON está cerca (277 de 283). Unicode y regex necesitan
  trabajo, y el error silencioso de regex con sintaxis que no conoce es lo
  primero.
- **Velocidad:** salvo gzip al comprimir (1,2× a 4,3×) y JSON con poco número
  (2,6× a 5,4× de Rust), C-Forge está entre **100 y 6 000 veces** más lento.
  La causa común: las librerías trabajan byte a byte sobre `texto`; los
  issues #235 (intrínsecos) y #241 (tipo `bytes`) son la base para cambiarlo.

## Versiones

| | |
|---|---|
| C-Forge | 6.28.1 (`9cb905e`) |
| Rust | rustc 1.97.0; serde_json 1, simd-json 0.15, regex 1, flate2 1, lz4_flex 0.11, zstd 0.13, sha2 0.10, chacha20poly1305 0.10; `--release`, LTO |
| C++ | g++ 13.3 `-O3 -march=native`; simdjson `3964a5a`, nlohmann/json `7c42365`, PCRE2, zlib y OpenSSL 3.0.13 del sistema |
| Datos | simdjson `3964a5a` (twitter, citm_catalog), nativejson-benchmark `478d572` (canada), rebar `463d00f` (sherlock), Silesia (copia en GitHub: MiloszKrajewski/SilesiaCorpus) |

# benchmarks/librerias

Programas de [docs/MEDICIONES-LIBRERIAS.md](../../docs/MEDICIONES-LIBRERIAS.md).
Solo miden: no cambian la stdlib. / Programs behind
[docs/MEDICIONES-LIBRERIAS.en.md](../../docs/MEDICIONES-LIBRERIAS.en.md).
They only measure.

| Carpeta / Folder | Qué / What |
|---|---|
| `correctitud/json.cfv` | JSONTestSuite (`nst/JSONTestSuite`, `test_parsing/`) |
| `correctitud/unicode.cfv` | NormalizationTest y GraphemeBreakTest de Unicode 18.0 (`unicode-org/unicodetools`) |
| `correctitud/regex_casos.py` + `regex.cfv` | Suite de `rust-lang/regex` (`testdata/`) |
| `velocidad/bench.cfv`, `rust/`, `cpp/` | JSON, regex, compresión, SHA-256 y ChaCha20 en C-Forge, Rust y C++ |

Datos / Data: `twitter.json` y `citm_catalog.json` (simdjson), `canada.json`
(nativejson-benchmark), `sherlock.txt` (rebar), `dickens`, `xml`, `x-ray`
(Silesia) y sus versiones `.gz`/`.lz4`/`.zst`, en una carpeta `datos/`.

```
cforge build --release velocidad/bench.cfv -o bench && (cd datos && ../bench)
(cd velocidad/rust && cargo build --release) && (cd datos && ../velocidad/rust/target/release/bench)
g++ -O3 -march=native -std=c++17 velocidad/cpp/bench.cpp simdjson.cpp -lpcre2-8 -lz -lcrypto -o bench_cpp
```

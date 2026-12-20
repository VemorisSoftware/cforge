# C-Forge libraries plan

[Español](PLAN-LIBRERIAS.md) · [English](PLAN-LIBRERIAS.en.md)

**Goal:** make C-Forge's libraries better than Rust's and C++'s, measured
honestly. Go, Python and the rest are only a reference.

**Status:** approved on Dec 20, 2026, with the decisions in §3. Nothing here changes the stdlib or the
compiler: the stdlib is being moved to the ownership model in 6.29 and is not
touched until that is done. The full module-by-module inventory is in
[LIBRERIAS.en.md](LIBRERIAS.en.md).

## Rules

- No compiler changes and no C-Forge releases from this work: that belongs to
  the main thread. Whatever a library needs from the language goes in an
  issue (§6).
- Own branches (`librerias/…`), squash-merged PRs, commits as Vemoris Software.
- "Better than" only with reproducible measurements (§4). Anything not
  measured says **not measured**.
- Cryptography without an external audit: **not suitable for production**,
  and its documentation says so.
- Everything in Spanish and English.

## 1. What exists today (inventory summary)

| | |
|---|---:|
| Files in `stdlib/` | 486 |
| Modules with an implementation | 269 |
| English aliases (only translate names) | 217 |
| Level A: ≥ 30 assertions and official vectors | 10 |
| Level B: ≥ 10 assertions | 156 |
| Level C: 1 to 9 assertions | 80 |
| Level D: no assertions of their own | 23 |
| With official vectors in their tests | 56 |
| Loading a system library | 34 |

The good part is breadth. Neither Rust's nor C++'s `std` ships HTTP, JSON,
databases or TLS; C-Forge ships 269 modules, almost all written in C-Forge
with no dependencies. What is missing is **measured depth**. Only 10 modules
have strong tests with official vectors, no module has a published
measurement against its Rust or C++ equivalent (except JSON in
`benchmarks/comparativa`), and none has a documentation page with tested
examples.

## 2. Comparison by area

Against the best of Rust and of C++ first. "Distance" estimates the work
left to beat them; **no figure in this section is a measurement**, except
where one is quoted.

### Cryptography

| | |
|---|---|
| **Best in Rust** | RustCrypto (pure-Rust primitives, including `ml-kem` and `ml-dsa`) and `aws-lc-rs`/`ring` (assembly, hardware acceleration) |
| **Best in C++** | OpenSSL 3.5 (C; ML-KEM, ML-DSA and SLH-DSA since April 2025, X25519MLKEM768 by default in TLS) and BoringSSL |
| **We have** | SHA-1/256/384/512, BLAKE2b, BLAKE3, HMAC, HKDF, AES-128/256-GCM, ChaCha20-Poly1305 and XChaCha20, X25519, Ed25519, ECDSA P-256/P-384, secp256k1, RSA (OAEP, PSS, PKCS#1 v1.5), Argon2id, bcrypt, scrypt, PBKDF2, Noise, in-house TLS 1.3 (`blindaje`), QUIC, PASETO, TOTP. `crypto` has 67 assertions with vectors from RFC 8439, 7748, 8032, 7693, 5869, 4231, 9106 and NIST GCM. |
| **Missing** | Full Wycheproof and NIST CAVP/ACVP vectors; **verified constant time** (nothing has been measured); post-quantum (ML-KEM, ML-DSA, SLH-DSA, hybrid X25519MLKEM768 in `blindaje`); public SHA-3/SHAKE API; Ed448/X448; HPKE; hardware acceleration (AES-NI, PCLMULQDQ, SHA-NI, ARMv8 extensions); external audit. |
| **Distance** | Correctness: medium (add Wycheproof and fix what shows up). Constant time: unknown until measured. Post-quantum: large but bounded (FIPS 203/204 are well specified and have vectors). Speed vs OpenSSL and `aws-lc-rs`: **long**; without CPU intrinsics it cannot be won, and it must not be promised. |

### JSON and serialization

| | |
|---|---|
| **Best in Rust** | `serde` + `serde_json` (typed via `derive`); `simd-json` and `sonic-rs` |
| **Best in C++** | simdjson (several GB/s with SIMD); Glaze and nlohmann/json |
| **We have** | `json` (in the runtime), `rayo_json` (on-demand, no SIMD), `molde` (Serde-style, schema at run time), `paquete_bin`, `sin_copia`, `ajustes` (TOML/YAML), `xml`, `csv`. Measured: JSON 408 ms vs serde's 375–451 ms in `benchmarks/comparativa/json` (a tie on that test). |
| **Missing** | JSONTestSuite conformance (not measured); typed conversion generated at compile time (what `derive` does); zero-copy deserialization; integer SIMD to compete with simdjson. |
| **Distance** | Vs serde: medium, and it depends on compile-time reflection (already on the roadmap). Vs simdjson: long, depends on integer SIMD. |

### HTTP

| | |
|---|---|
| **Best in Rust** | `hyper` (HTTP/1.1 and HTTP/2) with `reqwest` (client) and `axum` (server) on Tokio |
| **Best in C++** | Boost.Beast (on Asio), Drogon; libcurl (C) as a client |
| **We have** | `red` (client, runtime functions; HTTPS through the system's OpenSSL), `cartero`, `transporte` (libcurl-style, with FTP), `web` (basic server), `torrente`, `proxy`, `veloz` (in-house QUIC and HTTP/3), `blindaje` (in-house TLS), HTTP/2 frames inside `llamada` (gRPC). |
| **Missing** | Full HTTP/2 client and server; a server with real async I/O (today each task is an OS thread); measured conformance (h2spec, HTTP/1.1 tests); own tests for `red` and `web` (`red` has 0 assertions today). |
| **Distance** | Long for servers: it depends on the language's async model (§6). Medium for clients. |

### Databases

| | |
|---|---|
| **Best in Rust** | `sqlx` (compile-time checked queries), `tokio-postgres`, `rusqlite`, `diesel` |
| **Best in C++** | libpqxx, SQLiteCpp, Boost.MySQL, redis-plus-plus |
| **We have** | `sqlite` (system library), native `postgres` and `mysql` (no libpq or libmysqlclient), `redis`/`memoria_rapida`, `cofre` (single-file ACID), `archivo_kv` (LSM), `analitica`, `mapeador`, `ligero`, `modelo_db`, `columnas` (Parquet and Arrow). |
| **Missing** | CI tests against real servers (`postgres` and `mysql` have 0 assertions); connection pooling and async use; compile-time checked queries. |
| **Distance** | Medium. Test against real servers first, then measure. |

### Text and Unicode

| | |
|---|---|
| **Best in Rust** | ICU4X, `unicode-normalization`, `unicode-segmentation` |
| **Best in C++** | ICU |
| **We have** | `unicode` (NFC/NFD, graphemes, case folding, width, per-language collation), `grafia` (OpenType shaping), `buscador`, `fichas`, `idiomas`, `marcado`. |
| **Missing** | Passing the official Unicode files (`NormalizationTest.txt`, `GraphemeBreakTest.txt`, `WordBreakTest.txt`); CLDR data for per-country formats. |
| **Distance** | Short for correctness (the official tests exist), medium for locale data. |

### Collections

| | |
|---|---|
| **Best in Rust** | `std::collections` (`HashMap` on hashbrown/SwissTable, `BTreeMap`, `VecDeque`), `indexmap` |
| **Best in C++** | STL, Abseil (`flat_hash_map`), Boost.Unordered |
| **We have** | `lista`, `mapa`, `colecciones` (queue, stack, set and heap built on maps; 6 assertions), `algoritmos`, `caja` (LRU), `grafos`. |
| **Missing** | Collections with checked generics, compact and unboxed per element; an ordered map; non-copying iterators. |
| **Distance** | Long, and almost all of it depends on 6.29 (ownership, no GC) and bounded generics. |

### Dates

| | |
|---|---|
| **Best in Rust** | `jiff` (time zones, RFC 9557), `chrono`, `time` |
| **Best in C++** | C++20 `std::chrono` (calendar and zones) |
| **We have** | `fecha` (10 functions, no zones), `agenda` (real zones from TZif, missing and repeated hours, DST-aware cron), `reloj`. Note: `docs/BRECHAS.md` says "time zones ❌" although `agenda` already has them; it needs fixing. |
| **Missing** | Date types in the core (instant, zoned date-time, duration); RFC 3339 and RFC 9557; calendar arithmetic; tests against every zone in the IANA database. |
| **Distance** | Short to medium. |

### Compression

| | |
|---|---|
| **Best in Rust** | `zstd`, `flate2` with `zlib-rs`, `lz4_flex` |
| **Best in C++** | zstd, zlib-ng, libdeflate, lz4 |
| **We have** | `compacta`: zstd **decompresses** any frame but **compresses only with RLE and raw blocks** (no real compression); LZ4 and Snappy both ways; gzip over the in-house zlib. `archivador` (safe ZIP and TAR). |
| **Missing** | A real zstd compressor (levels); brotli; xz; measurement on the Silesia corpus (ratio and MB/s). |
| **Distance** | Long for zstd; short for LZ4/gzip if measurements agree. |

### Images

| | |
|---|---|
| **Best in Rust** | `image` with `zune-*`, `fast_image_resize` |
| **Best in C++** | libjpeg-turbo, libspng/libpng, libvips, OpenCV |
| **We have** | `imagen` (full PNG, baseline and progressive JPEG, and more), `formato_web` (lossless WebP), `revelado`, `vision`, `codigo_qr`, `lector` (OCR). |
| **Missing** | AVIF and lossy WebP; PngSuite conformance; measured speed (without SIMD we expect to trail libjpeg-turbo). |
| **Distance** | Long on speed, medium on formats. |

### Regular expressions

| | |
|---|---|
| **Best in Rust** | `regex` (linear time, lazy DFA, `memchr` prefilters) |
| **Best in C++** | RE2 (linear), PCRE2 with JIT, Hyperscan, CTRE (compile time) |
| **We have** | `regex` on a Pike VM: **linear time**, no ReDoS, the same guarantee as Rust's `regex` and RE2. 30 assertions, no official suite. |
| **Missing** | Lazy DFA, one-pass engine, literal prefilters; passing Rust `regex`'s test suite; measuring with rebar (BurntSushi's benchmark, which already covers Rust, RE2, PCRE2 and Hyperscan). |
| **Distance** | Correctness: short. Speed: long (without a DFA or prefilters, a Pike VM is usually several times slower). |

### CLI and terminal

| | |
|---|---|
| **Best in Rust** | `clap`, `ratatui`, `indicatif` |
| **Best in C++** | CLI11, FTXUI |
| **We have** | `orden` (clap-style), `pregunta`, `progreso`, `tinta`, `vitrina`, `terminal` (Ratatui-style). |
| **Missing** | Defining the CLI from a typed struct (what `derive` does in clap); generating shell completions. |
| **Distance** | Short. |

### Async and concurrency

| | |
|---|---|
| **Best in Rust** | Tokio (lightweight work-stealing tasks, epoll/kqueue/IOCP), `rayon` |
| **Best in C++** | Asio with C++20 coroutines, Seastar, oneTBB |
| **We have** | The language's `async`/`await` (each task is an OS thread), `marea` (Tokio-style API on threads), `latido` (poll), `anillo` (io_uring), `enjambre` (rayon-style), `torrente`. |
| **Missing** | Lightweight tasks (many tasks per thread) and a built-in I/O reactor. |
| **Distance** | Long, and almost all of it is the language's (§6). Libraries cannot close it alone. |

## 3. Core and official packages

### Criteria

A module goes into the **core** if it meets all three:

1. The compiler or runtime uses it, or nearly every program does.
2. Its API can be promised stable from 7.0 on (COMPATIBILIDAD.md).
3. It needs no system libraries and no large data.

Everything else becomes an **official package**: versioned separately,
published signed on `pkg.c-forge.org`, and free to ship releases without
waiting for the compiler (as RustCrypto, Tokio or Serde are to Rust).

### Proposal

| Where | What | Count |
|---|---|---:|
| **Core** (`stdlib/` in `cforge`) | `aleatorio`, `algoritmos`, `base64`, `colecciones`, `concurrencia`, `errores`, `fecha`, `agenda` (dates and zones together), `io`, `json`, `lista`, `mapa`, `matematica`, `numero`, `rastreo`, `regex`, `unicode`, `tls` | 18 |
| **`cforge` repo**, outside the stdlib | The compiler's own interop and tools: `puente`, `bindgen`, `java`, `dotnet`, `apple`, `navegador`, `analiza`, `revisar` | 8 |
| **`VemorisSoftware/cforge-cripto`** | Cryptography: `crypto`, `blindaje`, `apreton`, `cadena`, `certifica`, `clave`, `curva`, `federa`, `paseo`, `secretos`, `segundo_factor`, `semilla`, `sobre` | 13 |
| **`VemorisSoftware/cforge-paquetes`** | The other 230, in families: `datos`, `red`, `bd`, `texto`, `async`, `terminal`, `imagenes`, `graficos`, `juegos`, `audio`, `gui`, `ciencia`, `geo`, `documentos`, `sistema`, `web`, `observabilidad`, `seguridad`, `herramientas` | 230 |

Each module's destination is in the last column of
[LIBRERIAS.en.md](LIBRERIAS.en.md).

### How the two repos are laid out

```
cforge-paquetes/
  datos/molde/            cforge.toml, src/, pruebas/, LEEME.md, README.md
  red/web/
  …
  vectores/               official suites (pinned commit)
  comparativa/            benchmarks against Rust and C++ (§4)
  .github/workflows/      CI per family + nightly measurement

cforge-cripto/
  blindaje/  crypto/  …   one package per folder
  vectores/               Wycheproof and NIST (pinned commit)
  medicion/               Wycheproof, dudect and benchmarks vs RustCrypto and OpenSSL
  SECURITY.md             its own security policy
```

`cforge-cripto` has stricter rules: two reviews per PR, no change without
official vectors covering it, private security advisories, and "not
suitable for production" on every package until the external audit.

- **One repo, many packages** (like RustCrypto and Boost): a PR can change
  two related packages at once, and CI runs only what changed.
- **Each package exports both languages from a single file.** The 217
  English aliases stop being separate files.
- **Support levels** for each package: stable, preview or experimental.
- **Nothing breaks:** each C-Forge release ships a pinned version of the
  official packages, so `importar "blindaje"` keeps working offline.
  `cforge pkg` can update a package before the next compiler release.

### Decisions (Dec 20, 2026)

1. **When:** the move finishes before 7.0 (Jun 16, 2027). Each 6.x release
   bundles the official packages, so nothing breaks.
2. **Repos:** cryptography goes in `cforge-cripto`, with its own
   `SECURITY.md`, stricter reviews and "not suitable for production" until
   audited. Everything else goes in `cforge-paquetes`.
3. **`red` and `web`:** become packages once the runtime has the stable
   sockets API (§6, issue 4).

## 4. Measurement method

Each library is compared against **the best of Rust and the best of C++** on
four axes. Everything lives in `cforge-paquetes/comparativa/` and runs with
a single command.

| Axis | How | Example |
|---|---|---|
| **Correctness** | Official suites, pinned by commit: Wycheproof, NIST CAVP/ACVP, JSONTestSuite, Unicode tests, Rust `regex`'s suite, PngSuite, h2spec. Results are published as "passes N of M"; failures are never hidden. | `blindaje`: Wycheproof `aes_gcm_test.json`, `x25519_test.json`… |
| **Speed** | Same task and same input in all three languages. Optimized builds in all three (`--release`, `cargo --release`, `-O3`). 10 runs after warm-up; median and interquartile range; result as a ratio against the best. | JSON: `twitter.json`, `canada.json`, `citm_catalog.json` |
| **Memory** | Peak resident memory (`/usr/bin/time -v` on Linux, `-l` on macOS) and allocation count where possible. | |
| **API** | A fixed rubric per area: coverage, lines for typical tasks, whether misuse is hard (weak keys, reused nonces), error messages. | Crypto: can a nonce be reused by accident? |

**Constant time (crypto):** the dudect method. Two input classes (fixed and
random), millions of interleaved measurements, Welch's t-test; the maximum
|t| is published. No observable leak means |t| < 4.5 after 10 million
measurements, on x86-64 and ARM64. dudect does not prove there is no leak;
only that none was seen.

**Reproducible:** each result records the C-Forge commit, exact Rust and C++
versions (`Cargo.lock`, commit of each C++ library), CPU, OS and power
settings. Runs happen on a fixed machine (the VPS or a dedicated runner),
never on shared runners for published numbers.

**When a library is "better":** only if it passes 100% of the applicable
vectors, is as fast or faster than the best of Rust and of C++ beyond
measurement noise, uses the same or less memory, and its API is no worse on
the rubric. If it wins on one axis and loses on another, it is published as
such: 🟡.

## 5. Priorities

Each phase ends with its measurement table in `docs/`, and nothing is
announced before that.

**Phase 0 (now, without touching the stdlib).** This inventory. Create
`cforge-cripto` and `cforge-paquetes` with their layout and CI. Bring in
the vectors (Wycheproof and NIST). First **baseline**: run Wycheproof and
dudect against the crypto on `main` as it is, and measure it against
RustCrypto and OpenSSL. Measurement only; fixes wait until 6.29 is done.

**Phase 1: cryptography** (vs RustCrypto and OpenSSL).

1. Full Wycheproof and NIST for everything that already exists; fix what
   fails.
2. Constant time with dudect for AES, GHASH, Poly1305, X25519, Ed25519,
   ECDSA, RSA and comparisons; replace whatever leaks.
3. ML-KEM-512/768/1024 (FIPS 203) and ML-DSA-44/65/87 (FIPS 204) with ACVP
   and Wycheproof vectors; then the hybrid X25519MLKEM768 in `blindaje`.
4. Public SHA-3/SHAKE, HPKE, Ed448/X448.
5. Speed, once the language has intrinsics (§6).

The phase's honest goal: **as correct as RustCrypto, with verified constant
time**. Beating OpenSSL on speed is not a goal of this phase.

**Phase 2: JSON** (vs serde and simdjson). 100% of JSONTestSuite; the three
standard nativejson-benchmark files; typed conversion as soon as
compile-time reflection exists; SIMD once integer SIMD exists.

**Phase 3: HTTP** (vs reqwest/hyper and Boost.Beast). Own tests for `red`
and `web`; full HTTP/2; h2spec; client and server measured with `oha` or
`wrk` on the same machine.

**Phase 4: databases.** `postgres` and `mysql` tested in CI against real
servers; connection pooling; measured against `tokio-postgres`/`sqlx` and
libpqxx.

**Phase 5: regex.** Rust `regex`'s suite; rebar; lazy DFA and prefilters.

**Later:** Unicode (official tests), dates, compression (Silesia and a real
zstd compressor), images (PngSuite), CLI, collections and async (these two
depend mostly on the language).

## 6. What to ask the main thread for (issues)

Opened as issues in `cforge` once you approve the plan; none is programmed
from here.

1. **CPU intrinsics:** integer SIMD, AES-NI, PCLMULQDQ, SHA-NI and the ARMv8
   crypto extensions. Without them there is no way to compete on speed with
   OpenSSL, simdjson or `regex`.
2. **Constant-time tooling:** a barrier the optimizer cannot see through
   (like `black_box`), guaranteed branch-free selection, and memory wiping
   the optimizer cannot remove.
3. **Move crypto out of the runtime:** today the primitives live in
   `runtime/cripto.cfv`. For `cripto` to be a package with its own release
   pace, the runtime should keep only what it uses itself.
4. **A stable sockets and I/O API in the runtime,** so `red` and `web` can
   be packages.
5. **Bundled official packages:** each C-Forge release ships a pinned
   version of `cforge-paquetes`, plus workspaces (several packages in one
   repo) in `cforge.toml`.
6. **Exporting under two names** from one module, to remove the 217 alias
   files.
7. **A bytes type** with zero-copy views, checked by the compiler (crypto
   works on `texto` today).
8. **Lightweight tasks and an I/O reactor** for async (already on the
   roadmap as concurrency; this only records that HTTP and databases depend
   on it).

## References

- OpenSSL 3.5 and post-quantum: https://openssl-library.org/post/2025-04-08-openssl-35-final-release
- RustCrypto `ml-kem` and `ml-dsa`: https://docs.rs/ml-kem · https://docs.rs/ml-dsa
- Wycheproof: https://github.com/C2SP/wycheproof
- dudect: https://github.com/oreparaz/dudect
- rebar: https://github.com/BurntSushi/rebar
- JSONTestSuite: https://github.com/nst/JSONTestSuite

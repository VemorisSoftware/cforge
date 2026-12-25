# C-Forge libraries: inventory

[Español](LIBRERIAS.md) · [English](LIBRERIAS.en.md)

Inventory of the **486 files** in `stdlib/` on `main` (6.28.0, Dec 20, 2026): **269 modules with an implementation** and **217 English aliases** (short files that only translate names). 148,346 lines in total (139,888 in implemented modules).

This document is an **inventory**, not a performance measurement. The comparison plan, the core/packages proposal and the measurement method are in [PLAN-LIBRERIAS.en.md](PLAN-LIBRERIAS.en.md).

## Summary

| | Modules |
|---|---:|
| With an implementation | 269 |
| Level A (≥ 30 assertions and official vectors) | 10 |
| Level B (≥ 10 assertions) | 156 |
| Level C (1 to 9 assertions) | 80 |
| Level D (no assertions of their own) | 23 |
| With official vectors (RFC, NIST, FIPS…) in their tests | 56 |
| Loading a system library (`extern`) | 34 |
| Proposed for the core | 18 |
| Proposed to stay in the `cforge` repo (interop and compiler tools) | 8 |
| Proposed for `cforge-cripto` (separate repo; **beta**, 0.x versions, not for production until audited) | 13 |
| Proposed for `cforge-paquetes` | 230 |

> `cforge-cripto`: **Status: beta.** This library is under development, has not been externally audited and is not suitable for production. The API may change. 0.x versions during the beta. This applies to `cforge-cripto` only; C-Forge's own status does not change.

## How it was measured (and its limits)

- **Assertions:** count of `igual(`, `afirmar(`, `distinto(`, `lanza(` calls in `tests/` files that import the module (`prueba_*.cfv` and `tests/cfv/`). It is an automatic count: it says how much is tested, not how well. One assertion with an official vector is worth more than ten with made-up values. If a test file imports several modules, its assertions count for all of them: that is why `json` scores so high.
- **Official vectors:** the test mentions an RFC, NIST, FIPS, Wycheproof or a spec. It does not check that every vector of the standard is used.
- **Doc:** comment lines inside the module (✅ ≥ 15, 🟡 5–14, ❌ < 5). No module has its own documentation page with tested examples yet.
- **Equivalents:** the most used or strongest library in each language for the same job, as of December 2026. "—" = no clear reference.
- **Destination:** decided on Dec 20, 2026 (see PLAN-LIBRERIAS.en.md §3); the move finishes before 7.0.
- **Compression:** `compacta`'s zstd compressor does not really compress yet: it only shrinks runs of a single byte (RLE blocks) and stores everything else uncompressed (raw blocks). LZ4, Snappy and gzip do compress.
- Nothing in this table measures speed, memory or security. **No cryptography module has been audited**, and none should be used in production until it is.


## Scoreboard against Rust

A row counts as **won** only with evidence:
- official vectors or well-known test suites;
- measurement against the equivalent Rust library, built with `--release`,
  on Linux, macOS and Windows;
- its row here.

Today there are only Linux measurements, on a shared 2-core cloud machine. No
row can be marked won until all three platforms are measured. This table is
updated in every PR that changes a number.

"×" is how many times slower C-Forge is than Rust (1.0× = equal; below 1.0× =
C-Forge wins).

🟢 wins · 🟡 tie or close · 🔴 loses · ⚪ not measured · ⏳ waits for a
language feature.

| Area | Row | Rust | Today (measured) | Status |
|---|---|---|---|---|
| Crypto | Measured constant time | RustCrypto + `subtle` | `cforge-cripto` harness null test: max \|t\| 2.90 over 9 runs (6.28.3); HMAC 1.10 and secp256k1 1.48 (6.28.2). Re-run everything with the main chat's corrected harness | 🟡 |
| | Constant time by type | `subtle` | None | ⏳ #236 |
| | Secret wiping | `zeroize` | Manual: `borrar_texto(t)` wipes an owned text in place and the runtime wipes its temporaries on release; GC copies are not wiped, and `cforge-cripto` does not call `borrar_texto` yet | 🔴 ⏳ 6.30 / #236 |
| | Misuse-resistant API | ring, RustCrypto | Unauthenticated CBC in the normal API; reusable nonces | 🔴 public API change: Javier decides |
| | SHA-256 / ChaCha20-Poly1305 | `sha2`, `chacha20poly1305` | 125× / 143× (6.28.1) | 🔴 |
| | ML-KEM vectors / speed | `ml-kem` 0.2.3 | 34,624 of 34,624 / 116–172× | 🟡 / 🔴 |
| | ML-DSA vectors / speed | `ml-dsa` 0.1.3 | 1,753 of 1,753 with `sha2/` (`cforge-cripto` PR #8) / 111–314× | 🟡 / 🔴 |
| | Classic Wycheproof | RustCrypto | 7,097 vectors, 0 failures, 358 unsupported (6.28.3) | 🟡 |
| | Differential fuzzing, TLS 1.3 | rustls | Not measured | ⚪ |
| | External audit | RustCrypto (partly), rustls | None | 🔴 |
| Serialization | JSON, standard files | `serde_json` | twitter 2.6×, citm 5.4×, canada 212× (6.28.1) | 🔴 |
| | JSON, dynamic code | `serde_json` | 408 ms vs 375–451 ms (6.25, `BRECHAS.md`) | 🟡 |
| | JSON correctness | `serde_json` | JSONTestSuite 277 of 283 | 🟡 |
| | derive | `serde` | None | ⏳ 6.34 |
| Network | HTTP client | `reqwest` | Safe limits since 6.28.3; HTTP/1.1 only; speed not measured | ⚪ |
| | Web server | `hyper`/`axum` | Single-threaded; a slow connection holds it up to ~30 s | 🔴 ⏳ 6.34 |
| | HTTP/2, WebSocket | `hyper`, `tungstenite` | No HTTP/2 server; Autobahn not run | 🔴 / ⚪ |
| Databases | Compile-time checked queries | `sqlx` | None | 🔴 |
| | MySQL and Redis protocols | `mysql_async`, `redis` | 2 advisories fixed in 6.28.3; no continuous fuzzing | 🟡 |
| Regex | Speed (5 rebar patterns) / correctness | `regex` | 186×–6,276× / 179 of 484 | 🔴 |
| Dates | Time zones | `jiff`, `chrono-tz` | System TZif in `agenda`; `fecha` without zones | 🟡 |
| Compression | gzip compress / decompress | `flate2` | 1.2–1.7× / 246–621× | 🟡 / 🔴 |
| Unicode | Normalization / graphemes | `unicode-normalization`, `unicode-segmentation` | 16,482 of 20,171 / 641 of 853 | 🔴 |
| Media | Image, audio, physics | `image`, `rodio`, `rapier` | Not measured | ⚪ |
| Quality | Per-module coverage | `cargo llvm-cov` | Not measured | ⚪ |

**Today: 0 rows won.** The closest are ML-KEM vectors, JSON in dynamic code
and gzip compression. Targets and "what makes us better" are in the Spanish
table.

## Cryptography

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `apreton` / `noise_protocol` | Noise Protocol | 267 | 14 | — | ✅ | — | B | snow | noise-c | `cforge-cripto/apreton` |
| `blindaje` / `rustls` | In-house TLS 1.3 (client and server) | 1940 | 17 | — | ✅ | libc | B | rustls | OpenSSL, BoringSSL | `cforge-cripto/blindaje` |
| `cadena` / `evm` | Ethereum/EVM: Keccak, RLP, transactions | 671 | 21 | — | ✅ | — | B | alloy, ethers | — | `cforge-cripto/cadena` |
| `certifica` / `acme` | ACME certificates (RFC 8555) | 552 | 9 | yes | ✅ | — | C | instant-acme | — | `cforge-cripto/certifica` |
| `clave` / `password` | Password hashing (bcrypt, scrypt, PBKDF2) | 587 | 14 | yes | ✅ | — | B | password-hash, bcrypt, scrypt | libsodium | `cforge-cripto/clave` |
| `crypto` | Safe-by-default crypto API | 194 | 67 | yes | ✅ | — | A | RustCrypto, ring | libsodium, OpenSSL | `cforge-cripto/crypto` |
| `curva` / `secp256k1` | secp256k1 (ECDSA and Schnorr) | 604 | 16 | yes | ✅ | — | B | k256, secp256k1 | libsecp256k1 | `cforge-cripto/curva` |
| `federa` / `oidc` | OAuth 2.0 and OpenID Connect | 475 | 21 | — | ✅ | — | B | oauth2, openidconnect | — | `cforge-cripto/federa` |
| `paseo` / `paseto` | PASETO v4.public tokens | 167 | 11 | yes | ✅ | — | B | pasetors, rusty_paseto | libpaseto | `cforge-cripto/paseo` |
| `secretos` / `secrets` | Encrypted secrets in the repo | 149 | 13 | — | ✅ | — | B | age | — | `cforge-cripto/secretos` |
| `segundo_factor` / `totp` | TOTP and HOTP | 143 | 17 | yes | ✅ | — | B | totp-rs | — | `cforge-cripto/segundo_factor` |
| `semilla` / `hdwallet` | BIP-39 and BIP-32 | 533 | 20 | — | ✅ | — | B | bip39, bitcoin | libwally | `cforge-cripto/semilla` |
| `sobre` / `envelope` | Public-key file encryption | 206 | 12 | yes | ✅ | — | B | age | libsodium (sealed boxes) | `cforge-cripto/sobre` |
| `tls` | Enable HTTPS (system OpenSSL) | 25 | 0 | — | ✅ | libc | D | native-tls | OpenSSL | **core** |

## Published security advisories

GitHub advisories already public that affect modules in this inventory. The
rest stay in draft until they have a CVE. Upgrading to a fixed version is
enough.

| Advisory | Module | Severity | Fixed in |
|---|---|---|---|
| [GHSA-fw8p-vc7h-mg6f](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-fw8p-vc7h-mg6f) | `mysql` | Medium | 6.28.3 and 6.27.3 |
| [GHSA-rp8v-gm6q-4pgx](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-rp8v-gm6q-4pgx) | `web` | Medium | 6.28.3 and 6.27.3 |
| [GHSA-7gp7-v38x-gpqm](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-7gp7-v38x-gpqm) | `red` | Low | 6.28.3 and 6.27.3 |
| [GHSA-6m79-jxwf-hfvp](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-6m79-jxwf-hfvp) | `blindaje` (RSA-PSS) | Low | 6.28.3 and 6.27.3 |
| [GHSA-7c4f-cw6f-84xx](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-7c4f-cw6f-84xx) | `blindaje` (ECDSA, DER) | Low | 6.28.2 and 6.27.2 |
| [GHSA-3wwg-qg7x-p7v7](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-3wwg-qg7x-p7v7) | `crypto` (HMAC-SHA256) | Low | 6.28.2 and 6.27.2 |

## JSON and serialization

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `ajustes` / `config` | TOML 1.0 and YAML 1.2 config | 1556 | 17 | — | ✅ | — | B | toml, serde_yaml | toml++, yaml-cpp | `datos/ajustes` |
| `calco` / `mapper` | Struct-to-struct mapping | 152 | 12 | — | ✅ | — | B | — | — | `datos/calco` |
| `csv` | CSV RFC 4180 | 136 | 33 | — | ✅ | — | B | csv | rapidcsv, fast-cpp-csv-parser | `datos/csv` |
| `esquema` / `schema` | Schema validation | 143 | 37 | — | ✅ | — | B | jsonschema, garde | valijson | `datos/esquema` |
| `formatos` / `dataformat` | JSON, XML, CSV and YAML in one API | 1022 | 30 | yes | ✅ | — | A | serde + formatos | — | `datos/formatos` |
| `infra` / `hcl` | HCL-style config language | 292 | 11 | — | ✅ | — | B | hcl-rs | — | `datos/infra` |
| `json` | JSON: parse and serialize | 42 | 387 | yes | 🟡 | — | A | serde_json | nlohmann/json, simdjson, RapidJSON | **core** |
| `llamada` / `protobuf` | Protocol Buffers and gRPC | 780 | 13 | — | ✅ | — | B | prost, tonic | protobuf, gRPC C++ | `datos/llamada` |
| `mensaje_bancario` / `iso8583` | ISO 8583 messages | 213 | 12 | — | ✅ | — | B | iso8583_rs | — | `datos/mensaje_bancario` |
| `molde` / `serde` | Schema-driven serialization (Serde-style) | 538 | 47 | — | ✅ | — | B | serde | Boost.Serialization, cereal, Glaze | `datos/molde` |
| `paquete_bin` / `msgpack` | MessagePack | 211 | 31 | yes | ✅ | — | A | rmp-serde | msgpack-c | `datos/paquete_bin` |
| `rayo_json` / `simdjson` | Fast on-demand JSON | 659 | 8 | — | ✅ | — | C | simd-json, sonic-rs | simdjson | `datos/rayo_json` |
| `regla` / `validator` | Fluent validation | 168 | 11 | — | ✅ | — | B | validator, garde | — | `datos/regla` |
| `sin_copia` / `flatbuffers` | Zero-copy serialization (FlatBuffers) | 786 | 20 | — | ✅ | — | B | flatbuffers, rkyv | FlatBuffers, Cap'n Proto | `datos/sin_copia` |
| `xml` | Safe XML | 252 | 46 | yes | ✅ | — | A | quick-xml, roxmltree | pugixml, libxml2 | `datos/xml` |

## HTTP and web server

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `api_rapida` / `fastapi` | HTTP APIs with validation and OpenAPI | 401 | 12 | — | ✅ | — | B | poem-openapi, utoipa | — | `red/api_rapida` |
| `cartero` / `httpclient` | HTTP client with interceptors | 401 | 17 | — | ✅ | — | B | reqwest-middleware | cpr | `red/cartero` |
| `casco` / `helmet` | HTTP security headers | 86 | 19 | — | ✅ | — | B | tower-http | — | `red/casco` |
| `contrato` / `openapi` | OpenAPI 3.1 from routes | 180 | 19 | — | ✅ | — | B | utoipa | — | `red/contrato` |
| `extremo` / `trpc` | Shared-type APIs (tRPC) | 419 | 15 | — | ✅ | — | B | rspc | — | `red/extremo` |
| `freno` / `ratelimit` | Rate limiting | 79 | 15 | — | ✅ | — | B | governor | — | `red/freno` |
| `grafo_api` / `graphql` | GraphQL server | 981 | 8 | yes | ✅ | — | C | async-graphql | cppgraphqlgen | `red/grafo_api` |
| `proxy` / `reverseproxy` | Reverse proxy and load balancing | 327 | 17 | — | ✅ | — | B | pingora | Envoy, nginx (C) | `red/proxy` |
| `red` | HTTP/HTTPS and UDP client | 395 | 0 | yes | ✅ | — | D | reqwest, hyper | Boost.Beast, cpr, libcurl | `red/red` |
| `resiste` / `resilience` | Retries and circuit breakers | 61 | 11 | — | ✅ | — | B | backoff, tower | — | `red/resiste` |
| `subida` / `multipart` | Multipart forms | 207 | 21 | yes | ✅ | — | B | multer | — | `red/subida` |
| `transporte` / `libcurl` | URL transfers (HTTP, FTP…) | 578 | 3 | — | ✅ | — | C | curl, reqwest | libcurl | `red/transporte` |
| `web` | HTTP server | 128 | 13 | — | ✅ | — | B | axum, hyper | Boost.Beast, Drogon, Crow | `red/web` |

## Databases

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `analitica` / `duckdb` | DuckDB-style embedded analytical SQL | 2646 | 6 | — | ✅ | — | C | polars-sql, datafusion | DuckDB | `bd/analitica` |
| `archivo_kv` / `kvstore` | On-disk LSM key-value store | 676 | 17 | — | ✅ | libc | B | sled, fjall | RocksDB, LevelDB | `bd/archivo_kv` |
| `cofre` / `embeddb` | Single-file ACID embedded DB | 783 | 16 | — | ✅ | libc | B | redb | LMDB | `bd/cofre` |
| `columnas` / `columnar` | Parquet and Arrow | 1138 | 14 | — | ✅ | — | B | arrow-rs, parquet | Apache Arrow C++ | `bd/columnas` |
| `consulta_archivos` / `sqlfiles` | SQL over CSV and JSON | 795 | 16 | — | ✅ | — | B | datafusion | DuckDB | `bd/consulta_archivos` |
| `db` | Safe CRUD over SQLite | 152 | 14 | — | ✅ | — | B | rusqlite | SQLiteCpp | `bd/db` |
| `ligero` / `dapper` | Micro-ORM | 352 | 18 | — | ✅ | — | B | sqlx | sqlpp11 | `bd/ligero` |
| `mapeador` / `dbmapper` | ORM with migrations | 617 | 25 | — | ✅ | — | B | diesel, sea-orm | ODB | `bd/mapeador` |
| `memoria_rapida` / `redisx` | Redis client with clusters | 879 | 22 | — | ✅ | — | B | redis-rs, fred | redis-plus-plus | `bd/memoria_rapida` |
| `modelo_db` / `orm` | DB schemas in code | 540 | 14 | — | ✅ | — | B | sea-query | sqlpp11 | `bd/modelo_db` |
| `mysql` | Native MySQL/MariaDB client | 281 | 0 | — | ✅ | — | D | mysql_async, sqlx | MySQL Connector/C++, Boost.MySQL | `bd/mysql` |
| `postgres` | Native PostgreSQL client | 243 | 0 | — | ✅ | — | D | tokio-postgres, sqlx | libpqxx | `bd/postgres` |
| `redis` | Redis client (RESP) | 256 | 0 | yes | ✅ | — | D | redis-rs | hiredis, redis-plus-plus | `bd/redis` |
| `sqlite` | SQLite (system library) | 391 | 18 | — | ✅ | libsqlite3 | B | rusqlite | SQLiteCpp | `bd/sqlite` |

## Text

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `base64` | Base64 and simple hashes | 44 | 226 | yes | 🟡 | — | A | base64 | cppcodec | **core** |
| `buscador` / `fulltext` | Full-text search with analyzers | 476 | 18 | — | ✅ | — | B | tantivy | Xapian | `texto/buscador` |
| `fichas` / `tokenizers` | BPE and WordPiece tokenization | 762 | 15 | yes | ✅ | — | B | tokenizers | sentencepiece | `texto/fichas` |
| `grafia` / `shaping` | OpenType shaping | 1102 | 9 | — | ✅ | — | C | rustybuzz | HarfBuzz | `texto/grafia` |
| `gramatica` / `parser` | Parser combinators | 234 | 9 | — | ✅ | — | C | nom, winnow | Boost.Spirit, PEGTL | `texto/gramatica` |
| `hibrida` / `hybrid` | Hybrid text + vector search | 132 | 10 | — | ✅ | — | B | tantivy + hnsw | — | `texto/hibrida` |
| `idiomas` / `i18n` | Internationalization | 133 | 23 | — | ✅ | — | B | fluent, rust-i18n | ICU, Boost.Locale | `texto/idiomas` |
| `indice` / `search` | Inverted text index | 227 | 18 | — | ✅ | — | B | tantivy | Xapian | `texto/indice` |
| `marcado` / `markdown` | Safe Markdown to HTML | 244 | 16 | — | ✅ | — | B | pulldown-cmark, comrak | cmark, md4c | `texto/marcado` |
| `nlp` | Natural language processing | 332 | 37 | — | ✅ | — | B | rust-bert | MITIE | `texto/nlp` |
| `numero` | Number formatting | 353 | 36 | — | ✅ | — | B | num-format | std::format, fmt | **core** |
| `telefono` / `phone` | Phone numbers | 111 | 13 | — | ✅ | — | B | phonenumber | libphonenumber | `texto/telefono` |
| `unicode` / `unicode_en` | Normalization, graphemes, collation | 536 | 24 | — | ✅ | — | B | icu4x, unicode-normalization | ICU | **core** |
| `vecindad` / `vectors` | k-NN vector search | 149 | 16 | — | ✅ | — | B | hnsw_rs, usearch | FAISS, hnswlib | `texto/vecindad` |

## Collections

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `algoritmos` | Algorithms and data structures | 380 | 3 | — | ✅ | — | C | std::collections, itertools | <algorithm> | **core** |
| `caja` / `cache` | Caches and advanced collections | 590 | 23 | — | ✅ | — | B | moka, lru | Boost.MultiIndex | `datos/caja` |
| `colecciones` | Queue, stack, set and heap | 191 | 6 | — | 🟡 | — | C | std::collections | STL | **core** |
| `grafos` / `graph` | Graphs and algorithms | 940 | 24 | — | ✅ | — | B | petgraph | Boost.Graph | `datos/grafos` |
| `lista` | List operations | 185 | 7 | — | ✅ | — | C | Vec, itertools | <vector>, ranges | **core** |
| `mapa` | Map utilities | 116 | 4 | — | ✅ | — | C | HashMap | std::unordered_map | **core** |

## Dates

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `agenda` / `schedule` | Time zones (TZif) and DST-aware cron | 406 | 17 | — | ✅ | — | B | chrono-tz, jiff | std::chrono (C++20), Howard Hinnant date | **core** |
| `fecha` | Basic date and time | 59 | 6 | yes | 🟡 | — | C | chrono, time, jiff | std::chrono | **core** |
| `reloj` / `cron` | Cron expressions | 205 | 25 | — | ✅ | — | B | cron, croner | croncpp | `datos/reloj` |

## Compression

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `archivador` / `archive` | Safe ZIP and TAR | 263 | 33 | yes | ✅ | — | A | zip, tar | libarchive, libzip | `datos/archivador` |
| `compacta` / `compress` | LZ4, Snappy and gzip; zstd does not really compress yet (RLE and raw blocks only) | 1246 | 20 | — | ✅ | — | B | zstd, lz4_flex, snap, flate2 | zstd, lz4, zlib | `datos/compacta` |

## Images

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `codigo_qr` / `qrcode` | QR codes 1–40 | 758 | 20 | — | ✅ | — | B | qrcode | Nayuki QR-Code-generator | `imagenes/codigo_qr` |
| `escaner` / `leptonica` | Scanned documents (Leptonica) | 314 | 4 | — | ✅ | — | C | — | Leptonica | `imagenes/escaner` |
| `formato_web` / `libwebp` | Lossless WebP | 708 | 2 | — | ✅ | — | C | image-webp | libwebp | `imagenes/formato_web` |
| `imagen` | PNG, JPEG, BMP, GIF, QOI | 95 | 23 | — | ✅ | — | B | image | stb_image, libpng, libjpeg-turbo | `imagenes/imagen` |
| `lector` / `tesseract` | Tesseract-style OCR | 541 | 5 | — | ✅ | — | C | ocrs | Tesseract | `imagenes/lector` |
| `revelado` / `vips` | libvips-style image processing | 863 | 2 | — | ✅ | — | C | image, fast_image_resize | libvips, OpenCV | `imagenes/revelado` |
| `vision` / `opencv` | Computer vision | 719 | 4 | — | ✅ | — | C | imageproc | OpenCV | `imagenes/vision` |

## Regex

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `regex` | Regular expressions (Pike VM) | 39 | 30 | — | 🟡 | — | B | regex | RE2, PCRE2, CTRE, Hyperscan | **core** |

## CLI and terminal

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `orden` / `cli` | Command-line arguments | 129 | 18 | — | ✅ | — | B | clap | CLI11, cxxopts, Boost.Program_options | `terminal/orden` |
| `pregunta` / `prompt` | Interactive terminal prompts | 188 | 18 | — | ✅ | — | B | inquire, dialoguer | — | `terminal/pregunta` |
| `progreso` / `progress` | Progress bars | 64 | 5 | — | 🟡 | — | C | indicatif | indicators | `terminal/progreso` |
| `terminal` / `tui` | Ratatui-style terminal UIs | 747 | 20 | — | ✅ | libc | B | ratatui | FTXUI, ncurses | `terminal/terminal` |
| `tinta` / `ink` | ANSI colors | 99 | 11 | — | ✅ | — | B | owo-colors, colored | fmt/color, termcolor | `terminal/tinta` |
| `vitrina` / `rich` | Tables and panels in the terminal | 168 | 10 | — | ✅ | — | B | comfy-table, tabled | tabulate | `terminal/vitrina` |

## Async and concurrency

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `anillo` / `iouring` | Async I/O with io_uring (Linux) | 423 | 6 | — | ✅ | libc | C | io-uring, tokio-uring | liburing, Asio | `async/anillo` |
| `cola` / `queue` | Background job queue | 168 | 17 | — | ✅ | — | B | apalis | — | `async/cola` |
| `concurrencia` | Channels and concurrency | 135 | 16 | — | ✅ | — | B | crossbeam | std::thread, Boost.Fiber | **core** |
| `enjambre` / `parallel` | Data parallelism | 355 | 20 | — | ✅ | — | B | rayon | TBB, std::execution | `async/enjambre` |
| `latido` / `eventloop` | libuv-style event loop | 428 | 11 | — | ✅ | libc | B | mio | libuv, Asio | `async/latido` |
| `marea` / `asyncrt` | Tokio-style concurrency (on threads) | 356 | 21 | — | ✅ | — | B | tokio | Asio, Boost.Asio, cppcoro | `async/marea` |
| `proceso` / `workflow` | Durable workflows | 290 | 14 | yes | ✅ | — | B | temporal-sdk-core | — | `async/proceso` |
| `torrente` / `pipeline` | Netty-style high-traffic networking | 371 | 12 | — | ✅ | — | B | tokio + tower | Seastar, Asio | `async/torrente` |

## Core utilities

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `aleatorio` | Random numbers | 60 | 13 | — | 🟡 | — | B | rand | <random> | **core** |
| `dinero` / `money` | Exact decimal for money | 199 | 24 | — | ✅ | — | B | rust_decimal | Boost.Multiprecision | `datos/dinero` |
| `errores` | Error handling | 151 | 7 | — | ✅ | — | C | anyhow, thiserror | std::expected | **core** |
| `ident` / `ids` | UUID v4/v7, ULID and NanoID | 127 | 19 | yes | ✅ | — | B | uuid, ulid | stduuid, Boost.UUID | `datos/ident` |
| `interruptor` / `flags` | Feature flags | 122 | 13 | — | ✅ | — | B | — | — | `datos/interruptor` |
| `io` | I/O utilities | 95 | 12 | yes | ✅ | — | B | std::io | <fstream>, <filesystem> | **core** |
| `matematica` | Math utilities | 171 | 6 | — | ✅ | — | C | std (f64), num | <cmath> | **core** |
| `rastreo` / `glob` | Directory walking and globs | 215 | 12 | — | ✅ | — | B | walkdir, glob | <filesystem> | **core** |

## Networking and protocols

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `bandeja` / `mailbox` | Read mail (MIME, IMAP, POP3) | 617 | 13 | yes | ✅ | — | B | mail-parser, async-imap | vmime, mimetic | `red/bandeja` |
| `consenso` / `raft` | Raft consensus | 322 | 10 | — | ✅ | — | B | raft-rs, openraft | NuRaft | `red/consenso` |
| `consola_remota` / `libssh2` | SSH 2 client, SFTP and tunnels | 696 | 5 | — | ✅ | — | C | russh, ssh2 | libssh2, libssh | `red/consola_remota` |
| `correo` / `mailer` | Send mail (SMTP, DKIM) | 737 | 16 | yes | ✅ | — | B | lettre | mailio | `red/correo` |
| `descubre` / `discovery` | Discovery with etcd and Consul | 318 | 24 | — | ✅ | — | B | etcd-client | etcd-cpp-apiv3 | `red/descubre` |
| `directo` / `webrtc` | In-house WebRTC | 1526 | 3 | — | ✅ | — | C | webrtc-rs | libwebrtc | `red/directo` |
| `malla` / `libp2p` | libp2p-style P2P | 782 | 6 | — | ✅ | libc | C | rust-libp2p | cpp-libp2p | `red/malla` |
| `objetos` / `s3` | S3 storage | 237 | 12 | — | ✅ | — | B | aws-sdk-s3, object_store | AWS SDK C++, minio-cpp | `red/objetos` |
| `puertos` / `portmap` | UPnP and NAT-PMP | 286 | 18 | yes | ✅ | — | B | igd-next | miniupnpc | `red/puertos` |
| `senal` / `signalr` | SignalR client | 416 | 17 | — | ✅ | — | B | signalrs | SignalR-Client-Cpp | `red/senal` |
| `tunel` / `wireguard` | WireGuard protocol | 562 | 1 | yes | ✅ | — | C | boringtun | wireguard-go (Go) | `red/tunel` |
| `vecinos` / `zeroconf` | mDNS/DNS-SD | 506 | 16 | — | ✅ | — | B | mdns-sd | Avahi, mjansson/mdns | `red/vecinos` |
| `veloz` / `quinn` | In-house QUIC v1 and HTTP/3 | 1263 | 5 | yes | ✅ | — | C | quinn, quiche | MsQuic, ngtcp2 | `red/veloz` |

## Messaging

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `buzon` / `zeromq` | ZeroMQ-compatible messaging | 460 | 13 | — | ✅ | libc | B | zeromq | cppzmq, libzmq | `red/buzon` |
| `colas` / `amqp` | AMQP 0-9-1 client (RabbitMQ) | 701 | 23 | — | ✅ | — | B | lapin | AMQP-CPP | `red/colas` |
| `correo_rapido` / `nats` | NATS client | 418 | 16 | — | ✅ | — | B | async-nats | nats.c | `red/correo_rapido` |
| `flujo` / `kafka` | Kafka protocol | 767 | 4 | — | ✅ | — | C | rdkafka (librdkafka) | librdkafka | `red/flujo` |
| `sensor` / `mqtt` | MQTT 3.1.1/5 | 534 | 12 | — | ✅ | — | B | rumqttc | Paho MQTT C++ | `red/sensor` |

## Observability

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `alerta` / `errors` | Production error reporting | 189 | 16 | — | ✅ | — | B | sentry | sentry-native | `observabilidad/alerta` |
| `bitacora` / `logger` | Leveled text/JSON logs | 73 | 9 | — | ✅ | — | C | log, env_logger | spdlog | `observabilidad/bitacora` |
| `metricas` / `metrics` | Prometheus metrics | 170 | 6 | — | ✅ | — | C | prometheus, metrics | prometheus-cpp | `observabilidad/metricas` |
| `recolector` / `logpipe` | Vector-style log pipeline | 920 | 16 | yes | ✅ | libc | B | vector | fluent-bit (C) | `observabilidad/recolector` |
| `registro` / `logging` | Logging facade | 294 | 17 | — | ✅ | — | B | log, tracing | spdlog | `observabilidad/registro` |
| `traza` / `tracing` | Distributed tracing | 184 | 12 | — | ✅ | — | B | tracing, opentelemetry | opentelemetry-cpp | `observabilidad/traza` |

## Security (non-crypto)

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `antivirus` / `clamav` | ClamAV-style signature scanner | 490 | 2 | — | ✅ | — | C | — | libclamav | `seguridad/antivirus` |
| `auditoria` | Audit trail | 172 | 16 | — | ✅ | — | B | — | — | `seguridad/auditoria` |
| `auth` | Authentication and authorization | 267 | 39 | yes | ✅ | — | A | axum-login | — | `seguridad/auth` |
| `centinela` / `suricata` | Suricata-style intrusion detection | 726 | 14 | — | ✅ | — | B | — | Suricata, Snort | `seguridad/centinela` |
| `cobro` / `payments` | Safe payments (webhook signatures, idempotency) | 160 | 19 | — | ✅ | — | B | async-stripe | — | `seguridad/cobro` |
| `huella` / `yara` | YARA-style rules | 1385 | 5 | — | ✅ | — | C | yara-x | libyara | `seguridad/huella` |
| `permisos` / `rbac` | Access control (RBAC) | 117 | 11 | — | ✅ | — | B | casbin-rs | casbin-cpp | `seguridad/permisos` |
| `sonda` / `libpcap` | Packet capture and analysis | 1192 | 5 | yes | ✅ | libc | C | pcap, etherparse | libpcap, libtins | `seguridad/sonda` |

## Web and browser

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `atributo` / `hypermedia` | HTML-attribute interactivity (htmx) | 389 | 13 | — | ✅ | — | B | — | — | `web/atributo` |
| `cosecha` / `scrape` | HTML parsing and CSS selectors | 501 | 28 | — | ✅ | — | B | scraper, html5ever | Gumbo, lexbor | `web/cosecha` |
| `css` | CSS minify and parse | 259 | 23 | — | ✅ | — | B | lightningcss | — | `web/css` |
| `empaca` / `bundler` | JavaScript bundler | 775 | 14 | — | ✅ | — | B | rolldown, swc | — | `web/empaca` |
| `estilos` / `tailwind` | Tailwind-style utilities | 896 | 22 | — | ✅ | — | B | encre-css | — | `web/estilos` |
| `navegador` | Browser APIs (wasm) | 142 | 0 | — | ✅ | navegador | D | web-sys | Emscripten | repo `cforge` |
| `piloto` / `browser` | Chrome automation via CDP | 469 | 13 | — | ✅ | libc | B | chromiumoxide, headless_chrome | — | `web/piloto` |
| `plantilla` / `template` | Auto-escaping HTML templates | 143 | 16 | — | ✅ | — | B | askama, minijinja | inja, Mustache | `web/plantilla` |
| `recolecta` / `crawler` | Browse sites without a browser | 617 | 16 | yes | ✅ | — | B | reqwest + scraper | — | `web/recolecta` |

## GUI

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `cristal` / `tauri` | Desktop apps with web UI | 403 | 12 | — | ✅ | libc | B | tauri | webview, Electron (C++) | `gui/cristal` |
| `escritorio` / `avalonia` | Desktop apps with XAML | 729 | 12 | — | ✅ | — | B | slint | Qt (QML) | `gui/escritorio` |
| `flex` / `flexbox` | Flexbox layout engine | 272 | 13 | — | ✅ | — | B | taffy | Yoga | `gui/flex` |
| `mini_gui` / `nuklear` | Nuklear-style minimal GUI | 195 | 3 | — | ✅ | — | C | egui | Nuklear | `gui/mini_gui` |
| `nativa` / `iced` | Iced-style reactive GUI | 1210 | 4 | — | ✅ | — | C | iced | Qt | `gui/nativa` |
| `panel` / `imgui` | Immediate-mode GUI | 1139 | 11 | — | ✅ | — | B | egui | Dear ImGui | `gui/panel` |

## Graphics and 3D

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `animacion` / `lottie` | Lottie animation player | 414 | 12 | — | ✅ | — | B | velato | rlottie | `graficos/animacion` |
| `carga3d` / `gltf` | glTF 2.0 models | 654 | 19 | — | ✅ | — | B | gltf | tinygltf | `graficos/carga3d` |
| `fuente` | TrueType fonts | 555 | 0 | — | ✅ | — | D | ttf-parser, fontdue | FreeType, stb_truetype | `graficos/fuente` |
| `gl` | OpenGL 3D engine | 318 | 0 | yes | ✅ | — | D | glow, glium | OpenGL + GLFW | `graficos/gl` |
| `gpu` / `wgpu` | wgpu-style GPU API (software backend) | 770 | 3 | yes | ✅ | — | C | wgpu | Dawn, bgfx | `graficos/gpu` |
| `grafica` / `chart` | SVG charts | 300 | 13 | — | ✅ | — | B | plotters | matplot++ | `graficos/grafica` |
| `graficos` | Software 2D/3D graphics | 473 | 0 | yes | ✅ | — | D | tiny-skia | — | `graficos/graficos` |
| `importa3d` / `meshio` | 3D model import/export | 720 | 13 | — | ✅ | — | B | tobj, gltf | Assimp | `graficos/importa3d` |
| `manipulador` / `gizmo3d` | 3D editor gizmos | 642 | 3 | yes | ✅ | — | C | transform-gizmo | ImGuizmo | `graficos/manipulador` |
| `modelo` | 3D meshes and OBJ | 273 | 16 | yes | ✅ | — | B | tobj | tinyobjloader | `graficos/modelo` |
| `optimalla` / `meshopt` | Mesh optimization and LOD | 655 | 16 | — | ✅ | — | B | meshopt | meshoptimizer | `graficos/optimalla` |
| `pizarra` / `canvasobjects` | Interactive object canvas | 619 | 19 | — | ✅ | — | B | — | — | `graficos/pizarra` |
| `ruido` / `noise` | Procedural noise | 246 | 15 | yes | ✅ | — | B | noise | FastNoiseLite | `graficos/ruido` |
| `sdl` | SDL2 bindings | 176 | 14 | — | ✅ | — | B | sdl2 | SDL2 | `graficos/sdl` |
| `sombreador` / `shader` | WGSL shader translator | 3014 | 3 | — | ✅ | — | C | naga | Tint, SPIRV-Cross | `graficos/sombreador` |
| `textura` / `texcompress` | GPU texture compression | 762 | 12 | — | ✅ | — | B | basis-universal | Basis Universal | `graficos/textura` |
| `trazo` / `vello` | Vello-style vector graphics | 1086 | 6 | — | ✅ | — | C | vello | Skia, Blend2D | `graficos/trazo` |
| `vector` / `vectorgfx` | Cairo-style vector graphics | 1127 | 25 | yes | ✅ | — | B | tiny-skia, resvg | Cairo, Skia | `graficos/vector` |

## Games

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `assets` | Game asset management | 244 | 21 | — | ✅ | — | B | bevy_asset | — | `juegos/assets` |
| `colision` | Game collision | 302 | 0 | yes | 🟡 | — | D | parry | Box2D | `juegos/colision` |
| `determinista` / `fixedphysics` | Fixed-point 2D physics | 659 | 8 | yes | ✅ | — | C | fixed + rapier (enhanced-determinism) | — | `juegos/determinista` |
| `dialogo` / `dialogue` | Interactive narrative | 222 | 13 | — | ✅ | — | B | yarnspinner | ink (C#) | `juegos/dialogo` |
| `elenco` / `ecs` | Entity-Component-System | 145 | 16 | — | ✅ | — | B | bevy_ecs, hecs | EnTT, flecs | `juegos/elenco` |
| `entidades` / `entities` | High-performance ECS | 364 | 13 | — | ✅ | — | B | hecs | EnTT | `juegos/entidades` |
| `esqueleto` / `skeleton2d` | 2D skeletal animation (Spine) | 1223 | 6 | — | ✅ | — | C | rusty_spine | spine-cpp | `juegos/esqueleto` |
| `fisica2d` | 2D rigid-body physics | 846 | 4 | yes | ✅ | — | C | rapier2d | Box2D | `juegos/fisica2d` |
| `fisica3d` | Basic 3D physics | 620 | 4 | yes | ✅ | — | C | rapier3d | Bullet | `juegos/fisica3d` |
| `input` | Game input | 265 | 0 | yes | ✅ | — | D | gilrs, winit | SDL, GLFW | `juegos/input` |
| `juego` | 2D game engine | 476 | 0 | — | ✅ | SDL2 | D | macroquad, bevy | raylib, SFML | `juegos/juego` |
| `mosaico` / `tilemap` | Tile maps | 213 | 15 | — | ✅ | — | B | tiled | tmxlite | `juegos/mosaico` |
| `multitud` / `crowd` | Crowd simulation | 260 | 7 | — | ✅ | — | C | — | RVO2 | `juegos/multitud` |
| `navegacion` / `navmesh` | Pathfinding (A*, navmesh) | 616 | 13 | — | ✅ | — | B | pathfinding | Recast/Detour | `juegos/navegacion` |
| `nodos` / `scenetree` | Scene tree with signals | 480 | 20 | — | ✅ | — | B | bevy_hierarchy | Godot (C++) | `juegos/nodos` |
| `particulas` | Particle system | 289 | 0 | yes | ✅ | — | D | bevy_hanabi | — | `juegos/particulas` |
| `solido` / `jolt` | Jolt-style 3D physics | 1224 | 16 | — | ✅ | — | B | rapier3d | Jolt Physics | `juegos/solido` |

## Audio

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `audio` | Game audio | 417 | 37 | — | ✅ | SDL2 | B | rodio, kira | miniaudio, SDL_mixer | `audio/audio` |
| `espacial` / `audio3d` | OpenAL-style 3D audio | 377 | 10 | — | ✅ | — | B | kira | OpenAL Soft | `audio/espacial` |
| `estudio` / `portaudio` | Real-time audio I/O | 486 | 9 | — | ✅ | — | C | cpal | PortAudio, RtAudio | `audio/estudio` |
| `mezcla` / `mixer` | FLAC and track mixing | 1104 | 39 | — | ✅ | — | B | claxon, symphonia | libFLAC | `audio/mezcla` |
| `mezcla_mp3` / `mp3` | MP3 decoder | 1210 | 0 | — | ✅ | — | D | symphonia, minimp3 | minimp3, mpg123 | `audio/mezcla_mp3` |
| `mezcla_vorbis` / `vorbis` | Ogg Vorbis decoder | 1193 | 0 | — | ✅ | — | D | lewton, symphonia | libvorbis, stb_vorbis | `audio/mezcla_vorbis` |
| `tuberia` / `gstreamer` | Multimedia pipelines | 522 | 8 | — | ✅ | — | C | gstreamer-rs | GStreamer | `audio/tuberia` |
| `voz_activa` / `vad` | Voice activity detection | 755 | 7 | — | ✅ | — | C | webrtc-vad | WebRTC VAD | `audio/voz_activa` |

## Science, ML and numerics

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `algebra` / `linalg` | Eigen-style dense linear algebra | 885 | 6 | — | ✅ | — | C | nalgebra | Eigen | `ciencia/algebra` |
| `aprende` / `ml` | Classic machine learning | 421 | 20 | — | ✅ | — | B | linfa, smartcore | mlpack | `ciencia/aprende` |
| `astro` / `astronomy` | Practical astronomy | 150 | 9 | — | ✅ | — | C | astro | libnova | `ciencia/astro` |
| `blas` / `openblas` | BLAS and LAPACK | 738 | 9 | — | ✅ | — | C | ndarray-linalg, faer | OpenBLAS, Eigen | `ciencia/blas` |
| `cerebro` / `onnxruntime` | ONNX inference | 1128 | 4 | — | ✅ | — | C | ort, tract | ONNX Runtime | `ciencia/cerebro` |
| `ciencia` / `science` | Optimization and interpolation | 354 | 2 | — | ✅ | — | C | argmin | NLopt, Boost.Math | `ciencia/ciencia` |
| `cientifica` / `gsl` | Special functions and ODEs | 901 | 6 | yes | ✅ | — | C | statrs, ode_solvers | GSL, Boost.Math | `ciencia/cientifica` |
| `cuaternion` / `quaternion` | 3D rotations | 446 | 1 | yes | ✅ | — | C | glam, nalgebra | GLM, Eigen | `ciencia/cuaternion` |
| `derivados` / `quant` | Quant finance (options) | 226 | 4 | — | ✅ | — | C | RustQuant | QuantLib | `ciencia/derivados` |
| `estadistica` / `stats` | Statistical tests and distributions | 287 | 8 | — | ✅ | — | C | statrs | Boost.Math | `ciencia/estadistica` |
| `fourier` / `fft` | Any-length FFT | 216 | 4 | yes | ✅ | — | C | rustfft | FFTW, pocketfft | `ciencia/fourier` |
| `genoma` / `bio` | Bioinformatics (FASTA/FASTQ) | 309 | 19 | — | ✅ | — | B | rust-bio | SeqAn | `ciencia/genoma` |
| `gradiente` / `autograd` | Autodiff and small nets | 281 | 8 | — | ✅ | — | C | burn, candle | LibTorch | `ciencia/gradiente` |
| `indicadores` / `ta` | Technical analysis (SMA, RSI…) | 264 | 11 | — | ✅ | — | B | ta | TA-Lib | `ciencia/indicadores` |
| `matriz` / `ndarray` | N-dimensional arrays | 344 | 27 | — | ✅ | — | B | ndarray | xtensor, mdspan | `ciencia/matriz` |
| `molecula` / `rdkit` | Chemistry with SMILES | 1009 | 4 | — | ✅ | — | C | purr | RDKit | `ciencia/molecula` |
| `numerica` / `numeric` | Statistics and numerics | 291 | 15 | yes | ✅ | — | B | statrs | Boost.Math | `ciencia/numerica` |
| `oido` / `whispercpp` | Whisper-style speech-to-text | 669 | 7 | yes | ✅ | — | C | whisper-rs, candle | whisper.cpp | `ciencia/oido` |
| `oraculo` / `llamacpp` | LLaMA models in GGUF | 488 | 3 | — | ✅ | — | C | candle, llama-cpp-rs | llama.cpp | `ciencia/oraculo` |
| `planilla` / `pivot` | Tabular analysis (pivots) | 410 | 21 | — | ✅ | — | B | polars | — | `ciencia/planilla` |
| `robotica` / `mujoco` | Rigid-body dynamics | 565 | 7 | — | ✅ | — | C | rapier | MuJoCo | `ciencia/robotica` |
| `simbolo` / `symbolic` | Symbolic math | 503 | 16 | — | ✅ | — | B | symbolica | SymEngine, GiNaC | `ciencia/simbolo` |
| `tabla` / `dataframe` | DataFrames | 357 | 45 | — | ✅ | — | B | polars | DataFrame (hosseinmoein) | `ciencia/tabla` |
| `vela` / `trees` | Decision trees and forests | 368 | 13 | — | ✅ | — | B | linfa-trees, smartcore | XGBoost, LightGBM | `ciencia/vela` |

## Geospatial

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `geometria` / `geo` | Distances and geography | 283 | 11 | — | ✅ | — | B | geo | Boost.Geometry | `geo/geometria` |
| `malla_geo` / `geometry2d` | Computational geometry (triangulation) | 412 | 18 | — | ✅ | — | B | spade, geo | CGAL | `geo/malla_geo` |
| `panal` / `hexgrid` | H3 hexagonal index | 367 | 23 | — | ✅ | — | B | h3o | h3 (C) | `geo/panal` |
| `proyeccion` / `proj` | Map projections | 565 | 8 | — | ✅ | — | C | proj4rs | PROJ | `geo/proyeccion` |
| `territorio` / `gdal` | Vector geospatial data | 941 | 4 | — | ✅ | — | C | geozero, gdal | GDAL/OGR | `geo/territorio` |

## Documents

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `composicion` / `typeset` | PDF typesetting | 541 | 8 | — | ✅ | — | C | typst | — | `documentos/composicion` |
| `conversor` / `docconvert` | Document format conversion | 1529 | 25 | — | ✅ | — | B | — | pandoc (Haskell) | `documentos/conversor` |
| `documento` / `pdf` | Create PDF | 856 | 17 | — | ✅ | — | B | printpdf, lopdf | PoDoFo, libharu | `documentos/documento` |
| `hoja` / `xlsx` | Create .xlsx | 152 | 10 | — | ✅ | — | B | rust_xlsxwriter | libxlsxwriter, OpenXLSX | `documentos/hoja` |
| `lee_excel` / `read_xlsx` | Read .xlsx | 191 | 10 | — | ✅ | — | B | calamine | OpenXLSX | `documentos/lee_excel` |

## System and hardware

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `bus` / `dbus` | D-Bus (Linux) | 891 | 21 | yes | ✅ | libc | B | zbus | sdbus-c++ | `sistema/bus` |
| `contenedor` / `docker` | Docker/Podman control | 678 | 18 | yes | ✅ | libc | B | bollard | — | `sistema/contenedor` |
| `mando` / `hidapi` | USB HID devices | 442 | 2 | — | ✅ | libc | C | hidapi | hidapi | `sistema/mando` |
| `nucleo` / `ebpf` | eBPF virtual machine | 1208 | 5 | — | ✅ | — | C | rbpf, aya | ubpf, libbpf | `sistema/nucleo` |
| `orquesta` / `kubernetes` | Kubernetes client | 313 | 24 | yes | ✅ | — | B | kube-rs | kubernetes-client/c | `sistema/orquesta` |
| `pines` / `gpio` | GPIO, I2C, SPI and PWM | 972 | 8 | — | ✅ | libc | C | rppal, linux-embedded-hal | libgpiod, WiringPi | `sistema/pines` |
| `serie` / `serialport` | Serial ports | 520 | 34 | yes | ✅ | libc | A | serialport | Boost.Asio serial_port | `sistema/serie` |
| `sistema` / `sysinfo` | System information | 504 | 36 | yes | ✅ | libc | A | sysinfo | — | `sistema/sistema` |
| `teclado` / `input_sim` | Keyboard and mouse simulation | 545 | 2 | — | ✅ | ApplicationServices, libX11-xcb.so.1, li | C | enigo | — | `sistema/teclado` |
| `usb` / `libusb` | Low-level USB | 367 | 3 | yes | ✅ | libc | C | rusb, nusb | libusb | `sistema/usb` |
| `ventanas_api` / `windows` | Native Windows APIs | 872 | 19 | yes | ✅ | advapi32, kernel32, ntdll, ole32, shell3 | B | windows | Win32 SDK | `sistema/ventanas_api` |
| `vigia` / `notify` | File watching | 301 | 9 | — | ✅ | libc | C | notify | efsw | `sistema/vigia` |

## Interop

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `apple` | Objective-C bridge (macOS/iOS) | 110 | 0 | — | ✅ | Foundation, libobjc.A.dylib | D | objc2 | Objective-C++ | repo `cforge` |
| `bindgen` | C header to C-Forge module | 679 | 0 | — | ✅ | C, npm:paquete | D | bindgen | SWIG | repo `cforge` |
| `dotnet` | C#/.NET from C-Forge | 31 | 0 | — | ✅ | libc | D | netcorehost | nethost | repo `cforge` |
| `huesped` / `wasm` | Embedded WebAssembly runtime | 1597 | 9 | — | ✅ | — | C | wasmtime | wasm3, WAMR | `herramientas/huesped` |
| `java` | Java (embedded JVM) | 21 | 0 | — | ✅ | libc | D | jni | JNI | repo `cforge` |
| `lua` | Embedded Lua (Lua C API) | 306 | 0 | — | ✅ | libc | D | mlua | sol2 | `herramientas/lua` |
| `puente` | Use C++ and Rust libraries | 1793 | 0 | — | ✅ | C | D | cxx, autocxx | — | repo `cforge` |
| `wasi` | WASI for the wasm interpreter | 199 | 0 | — | ✅ | — | D | wasmtime-wasi | WAMR | `herramientas/wasi` |

## Developer tools

| Module | Purpose | Lines | Assertions | Official | Doc | Uses from the system | Level | Rust | C++ | Destination |
|---|---|---:|---:|:---:|:---:|---|:---:|---|---|---|
| `analiza` / `code_analysis` | Compiler-as-a-service for C-Forge code | 1207 | 8 | — | ✅ | — | C | rust-analyzer (ra_ap) | libclang | repo `cforge` |
| `cronometro` / `bench` | Statistical micro-benchmarks | 93 | 9 | — | ✅ | — | C | criterion | Google Benchmark | `herramientas/cronometro` |
| `depura` / `dap` | Debug Adapter Protocol client | 396 | 14 | — | ✅ | — | B | dap | — | `herramientas/depura` |
| `desarma` / `capstone` | x86-64/ARM64 assembler and disassembler | 2185 | 9 | — | ✅ | — | C | iced-x86, yaxpeax | Capstone, Keystone | `herramientas/desarma` |
| `diagnostico` / `diagnostics` | Pretty diagnostics | 165 | 8 | — | ✅ | — | C | ariadne, miette | — | `herramientas/diagnostico` |
| `emulador` / `unicorn` | x86-64/ARM64 CPU emulator | 1228 | 7 | — | ✅ | — | C | unicorn-engine | Unicorn | `herramientas/emulador` |
| `ensayo` / `vitest` | Tests with mocks and snapshots | 491 | 16 | — | ✅ | — | B | insta, mockall | GoogleTest | `herramientas/ensayo` |
| `entorno` / `testcontainers` | Real services in tests | 286 | 12 | — | ✅ | — | B | testcontainers | — | `herramientas/entorno` |
| `ficticio` / `faker` | Reproducible fake data | 173 | 17 | — | ✅ | — | B | fake | — | `herramientas/ficticio` |
| `historia` / `libgit2` | Native Git repositories | 767 | 4 | — | ✅ | — | C | gix (gitoxide) | libgit2 | `herramientas/historia` |
| `intermedio` / `ssa_ir` | SSA IR and optimizations | 1204 | 4 | — | ✅ | — | C | cranelift | LLVM | `herramientas/intermedio` |
| `jit` / `jit_asm` | Runtime machine code | 798 | 3 | — | ✅ | libc | C | dynasmrt, cranelift-jit | AsmJit, Xbyak | `herramientas/jit` |
| `revisar` | C-Forge linter | 473 | 0 | — | ✅ | — | D | clippy | clang-tidy | repo `cforge` |
| `sintaxis` / `treesitter` | tree-sitter-style syntax trees | 1715 | 1 | — | ✅ | — | C | tree-sitter | tree-sitter (C) | `herramientas/sintaxis` |

## English aliases

Each alias re-exports a module with English names. The proposal is that, in packages, each module exports both languages from a single file, and these files go away (see PLAN-LIBRERIAS.en.md §3).

| Module | Alias |
|---|---|
| `agenda` | `schedule` |
| `ajustes` | `config` |
| `alerta` | `errors` |
| `algebra` | `linalg` |
| `analitica` | `duckdb` |
| `analiza` | `code_analysis` |
| `anillo` | `iouring` |
| `animacion` | `lottie` |
| `antivirus` | `clamav` |
| `api_rapida` | `fastapi` |
| `aprende` | `ml` |
| `apreton` | `noise_protocol` |
| `archivador` | `archive` |
| `archivo_kv` | `kvstore` |
| `astro` | `astronomy` |
| `atributo` | `hypermedia` |
| `bandeja` | `mailbox` |
| `bitacora` | `logger` |
| `blas` | `openblas` |
| `blindaje` | `rustls` |
| `bus` | `dbus` |
| `buscador` | `fulltext` |
| `buzon` | `zeromq` |
| `cadena` | `evm` |
| `caja` | `cache` |
| `calco` | `mapper` |
| `carga3d` | `gltf` |
| `cartero` | `httpclient` |
| `casco` | `helmet` |
| `centinela` | `suricata` |
| `cerebro` | `onnxruntime` |
| `certifica` | `acme` |
| `ciencia` | `science` |
| `cientifica` | `gsl` |
| `clave` | `password` |
| `cobro` | `payments` |
| `codigo_qr` | `qrcode` |
| `cofre` | `embeddb` |
| `cola` | `queue` |
| `colas` | `amqp` |
| `columnas` | `columnar` |
| `compacta` | `compress` |
| `composicion` | `typeset` |
| `consenso` | `raft` |
| `consola_remota` | `libssh2` |
| `consulta_archivos` | `sqlfiles` |
| `contenedor` | `docker` |
| `contrato` | `openapi` |
| `conversor` | `docconvert` |
| `correo` | `mailer` |
| `correo_rapido` | `nats` |
| `cosecha` | `scrape` |
| `cristal` | `tauri` |
| `cronometro` | `bench` |
| `cuaternion` | `quaternion` |
| `curva` | `secp256k1` |
| `depura` | `dap` |
| `derivados` | `quant` |
| `desarma` | `capstone` |
| `descubre` | `discovery` |
| `determinista` | `fixedphysics` |
| `diagnostico` | `diagnostics` |
| `dialogo` | `dialogue` |
| `dinero` | `money` |
| `directo` | `webrtc` |
| `documento` | `pdf` |
| `elenco` | `ecs` |
| `empaca` | `bundler` |
| `emulador` | `unicorn` |
| `enjambre` | `parallel` |
| `ensayo` | `vitest` |
| `entidades` | `entities` |
| `entorno` | `testcontainers` |
| `escaner` | `leptonica` |
| `escritorio` | `avalonia` |
| `espacial` | `audio3d` |
| `esqueleto` | `skeleton2d` |
| `esquema` | `schema` |
| `estadistica` | `stats` |
| `estilos` | `tailwind` |
| `estudio` | `portaudio` |
| `extremo` | `trpc` |
| `federa` | `oidc` |
| `fichas` | `tokenizers` |
| `ficticio` | `faker` |
| `flex` | `flexbox` |
| `flujo` | `kafka` |
| `formato_web` | `libwebp` |
| `formatos` | `dataformat` |
| `fourier` | `fft` |
| `freno` | `ratelimit` |
| `genoma` | `bio` |
| `geometria` | `geo` |
| `gpu` | `wgpu` |
| `gradiente` | `autograd` |
| `grafia` | `shaping` |
| `grafica` | `chart` |
| `grafo_api` | `graphql` |
| `grafos` | `graph` |
| `gramatica` | `parser` |
| `hibrida` | `hybrid` |
| `historia` | `libgit2` |
| `hoja` | `xlsx` |
| `huella` | `yara` |
| `huesped` | `wasm` |
| `ident` | `ids` |
| `idiomas` | `i18n` |
| `importa3d` | `meshio` |
| `indicadores` | `ta` |
| `indice` | `search` |
| `infra` | `hcl` |
| `intermedio` | `ssa_ir` |
| `interruptor` | `flags` |
| `jit` | `jit_asm` |
| `latido` | `eventloop` |
| `lector` | `tesseract` |
| `lee_excel` | `read_xlsx` |
| `ligero` | `dapper` |
| `llamada` | `protobuf` |
| `malla` | `libp2p` |
| `malla_geo` | `geometry2d` |
| `mando` | `hidapi` |
| `manipulador` | `gizmo3d` |
| `mapeador` | `dbmapper` |
| `marcado` | `markdown` |
| `marea` | `asyncrt` |
| `matriz` | `ndarray` |
| `memoria_rapida` | `redisx` |
| `mensaje_bancario` | `iso8583` |
| `metricas` | `metrics` |
| `mezcla` | `mixer` |
| `mezcla_mp3` | `mp3` |
| `mezcla_vorbis` | `vorbis` |
| `mini_gui` | `nuklear` |
| `modelo_db` | `orm` |
| `molde` | `serde` |
| `molecula` | `rdkit` |
| `mosaico` | `tilemap` |
| `multitud` | `crowd` |
| `nativa` | `iced` |
| `navegacion` | `navmesh` |
| `nodos` | `scenetree` |
| `nucleo` | `ebpf` |
| `numerica` | `numeric` |
| `objetos` | `s3` |
| `oido` | `whispercpp` |
| `optimalla` | `meshopt` |
| `oraculo` | `llamacpp` |
| `orden` | `cli` |
| `orquesta` | `kubernetes` |
| `panal` | `hexgrid` |
| `panel` | `imgui` |
| `paquete_bin` | `msgpack` |
| `paseo` | `paseto` |
| `permisos` | `rbac` |
| `piloto` | `browser` |
| `pines` | `gpio` |
| `pizarra` | `canvasobjects` |
| `planilla` | `pivot` |
| `plantilla` | `template` |
| `pregunta` | `prompt` |
| `proceso` | `workflow` |
| `progreso` | `progress` |
| `proxy` | `reverseproxy` |
| `proyeccion` | `proj` |
| `puertos` | `portmap` |
| `rastreo` | `glob` |
| `rayo_json` | `simdjson` |
| `recolecta` | `crawler` |
| `recolector` | `logpipe` |
| `registro` | `logging` |
| `regla` | `validator` |
| `reloj` | `cron` |
| `resiste` | `resilience` |
| `revelado` | `vips` |
| `robotica` | `mujoco` |
| `ruido` | `noise` |
| `secretos` | `secrets` |
| `segundo_factor` | `totp` |
| `semilla` | `hdwallet` |
| `senal` | `signalr` |
| `sensor` | `mqtt` |
| `serie` | `serialport` |
| `simbolo` | `symbolic` |
| `sin_copia` | `flatbuffers` |
| `sintaxis` | `treesitter` |
| `sistema` | `sysinfo` |
| `sobre` | `envelope` |
| `solido` | `jolt` |
| `sombreador` | `shader` |
| `sonda` | `libpcap` |
| `subida` | `multipart` |
| `tabla` | `dataframe` |
| `teclado` | `input_sim` |
| `telefono` | `phone` |
| `terminal` | `tui` |
| `territorio` | `gdal` |
| `textura` | `texcompress` |
| `tinta` | `ink` |
| `torrente` | `pipeline` |
| `transporte` | `libcurl` |
| `traza` | `tracing` |
| `trazo` | `vello` |
| `tuberia` | `gstreamer` |
| `tunel` | `wireguard` |
| `unicode` | `unicode_en` |
| `usb` | `libusb` |
| `vecindad` | `vectors` |
| `vecinos` | `zeroconf` |
| `vector` | `vectorgfx` |
| `vela` | `trees` |
| `veloz` | `quinn` |
| `ventanas_api` | `windows` |
| `vigia` | `notify` |
| `vision` | `opencv` |
| `vitrina` | `rich` |
| `voz_activa` | `vad` |

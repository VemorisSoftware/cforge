# Library measurements: baseline

[Español](MEDICIONES-LIBRERIAS.md) · [English](MEDICIONES-LIBRERIAS.en.md)

First correctness and speed measurement of the stdlib **as it is**
(C-Forge 6.28.1), following [PLAN-LIBRERIAS.en.md](PLAN-LIBRERIAS.en.md) §4.
No stdlib, runtime or compiler changes. The programs behind these numbers
are in `benchmarks/librerias/`.

> **Limit:** measured on a shared cloud machine (Intel Xeon 2.3 GHz, 2 vCPU,
> Linux 6.18). This is a baseline; any announced number is repeated on a
> fixed machine.

## 1. Correctness: passes N of M

| Module | Official suite (version) | Pass | Of | % |
|---|---|---:|---:|---:|
| `json` | JSONTestSuite `y_` (must accept) — nst/JSONTestSuite `1ef36fa` | 95 | 95 | 100% |
| `json` | JSONTestSuite `n_` (must reject) | 182 | 188 | 97% |
| `unicode` | NormalizationTest 18.0 (NFC and NFD) | 16,482 | 20,171 | 82% |
| `unicode` | GraphemeBreakTest 18.0 | 641 | 853 | 75% |
| `regex` | Rust `regex` test suite (`rust-lang/regex` `fde4946`), applicable cases | 179 | 484 | 37% |
| `imagen` | PngSuite | — | — | not measured (official site not reachable from the measuring machine) |
| `web` | h2spec | — | — | not applicable: C-Forge has no HTTP/2 server |

- **JSON:** accepts `-01`, `012`, and strings with unescaped tab, newline or
  control characters. Of the 35 `i_` cases (implementation-defined) it
  accepts 31 and rejects 4.
- **Unicode:** failures are in canonical ordering of combining marks and some
  compositions; for graphemes, mostly carriage return followed by marks.
  NFKC, NFKD and word segmentation were not measured: the module lacks them.
- **Regex:** of 1,207 suite cases, 723 use options the API does not offer
  (anchored mode, non-Unicode, regex sets, limits) and are not counted. Of
  the remaining 484, most failures are missing syntax: inline flags (`(?i)`,
  `(?m)`, `(?s)`, `(?U)`, `(?R)`), POSIX classes (`[:space:]`), `\pL` and
  `(?-u)`. Those regexes **do not error: they return zero matches**. Also,
  after an empty match one extra match is reported (`b|` gives
  `["", "b", "", ""]` instead of `["", "b", ""]`).

## 2. Speed

Median of 3 runs of at least 1 s each. MB/s: higher is better. "×" = how many
times slower C-Forge is than the best library in that language.

### JSON (parse into a tree)

| File | C-Forge | Rust: serde_json | Rust: simd-json | C++: simdjson | C++: nlohmann | × Rust | × C++ |
|---|---:|---:|---:|---:|---:|---:|---:|
| twitter.json (632 KB) | 135 | 250 | 356 | 4,495 | 202 | 2.6 | 33 |
| canada.json (2.2 MB) | **1.6** | 328 | 252 | 1,025 | 306 | 212 | 661 |
| citm_catalog.json (1.7 MB) | 82 | 380 | 437 | 4,096 | 397 | 5.4 | 50 |

`canada.json` is almost all floating-point numbers: number parsing is `json`'s
weakest point today.

### Regex (rebar's `sherlock.txt`, 595 KB; all matches)

| Pattern | Matches | C-Forge | Rust: regex | C++: std::regex | C++: PCRE2 (JIT) | × Rust | × best C++ |
|---|---:|---:|---:|---:|---:|---:|---:|
| `Sherlock Holmes` | 91 | 4.8 | 29,876 | 85 | 25,931 | 6,276 | 5,448 |
| `Sherlock\|Holmes\|Watson\|Irene\|Adler` | 670 | 2.4 | 7,850 | 35 | 664 | 3,326 | 281 |
| `[a-zA-Z]+ing` | 2,824 | 3.0 | 557 | 22 | 304 | 186 | 101 |
| `\w+\s+Holmes` | 319 | 2.9 | 13,871 | 19 | 236 | 4,867 | 83 |
| `[0-9]+` | 253 | 4.7 | 21,993 | 96 | 3,134 | 4,699 | 670 |

All four engines report the same match counts. This is not full rebar: it is
5 patterns from its corpus; full rebar runs once a fixed machine exists.

### Compression (3 files from the Silesia corpus)

| Task | File | C-Forge | Rust | C++/C: zlib | × Rust | × zlib |
|---|---|---:|---:|---:|---:|---:|
| gzip level 6 (MB/s · ratio) | dickens | 15.8 · 2.52 | 18.4 · 2.63 (flate2) | 36.0 · 2.65 | 1.2 | 2.3 |
| | xml | 31.0 · 7.08 | 50.7 · 7.90 | 121.9 · 7.81 | 1.6 | 3.9 |
| | x-ray | 14.8 · 1.42 | 25.6 · 1.41 | 63.8 · 1.36 | 1.7 | 4.3 |
| gunzip | dickens | 1.2 | 288 | 460 | 246 | 393 |
| | xml | 2.7 | 662 | 1,260 | 247 | 470 |
| | x-ray | 0.39 | 242 | 281 | 621 | 720 |
| LZ4 decompress | dickens | 9.6 | 1,935 (lz4_flex) | — | 201 | — |
| LZ4 compress (ratio) | dickens | 2.3 (1.60) | 362 (1.59) | — | 159 | — |
| zstd decompress | dickens | 3.3 | 717 (zstd) | — | 218 | — |
| zstd compress (ratio) | dickens | — (1.00) | 135 (2.77) | — | — | — |

gzip compression is the closest (1.2× Rust). Decompression is 200–700×
slower. C-Forge's zstd compressor does not reduce size (ratio 1.00), as
LIBRERIAS.en.md already states.

### Hashing and encryption (16 KiB)

| Task | C-Forge | Rust (RustCrypto) | C++/C: OpenSSL 3.0 | × Rust | × OpenSSL |
|---|---:|---:|---:|---:|---:|
| SHA-256 | 14.2 | 1,769 | 1,680 | 125 | 119 |
| ChaCha20-Poly1305 | 9.2 | 1,311 | 2,625 | 143 | 287 |

## Summary

- **Correctness:** JSON is close (277 of 283). Unicode and regex need work;
  regex silently ignoring unknown syntax comes first.
- **Speed:** except gzip compression (1.2×–4.3×) and number-light JSON
  (2.6×–5.4× Rust), C-Forge is **100 to 6,000 times** slower. The common
  cause: libraries work byte by byte on `texto`; issues #235 (intrinsics) and
  #241 (`bytes` type) are the foundation to change that.

## Versions

| | |
|---|---|
| C-Forge | 6.28.1 (`9cb905e`) |
| Rust | rustc 1.97.0; serde_json 1, simd-json 0.15, regex 1, flate2 1, lz4_flex 0.11, zstd 0.13, sha2 0.10, chacha20poly1305 0.10; `--release`, LTO |
| C++ | g++ 13.3 `-O3 -march=native`; simdjson `3964a5a`, nlohmann/json `7c42365`, system PCRE2, zlib and OpenSSL 3.0.13 |
| Data | simdjson `3964a5a` (twitter, citm_catalog), nativejson-benchmark `478d572` (canada), rebar `463d00f` (sherlock), Silesia (GitHub copy: MiloszKrajewski/SilesiaCorpus) |

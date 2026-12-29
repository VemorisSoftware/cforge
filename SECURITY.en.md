# C-Forge security

Official site: **[c-forge.org](https://c-forge.org)** · Español: [SECURITY.md](SECURITY.md)

## Supported versions

Today security fixes go to **the `6.29` series, and only for serious
flaws**. 6.29.2 closes the series: no further releases are planned. That
support lasts until **6 months after 6.30 is released** (policy in
`docs/COMPATIBILIDAD.md`).

**This changes what was promised** (December 28, 2026):

- It used to be 12 months of security fixes. It is now 6 months, and only
  for serious flaws.
- **The `6.28` series no longer receives fixes.** It ended with 6.28.4.
  This page used to say the previous minor version was supported. Update to
  6.29.2 with the installer (`install.sh` or `install.ps1`), which installs
  over what you have.
- 6.27 and earlier get no fixes either.

From 6.30 on, only the current minor version receives fixes. The previous
one receives fixes for serious security flaws for 6 months only when
moving to the new one requires code changes, as from 6.29 to 6.30.

C-Forge has no regulatory certification for critical environments. Do not
run `.cfv` programs of unknown origin: a program can read files, open
connections and start processes like any other.

## Reporting a vulnerability

Do not post the details in an issue. Write to `seguridad@c-forge.org` or
`hola@vemorisgroup.com` with the version (`cforge --version`), the platform,
a minimal program that reproduces it and what it allows. We confirm we got
it, coordinate the fix with you and publish an advisory
([Security Advisories](https://github.com/VemorisSoftware/cforge/security/advisories))
once a fixed version exists. The details of a vulnerability go only in the
advisory: not in commits, not in pull requests, not in the changelog.

Published advisories: [GHSA-wf4h-qp58-78g4](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-wf4h-qp58-78g4)
(threads; fixed in 6.24.2).

## Checking what you download

Every version publishes `SHA256SUMS`, which the installer always checks,
and since 6.25.0 also:

- A **provenance signature** for each file (Sigstore, with the identity of
  this repository's release workflow; there are no private keys anyone
  could lose):

  ```sh
  gh attestation verify cforge-6.25.0-linux-x64.tar.gz --repo VemorisSoftware/cforge
  ```

- An **SBOM** (`cforge-X.Y.Z.spdx.json`, SPDX 2.3), signed the same way: it
  lists every published file with its SHA-256 and what C-Forge carries from
  third parties. C-Forge links no libraries; code adapted from other
  projects is in [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md).

The binaries are reproducible: the seed (`bootstrap/semilla`) compiles the
compiler and the result is identical byte for byte (`make semilla-check`).

## What is checked before a release

A version ships only if it passes all of this (`docs/fuzz/README.md`):

- The full `make release-check` and CI on Linux, macOS and Windows, on
  x86-64 and ARM64.
- Fuzz Lab for 30 minutes with 0 failures: generated programs, damaged
  inputs to the standard library and programs with several threads over the
  same data, with memory, process and time limits.
- The collector in stress mode over the whole suite, on the three
  platforms.
- Installing over the previous version with the official installer.

These checks do not replace an independent audit, which C-Forge does not
have yet.

## Cryptography

The cryptography is C-Forge's own code, with no external libraries. What
handles secrets is written so that its timing does not depend on them: no
tables indexed by secret data and no branches on it.

| Primitive | Constant time | Since |
|---|---|---|
| AES-GCM and AES per block | yes; with the processor instructions (AES-NI) when present and in software otherwise | 6.28.1 (instructions: 6.29.1 and 6.28.4) |
| SHA-256, HMAC-SHA256, HKDF-SHA256, PBKDF2-SHA256 and hex encoding | yes | 6.28.2 (on AMD EPYC 7763 and 9V74: 6.29.1 and 6.28.4) |
| SHA-512, SHA-384 and their HMACs, HKDF-SHA512 | **yes, with exceptions** (see below) | 4.x |
| ChaCha20-Poly1305 (also `crypto_cifrar`) | **yes, with exceptions** (see below) | 4.x |
| GHASH, X25519, Ed25519 | yes | 4.x |
| P-256, P-384 and secp256k1: k·P, ECDH, ECDSA and Schnorr signing | yes; ECDSA with a deterministic nonce (RFC 6979) | 6.28.2 |
| RSA with a private key (`rsa_potencia_segura`, DKIM) | **yes, with exceptions** (see below); with blinding and a result check | 6.28.2 |
| base64 and keys in PEM | yes | 6.29.1 and 6.28.4 |
| Comparing codes and signatures (`comparar_seguro`) | yes | 4.x |
| Unauthenticated AES-CBC (`aes_cifrar`, `aes_descifrar_heredado`) | not promised: only to read old data | — |

**Known exceptions** (measured; details in [GHSA-5w74-25g3-cx4g](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-5w74-25g3-cx4g)):

- **AMD EPYC 7763 and EPYC 9V74:** SHA-512 timing depends on the data.
  Comparing two different fixed inputs, with 6.29.1, it showed a difference
  in 11 of 18 measurements on EPYC 7763 (3 more were inconclusive) and in
  24 of 24 on EPYC 9V74; HMAC-SHA-512, in 3 of 18 and in 7 of 24 (5 more
  inconclusive); ChaCha20-Poly1305, in 0 of 18 and in 3 of 24 (1 more
  inconclusive). This reaches what uses them internally: SHA-384, HKDF-SHA512,
  `crypto_cifrar` and the TLS suites with ChaCha20-Poly1305 or SHA-384. On
  those two models, SHA-256 and hex encoding were also measured with two
  fixed inputs and came out clean, and so did AES, AES-256-GCM,
  HMAC-SHA256, HKDF-SHA256 and PBKDF2-SHA256 (0 with a difference out of
  24 and of 18). Ed25519 came out clean with the fixed-against-random
  model; it was not measured with two fixed inputs. OpenSSL's SHA-512,
  with the same model and on the same machines, showed no difference: it
  comes from C-Forge's code. The cause is not known. **This difference is
  still present in 6.29.2; its fix is planned for 6.30.**
- **ARM64 Neoverse-N2:** RSA modular exponentiation without blinding showed
  a difference depending on how the executable was laid out. It was not
  observed in the published release or on Neoverse-V3. The cause is not
  known. It does not change in 6.29.2; it is measured again with 6.30.
- Neither was observed on Intel Xeon or AMD EPYC 9V45.

Related advisories: [GHSA-3r95-6jjg-66w2](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-3r95-6jjg-66w2)
(unauthenticated AES-CBC), [GHSA-5w74-25g3-cx4g](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-5w74-25g3-cx4g)
(timing on AMD and ARM64) and [GHSA-24h7-28hv-892r](https://github.com/VemorisSoftware/cforge/security/advisories/GHSA-24h7-28hv-892r)
(base64).

- **How it is checked:** official vectors (NIST, RFC), 5,740 Wycheproof
  vectors in the gate (`tests/wycheproof`) and a dudect-style statistical
  timing measurement (`make dudect`), which runs in CI on five platforms.
  The measurement is not a proof.
- **Limits:** verifying signatures is not constant time (it only uses
  public data); bcrypt and Argon2 access memory according to the password,
  by design of those algorithms; the inverse of the RSA blinding factor is
  not constant time (the factor is random and used once); the length of a
  text and of a key are not hidden.
- **Deprecated:** `aes_cifrar` (unauthenticated AES-CBC) gives a warning at
  compile time and is removed in 7.0. Use `aes_cifrar_autenticado`,
  `aes_gcm_cifrar` or `crypto_cifrar`.
- **Retired in 6.29.1:** `aes_descifrar` and `crypto_descifrar_heredado` no
  longer compile. To read old data there is `aes_descifrar_heredado`;
  `cforge migrate --retired` makes the change (rule in
  `docs/COMPATIBILIDAD.md`).
- There is no independent audit of the cryptography yet.

Guide: `docs/guias/cryptography.en.md`.

## Security model of the language

- **Memory:** checked indexes, no loose pointers outside `inseguro { }`,
  garbage collector.
- **Threads (6.25):** no data races, checked at compile time when possible
  and always at run time: only frozen data, a copy, or data inside
  `protegido` crosses to another thread. Outside the guarantee: whatever a
  C function (`extern`) does.
- **Integers:** untyped integers do not overflow; fixed-size ones raise an
  error if the value does not fit.

## Hardening against hostile input (4.5)

Reviewed with an offensive audit; each item has a test in
`tests/seguridad/` (a C-Forge suite in the gate on the three platforms and
`ataques.py` with real attacks in the Linux CI):

| Area | Defense |
|---|---|
| `cforge add` | user, repo and `@ref` are validated (no `..`, no extra `/`, no leading `-`); a package's `principal` cannot leave its folder |
| Memory | `mem_reservar` rejects negative sizes or sizes over 1 TiB |
| Images | at most 65,535 per side and 268 megapixels; a PNG's IDAT can only produce the expected size; JPEG validates the spectral band (`Ss`, `Se`, `Ah`, `Al`) and rejects repeated SOF |
| zlib / gzip | expansion limit (256 MiB by default, configurable) against compression bombs |
| Secrets | `borrar_texto` and the temporary buffers of the cryptography are wiped byte by byte with a memory barrier (`mfence` / `dmb ish`); literals are not touched |
| Executables | programs over 1 GiB are rejected (32-bit fields in ELF, PE, Mach-O and the signature); unsigned LEB128 rejects negatives |
| HTTP server | headers ≤ 8 KiB (431), body ≤ 16 MiB (413), a timeout per read and a total deadline for the headers (408, anti-Slowloris), `Content-Length` + `Transfer-Encoding`, repeated or non-numeric `Content-Length` (400), unsupported `Transfer-Encoding` (501); configurable with `servidor_http_limites` |
| WebSocket | frames ≤ 1 MiB and messages ≤ 16 MiB before allocating (1009), RSV bits, opcodes, control frames and continuations per RFC 6455 (1002); `ws_limites` |
| TLS | TLS 1.2 at least; in 1.2 only ECDHE suites with AES-GCM or ChaCha20-Poly1305 (OpenSSL); Schannel with `SCH_CREDENTIALS`: TLS 1.3 or 1.2 with strong ciphers, SSL 2/3 and TLS 1.0/1.1 disabled (falls back to TLS 1.2 on Windows before 1809) |
| TrueType fonts | tables inside the file, glyph indexes and outlines validated |
| Parser | nesting of at most 1,000 levels (before, a file with 200,000 parentheses brought the compiler down) |
| Runtime | `byte_en` out of range raises a catchable error instead of aborting |

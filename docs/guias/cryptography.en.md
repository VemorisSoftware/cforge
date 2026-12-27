# Cryptography in C-Forge

Which functions to use, which are constant-time and how that is checked.
Español: [criptografia.md](criptografia.md).

Cryptography ships with the language: nothing to install or link. Binary
data (keys, ciphertexts, signatures) are byte strings; `bytes_de_hex` and
`hex_de_bytes` convert to and from hexadecimal.

## What to use

| For | Use |
|---|---|
| Encrypting with a key or passphrase | `aes_cifrar_autenticado(key, text)` and `aes_descifrar_autenticado(key, ciphertext)`, or `crypto_cifrar` from the `crypto` module |
| Encrypting with a 16- or 32-byte key and your own nonce | `aes_gcm_cifrar(key, nonce, text, aad)`, `chacha20_poly1305_cifrar(...)` |
| Storing passwords | `crypto_hash_contrasena` and `crypto_verificar_contrasena` (`crypto` module, Argon2id) |
| Signing | `ed25519_firmar(seed, message)`; ECDSA with `ecdsa_firmar` |
| Key agreement | `x25519(private, public)`; ECDH with `ec_multiplicar` |
| Comparing codes or signatures | `comparar_seguro(a, b)` |

`aes_cifrar_autenticado` does not stretch the key: use it with a long random
key. With a short passphrase, whoever holds the ciphertext can try
passphrases; for that, derive the key with `argon2id` first.

## Curves P-256, P-384 and secp256k1 (6.28.2)

```cfv
sea privada = bytes_aleatorios(32)
sea publica = ec_multiplicar("P-256", privada, nulo)        // X ‖ Y, 64 bytes
sea resumen = sha256_bytes("message")
sea firma = ecdsa_firmar("P-256", privada, resumen)         // r ‖ s ‖ v, 65 bytes
mostrar(ecdsa_verificar("P-256", publica, resumen, subtexto(firma, 0, 64)))

// ECDH: the x of the shared point
sea otra = bytes_aleatorios(32)
sea compartido = subtexto(ec_multiplicar("P-256", otra, publica), 0, 32)
```

- `ec_multiplicar(curve, scalar, point)`: k·P. `scalar` has the curve's
  length (32 bytes, 48 for P-384); `point` is X ‖ Y, or `nulo` for the base
  point. Returns X ‖ Y, or `""` if the result is the point at infinity.
  Fails if the point is not on the curve.
- `ecdsa_firmar(curve, private, digest, hash)`: the nonce is deterministic
  (RFC 6979): the same key and digest give the same signature, and signing
  does not depend on the random number generator. The last byte, `v`, holds
  the parity of the y of point R (bit 0) and whether its x exceeded the
  order (bit 1).
- `ecdsa_verificar(curve, public, digest, signature)`: true or false; it
  never fails on a malformed signature or key.
- `ec_escalar_muladd(curve, a, b, c)`: (a·b + c) mod n, and
  `ec_escalar_inverso(curve, a)`: for your own protocols (Schnorr, BIP-32).
- The `curva` (secp256k1, Schnorr), `certifica` (P-256), `blindaje` (TLS)
  and `cadena` modules use these functions internally.

## RSA with the private key (6.28.2)

`rsa_potencia_segura(base, d, n, e)`: base^d mod n in constant time. With
`e` (the public exponent) it also blinds the base with a random factor and
checks the result before returning it. DKIM signing in the `correo` module
uses it.

## What is constant-time

An operation is constant-time when how long it takes does not depend on
the secrets: whoever measures the time, or shares the processor cache,
learns nothing about the key.

| Primitive | Constant-time | Since |
|---|---|---|
| AES (GCM, block, CBC) | yes, in software | 6.28.1 |
| GHASH, ChaCha20-Poly1305, X25519, Ed25519 | yes | 4.x |
| P-256, P-384, secp256k1: k·P, ECDH, ECDSA, Schnorr | yes | 6.28.2 |
| RSA with the private key | yes, with blinding | 6.28.2 |
| HMAC-SHA256, SHA-256, HKDF, PBKDF2, hexadecimal | yes | 6.28.2 |
| `comparar_seguro` | yes | 4.x |

Not constant-time, and not needed: signature verification (public data
only). Neither are bcrypt and Argon2, by design. The length of texts and
keys is not hidden.

**How it is checked.** `tests/wycheproof` (5,740 vectors, in the gate), the
RFC vectors and `make dudect`, a statistical measurement: it compares the
time with a fixed secret against random secrets using Welch's t-test; with
|t| < 4.5 there is no evidence of a leak. It is a measurement on one
machine, not a proof. Numbers for 6.28.2 (Linux x86-64):

| Operation | Before: ms (fixed / random) and \|t\| | Now: ms and \|t\| |
|---|---|---|
| P-256, k·P | 4.3 / 56.3 · 378 | 3.3 / 3.3 · 0.29 |
| P-384, k·P | 13.2 / 163.4 · 476 | 8.5 / 8.5 · 0.17 |
| secp256k1, k·G | 3.9 / 46.7 · 369 | 3.2 / 3.2 · 0.93 |
| RSA-1024, private key | 50.3 / 60.9 · 106 | 5.6 / 5.6 · 0.09 |
| X25519 | 5.0 / 5.0 · 1.2 | 4.8 / 4.8 · 0.45 |
| Ed25519, signing | 20.5 / 20.5 · 0.1 | 19.0 / 19.0 · 1.5 |
| HMAC-SHA256 (60,000 samples) | 0.022 / 0.023 · 125 | 0.016 / 0.016 · 1.2 |

"Before" is 6.28.1 with 300 samples; "now", 2,000 samples.

## Deprecated: `aes_cifrar`. Retired: `aes_descifrar` and `crypto_descifrar_heredado`

They encrypt with unauthenticated AES-CBC: if someone alters the
ciphertext, nothing notices. `aes_cifrar` has warned since 6.28.2 and is
removed in 7.0. `aes_descifrar` and `crypto_descifrar_heredado` were
retired in 6.29.1: using them is a compile error.

| You wrote | Write now |
|---|---|
| `aes_cifrar(key, text)` | `aes_cifrar_autenticado(key, text)` |
| `aes_descifrar(key, ciphertext)` | `aes_descifrar_autenticado(key, ciphertext)` for new data |

### Migrating old data: `aes_descifrar_heredado`

`aes_descifrar_heredado(key, ciphertext)` opens what `aes_cifrar` and the
format before `cf2:` produced in any version. It returns the text, or
`null` when it cannot decrypt (it does not throw). Use it once per item and
encrypt again:

```
let text = aes_descifrar_heredado(key, old)
if (text != null) { save(aes_cifrar_autenticado(key, text)) }
```

`cforge migrate --retired [folder]` rewrites the calls and adds the null
check where it can; it lists the ones to review by hand.

It is only for data stored by the program itself. It is not safe for data
that comes from outside: the text and `null` leave through the same path,
but if the program responds differently, or takes a different time, when
it receives `null`, whoever sends the data can tell the two cases apart.
This does not make unauthenticated AES-CBC safe; for outside data the fix
is `aes_descifrar_autenticado` (AES-256-GCM).

## `crypto_descifrar` only accepts `cf2:` (6.28.2)

`crypto_cifrar` (`crypto` module) returns `cf2:…`, encrypted and
authenticated with XChaCha20-Poly1305. `crypto_descifrar` used to decrypt
the old format too (`iv:datos`, unauthenticated AES-CBC); since 6.28.2 only
`cf2:`. If you stored data in the old format, migrate once:

```cfv
importar "crypto"
sea claro = crypto_descifrar_heredado(clave, viejo)   // deprecated: migration only
sea nuevo = crypto_cifrar(clave, claro)               // cf2:…
```

Do not use `crypto_descifrar_heredado` on data that comes from outside:
tampering goes undetected. It is removed in 7.0.

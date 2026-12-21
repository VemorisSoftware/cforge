# Vectores de Wycheproof

`vectores.tsv` son 5 740 vectores de prueba de
[Wycheproof](https://github.com/C2SP/wycheproof) (commit
`cb2308fa39a7451e03405ef4796d62dc9924d82d`, 14 de diciembre de 2026),
convertidos con `herramientas/seguridad/wycheproof.py`. Wycheproof se
distribuye con la licencia Apache 2.0 (ver `THIRD_PARTY_NOTICES.md`).

*`vectores.tsv` holds 5,740 test vectors from Wycheproof (Apache 2.0),
converted with `herramientas/seguridad/wycheproof.py`.*

```sh
cd tests/wycheproof && cforge prueba.cfv            # todos
cd tests/wycheproof && cforge prueba.cfv ecdsa_k1   # un algoritmo
```

| Algoritmo | Qué prueba | Vectores | Sin copiar |
|---|---|---|---|
| `ecdsa_p256` | `certifica_verificar` (P-256, SHA-256, r ‖ s) | 262 | 0 |
| `ecdsa_k1` | `curva_verificar` (secp256k1, SHA-256, r ‖ s) | 252 | 0 |
| `ecdsa_p256_der` | verificación de `blindaje` (P-256, firma DER) | 484 | 0 |
| `ecdsa_p384_der` | verificación de `blindaje` (P-384, firma DER) | 504 | 0 |
| `ecdh_p256` | ECDH de `blindaje` (P-256) | 355 | 0 |
| `ecdh_p384` | ECDH de `blindaje` (P-384) | 790 | 0 |
| `ecdh_k1` | `curva_compartido` (secp256k1) | 492 | 260 |
| `x25519` | `x25519` | 518 | 0 |
| `ed25519` | `ed25519_verificar` | 210 | 0 |
| `aes_gcm` | `aes_gcm_cifrar` y `aes_gcm_descifrar` | 133 | 183 |
| `chacha` | `chacha20_poly1305_cifrar` y `_descifrar` | 316 | 9 |
| `xchacha` | lo mismo con nonce de 24 bytes | 306 | 9 |
| `rsa_pkcs1` | `federa_rsa_verificar` (RSA-2048, SHA-256) | 259 | 0 |
| `rsa_pss` | verificación RSA-PSS de `blindaje` | 108 | 0 |
| `hmac_sha256`, `hmac_sha384`, `hmac_sha512` | `hmac_sha256_bytes`, `hmac_sha384_bytes`, `hmac_sha512_bytes` (también códigos recortados) | 174 cada uno | 0 |
| `hkdf_sha256`, `hkdf_sha512` | `hkdf_sha256`, `hkdf_sha512` | 86 y 83 | 0 |
| `pbkdf2_sha256` | `pbkdf2_sha256` | 60 | 0 |

**Sin copiar** son los vectores que la biblioteca no puede expresar, no
vectores que fallen: claves AES de 192 bits y nonces o etiquetas de otro
largo (`aes_gcm`, `chacha`, `xchacha`) y claves públicas de secp256k1 en codificaciones distintas
de la estándar sin comprimir (`ecdh_k1`).

Qué significa pasar: un vector **válido** tiene que dar el resultado
esperado, uno **inválido** tiene que rechazarse y uno **aceptable** puede
rechazarse, pero si se acepta el resultado tiene que ser el esperado.

Wycheproof no trae vectores de firma ECDSA (la firma depende del número de
un solo uso): la firma determinista se prueba en
`tests/cfv/33_curvas_tiempo_constante.cfv` con los vectores de la RFC 6979
y contra OpenSSL.

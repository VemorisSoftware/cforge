# Criptografía en C-Forge

Qué funciones usar, cuáles son de tiempo constante y cómo se comprueban.
English: [cryptography.en.md](cryptography.en.md).

La criptografía viene con el lenguaje: no hay que instalar ni enlazar nada.
Los datos binarios (claves, cifrados, firmas) son textos de bytes;
`bytes_de_hex` y `hex_de_bytes` los pasan a hexadecimal y de vuelta.

## Qué usar

| Para | Usa |
|---|---|
| Cifrar con una clave o frase | `aes_cifrar_autenticado(clave, texto)` y `aes_descifrar_autenticado(clave, cifrado)`, o `crypto_cifrar` del módulo `crypto` |
| Cifrar con una clave de 16 o 32 bytes y tu propio nonce | `aes_gcm_cifrar(clave, nonce, texto, aad)`, `chacha20_poly1305_cifrar(...)` |
| Guardar contraseñas | `crypto_hash_contrasena` y `crypto_verificar_contrasena` (módulo `crypto`, Argon2id) |
| Firmar | `ed25519_firmar(semilla, mensaje)`; ECDSA con `ecdsa_firmar` |
| Acordar una clave | `x25519(privada, publica)`; ECDH con `ec_multiplicar` |
| Comparar códigos o firmas | `comparar_seguro(a, b)` |

`aes_cifrar_autenticado` no estira la clave: úsala con una clave larga y al
azar. Con una frase corta, quien tenga lo cifrado puede probar frases; para
eso, deriva antes la clave con `argon2id`.

## Curvas P-256, P-384 y secp256k1 (6.28.2)

```cfv
sea privada = bytes_aleatorios(32)
sea publica = ec_multiplicar("P-256", privada, nulo)        // X ‖ Y, 64 bytes
sea resumen = sha256_bytes("mensaje")
sea firma = ecdsa_firmar("P-256", privada, resumen)         // r ‖ s ‖ v, 65 bytes
mostrar(ecdsa_verificar("P-256", publica, resumen, subtexto(firma, 0, 64)))

// ECDH: la x del punto compartido
sea otra = bytes_aleatorios(32)
sea compartido = subtexto(ec_multiplicar("P-256", otra, publica), 0, 32)
```

- `ec_multiplicar(curva, escalar, punto)`: k·P. `escalar` tiene el largo de
  la curva (32 bytes, 48 en P-384); `punto` es X ‖ Y, o `nulo` para el punto
  base. Devuelve X ‖ Y, o `""` si el resultado es el punto del infinito.
  Falla si el punto no está en la curva.
- `ecdsa_firmar(curva, privada, resumen, hash)`: el número de un solo uso
  es determinista (RFC 6979): la misma clave y el mismo resumen dan la
  misma firma, y firmar no depende del generador de números al azar. El
  último byte, `v`, trae la paridad de la y del punto R (bit 0) y si su x
  pasó del orden (bit 1).
- `ecdsa_verificar(curva, publica, resumen, firma)`: verdadero o falso;
  nunca falla por una firma o una clave mal formada.
- `ec_escalar_muladd(curva, a, b, c)`: (a·b + c) mod n, y
  `ec_escalar_inverso(curva, a)`: para protocolos propios (Schnorr, BIP-32).
- Los módulos `curva` (secp256k1, Schnorr), `certifica` (P-256), `blindaje`
  (TLS) y `cadena` usan estas funciones por dentro.

## RSA con la clave privada (6.28.2)

`rsa_potencia_segura(base, d, n, e)`: base^d mod n en tiempo constante. Con
`e` (el exponente público) además ciega la base con un factor al azar y
comprueba el resultado antes de devolverlo. La firma DKIM del módulo
`correo` la usa.

## Qué es de tiempo constante

Una operación es de tiempo constante cuando lo que tarda no depende de los
secretos: quien mida el tiempo, o comparta la caché del procesador, no
aprende nada de la clave.

| Primitiva | Tiempo constante | Desde |
|---|---|---|
| AES (GCM, bloque, CBC) | sí, por software | 6.28.1 |
| GHASH, ChaCha20-Poly1305, X25519, Ed25519 | sí | 4.x |
| P-256, P-384, secp256k1: k·P, ECDH, ECDSA, Schnorr | sí | 6.28.2 |
| RSA con clave privada | sí, con cegado | 6.28.2 |
| HMAC-SHA256, SHA-256, HKDF, PBKDF2, hexadecimal | sí | 6.28.2 |
| `comparar_seguro` | sí | 4.x |

No lo son, y no hace falta: verificar firmas (solo datos públicos). Tampoco
bcrypt ni Argon2, por diseño. El largo de los textos y de las claves no se
oculta.

**Cómo se comprueba.** `tests/wycheproof` (5 740 vectores, en el gate),
los vectores de las RFC y `make dudect`, una medición estadística: compara
el tiempo con un secreto fijo contra secretos al azar con la prueba t de
Welch; con |t| < 4,5 no hay evidencia de fuga. Es una medición en una
máquina, no una demostración. Números de la 6.28.2 (Linux x86-64):

| Operación | Antes: ms (fijo / al azar) y \|t\| | Ahora: ms y \|t\| |
|---|---|---|
| P-256, k·P | 4,3 / 56,3 · 378 | 3,3 / 3,3 · 0,29 |
| P-384, k·P | 13,2 / 163,4 · 476 | 8,5 / 8,5 · 0,17 |
| secp256k1, k·G | 3,9 / 46,7 · 369 | 3,2 / 3,2 · 0,93 |
| RSA-1024, clave privada | 50,3 / 60,9 · 106 | 5,6 / 5,6 · 0,09 |
| X25519 | 5,0 / 5,0 · 1,2 | 4,8 / 4,8 · 0,45 |
| Ed25519, firmar | 20,5 / 20,5 · 0,1 | 19,0 / 19,0 · 1,5 |
| HMAC-SHA256 (60 000 muestras) | 0,022 / 0,023 · 125 | 0,016 / 0,016 · 1,2 |

"Antes" es la 6.28.1 con 300 muestras; "ahora", 2 000 muestras.

## Obsoleta: `aes_cifrar`. Retiradas: `aes_descifrar` y `crypto_descifrar_heredado`

Cifran con AES-CBC sin autenticar: si alguien altera lo cifrado, no se
nota. `aes_cifrar` da un aviso desde la 6.28.2 y se quita en la 7.0.
`aes_descifrar` y `crypto_descifrar_heredado` se retiraron en la 6.29.1:
usarlas es un error al compilar.

| Escribías | Escribe ahora |
|---|---|
| `aes_cifrar(clave, texto)` | `aes_cifrar_autenticado(clave, texto)` |
| `aes_descifrar(clave, cifrado)` | `aes_descifrar_autenticado(clave, cifrado)` para datos nuevos |

### Pasar datos viejos: `aes_descifrar_heredado`

`aes_descifrar_heredado(clave, cifrado)` abre lo que cifraron `aes_cifrar`
y el formato anterior a `cf2:` en cualquier versión. Entrega el texto, o
`nulo` si no descifra (no lanza un error). Úsala una vez por dato y vuelve
a cifrar:

```
sea texto = aes_descifrar_heredado(clave, viejo)
si (texto != nulo) { guardar(aes_cifrar_autenticado(clave, texto)) }
```

`cforge migrar --retiradas [carpeta]` cambia las llamadas y agrega la
comprobación de `nulo` donde puede; lista las que hay que revisar a mano.

Es solo para datos guardados por el propio programa. Con datos que llegan
de fuera no es segura: el texto y `nulo` salen por el mismo camino, pero si
el programa responde distinto, o tarda distinto, cuando recibe `nulo`,
quien envía los datos puede distinguir los dos casos. AES-CBC sin
autenticar no se vuelve seguro con esto; para datos de fuera, la solución
es `aes_descifrar_autenticado` (AES-256-GCM).

## `crypto_descifrar` solo acepta `cf2:` (6.28.2)

`crypto_cifrar` (módulo `crypto`) devuelve `cf2:…`, cifrado y autenticado
con XChaCha20-Poly1305. `crypto_descifrar` descifraba también el formato
anterior (`iv:datos`, AES-CBC sin autenticar); desde la 6.28.2 solo `cf2:`.
Si guardaste datos en el formato anterior, migra una vez:

```cfv
importar "crypto"
sea claro = crypto_descifrar_heredado(clave, viejo)   // obsoleta: solo para migrar
sea nuevo = crypto_cifrar(clave, claro)               // cf2:…
```

No uses `crypto_descifrar_heredado` con datos que llegan de fuera: lo
alterado no se detecta. Se quita en la 7.0.

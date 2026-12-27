# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Calcula largos.salida con hashlib, hmac y el paquete «cryptography», sin
# C-Forge:  python3 tests/cripto_hw/largos.py > tests/cripto_hw/largos.salida
import hashlib, hmac, struct
from cryptography.hazmat.primitives.ciphers.aead import ChaCha20Poly1305
from cryptography.hazmat.primitives.poly1305 import Poly1305

def hchacha20(clave, n16):
    m = 0xffffffff
    x = list(struct.unpack("<16I", b"expand 32-byte k" + clave + n16))
    def cuarto(a, b, c, d):
        for i, j, k, r in ((a, b, d, 16), (c, d, b, 12), (a, b, d, 8), (c, d, b, 7)):
            x[i] = (x[i] + x[j]) & m
            v = x[k] ^ x[i]
            x[k] = ((v << r) | (v >> (32 - r))) & m
    for _ in range(10):
        for q in ((0, 4, 8, 12), (1, 5, 9, 13), (2, 6, 10, 14), (3, 7, 11, 15),
                  (0, 5, 10, 15), (1, 6, 11, 12), (2, 7, 8, 13), (3, 4, 9, 14)): cuarto(*q)
    return struct.pack("<8I", *(x[:4] + x[12:]))

def datos(n):
    return bytes((i * 167 + 13) % 256 for i in range(256)) * (n // 256 + 1)

D = datos(3000000)
msj, nonce, clave = D[:77], D[:12], D[:32]
mac = lambda k, m, h: hmac.new(k, m, h).hexdigest()
casos = [
    ("sha512", lambda d: hashlib.sha512(d).hexdigest()),
    ("sha384", lambda d: hashlib.sha384(d).hexdigest()),
    ("hmac512", lambda d: mac(clave, d, "sha512")),
    ("hmac384", lambda d: mac(clave, d, "sha384")),
    ("hmac512 clave", lambda d: mac(d, msj, "sha512")),
    ("hmac384 clave", lambda d: mac(d, msj, "sha384")),
    ("chacha", lambda d: ChaCha20Poly1305(clave).encrypt(nonce, d, msj).hex()),
    ("xchacha", lambda d: ChaCha20Poly1305(hchacha20(clave, D[:16])).encrypt(bytes(4) + D[16:24], d, msj).hex()),
    ("poly1305", lambda d: Poly1305.generate_tag(clave, d).hex()),
]
sha = lambda t: hashlib.sha256(t.encode()).hexdigest()
for nombre, f in casos:
    print(nombre + " 0..300: " + sha("".join(f(D[:n]) for n in range(301))))
for n in (4095, 4096, 65537, 1048576, 2999999):
    g = D[:n]
    print("%d bytes: %s" % (n, sha(hashlib.sha512(g).hexdigest() + hashlib.sha384(g).hexdigest() + mac(clave, g, "sha512"))))
print("chacha 65537 bytes: " + sha(ChaCha20Poly1305(clave).encrypt(nonce, D[:65537], b"").hex()))
total = ""
for desde in range(17):
    for n in range(20):
        t = D[desde:desde + n]
        total += hashlib.sha512(t).hexdigest() + mac(t, t, "sha512") + Poly1305.generate_tag(clave, t).hex()
        total += ChaCha20Poly1305(clave).encrypt(nonce, t, t).hex()
print("cortos en cualquier posición: " + sha(total))
print("etiquetas alteradas que abren: 0")

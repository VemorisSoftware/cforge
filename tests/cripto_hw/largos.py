# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Calcula largos.salida con hashlib, hmac y el paquete «cryptography», sin
# C-Forge:  python3 tests/cripto_hw/largos.py > tests/cripto_hw/largos.salida
import hashlib, hmac
from cryptography.hazmat.primitives.ciphers.aead import ChaCha20Poly1305
from cryptography.hazmat.primitives.poly1305 import Poly1305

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
    ("poly1305", lambda d: Poly1305.generate_tag(clave, d).hex()),
]
sha = lambda t: hashlib.sha256(t.encode()).hexdigest()
for nombre, f in casos:
    print(nombre + " 0..300: " + sha("".join(f(D[:n]) for n in range(301))))
for n in (4095, 4096, 65537, 1048576, 2999999):
    g = D[:n]
    print("%d bytes: %s" % (n, sha(hashlib.sha512(g).hexdigest() + hashlib.sha384(g).hexdigest() + mac(clave, g, "sha512"))))
print("chacha 65537 bytes: " + sha(ChaCha20Poly1305(clave).encrypt(nonce, D[:65537], b"").hex()))

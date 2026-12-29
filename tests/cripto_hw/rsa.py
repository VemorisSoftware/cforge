# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Escribe rsa.cfv: potencias modulares calculadas por Python, sin C-Forge.
#   python3 tests/cripto_hw/rsa.py > tests/cripto_hw/rsa.cfv
# Los números salen de una semilla fija; las «claves» no protegen nada.
import random
R = random.Random(630)
h = lambda x, n=None: x.to_bytes(n or max(1, (x.bit_length() + 7) // 8), "big").hex()

def primo(bits, e):
    while True:
        p = R.getrandbits(bits) | 1 | 3 << (bits - 2)
        if (p - 1) % e and all(p % q for q in (3, 5, 7, 11, 13, 17, 19, 23)) and all(pow(a, p - 1, p) == 1 for a in (2, 3, 5)): return p

casos = []
for bits in (512, 1024, 1536, 2048):
    for e in (3, 65537, 2**64 + 13):
        p, q = primo(bits // 2, e), primo(bits // 2, e)
        n = p * q
        try: d = pow(e, -1, (p - 1) * (q - 1))
        except ValueError: continue
        for m in (1, 2, n - 1, R.randrange(n)): casos.append((m, h(d), n, h(e), pow(m, d, n)))
        casos.append((0, h(d), n, "", 0))
# Módulos impares de cualquier largo, valores límite y exponentes con ceros delante.
for L in (2, 3, 7, 8, 9, 15, 16, 17, 24, 25, 31, 32, 33, 64, 65, 128, 129, 136):
    for n in (256**L - 1, 256**(L - 1) + 1, R.randrange(256**(L - 1), 256**L) | 1):
        d = R.randrange(1, 256**R.randrange(1, 20))
        for m in (n - 1, R.randrange(n)): casos.append((m, "00" * R.randrange(9) + h(d), n, "", pow(m, d, n)))
print('''// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
// Potencias RSA contra las de Python (rsa.py escribe este archivo): con y
// sin exponente público, módulos de 2 a 256 bytes y valores límite.
sea x = bytes_de_hex
sea mal = 0
sea n = 0
funcion p(b, d, m, e, r) {
    n = n + 1
    si (hex_de_bytes(rsa_potencia_segura(x(b), x(d), x(m))) != r) { mal = mal + 1 }
    si (e != "") {
        // cegada con números al azar: varias veces
        para i en rango(0, 3) { si (hex_de_bytes(rsa_potencia_segura(x(b), x(d), x(m), x(e))) != r) { mal = mal + 1 } }
    }
}''')
for m, d, n, e, r in casos: print('p("%s", "%s", "%s", "%s", "%s")' % (h(m), d, h(n), e, h(r, (n.bit_length() + 7) // 8)))
m, d, n, e, r = casos[3]
print('''// Con un exponente público que no es el de la clave no entrega nada.
sea entrego = verdadero
intentar { rsa_potencia_segura(x("%s"), x("%s"), x("%s"), x("05")) } capturar (e) { entrego = falso }
si (entrego) { mal = mal + 1 }
mostrar("potencias RSA: " + n + " · mal: " + mal)
si (mal > 0) { salir(1) }''' % (h(m), d, h(n)))

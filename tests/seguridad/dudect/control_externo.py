#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Control externo de dudect: el MISMO método de tests/seguridad/dudect/dudect.cfv
(tres clases con prueba nula, bloques en orden al azar, copia a un objeto
nuevo, Welch en línea, seis umbrales, tres corridas, el mismo veredicto)
aplicado a la criptografía de OpenSSL (hashlib/hmac y el paquete
«cryptography»), no a la de C-Forge.

    python3 tests/seguridad/dudect/control_externo.py aes|hmac|cbc [muestras] [corridas]

Sirve para separar el entorno del código: si en un mismo corredor OpenSSL
también da [FUGA] con este método, la causa es el corredor o el método; si
solo C-Forge da [FUGA], la causa está en C-Forge.
"""
import hashlib, hmac, math, os, random, sys, time
try: sys.stdout.reconfigure(encoding="utf-8")      # la consola de Windows no es UTF-8
except Exception: pass

def main():
    que = sys.argv[1] if len(sys.argv) > 1 else "hmac"
    n = int(sys.argv[2]) if len(sys.argv) > 2 else 20000
    corridas = int(sys.argv[3]) if len(sys.argv) > 3 else 3
    semilla = os.environ.get("DUDECT_SEMILLA") or os.urandom(8).hex()
    azar = random.Random(semilla)
    por = 16 if que == "aes" else 1
    if que in ("aes", "cbc"):
        from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
        from cryptography.hazmat.primitives import padding
    if que == "aes":
        clave = bytes(azar.getrandbits(8) for _ in range(32))
        cifrador = Cipher(algorithms.AES(clave), modes.ECB())
        fija = lambda: bytes(16)
        distinta = lambda: bytes(azar.getrandbits(8) for _ in range(16))
        def operar(e):
            c = cifrador.encryptor()
            return c.update(e)
    elif que == "hmac":
        fija = lambda: bytes(31) + b"\x01"
        distinta = lambda: b"\x7f" + bytes(azar.getrandbits(8) for _ in range(31))
        mensaje = b"un mensaje de prueba para dudect"
        def operar(e):
            return hmac.new(e, mensaje, hashlib.sha256).digest()
    elif que == "cbc":
        clave = hashlib.sha256(b"clave dudect").digest()
        iv = bytes(azar.getrandbits(8) for _ in range(16))
        rell = padding.PKCS7(128).padder()
        claro = rell.update(b"0123456789abcdef0123456789abcdef") + rell.finalize()
        c = Cipher(algorithms.AES(clave), modes.CBC(iv)).encryptor()
        ct = c.update(claro) + c.finalize()
        def alterado(pos):
            b = bytearray(ct)
            b[pos] ^= 0x05
            return bytes(b)
        fija = lambda: alterado(31)          # el relleno falla en su último byte
        distinta = lambda: alterado(16)      # el relleno falla en su primer byte
        def operar(e):
            d = Cipher(algorithms.AES(clave), modes.CBC(iv)).decryptor()
            claro = d.update(e) + d.finalize()
            try:
                u = padding.PKCS7(128).unpadder()
                u.update(claro); u.finalize()
            except ValueError:
                pass
    else:
        print("control externo: no conozco", que); sys.exit(64)
    print("datos: %s (OpenSSL) plataforma=%s semilla=%s" % (que, os.environ.get("DUDECT_PLATAFORMA", sys.platform), semilla))
    ordenes = [(0, 1, 2), (0, 2, 1), (1, 0, 2), (1, 2, 0), (2, 0, 1), (2, 1, 0)]
    reloj = time.perf_counter_ns

    def medir(c):
        xa = fija(); xb = distinta()
        e = bytes(bytearray(xb if c == 2 else xa))
        t0 = reloj()
        if por == 1: operar(e)
        else:
            for _ in range(por): operar(e)
        return (reloj() - t0) / 1000.0     # µs

    def corrida():
        inicial = 300 if n >= 3000 else n // 10 + 10
        lote = sorted(medir(c) for _ in range(inicial) for c in ordenes[azar.randrange(6)])
        total = len(lote)
        topes = [lote[total * p // 100] for p in (50, 75, 90, 95, 99)] + [1e18]
        est = [[[0, 0.0, 0.0] for _ in topes] for _ in range(3)]
        for _ in range(n):
            for c in ordenes[azar.randrange(6)]:
                t = medir(c)
                for u, tope in enumerate(topes):
                    if t <= tope:
                        e = est[c][u]
                        e[0] += 1
                        d = t - e[1]
                        e[1] += d / e[0]
                        e[2] += d * (t - e[1])
        def welch(x, y, u):
            a, b = est[x][u], est[y][u]
            if a[0] < 2 or b[0] < 2: return 0.0
            den = math.sqrt(a[2] / (a[0] - 1) / a[0] + b[2] / (b[0] - 1) / b[0])
            return abs(a[1] - b[1]) / den if den else 0.0
        return max(welch(0, 1, u) for u in range(6)), max(welch(0, 2, u) for u in range(6))

    nulas_mal = medidas_mal = 0
    peor_nula = peor_medida = 0.0
    for _ in range(corridas):
        nula, medida = corrida()
        nulas_mal += nula >= 4.5; medidas_mal += medida >= 4.5
        peor_nula = max(peor_nula, nula); peor_medida = max(peor_medida, medida)
    resumen = "%s (OpenSSL): peor nula |t| = %.2f · peor medida |t| = %.2f" % (que, peor_nula, peor_medida)
    if nulas_mal == 0 and medidas_mal == 0: print("[OK] " + resumen); sys.exit(0)
    if nulas_mal == 0 and medidas_mal >= 2: print("[FUGA] " + resumen); sys.exit(1)
    print("[RUIDO] " + resumen); sys.exit(2)
main()

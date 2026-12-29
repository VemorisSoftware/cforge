#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Control externo de dudect: el MISMO método de tests/seguridad/dudect/dudect.cfv
(cuatro clases simétricas con dos pruebas nulas, por lotes, sin nada que
dependa de la clase cerca del reloj, seis umbrales, tres corridas y el
mismo veredicto)
aplicado a la criptografía de OpenSSL (hashlib/hmac y el paquete
«cryptography»), no a la de C-Forge.

    python3 tests/seguridad/dudect/control_externo.py aes|hmac|cbc|sha512|hmac512|chacha|poly1305|rsa|
        sha384|sha|gcm|hkdf|pbkdf2 [muestras] [corridas]

Con DUDECT_MODELO=f2 o fi, los mismos datos fijos que dudect.cfv.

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
    elif que in ("sha512", "hmac512", "chacha", "poly1305"):
        fija = lambda: bytes(31) + b"\x01"
        distinta = lambda: b"\x7f" + bytes(azar.getrandbits(8) for _ in range(31))
        if que == "sha512":
            def operar(e): return hashlib.sha512(e).digest()
        elif que == "hmac512":
            def operar(e): return hmac.new(e, b"un mensaje de prueba para dudect", hashlib.sha512).digest()
        elif que == "chacha":
            from cryptography.hazmat.primitives.ciphers.aead import ChaCha20Poly1305
            nonce = bytes(azar.getrandbits(8) for _ in range(12))
            def operar(e): return ChaCha20Poly1305(e).encrypt(nonce, b"0123456789abcdef" * 4, None)
        else:
            from cryptography.hazmat.primitives.poly1305 import Poly1305
            def operar(e): return Poly1305.generate_tag(e, b"0123456789abcdef" * 4)
    elif que in ("sha384", "sha", "gcm", "hkdf", "pbkdf2"):
        largo = 256 if que == "gcm" else 32
        fija = lambda: bytes(largo - 1) + b"\x01"
        distinta = lambda: b"\x7f" + bytes(azar.getrandbits(8) for _ in range(largo - 1))
        if que == "gcm":
            from cryptography.hazmat.primitives.ciphers.aead import AESGCM
            gcm = AESGCM(bytes(azar.getrandbits(8) for _ in range(32)))
            nonce = bytes(azar.getrandbits(8) for _ in range(12))
            def operar(e): return gcm.encrypt(nonce, e, None)
        elif que == "hkdf":
            from cryptography.hazmat.primitives import hashes
            from cryptography.hazmat.primitives.kdf.hkdf import HKDF
            def operar(e): return HKDF(hashes.SHA256(), 32, b"sal de dudect", b"info de dudect").derive(e)
        elif que == "pbkdf2":
            def operar(e): return hashlib.pbkdf2_hmac("sha256", e, b"sal de dudect", 2, 32)
        else:
            resumir = hashlib.sha384 if que == "sha384" else hashlib.sha256
            def operar(e): return resumir(e).digest()
    elif que == "rsa":
        # la misma potencia que mide dudect.cfv (mismo módulo y misma base),
        # con la función de OpenSSL para exponentes secretos
        import ctypes, ctypes.util, re
        fuente = open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "dudect.cfv"), encoding="utf-8").read()
        modulo = bytes.fromhex(re.search(r'sea RSA_N = bytes_de_hex\("([0-9a-f]+)"', fuente).group(1))
        base = hashlib.sha512(b"dudect").digest() + hashlib.sha512(b"base").digest()
        ssl = ctypes.CDLL(ctypes.util.find_library("crypto"))
        for f in ("BN_new", "BN_CTX_new", "BN_bin2bn", "BN_MONT_CTX_new"): getattr(ssl, f).restype = ctypes.c_void_p
        ssl.BN_bin2bn.argtypes = [ctypes.c_char_p, ctypes.c_int, ctypes.c_void_p]
        ssl.BN_bn2binpad.argtypes = [ctypes.c_void_p, ctypes.c_char_p, ctypes.c_int]
        ssl.BN_MONT_CTX_set.argtypes = [ctypes.c_void_p] * 3
        ssl.BN_mod_exp_mont_consttime.argtypes = [ctypes.c_void_p] * 6
        ctx = ssl.BN_CTX_new(); bn_n = ssl.BN_bin2bn(modulo, 128, None); bn_b = ssl.BN_bin2bn(base, 128, None)
        mont = ssl.BN_MONT_CTX_new(); ssl.BN_MONT_CTX_set(mont, bn_n, ctx)
        bn_e = ssl.BN_new(); bn_r = ssl.BN_new(); sale = ctypes.create_string_buffer(128)
        # con el mismo largo en bits: OpenSSL recorre el exponente según su
        # largo, que no es secreto (dudect.cfv lo recorre siempre entero)
        fija = lambda: b"\x7f" + bytes(126) + b"\x01"
        distinta = lambda: b"\x7f" + bytes(azar.getrandbits(8) for _ in range(127))
        def operar(e):
            ssl.BN_bin2bn(e, 128, bn_e)
            if ssl.BN_mod_exp_mont_consttime(bn_r, bn_b, bn_e, bn_n, ctx, mont) != 1: raise RuntimeError("OpenSSL: la potencia falló")
            ssl.BN_bn2binpad(bn_r, sale, 128)
            return sale.raw
        prueba = distinta()
        if int.from_bytes(operar(prueba), "big") != pow(int.from_bytes(base, "big"), int.from_bytes(prueba, "big"), int.from_bytes(modulo, "big")):
            raise RuntimeError("OpenSSL: el control no calcula lo mismo")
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
    modelo = os.environ.get("DUDECT_MODELO", "")
    if modelo == "fc" and que == "rsa":
        fija = lambda: b"\x7f" + bytes(126) + b"\x01"
    if modelo == "fr":
        fija = lambda: uno
    if modelo in ("f2", "fi", "fr"):
        # dos datos fijos sin bytes en cero, o el mismo en las dos clases
        def sin_ceros(nombre):
            m = b"".join(hashlib.sha512((nombre + x).encode()).digest() for x in ("", " 2", " 3", " 4"))[:{"rsa": 128, "gcm": 256, "aes": 16}.get(que, 32)]
            return b"\x7f" + bytes(0x5a if c == 0 else c for c in m)[1:]
        uno = sin_ceros("dudect fija")
        dos = uno if modelo == "fi" else sin_ceros("dudect otra")
        fija = lambda: uno
        if modelo != "fr": distinta = lambda: dos
    print("datos: %s (OpenSSL) plataforma=%s semilla=%s" % (que, os.environ.get("DUDECT_PLATAFORMA", sys.platform), semilla))
    reloj = time.perf_counter_ns
    LOTE = 240

    def lote():
        # primero todas las entradas y sus clases; después se mide, sin nada
        # que dependa de la clase cerca del reloj
        entradas, clases, tiempos = [], [], [0.0] * LOTE
        for _ in range(LOTE):
            c = azar.randrange(4)
            xa = fija(); xb = distinta()
            entradas.append(bytes(bytearray(xb if c >= 2 else xa)))
            clases.append(c)
        for i in range(LOTE):
            e = entradas[i]
            t0 = reloj()
            if por == 1: operar(e)
            else:
                for _ in range(por): operar(e)
            tiempos[i] = (reloj() - t0) / 1000.0     # µs
        return tiempos, clases

    def corrida():
        inicial = sorted(t for _ in range(4) for t in lote()[0])
        total = len(inicial)
        topes = [inicial[total * p // 100] for p in (50, 75, 90, 95, 99)] + [1e18]
        est = [[[0, 0.0, 0.0] for _ in topes] for _ in range(6)]
        for _ in range(4 * n // LOTE + 1):
            tiempos, clases = lote()
            for t, c in zip(tiempos, clases):
                for g in (c, 4 + c // 2):
                    for u, tope in enumerate(topes):
                        if t <= tope:
                            e = est[g][u]
                            e[0] += 1
                            d = t - e[1]
                            e[1] += d / e[0]
                            e[2] += d * (t - e[1])
        def welch(x, y, u):
            a, b = est[x][u], est[y][u]
            if a[0] < 2 or b[0] < 2: return 0.0
            den = math.sqrt(a[2] / (a[0] - 1) / a[0] + b[2] / (b[0] - 1) / b[0])
            return abs(a[1] - b[1]) / den if den else 0.0
        mayor = lambda x, y: max(welch(x, y, u) for u in range(6))
        return max(mayor(0, 1), mayor(2, 3)), mayor(4, 5)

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

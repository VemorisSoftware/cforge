#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
"""Convierte los vectores de Wycheproof (https://github.com/C2SP/wycheproof,
Apache 2.0) al archivo compacto que lee tests/wycheproof/prueba.cfv.

    python3 herramientas/seguridad/wycheproof.py RUTA/wycheproof

Una línea por vector: algoritmo, número del vector en su archivo, resultado
(V válido, I inválido, A aceptable) y los campos en hexadecimal ("-" si va
vacío). Los vectores que la biblioteca no puede expresar (claves de 192 bits,
nonces de otro largo, claves públicas en codificaciones que no acepta) no se
copian, y se cuentan en tests/wycheproof/LEEME.md.
"""
import json, sys, os, subprocess, collections

raiz = sys.argv[1]
aqui = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'tests', 'wycheproof')
lineas, cuenta, fuera = [], collections.Counter(), collections.Counter()

def h(x): return x if x else '-'
def leer(nombre): return json.load(open(os.path.join(raiz, 'testvectors_v1', nombre + '_test.json')))
def poner(alg, t, *campos):
    lineas.append('\t'.join([alg, str(t['tcId']), t['result'][0].upper()] + [h(c) for c in campos]))
    cuenta[alg] += 1
def escalar(hexa, largo):
    b = bytes.fromhex(hexa).lstrip(b'\x00')
    return None if len(b) > largo else b.rjust(largo, b'\x00').hex()

for alg, archivo in (('ecdsa_p256', 'ecdsa_secp256r1_sha256_p1363'), ('ecdsa_k1', 'ecdsa_secp256k1_sha256_p1363'),
                     ('ecdsa_p256_der', 'ecdsa_secp256r1_sha256'), ('ecdsa_p384_der', 'ecdsa_secp384r1_sha384'), ('ed25519', 'ed25519')):
    for g in leer(archivo)['testGroups']:
        pub = g['publicKey'].get('uncompressed') or g['publicKey'].get('pk')
        for t in g['tests']: poner(alg, t, pub, t['msg'], t['sig'])
for alg, archivo, largo in (('ecdh_p256', 'ecdh_secp256r1_ecpoint', 32), ('ecdh_p384', 'ecdh_secp384r1_ecpoint', 48), ('ecdh_k1', 'ecdh_secp256k1', 32)):
    for g in leer(archivo)['testGroups']:
        for t in g['tests']:
            pub, priv = t['public'], escalar(t['private'], largo)
            if alg == 'ecdh_k1':
                # solo la clave pública estándar: SubjectPublicKeyInfo con el punto sin comprimir
                pre = '3056301006072a8648ce3d020106052b8104000a034200'
                if not (pub.startswith(pre) and len(pub) == len(pre) + 130): fuera[alg] += 1; continue
                pub = pub[len(pre):]
            if priv is None: fuera[alg] += 1; continue
            poner(alg, t, pub, priv, t['shared'])
for g in leer('x25519')['testGroups']:
    for t in g['tests']: poner('x25519', t, t['public'], t['private'], t['shared'])
for alg, archivo, iv in (('aes_gcm', 'aes_gcm', 96), ('chacha', 'chacha20_poly1305', 96), ('xchacha', 'xchacha20_poly1305', 192)):
    for g in leer(archivo)['testGroups']:
        for t in g['tests']:
            if g['ivSize'] != iv or g['tagSize'] != 128 or g['keySize'] not in (128, 256): fuera[alg] += 1; continue
            poner(alg, t, t['key'], t['iv'], t['aad'], t['msg'], t['ct'] + t['tag'])
for alg, archivo in (('rsa_pkcs1', 'rsa_signature_2048_sha256'), ('rsa_pss', 'rsa_pss_2048_sha256_mgf1_32')):
    for g in leer(archivo)['testGroups']:
        for t in g['tests']: poner(alg, t, g['publicKey']['modulus'], g['publicKey']['publicExponent'], t['msg'], t['sig'])
# HMAC: también los códigos recortados (se compara el principio)
for alg in ('hmac_sha256', 'hmac_sha384', 'hmac_sha512'):
    for g in leer(alg)['testGroups']:
        for t in g['tests']: poner(alg, t, t['key'], t['msg'], t['tag'])
for alg in ('hkdf_sha256', 'hkdf_sha512'):
    for g in leer(alg)['testGroups']:
        for t in g['tests']: poner(alg, t, t['ikm'], t['salt'], t['info'], '%x' % t['size'], t['okm'])
for g in leer('pbkdf2_hmacsha256')['testGroups']:
    for t in g['tests']:
        # los de millones de iteraciones tardarían minutos
        if t['iterationCount'] > 100000: fuera['pbkdf2_sha256'] += 1; continue
        poner('pbkdf2_sha256', t, t['password'], t['salt'], '%x' % t['iterationCount'], '%x' % t['dkLen'], t['dk'])

open(os.path.join(aqui, 'vectores.tsv'), 'w').write('\n'.join(lineas) + '\n')
commit = subprocess.run(['git', '-C', raiz, 'log', '-1', '--format=%H %cd', '--date=short'], capture_output=True, text=True).stdout.strip()
print('commit de Wycheproof:', commit)
for a in cuenta: print('%-16s %5d vectores, %d sin copiar' % (a, cuenta[a], fuera[a]))
print('total', sum(cuenta.values()), 'sin copiar', sum(fuera.values()))

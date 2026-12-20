import os, random
from cryptography.hazmat.primitives.ciphers.aead import AESGCM
from cryptography.hazmat.primitives.ciphers import Cipher, algorithms, modes
random.seed(20261220)
def rb(n): return bytes(random.randrange(256) for _ in range(n))
L=[]
L.append('// AES de tiempo constante (6.28.1): vectores de AES-GCM y de AES por bloque.')
L.append('// · Casos de prueba de la especificación de GCM (McGrew y Viega; NIST SP 800-38D):')
L.append('//   1 a 4 (AES-128) y 13 a 16 (AES-256), los de nonce de 96 bits.')
L.append('// · 96 vectores con claves, nonces, textos y datos asociados de largos variados,')
L.append('//   y 40 bloques sueltos, calculados con OpenSSL (por la biblioteca «cryptography»')
L.append('//   de Python; el generador usa la semilla 20261220).')
L.append('// Cada vector se cifra, se compara y se descifra; una etiqueta alterada se rechaza.')
L.append('importar "crypto"')
L.append('sea x = bytes_de_hex')
L.append('sea n = 0')
L.append('funcion gcm(k, iv, pt, aad, esperado, que) {')
L.append('    sea a = nulo')
L.append('    si (aad != "") { a = x(aad) }')
L.append('    sea c = aes_gcm_cifrar(x(k), x(iv), x(pt), a)')
L.append('    afirmar(hex_de_bytes(c) == esperado, que + ": " + hex_de_bytes(c) + " != " + esperado)')
L.append('    afirmar(hex_de_bytes(aes_gcm_descifrar(x(k), x(iv), c, a)) == pt, que + ": no descifra")')
L.append('    sea malo = x(subtexto(esperado, 0, longitud(esperado) - 2) + si(subtexto(esperado, longitud(esperado) - 2, longitud(esperado)) == "00", "01", "00"))')
L.append('    sea rechazo = falso')
L.append('    intentar { aes_gcm_descifrar(x(k), x(iv), malo, a) } capturar (e) { rechazo = verdadero }')
L.append('    afirmar(rechazo, que + ": aceptó una etiqueta alterada")')
L.append('    n = n + 1')
L.append('}')
L.append('funcion bloque(k, pt, esperado, que) {')
L.append('    afirmar(hex_de_bytes(aes_bloque(x(k), x(pt))) == esperado, que)')
L.append('    n = n + 1')
L.append('}')
def gcm(k,iv,pt,aad,name):
    c=AESGCM(k).encrypt(iv,pt,aad if aad else None)
    L.append('gcm("%s", "%s", "%s", "%s", "%s", "%s")'%(k.hex(),iv.hex(),pt.hex(),aad.hex(),c.hex(),name))
    return c
P=bytes.fromhex("d9313225f88406e5a55909c5aff5269a86a7a9531534f7da2e4c303d8a318a721c3c0c95956809532fcf0e2449a6b525b16aedf5aa0de657ba637b391aafd255")
A=bytes.fromhex("feedfacedeadbeeffeedfacedeadbeefabaddad2")
IV=bytes.fromhex("cafebabefacedbaddecaf888")
K128=bytes.fromhex("feffe9928665731c6d6a8f9467308308"); K256=K128+K128
z=bytes
c=gcm(z(16),z(12),b"",b"","GCM caso 1"); assert c.hex()=="58e2fccefa7e3061367f1d57a4e7455a"
gcm(z(16),z(12),z(16),b"","GCM caso 2")
gcm(K128,IV,P,b"","GCM caso 3")
c=gcm(K128,IV,P[:60],A,"GCM caso 4"); assert c.hex().endswith("5bc94fbc3221a5db94fae95ae7121a47")
c=gcm(z(32),z(12),b"",b"","GCM caso 13"); assert c.hex()=="530f8afbc74536b9a963b4f1c4cb738b"
gcm(z(32),z(12),z(16),b"","GCM caso 14")
gcm(K256,IV,P,b"","GCM caso 15")
c=gcm(K256,IV,P[:60],A,"GCM caso 16"); assert c.hex().endswith("76fc6ece0f4e1768cddf8853bb2d551b")
i=0
for kl in (16,32):
    for pl in (0,1,15,16,17,31,32,33,64,100,255,300):
        for al in (0,1,20,33):
            i+=1
            gcm(rb(kl),rb(12),rb(pl),rb(al),"GCM %d (clave %d, texto %d, datos %d)"%(i,kl*8,pl,al))
for j in range(40):
    k=rb(16 if j%2==0 else 32); pt=rb(16)
    e=Cipher(algorithms.AES(k),modes.ECB()).encryptor(); c=e.update(pt)+e.finalize()
    L.append('bloque("%s", "%s", "%s", "bloque %d")'%(k.hex(),pt.hex(),c.hex(),j+1))
L.append('// AES-CBC (la caja S inversa): ida y vuelta')
L.append('para i en rango(0, 20) {')
L.append('    sea t = ""')
L.append('    para j en rango(0, i * 7 + 1) { t = t + "á€x" }')
L.append('    afirmar(aes_descifrar("clave " + i, aes_cifrar("clave " + i, t)) == t, "AES-CBC ida y vuelta " + i)')
L.append('    n = n + 1')
L.append('}')
L.append('mostrar("[OK] AES de tiempo constante: " + n + " vectores (GCM de la especificación, GCM y bloques contra OpenSSL, CBC ida y vuelta)")')
open('/tmp/v626-main/tests/cfv/32_aes_vectores.cfv','w').write("\n".join(L)+"\n")

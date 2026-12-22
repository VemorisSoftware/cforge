#!/usr/bin/env python3
"""Cliente HTTP (http_solicitud y el módulo red) contra un servidor hostil:
límites de cabeceras y de cuerpo, Content-Length y chunked estrictos y plazo
total. Cada caso tiene que terminar en un error capturable o en la respuesta
correcta, y ninguno puede colgarse ni llenar la memoria.

    python3 tests/red/cliente_limites.py ./cforge
"""
import os, socket, subprocess, sys, tempfile, threading, time

CF = os.path.abspath(sys.argv[1])
ENV = dict(os.environ, CFORGE_STDLIB=os.path.abspath("stdlib"), CFORGE_AVISOS_7="0")
CAB = b"HTTP/1.1 200 OK\r\n"

def responder(ruta, c):
    if ruta == "/normal": c.sendall(CAB + b"Content-Length: 5\r\n\r\nhola!")
    elif ruta == "/chunked": c.sendall(CAB + b"Transfer-Encoding: chunked\r\n\r\n4;ext=1\r\nhola\r\n1\r\n!\r\n0\r\nX-Final: 1\r\n\r\n")
    elif ruta == "/cabeceras": c.sendall(CAB + b"X-A: " + b"a" * 200000 + b"\r\n\r\nx")
    elif ruta == "/grande": c.sendall(CAB + b"Content-Length: 5000\r\n\r\n" + b"a" * 5000)
    elif ruta == "/chunked-grande": c.sendall(CAB + b"Transfer-Encoding: chunked\r\n\r\n" + b"3e8\r\n" + b"a" * 1000 + b"\r\n" * 1 + b"3e8\r\n" + b"a" * 1000 + b"\r\n0\r\n\r\n")
    elif ruta == "/infinito":
        c.sendall(CAB + b"\r\n")
        try:
            for _ in range(200000): c.sendall(b"a" * 65536)
        except OSError: pass
    elif ruta == "/corto": c.sendall(CAB + b"Content-Length: 50\r\n\r\ncorto")
    elif ruta == "/cl-doble": c.sendall(CAB + b"Content-Length: 5\r\nContent-Length: 3\r\n\r\nhola!")
    elif ruta == "/cl-igual": c.sendall(CAB + b"Content-Length: 5\r\nContent-Length: 5\r\n\r\nhola!")
    elif ruta == "/cl-letras": c.sendall(CAB + b"Content-Length: 5abc\r\n\r\nhola!")
    elif ruta == "/cl-negativo": c.sendall(CAB + b"Content-Length: -5\r\n\r\nhola!")
    elif ruta == "/te-cl": c.sendall(CAB + b"Content-Length: 5\r\nTransfer-Encoding: chunked\r\n\r\n5\r\nhola!\r\n0\r\n\r\n")
    elif ruta == "/te-raro": c.sendall(CAB + b"Transfer-Encoding: gzip, chunked\r\n\r\n5\r\nhola!\r\n0\r\n\r\n")
    elif ruta == "/chunk-malo": c.sendall(CAB + b"Transfer-Encoding: chunked\r\n\r\n5 \r\nhola!\r\n0\r\n\r\n")
    elif ruta == "/chunk-sin-fin": c.sendall(CAB + b"Transfer-Encoding: chunked\r\n\r\n5\r\nhola!\r\n")
    elif ruta == "/chunk-sin-cierre": c.sendall(CAB + b"Transfer-Encoding: chunked\r\n\r\n5\r\nhola!XX0\r\n\r\n")
    elif ruta == "/estado": c.sendall(b"HOLA 200 OK\r\n\r\nx")
    elif ruta == "/cabecera-rota": c.sendall(CAB + b"sin dos puntos\r\n\r\nx")
    elif ruta == "/vacio": pass
    elif ruta == "/lento":
        c.sendall(CAB + b"Content-Length: 100\r\n\r\n")
        try:
            for _ in range(100): c.sendall(b"a"); time.sleep(0.2)
        except OSError: pass
    elif ruta == "/204": c.sendall(b"HTTP/1.1 204 No Content\r\n\r\n")

def atender(c):
    try:
        c.settimeout(10)
        d = b""
        while b"\r\n\r\n" not in d:
            x = c.recv(4096)
            if not x: return
            d += x
        responder(d.split(b" ")[1].decode(), c)
    except OSError: pass
    finally:
        try: c.close()
        except OSError: pass

srv = socket.socket(); srv.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
srv.bind(("127.0.0.1", 0)); srv.listen(16)
PUERTO = srv.getsockname()[1]
def bucle():
    while True:
        try: c, _ = srv.accept()
        except OSError: return
        threading.Thread(target=atender, args=(c,), daemon=True).start()
threading.Thread(target=bucle, daemon=True).start()

CASOS = [  # ruta, opciones, lo que tiene que salir
    ("/normal", "{}", "200 hola!"),
    ("/chunked", "{}", "200 hola!"),
    ("/cl-igual", "{}", "200 hola!"),
    ("/204", "{}", "204 "),
    ("/cabeceras", "{}", "ERROR: http_solicitud: las cabeceras de la respuesta pasan del límite de 65536 bytes"),
    ("/grande", '{"max_cuerpo": 1000}', "ERROR: http_solicitud: el cuerpo de la respuesta pasa del límite de 1000 bytes"),
    ("/grande", '{"max_cuerpo": 5000}', "200 5000 bytes"),
    ("/chunked-grande", '{"max_cuerpo": 1500}', "ERROR: http_solicitud: el cuerpo de la respuesta pasa del límite de 1500 bytes"),
    ("/infinito", '{"max_cuerpo": 100000}', "ERROR: http_solicitud: el cuerpo de la respuesta pasa del límite de 100000 bytes"),
    ("/corto", "{}", "ERROR: http_solicitud: respuesta incompleta (llegaron 5 de 50 bytes)"),
    ("/cl-doble", "{}", "ERROR: http_solicitud: respuesta inválida (Content-Length repetido y distinto)"),
    ("/cl-letras", "{}", "ERROR: http_solicitud: respuesta inválida (Content-Length)"),
    ("/cl-negativo", "{}", "ERROR: http_solicitud: respuesta inválida (Content-Length)"),
    ("/te-cl", "{}", "ERROR: http_solicitud: respuesta inválida (Content-Length y Transfer-Encoding a la vez)"),
    ("/te-raro", "{}", "ERROR: http_solicitud: respuesta inválida (Transfer-Encoding no soportado"),
    ("/chunk-malo", "{}", "ERROR: http_solicitud: respuesta inválida (tamaño de chunk)"),
    ("/chunk-sin-fin", "{}", "ERROR: http_solicitud: respuesta incompleta"),
    ("/chunk-sin-cierre", "{}", "ERROR: http_solicitud: respuesta inválida (chunk sin cierre)"),
    ("/estado", "{}", "ERROR: http_solicitud: respuesta inválida (línea de estado)"),
    ("/cabecera-rota", "{}", "ERROR: http_solicitud: respuesta inválida (cabecera mal formada)"),
    ("/vacio", "{}", "ERROR: http_solicitud: el servidor cerró la conexión sin responder"),
    ("/lento", '{"plazo_ms": 1500}', "ERROR: http_solicitud: se agotó el plazo de 1500 ms"),
    ("/normal", "{}", "200 hola!"),
]
fuente = 'importar "red"\nfuncion caso(ruta, opciones) {\n    sea t0 = tiempo_ms()\n    intentar {\n        sea r = http_solicitud("GET", "http://127.0.0.1:%d" + ruta, opciones)\n        sea c = r["cuerpo"]\n        si (longitud(c) > 100) { c = longitud(c) + " bytes" }\n        mostrar(r["estado"] + " " + c + " | " + (tiempo_ms() - t0))\n    } capturar (e) { mostrar("ERROR: " + e + " | " + (tiempo_ms() - t0)) }\n}\n' % PUERTO
for ruta, opciones, _ in CASOS: fuente += 'caso("%s", %s)\n' % (ruta, opciones)
fuente += 'intentar { mostrar(get("http://127.0.0.1:%d/normal")["cuerpo"]) } capturar (e) { mostrar("ERROR: " + e) }\n' % PUERTO
with tempfile.NamedTemporaryFile("w", suffix=".cfv", delete=False) as f: f.write(fuente)
t = time.time()
r = subprocess.run([CF, f.name], env=ENV, capture_output=True, text=True, timeout=120)
os.unlink(f.name)
lineas = r.stdout.strip().split("\n")
fallas = 0
for (ruta, opciones, esperado), linea in zip(CASOS, lineas):
    texto, _, ms = linea.rpartition(" | ")
    bien = texto.startswith(esperado) and int(ms) < 8000
    print(("  ✓ " if bien else "  ✗ ") + ruta + " " + opciones + " → " + texto[:110] + ("" if bien else "   (se esperaba: " + esperado + "; " + ms + " ms)"))
    fallas += not bien
if len(lineas) != len(CASOS) + 1 or lineas[-1] != "hola!":
    print("  ✗ el programa no terminó bien:", r.stdout[-300:], r.stderr[-300:]); fallas += 1
if fallas: sys.exit(1)
print("✓ cliente HTTP: %d respuestas hostiles, todas con error capturable o respuesta correcta (%.1f s)" % (len(CASOS), time.time() - t))

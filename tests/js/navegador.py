#!/usr/bin/env python3
"""tests/js/navegador.py COMPILADOR — C-Forge desde JavaScript en un navegador
real (Chromium headless): los casos de casos.mjs con frontera.cfv compilado
con --wasm, y el ejemplo de TypeScript de ejemplos/typescript/navegador con el
paquete de --npm."""
import os, shutil, subprocess, sys, tempfile, threading, http.server, functools, json
from playwright.sync_api import sync_playwright

CF = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else "./cforge")
RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
d = tempfile.mkdtemp()
env = dict(os.environ, CFORGE_STDLIB=os.path.join(RAIZ, "stdlib"))
for f in ("casos.mjs", "navegador.html"): shutil.copy(os.path.join(RAIZ, "tests/js", f), d)
subprocess.run([CF, "build", os.path.join(RAIZ, "tests/js/frontera.cfv"), "--wasm", "--release", "-o", "f"], cwd=d, env=env, check=True, capture_output=True)
ej = os.path.join(d, "ej")
shutil.copytree(os.path.join(RAIZ, "ejemplos/typescript/navegador"), ej)
subprocess.run([CF, "build", os.path.join(RAIZ, "ejemplos/typescript/texto.cfv"), "--npm", "--release", "-o", "texto-cfv"], cwd=ej, env=env, check=True, capture_output=True)
# main.js: tsc si está; si no, el mismo código sin las anotaciones de tipos
tsc = shutil.which("tsc")
if tsc: subprocess.run([tsc, "-p", "."], cwd=ej, check=True)
else:
    import re
    ts = open(os.path.join(ej, "main.ts"), encoding="utf-8").read()
    ts = ts.replace("<HTMLTextAreaElement>", "").replace("<HTMLPreElement>", "").replace(")!;", ");").replace("(): void", "()")
    open(os.path.join(ej, "main.js"), "w", encoding="utf-8").write(ts)

class Silencioso(http.server.SimpleHTTPRequestHandler):
    extensions_map = {**http.server.SimpleHTTPRequestHandler.extensions_map, ".mjs": "text/javascript", ".wasm": "application/wasm"}
    def log_message(self, *a): pass
srv = http.server.ThreadingHTTPServer(("127.0.0.1", 0), functools.partial(Silencioso, directory=d))
threading.Thread(target=srv.serve_forever, daemon=True).start()
base = f"http://127.0.0.1:{srv.server_address[1]}"

with sync_playwright() as p:
    b = p.chromium.launch(); pg = b.new_page(); errores = []
    pg.on("pageerror", lambda e: errores.append(str(e)))
    pg.goto(base + "/navegador.html")
    pg.wait_for_selector("body[data-resultado]", state="attached", timeout=120000)
    r = json.loads(pg.get_attribute("body", "data-resultado"))
    assert r["fallas"] == 0, r["lineas"]
    assert not errores, errores
    pg.goto(base + "/ej/index.html")
    pg.wait_for_selector("body[data-listo='1']", timeout=30000)
    s = pg.inner_text("#salida")
    assert "palabras: 5" in s and "título: Hola Desde C-forge Y Typescript" in s, s
    assert "sha-256: ee12f74ac5f5fc9cc084b9ac3314c375534a8e61981591b1d21b2fef20ee1772" in s, s
    pg.fill("#entrada", ""); pg.wait_for_timeout(100)
    s = pg.inner_text("#salida")
    assert "palabras: 0" in s and "error: el total no puede ser cero" in s, s
    assert not errores, errores
    version = b.version
    b.close()
srv.shutdown(); shutil.rmtree(d)
print(f"  ✓ navegador (Chromium {version}): {r['casos']} casos de frontera JS ↔ C-Forge y el ejemplo de TypeScript con el paquete npm")

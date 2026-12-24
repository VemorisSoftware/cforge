#!/usr/bin/env python3
# benchmarks/librerias/correctitud/regex_casos.py — convierte la suite TOML de
# rust-lang/regex (testdata/) en casos.json para regex.cfv. Solo toma los
# casos con una regex y opciones por defecto; cuenta y descarta el resto.
# Uso: python3 -I regex_casos.py <ruta a regex/testdata> > casos.json
import glob, json, os, sys, tomllib
OK = {"unicode": True, "utf8": True, "match-kind": "leftmost-first", "search-kind": "leftmost", "anchored": False}
casos, omitidos, total = [], {}, 0
for f in sorted(glob.glob(os.path.join(sys.argv[1], "**/*.toml"), recursive=True)):
    for t in tomllib.load(open(f, "rb")).get("test", []):
        total += 1
        motivo = None if isinstance(t.get("regex"), str) else "varias_regex"
        for k in ("anchored", "case-insensitive", "unescape", "line-terminator", "bounds", "match-limit", "utf8", "search-kind", "match-kind", "unicode"):
            if k in t and OK.get(k, "__") != t[k]: motivo = motivo or "opcion_" + k
        if motivo: omitidos[motivo] = omitidos.get(motivo, 0) + 1; continue
        hb, esp, ok = t["haystack"].encode(), [], True
        for m in t.get("matches", []):
            if isinstance(m, dict): m = m["span"]
            if m and isinstance(m[0], list): m = m[0]
            try: esp.append(hb[m[0]:m[1]].decode())
            except Exception: ok = False; break
        if not ok: omitidos["span_no_utf8"] = omitidos.get("span_no_utf8", 0) + 1; continue
        casos.append({"archivo": os.path.relpath(f, sys.argv[1]), "nombre": t["name"], "regex": t["regex"], "texto": t["haystack"], "compila": t.get("compiles", True), "esperados": esp})
json.dump(casos, sys.stdout, ensure_ascii=False)
print(f"total {total}, usables {len(casos)}, omitidos {omitidos}", file=sys.stderr)

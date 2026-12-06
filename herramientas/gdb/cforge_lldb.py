# C-Forge para lldb: muestra los valores del lenguaje (tipo "valor").
# Uso: command script import cforge_lldb.py  (cforge depurar lo hace solo)
import struct

import lldb

_LIMITE = 64


def _u64(proceso, direccion):
    error = lldb.SBError()
    v = proceso.ReadUnsignedFromMemory(direccion, 8, error)
    if not error.Success():
        raise MemoryError()
    return v


def _texto_crudo(p, s):
    largo = min(_u64(p, s), 4096)
    if largo == 0:
        return ""
    error = lldb.SBError()
    datos = p.ReadMemory(_u64(p, s + 16), largo, error)
    return datos.decode("utf-8", "replace") if error.Success() else "?"


def describir(p, v, nivel=0):
    v &= 0xFFFFFFFFFFFFFFFF
    if v == 0:
        return "nulo"
    if v == 2:
        return "falso"
    if v == 4:
        return "verdadero"
    if v & 1:
        n = v - (1 << 64) if v >= (1 << 63) else v
        return str(n >> 1)
    if nivel > 4:
        return "…"
    try:
        tipo = _u64(p, v)
        dato = _u64(p, v + 8)
        if tipo == 1:
            return '"%s"' % _texto_crudo(p, dato)
        if tipo == 4:
            return repr(struct.unpack("<d", struct.pack("<Q", dato))[0])
        if tipo == 2:
            n = _u64(p, dato)
            base = _u64(p, dato + 16)
            partes = [describir(p, _u64(p, base + 8 * i), nivel + 1) for i in range(min(n, _LIMITE))]
            if n > _LIMITE:
                partes.append("… (%d)" % n)
            return "[" + ", ".join(partes) + "]"
        if tipo == 3:
            f8 = _u64(p, dato + 8)
            if f8 & 7 == 4:
                # reenvío de un objeto chico que pasó a su propio bloque
                dato = f8 - 4
                f8 = _u64(p, dato + 8)
            if f8 & 1:
                # objeto compacto: [vivos][forma | 1 (| 2 si es chico)][valores…]; claves en la forma
                n = _u64(p, dato)
                cb = _u64(p, _u64(p, (f8 & ~3) + 8) + 16)
                vb = dato + 16
            else:
                claves = _u64(p, dato + 24)
                n = _u64(p, claves)
                vb = _u64(p, _u64(p, dato + 32) + 16)
                cb = _u64(p, claves + 16)
            par, orden = {}, []
            for i in range(min(n, _LIMITE)):
                k = _u64(p, cb + 8 * i)
                if k:
                    nombre = _texto_crudo(p, k)
                    par[nombre] = _u64(p, vb + 8 * i)
                    orden.append(nombre)
            if "__variante" in par and "__enum" in par:
                r = describir(p, par["__enum"]).strip('"') + "." + describir(p, par["__variante"]).strip('"')
                campos = [c for c in orden if not c.startswith("__")]
                if campos:
                    r += "(" + ", ".join(describir(p, par[c], nivel + 1) for c in campos) + ")"
                return r
            prefijo = describir(p, par["__clase"]).strip('"') + " " if "__clase" in par else ""
            return prefijo + "{" + ", ".join('"%s": %s' % (k, describir(p, par[k], nivel + 1)) for k in orden if k != "__clase") + "}"
        if tipo == 7:
            return "<funcion>"
        if tipo == 12:
            return "<entero grande>"
    except MemoryError:
        pass
    return "<valor 0x%x>" % v


def resumen(valor, _dict):
    return describir(valor.GetProcess(), valor.GetValueAsUnsigned())


def __lldb_init_module(depurador, _dict):
    depurador.HandleCommand("type summary add -F cforge_lldb.resumen valor")

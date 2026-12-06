# C-Forge para gdb: muestra los valores del lenguaje (tipo "valor") como
# C-Forge los imprime. Se carga solo desde los ejecutables de
# "cforge build -g" (sección .debug_gdb_scripts) o con: source cforge_gdb.py
import gdb

_LIMITE = 64


def _u64(direccion):
    return int(gdb.parse_and_eval("*(unsigned long long *)%d" % direccion)) & 0xFFFFFFFFFFFFFFFF


def _texto_crudo(s):
    largo = _u64(s)
    datos = _u64(s + 16)
    if largo > 4096:
        largo = 4096
    if largo == 0:
        return ""
    mem = gdb.selected_inferior().read_memory(datos, largo)
    return bytes(mem).decode("utf-8", "replace")


def _con_signo(v):
    return v - (1 << 64) if v >= (1 << 63) else v


def describir(v, nivel=0):
    v &= 0xFFFFFFFFFFFFFFFF
    if v == 0:
        return "nulo"
    if v == 2:
        return "falso"
    if v == 4:
        return "verdadero"
    if v & 1:
        return str(_con_signo(v) >> 1)
    if nivel > 4:
        return "…"
    try:
        tipo = _u64(v)
        dato = _u64(v + 8)
    except gdb.MemoryError:
        return "<0x%x>" % v
    if tipo == 1:
        return '"%s"' % _texto_crudo(dato)
    if tipo == 4:
        import struct
        return repr(struct.unpack("<d", struct.pack("<Q", dato))[0])
    if tipo == 2:
        n = _u64(dato)
        base = _u64(dato + 16)
        partes = [describir(_u64(base + 8 * i), nivel + 1) for i in range(min(n, _LIMITE))]
        if n > _LIMITE:
            partes.append("… (%d)" % n)
        return "[" + ", ".join(partes) + "]"
    if tipo == 3:
        f8 = _u64(dato + 8)
        if f8 & 7 == 4:
            # reenvío de un objeto chico que pasó a su propio bloque
            dato = f8 - 4
            f8 = _u64(dato + 8)
        if f8 & 1:
            # objeto compacto: [vivos][forma | 1 (| 2 si es chico)][valores…]; claves en la forma
            n = _u64(dato)
            cb = _u64(_u64((f8 & ~3) + 8) + 16)
            vb = dato + 16
        else:
            claves = _u64(dato + 24)
            n = _u64(claves)
            cb = _u64(claves + 16)
            vb = _u64(_u64(dato + 32) + 16)
        par = {}
        orden = []
        for i in range(min(n, _LIMITE)):
            k = _u64(cb + 8 * i)
            if k == 0:
                continue
            nombre = _texto_crudo(k)
            par[nombre] = _u64(vb + 8 * i)
            orden.append(nombre)
        if "__variante" in par and "__enum" in par:
            r = describir(par["__enum"], nivel + 1).strip('"') + "." + describir(par["__variante"], nivel + 1).strip('"')
            campos = [c for c in orden if not c.startswith("__")]
            if campos:
                r += "(" + ", ".join(describir(par[c], nivel + 1) for c in campos) + ")"
            return r
        prefijo = ""
        if "__clase" in par:
            prefijo = describir(par["__clase"], nivel + 1).strip('"') + " "
        return prefijo + "{" + ", ".join('"%s": %s' % (k, describir(par[k], nivel + 1)) for k in orden if k != "__clase") + "}"
    if tipo == 7:
        return "<funcion>"
    if tipo == 12:
        return "<entero grande>"
    return "<valor 0x%x>" % v


class ImpresorValor:
    def __init__(self, val):
        self.val = val

    def to_string(self):
        return describir(int(self.val))


def _buscar(val):
    if val.type.name == "valor" or val.type.unqualified().name == "valor":
        return ImpresorValor(val)
    return None


gdb.pretty_printers.append(_buscar)

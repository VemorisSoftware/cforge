#!/usr/bin/env python3
"""Ejecuta una orden con stderr (y, si se pide, stdout) en una seudoterminal y
escribe en stdout del propio script lo que la orden escribió en la terminal.

  seudoterminal.py [--ancho N] [--stdout-tubo archivo] -- orden args…

Con --stdout-tubo, la salida estándar de la orden va a ese archivo (una
tubería, no la terminal): así se comprueba que la barra no se mezcla con ella.
"""
import os, pty, sys, struct, fcntl, termios, select

def main():
    a = sys.argv[1:]
    ancho = 100
    tubo = None
    while a and a[0] != "--":
        if a[0] == "--ancho":
            ancho = int(a[1]); a = a[2:]
        elif a[0] == "--stdout-tubo":
            tubo = a[1]; a = a[2:]
        else:
            sys.exit("opción desconocida: " + a[0])
    orden = a[1:]
    amo, esclavo = pty.openpty()
    fcntl.ioctl(esclavo, termios.TIOCSWINSZ, struct.pack("HHHH", 40, ancho, 0, 0))
    pid = os.fork()
    if pid == 0:
        os.close(amo)
        os.dup2(esclavo, 2)
        if tubo is None:
            os.dup2(esclavo, 1)
        else:
            fd = os.open(tubo, os.O_WRONLY | os.O_CREAT | os.O_TRUNC, 0o644)
            os.dup2(fd, 1)
        nulo = os.open(os.devnull, os.O_RDONLY)
        os.dup2(nulo, 0)
        os.execvp(orden[0], orden)
    os.close(esclavo)
    datos = b""
    while True:
        try:
            r, _, _ = select.select([amo], [], [], 60)
            if not r:
                break
            trozo = os.read(amo, 65536)
        except OSError:
            break
        if not trozo:
            break
        datos += trozo
    _, estado = os.waitpid(pid, 0)
    sys.stdout.buffer.write(datos)
    sys.stdout.flush()
    sys.exit(os.waitstatus_to_exitcode(estado) if hasattr(os, "waitstatus_to_exitcode") else (estado >> 8))

main()

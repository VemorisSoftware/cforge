# SPDX-License-Identifier: Apache-2.0 WITH Swift-exception
# Corre un programa con la especulación de reenvío de memoria desactivada
# (Linux: prctl PR_SET_SPECULATION_CTRL, PR_SPEC_STORE_BYPASS, PR_SPEC_DISABLE).
# Si la máquina no lo permite, lo dice y no corre nada.
import ctypes, os, sys
libc = ctypes.CDLL(None, use_errno=True)
if libc.prctl(53, 0, 4, 0, 0) != 0:
    print("[RUIDO] sin_reenvio: la máquina no permite desactivarlo (errno %d)" % ctypes.get_errno())
    sys.exit(2)
os.execv(sys.argv[1], sys.argv[1:])

# Avisos de terceros / Third-party notices

C-Forge está escrito en C-Forge y no enlaza bibliotecas de terceros. Las
partes de abajo se adaptaron de otros proyectos y se reescribieron en
C-Forge; sus avisos se conservan aquí, como piden sus licencias.

C-Forge is written in C-Forge and links no third-party libraries. The parts
below were adapted from other projects and rewritten in C-Forge; their
notices are kept here, as their licenses require.

## Matemática / Math: exp, log, pow (`runtime/biblioteca.cfv`, `mt_exp`, `mt_log`, `mt_pow`)

Adaptado de musl libc (`src/math/pow.c`, `exp_data.c`, `pow_data.c`), que a
su vez toma estas rutinas de Arm Optimized Routines. Las tablas
(`mt_tablas_texto`) son las de esos archivos.

Adapted from musl libc (`src/math/pow.c`, `exp_data.c`, `pow_data.c`), which
takes these routines from Arm Optimized Routines. The tables
(`mt_tablas_texto`) are the ones in those files.

```
Copyright (c) 2018, Arm Limited.
SPDX-License-Identifier: MIT

Copyright © 2005-2020 Rich Felker, et al. (musl libc)

Permission is hereby granted, free of charge, to any person obtaining
a copy of this software and associated documentation files (the
"Software"), to deal in the Software without restriction, including
without limitation the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software, and to
permit persons to whom the Software is furnished to do so, subject to
the following conditions:

The above copyright notice and this permission notice shall be
included in all copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND,
EXPRESS OR IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF
MERCHANTABILITY, FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT.
IN NO EVENT SHALL THE AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY
CLAIM, DAMAGES OR OTHER LIABILITY, WHETHER IN AN ACTION OF CONTRACT,
TORT OR OTHERWISE, ARISING FROM, OUT OF OR IN CONNECTION WITH THE
SOFTWARE OR THE USE OR OTHER DEALINGS IN THE SOFTWARE.
```

## Matemática / Math: sin, cos, tan, atan (`mt_trig`, `mt_sin_nucleo`, `mt_cos_nucleo`, `mt_tan_nucleo`, `mt_reducir_grande`, `mt_atan`)

Adaptado de musl libc (`src/math/__sin.c`, `__cos.c`, `__tan.c`,
`__rem_pio2.c`, `__rem_pio2_large.c`, `atan.c`), que vienen de FreeBSD msun
(fdlibm).

Adapted from musl libc (`src/math/__sin.c`, `__cos.c`, `__tan.c`,
`__rem_pio2.c`, `__rem_pio2_large.c`, `atan.c`), which come from FreeBSD msun
(fdlibm).

```
====================================================
Copyright (C) 1993 by Sun Microsystems, Inc. All rights reserved.
Copyright 2004 Sun Microsystems, Inc.  All Rights Reserved.

Developed at SunSoft, a Sun Microsystems, Inc. business.
Permission to use, copy, modify, and distribute this
software is freely granted, provided that this notice
is preserved.
====================================================
```

Optimizaciones de `__rem_pio2.c` por Bruce D. Evans (FreeBSD).
Optimizations of `__rem_pio2.c` by Bruce D. Evans (FreeBSD).

## Vectores de prueba / Test vectors: Wycheproof (`tests/wycheproof/vectores.tsv`)

Vectores de prueba de criptografía del proyecto Wycheproof
(https://github.com/C2SP/wycheproof), convertidos a un archivo de texto con
`herramientas/seguridad/wycheproof.py`. Solo se usan en las pruebas: no van
en el compilador ni en los programas compilados.

Cryptography test vectors from Project Wycheproof, converted to a text file.
Used only by the tests: they are not part of the compiler or of compiled
programs.

```
Copyright 2016-2026 Google LLC and the Wycheproof authors.
Licensed under the Apache License, Version 2.0.
http://www.apache.org/licenses/LICENSE-2.0
```

## Curvas elípticas / Elliptic curves: suma completa (`ec_sumar`)

La suma de puntos sigue el algoritmo 1 de Joost Renes, Craig Costello y
Lejla Batina, "Complete addition formulas for prime order elliptic curves"
(EUROCRYPT 2016). El código es propio.

Point addition follows Algorithm 1 of Renes, Costello and Batina, "Complete
addition formulas for prime order elliptic curves" (EUROCRYPT 2016). The
code is our own.


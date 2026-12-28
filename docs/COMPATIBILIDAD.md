# Política de compatibilidad de C-Forge

Qué puede cambiar entre versiones y qué no. Vale desde la 6.25.0.

*English summary at the end.*

## Un cambio que rompe programas, una sola vez: la 6.30

Esta política decía que ninguna versión 6.x rompería un programa que
funcionaba, y que la propiedad obligatoria y el fin del recolector
llegarían en la 7.0, con seis meses de aviso. **Eso cambia una vez, en la
6.30.** Es una promesa que no se cumple tal como se escribió, y preferimos
decirlo así.

**Qué cambia en el lenguaje.** Desde la 6.30 no hay recolector de basura.
Cada valor tiene un dueño y se libera cuando su dueño termina. El
compilador revisa la propiedad y los préstamos en todos los programas, no
solo en los que lo pedían. Las funciones declaran sus tipos y cómo reciben
cada parámetro. Un programa escrito para la 6.29 puede no compilar en la
6.30 hasta migrarlo.

**Qué cambia en el soporte.** También aquí cambia lo prometido:

- **La serie 6.29 termina en la 6.29.2.** No tiene más versiones previstas.
  Recibe arreglos **solo para fallas graves de seguridad**, hasta **6 meses
  después de que salga la 6.30**. Antes esta política prometía 12 meses de
  arreglos de seguridad.
- **La serie 6.28 ya no recibe arreglos.** Terminó con la 6.28.4. Antes
  esta política decía que la versión menor anterior recibía arreglos de
  seguridad. Pasar a la 6.29.2 no pide cambios de código, salvo las dos
  funciones retiradas en la 6.29.1, que `cforge migrar --retiradas` cambia.
- La 6.27 y las anteriores siguen sin arreglos.
- **Desde la 6.30 recibe arreglos solo la versión menor actual.** Antes
  esta política decía «la actual y la anterior». La anterior recibe
  arreglos de fallas graves de seguridad durante 6 meses solo cuando pasar
  a la nueva obliga a cambiar código, como de la 6.29 a la 6.30.

**Por qué ahora.** C-Forge es joven y hay pocos programas escritos.
Mantener dos formas de manejar la memoria hasta la 7.0 habría significado
más programas que migrar después, y un lenguaje que durante meses se
comporta de dos maneras. Preferimos pedir el cambio ahora, cuando cuesta
menos, y poner todo el trabajo en la 6.30 en vez de repartirlo entre tres
series.

**Qué puedes hacer.**

- **Ver cuánto cambia tu programa.** `cforge migrar --revisar` muestra lo
  que el revisor de la 6.29 ya detecta, sin tocar ningún archivo. La 6.30
  pide además las firmas de las funciones, así que la lista completa la da
  la 6.30. Escribir los cambios (`cforge migrar`) llega con la 6.30.
- **Quedarte en la 6.29.** Con el soporte de arriba. `cforge actualizar` y
  los instaladores no pasan de la 6.29 a la 6.30 sin explicarte el cambio y
  pedirte confirmación.
- **Esperar.** La 6.30 no tiene fecha. Sale cuando pase todas las pruebas
  de memoria.

**Qué no cambia.** Lo demás de esta política sigue en pie desde la 6.30:
las versiones de parche no rompen nada, y una versión menor solo cambia el
comportamiento con las cuatro condiciones de abajo. Lo que quede para la
7.0 entra como edición: un proyecto lo adopta cuando quiere, y si no lo
adopta sigue compilando.

## Las versiones

`MAYOR.MENOR.PARCHE`, por ejemplo `6.25.1`.

| Cambia | Qué puede traer | Qué no |
|---|---|---|
| **PARCHE** (`6.25.0` → `6.25.1`) | Correcciones de errores y de seguridad, mejoras de velocidad. | Ningún programa que compilaba y funcionaba deja de hacerlo, salvo que dependiera del error que se corrige. |
| **MENOR** (`6.25` → `6.26`) | Funciones, sintaxis y módulos nuevos. Cambios de comportamiento, solo con las reglas de abajo. | Cambios de comportamiento sin aviso. |
| **MAYOR** (`6` → `7`) | Cambios que rompen programas, con las reglas de "La versión mayor". | Romper algo sin haberlo avisado antes. |

## Cuando una versión menor cambia el comportamiento

Solo si el comportamiento anterior era una fuente de errores (un valor que
faltaba y llegaba como `nulo`, una carrera de datos, un texto contado por
bytes). Y siempre con las cuatro cosas:

1. **Está en el changelog**, en una tabla de migración: qué escribías, qué
   escribir ahora.
2. **Falla al compilar, con un mensaje que dice qué hacer**, siempre que el
   compilador pueda verlo. Un programa que cambia de resultado en silencio
   es el peor caso y se evita todo lo posible.
3. **Hay una forma de seguir como antes, archivo por archivo**, cuando el
   cambio es de significado y no un error nuevo (ejemplo: `// usar
   textos_por_bytes`). Esa forma se mantiene al menos **dos versiones
   menores**.
4. **La biblioteca estándar ya está migrada** en esa misma versión.

## Lo que se quita

Nada desaparece de golpe. Una función o una sintaxis se marca como obsoleta
(el compilador avisa y dice el reemplazo) durante al menos **dos versiones
menores** antes de quitarse.

Marcado como obsoleto hoy:

| Qué | Desde | Se quita | Reemplazo |
|---|---|---|---|
| `aes_cifrar` (AES-CBC sin autenticar) | 6.28.2 | 7.0 | `aes_cifrar_autenticado` (mismos argumentos), o `aes_gcm_cifrar` |

Retirado antes de plazo (ver «Seguridad», más abajo):

| Qué | Obsoleta desde | Retirada en | Reemplazo |
|---|---|---|---|
| `aes_descifrar` (AES-CBC sin autenticar) | 6.28.2 | 6.29.1 | Para migrar datos guardados, `aes_descifrar_heredado` (entrega el texto o `nulo`); para datos nuevos, `aes_descifrar_autenticado` |
| `crypto_descifrar_heredado` (el formato anterior a `cf2:`) | 6.28.2 | 6.29.1 | `aes_descifrar_heredado`, y volver a cifrar con `crypto_cifrar` |

Usarlas es un error al compilar que dice el reemplazo; `cforge migrar
--retiradas` hace el cambio.

El aviso sale en `cforge build` y `cforge check`, con archivo y línea, y se
apaga con `CFORGE_AVISOS_OBSOLETAS=0`.

## Qué es estable

- La sintaxis y el comportamiento descritos en `docs/SPEC.md` con ✅.
- Las funciones del lenguaje y de la biblioteca estándar que están en la
  documentación, con sus nombres en español y en inglés.
- La línea de órdenes: `cforge archivo.cfv`, `build`, `check`, `test`,
  `fmt`, `doc`, `pkg`, `install`, y sus opciones documentadas.
- El formato de `cforge.toml`, del archivo de bloqueo y de los paquetes
  firmados.
- La forma de llamar a una biblioteca hecha en C-Forge (`--lib`) desde C.

## Qué no es estable

- Lo marcado 🧪 (experimental) en `docs/SPEC.md` y lo que no está
  documentado.
- Las funciones internas del runtime (las que empiezan con `dyn_`, `str_`,
  `mem_`, `__`): un programa no puede llamarlas.
- El texto exacto de los mensajes de error (sí su significado y que traigan
  archivo y línea).
- Los bytes exactos del ejecutable, la velocidad y el uso de memoria.
- El formato de `capabilities.json` entre versiones menores.

## Plataformas

Linux, macOS y Windows, en x86-64 y ARM64: se prueban en cada cambio y una
versión no sale si alguna falla. Linux RISC-V y WebAssembly se prueban en
Linux (qemu y Node.js); sus límites están en `capabilities.json`.

## La versión mayor (7.0)

Una versión mayor es el único lugar donde se puede romper algo que no era
una fuente de errores. La única excepción es la 6.30, declarada al
principio de este documento. Qué puede traer:

- quitar lo que ya estaba marcado como obsoleto;
- cambiar el significado de sintaxis o de funciones estables;
- cambiar formatos estables (`cforge.toml`, paquetes, la interfaz de `--lib`);
- dejar de dar soporte a una plataforma.

Con cuánto aviso:

1. **Se anuncia al menos 6 meses antes** y con **dos versiones menores** de
   por medio, con la lista de lo que va a cambiar.
2. **El compilador avisa desde antes:** todo lo que la 7.0 vaya a quitar o
   cambiar da un aviso en la última versión menor de la 6, con el reemplazo.
   Un programa que compila sin avisos en esa versión compila en la 7.0.
3. **Guía de migración completa** el día que sale.
4. **La serie anterior no se abandona ese día:** recibe arreglos para
   fallas graves de seguridad durante 6 meses desde que sale la versión
   nueva. (Hasta el 28 de diciembre de 2026 esta regla decía 12 meses.)

**La 7.0 se anunció el 16 de diciembre de 2026** con ownership y préstamos
obligatorios y sin recolector de basura. **Eso ya no espera a la 7.0: llega
en la 6.30** (ver «Un cambio que rompe programas, una sola vez», arriba).
Desde la 6.28, las 6.x avisan de lo que cambia. La 7.0 no tiene fecha.

## Seguridad

- **Qué versiones reciben arreglos de seguridad:** hoy, la 6.29, y solo
  para fallas graves (termina en la 6.29.2; el plazo está arriba). La 6.28
  terminó con la 6.28.4 y ya no recibe arreglos; las más viejas tampoco:
  hay que actualizar.
- **Desde la 6.30, recibe arreglos solo la versión menor actual.** La
  anterior recibe arreglos de fallas graves de seguridad durante 6 meses
  solo cuando pasar a la nueva obliga a cambiar código.
- El arreglo sale como versión de parche de cada una (por ejemplo `6.25.1`
  y `6.24.3`).
- Una corrección de seguridad puede cambiar el comportamiento en una
  versión de parche. Se explica en el changelog y en el aviso
  (`SECURITY.md`).
- Una función ya marcada como obsoleta puede retirarse en una versión de
  parche, sin esperar las dos versiones menores, cuando no se puede
  corregir un problema de seguridad sin cambiar lo que entrega. El error
  de compilación dice el motivo y el reemplazo, y `cforge migrar` hace el
  cambio. El retiro se anuncia en el changelog y en el aviso de seguridad.

---

## English summary

- **Patch** releases (`6.25.0` → `6.25.1`) only fix bugs and security
  issues: no working program stops working, unless it relied on the bug.
- **Minor** releases may change behavior only when the old behavior caused
  bugs, and always with: a migration table in the changelog; a compile-time
  error that says what to do whenever the compiler can see it; a per-file
  way to keep the old meaning for at least two minor releases when the
  change is one of meaning (for example `// usar textos_por_bytes`); and the
  standard library already migrated.
- Nothing is removed without being deprecated, with a compiler notice, for
  at least two minor releases.
- A function already marked as deprecated may be retired in a patch
  release, without waiting two minor releases, when a security problem
  cannot be fixed without changing what the function returns. The compile
  error states the reason and the replacement, and `cforge migrate` applies
  the change. The retirement is announced in the changelog and in the
  security advisory. Retired this way in 6.29.1: `aes_descifrar` and
  `crypto_descifrar_heredado` (replacement: `aes_descifrar_heredado`).
- **One breaking change, once: 6.30.** This policy said that no 6.x
  release would break a working program, and that mandatory ownership and
  the end of the garbage collector would arrive in 7.0, with six months'
  notice. **That changes once, in 6.30.** It is a promise that is not kept
  as written, and we would rather say so. From 6.30 on there is no garbage
  collector: every value has an owner and is freed when its owner ends, the
  compiler checks ownership and borrows in every program, and functions
  declare their types and how they receive each parameter. A program
  written for 6.29 may not compile on 6.30 until it is migrated.
  `cforge migrate --check` shows what the 6.29 checker already detects,
  without touching any file; 6.30 also requires function signatures, so the
  full list comes with 6.30, and so does writing the changes
  (`cforge migrate`). `cforge update` and the installers do not move from
  6.29 to 6.30 without explaining the change and asking you to confirm.
  6.30 has no date: it ships when it passes every memory test. Everything
  else in this policy stands from 6.30 on, and whatever is left for 7.0 arrives as
  an edition: a project adopts it when it chooses, and keeps compiling if
  it does not.
- **Security support, and what changes in it.** The promise changes here
  too. **The 6.29 series ends with 6.29.2**: no further releases are
  planned, and it receives fixes **only for serious security flaws, until
  6 months after 6.30 is released** (this policy used to promise 12 months
  of security fixes). **The 6.28 series no longer receives fixes**: it
  ended with 6.28.4 (this policy used to say the previous minor release
  received security fixes). Moving to 6.29.2 needs no code changes, except
  for the two functions retired in 6.29.1, which `cforge migrate --retired`
  rewrites. 6.27 and earlier get none. **From 6.30 on, only the current
  minor release receives fixes** (this policy used to say "the current one
  and the previous one"). The previous one receives fixes for serious
  security flaws for 6 months only when moving to the new one requires code
  changes, as from 6.29 to 6.30.
- **Major release (7.0):** the only place where stable things may break,
  with 6.30 as the one declared exception (removing deprecated features, changing stable syntax, functions or
  formats, dropping a platform). Announced at least 6 months and two minor
  releases ahead; a full migration guide ships with it; the previous series
  gets fixes for serious security flaws for 6 months after the new release
  (until December 28, 2026 this rule said 12 months). 7.0 was announced on
  December 16, 2026 with mandatory ownership and borrowing and no garbage
  collector; that no longer waits for 7.0 and arrives in 6.30. 7.0 has no
  date.
- Stable: what `docs/SPEC.md` marks ✅, the documented language and standard
  library functions, the documented command line, package formats and the C
  interface of `--lib` libraries. Not stable: anything marked 🧪 or
  undocumented, runtime internals, the exact wording of error messages,
  executable bytes and performance.

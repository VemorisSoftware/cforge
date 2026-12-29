# Política de compatibilidad de C-Forge

Qué puede cambiar entre versiones y qué no. Vale desde la 6.25.0.

*English summary at the end.*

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
una fuente de errores. Qué puede traer:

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
4. **La 6 no se abandona ese día:** su última versión menor recibe arreglos
   de seguridad durante 12 meses desde que sale la 7.0.

**La 7.0 se anunció el 16 de diciembre de 2026:** ownership y préstamos
obligatorios y sin recolector de basura (`docs/HOJA-DE-RUTA.md`,
`docs/PROPIEDAD.md`). **La 7.0 no tiene fecha de salida.** Sale cuando se
cumplan dos condiciones: todo el trabajo de la 6.30 a la 6.36 publicado
(`docs/HOJA-DE-RUTA.md`), y pasados 6 meses desde el anuncio del último
cambio que rompe código. Los últimos se anunciaron el 24 de diciembre de
2026 (la tabla de abajo), así que el piso es **no antes del 24 de junio de
2027**. Es un piso, no una fecha de salida. Para no moverlo sin querer, todo
cambio que rompa código y entre en la 7.0 se anuncia lo antes posible en la
tabla de abajo; uno nuevo mueve el piso 6 meses desde su anuncio. Desde
la 6.28, las 6.x avisan de todo lo que cambia, y la última 6.x recibe
arreglos de seguridad durante 12 meses desde que sale la 7.0.

**El revisor de préstamos antes de la 7.0.** Los errores del revisor (E0026
y E0036 en adelante) solo aparecen con `--propiedad` o con
`memoria = "propiedad"` en `cforge.toml`. Un programa que funciona en la
6.29 sin esa opción sigue funcionando en todas las 6.x: lo que el revisor
aprenda a rechazar en cada versión es un error nuevo solo para quien ya lo
activó, y un aviso de la 7.0 para los demás. El recolector no se quita
mientras el revisor tenga un hueco conocido
([`AUDITORIA-REVISOR.md`](AUDITORIA-REVISOR.md)).

**Cambios de la 7.0 ya anotados**, además de la propiedad:

| Qué | Hoy | En la 7.0 |
|---|---|---|
| Línea de `cforge install` sin terminal | `✓ N paquete(s) listos` | `✓ 1 paquete listo` / `✓ N paquetes listos`, como ya se ve en una terminal desde la 6.29 |
| Firma de las funciones (anunciado el 24-12-2026) | Tipos y modos opcionales | Obligatorios: tipos de parámetros y retorno, `&mut`, `mover` y `de x` donde haga falta. Aviso con `--propiedad`; `cforge migrar` las escribe (`PROPIEDAD.md` §18.2) |
| Llamar a `destruir()` a mano (24-12-2026) | Permitido | Error; se usa `soltar(x)`. Aviso con `--propiedad` |
| Globales que se modifican (24-12-2026) | Cualquier `sea` global | Tienen que ser `celda` o `protegido`. Aviso desde antes |
| `c_reservar`, `c_liberar`, `c_leer*`, `c_escribir*` y `*p` (24-12-2026) | En cualquier parte | Solo dentro de `inseguro`; la forma normal es el tipo `MemoriaC`. Aviso con `--propiedad` |
| Visibilidad por defecto (24-12-2026) | Todo es público | Privado por defecto, con `publico` y `paquete`; entra con la edición 7.0 y `cforge migrar` marca lo que se usa desde fuera |
| API de criptografía segura por tipos (24-12-2026) | Nonce como bytes cualesquiera; CBC y los modos sin autenticar en la API normal | El nonce es un tipo que se consume al usarse (reusarlo es error al compilar), y CBC y los modos sin autenticar pasan a un módulo heredado (`cripto_heredado`, en inglés `legacy`). La API nueva sale en la 6.30 junto a la vieja; la vieja da aviso con `--propiedad` y `cforge revisar`, `cforge migrar` la cambia donde se pueda, y en la 7.0 se quita de la API normal |
| Una línea termina la sentencia (25-12-2026) | Una línea que empieza con `[`, `(`, `-` u otro operador continúa la sentencia de la línea anterior, y `retornar` toma el valor de la línea siguiente | Una línea termina la sentencia, salvo que esté dentro de paréntesis o corchetes abiertos, o termine en un operador o una coma. Una línea que empieza con `[`, `(` o `-` no continúa la anterior. `retornar` solo en su línea no retorna nada; un valor en la línea siguiente es error («pon el valor en la misma línea que retornar»). Aviso desde la 6.30 con `--propiedad` y `cforge revisar`; `cforge migrar` lo arregla. Hoy hay 7 líneas así en todo el repositorio, las 7 con `+` al principio (`python3 herramientas/propiedad/uniones.py`) |
| `sqlite`, `lua`, `java`, `dotnet`, `puente` (24-12-2026) | Módulos de la stdlib | Paquetes aparte (`cforge install sqlite`), después de la 6.30; el módulo de la stdlib avisa antes de irse |

**Funciones nuevas del lenguaje en la 6.30** (estables desde que se
publique): `intercambiar(lista, i, j)` cambia de lugar dos elementos sin
copiarlos, y `sacar_clave(mapa, clave)` saca un valor de un mapa y lo
devuelve (`nulo` si no está). Si un programa ya define una función con
alguno de esos nombres, se usa la suya.

## Seguridad

- **Qué versiones reciben arreglos de seguridad:** la versión menor actual
  y la anterior (hoy, 6.29 y 6.28). Las más viejas, no: hay que actualizar.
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

- **Before 7.0, the borrow checker is opt-in:** its errors only appear with
  `--propiedad` (or `memoria = "propiedad"`). A program that works on 6.29
  without it keeps working on every 6.x. The garbage collector is not
  removed while the checker has a known hole
  ([`AUDITORIA-REVISOR.md`](AUDITORIA-REVISOR.md)). Noted for 7.0: the
  no-terminal line of `cforge install` changes from `N paquete(s) listos`
  to proper plurals. New in 6.30: `intercambiar(list, i, j)` and
  `sacar_clave(map, key)`; a program's own function with either name wins.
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
- **Security support:** the current minor release and the previous one
  receive security fixes (today 6.29 and 6.28), as patch releases.
- **Major release (7.0):** the only place where stable things may break
  (removing deprecated features, changing stable syntax, functions or
  formats, dropping a platform). Announced at least 6 months and two minor
  releases ahead; the last 6.x minor warns about everything 7.0 changes, so
  a program that compiles there without warnings compiles on 7.0; a full
  migration guide ships with it; the last 6.x minor gets security fixes for
  12 months after 7.0. 7.0 was announced on December 16, 2026: mandatory
  ownership and borrowing and no garbage collector (`docs/HOJA-DE-RUTA.en.md`,
  `docs/PROPIEDAD.md`). **7.0 has no release date.** It ships once two
  conditions hold: all work from 6.30 to 6.36 is released
  (`docs/HOJA-DE-RUTA.en.md`), and 6 months have passed since the last
  breaking change was announced. The latest were announced on December 24,
  2026, so the floor is **no earlier than June 24, 2027**. That is a floor,
  not a release date. To avoid moving it by accident, every breaking change
  going into 7.0 is announced as early as possible; a new one moves the
  floor to 6 months after its announcement. From 6.28 on, 6.x releases
  warn about everything that changes, and the last 6.x gets security fixes
  for 12 months after 7.0 ships. Announced on December 24, 2026 for 7.0:
  mandatory function signatures (types, `&mut`, `mover`, `de x`), no manual
  `destruir()` calls (`soltar(x)` instead), mutated globals as `celda` or
  `protegido`, C memory and `*p` only inside `inseguro` (with the owning
  type `MemoriaC`), private-by-default visibility with the 7.0 edition, and
  `sqlite`, `lua`, `java`, `dotnet` and `puente` moving to separate packages
  after 6.30, and a type-safe cryptography API: the nonce is a type consumed
  on use (reusing it is a compile error), and CBC and unauthenticated modes
  move to a legacy module (`cripto_heredado` / `legacy`); the new API ships
  in 6.30 alongside the old one, the old one warns with `--propiedad` and
  `cforge revisar`, `cforge migrar` rewrites it where possible, and 7.0
  removes it from the normal API. Announced on December 25, 2026 for 7.0:
  **a line ends the statement**, unless it is inside open parentheses or
  brackets, or ends with an operator or a comma. A line starting with `[`,
  `(` or `-` no longer continues the previous one, and `retornar` alone on
  its line returns nothing (a value on the next line is an error: "put the
  value on the same line as retornar"). Today such lines continue the
  previous statement. Warning from 6.30 with `--propiedad` and
  `cforge revisar`; `cforge migrar` fixes it. The repository has 7 such
  lines today, all starting with `+`. Each is a warning first and `cforge migrar` fixes what it can.
- Stable: what `docs/SPEC.md` marks ✅, the documented language and standard
  library functions, the documented command line, package formats and the C
  interface of `--lib` libraries. Not stable: anything marked 🧪 or
  undocumented, runtime internals, the exact wording of error messages,
  executable bytes and performance.

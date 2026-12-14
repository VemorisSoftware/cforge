# Política de compatibilidad de C-Forge

Qué puede cambiar entre versiones y qué no. Vale desde la 6.25.0.

*English summary at the end.*

## Las versiones

`MAYOR.MENOR.PARCHE`, por ejemplo `6.25.1`.

| Cambia | Qué puede traer | Qué no |
|---|---|---|
| **PARCHE** (`6.25.0` → `6.25.1`) | Correcciones de errores y de seguridad, mejoras de velocidad. | Ningún programa que compilaba y funcionaba deja de hacerlo, salvo que dependiera del error que se corrige. |
| **MENOR** (`6.25` → `6.26`) | Funciones, sintaxis y módulos nuevos. Cambios de comportamiento, solo con las reglas de abajo. | Cambios de comportamiento sin aviso. |
| **MAYOR** (`6` → `7`) | Lo que haga falta, con guía de migración. | — |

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
menores** antes de quitarse. Hoy no hay nada marcado como obsoleto; el aviso
del compilador se estrena con lo primero que se marque.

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

## Seguridad

Una corrección de seguridad puede cambiar el comportamiento en una versión
de parche. Se explica en el changelog y en el aviso (`SECURITY.md`).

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
- Stable: what `docs/SPEC.md` marks ✅, the documented language and standard
  library functions, the documented command line, package formats and the C
  interface of `--lib` libraries. Not stable: anything marked 🧪 or
  undocumented, runtime internals, the exact wording of error messages,
  executable bytes and performance.

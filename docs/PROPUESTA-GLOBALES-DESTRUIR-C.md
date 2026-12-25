# Propuesta: globales, `destruir()` y memoria de C

*English below.* · 24 de diciembre de 2026 · **Para decidir: Javier.** No
hay nada programado de esto.

Son las tres cosas de la auditoría del revisor
([`AUDITORIA-REVISOR.md`](AUDITORIA-REVISOR.md)) que no se cierran sin
cambiar una regla del lenguaje. Rust bloquea las tres. Cada cambio iría
como aviso con `--propiedad` y como error recién en la 7.0, con su entrada
en `COMPATIBILIDAD.md` y, donde se pueda, arreglo en `cforge migrar`.

Los números son de la stdlib y `ejemplos/` (486 módulos), contados por
patrones de texto: sirven para ver el tamaño, no son exactos.

## a) Variables globales (casos R02, R03, R04, X05)

**El problema.** Cualquier función puede leer, modificar o reemplazar una
variable del nivel superior. El revisor mira una función a la vez: si
`vaciar()` hace `G = []` mientras quien la llama tiene `&G[0]`, no lo ve.

| Opción | Qué pide al programador | A favor | En contra |
|---|---|---|---|
| **A1. Solo con `protegido` o `celda`.** Una global que se modifica se declara `sea G = celda([…])` (un hilo) o `protegido([…])` (varios). Las demás son de solo lectura después de su primera asignación. | Cambiar la declaración y cada uso: `G.con(funcion(&mut g) { … })` | Lo más simple de revisar y de explicar; es lo que hace Rust (`static` + `Mutex`/`RefCell`); ya existe para hilos (E0027) | Es el cambio más grande en el código: en la stdlib hay unas 600 globales que no son escalares en 265 módulos, y unas 50 se modifican desde funciones |
| **A2. La función declara qué globales toca.** `funcion vaciar() modifica G { … }`; el revisor lo propaga a quien la llama. | Una palabra en la firma; `cforge migrar` la puede escribir sola | El código casi no cambia; el error señala la línea exacta | Sintaxis nueva; las firmas crecen; con llamadas dinámicas (§9) no se puede saber y hay que rechazar |
| **A3. El revisor lo deduce.** Sin escribir nada: calcula qué globales modifica cada función (y las que llama) y lo usa al revisar cada llamada. | Nada | No cambia ningún programa correcto | El error puede aparecer lejos de la causa; un cambio en una función puede romper a quien la llama; igual que A2 con las llamadas dinámicas |

**Recomiendo A3 ahora y A1 como destino.** A3 cierra los cuatro casos sin
pedirle nada a nadie y se puede hacer en la 6.30 (es el paso 4 del plan).
Para las llamadas dinámicas, donde A3 no alcanza, la regla sería: una
función que no se sabe cuál es puede modificar cualquier global. En la 7.0,
las globales que de verdad se modifican (unas 50 en la stdlib) pasan a
`celda` o `protegido`, con aviso desde antes; ahí el error ya queda al lado
de la causa. A2 no la recomiendo: agrega sintaxis para algo que el
compilador puede saber solo.

## b) `destruir()` (casos Q01, Q02, Q03)

**El problema.** `destruir()` es un método como cualquier otro: se puede
llamar a mano (y después corre otra vez al salir del bloque) y puede
guardar `esto`, o un campo, en otro lado. Sin recolector, lo primero es
una doble liberación y lo segundo un objeto liberado que sigue en uso.

| Opción | Qué cambia |
|---|---|
| **B1. Prohibir llamarlo a mano y que reciba `esto` prestado.** `o.destruir()` es un error (arreglo: `soltar(o)`, o dejar que termine el bloque). Dentro, `esto` se puede leer y modificar, pero ni `esto` ni sus campos se pueden guardar o devolver; sí se pueden copiar. | Lo que hace Rust (`Drop::drop(&mut self)`, E0040) |
| **B2. Permitirlo y marcar el objeto como destruido.** La primera llamada lo consume, como `mover funcion`. | Menos estricto, pero deja abierto que `destruir()` guarde `esto` |

**Recomiendo B1**, con una función nueva `soltar(x)` para quien quiere
cerrar algo antes del final del bloque (equivale a `drop(x)`). El costo es
casi nulo: en la stdlib y los ejemplos hay una sola clase con `destruir()`
y una sola llamada a mano.

## c) Memoria de C y punteros (casos O01, O02, Y01, Y02)

**El problema.** `c_reservar` y `c_liberar` se usan en código normal:
liberar dos veces, o leer después de liberar, compila. Con los punteros de
`inseguro` pasa algo parecido: `@x` solo se escribe dentro de `inseguro`,
pero `*p` se puede usar afuera, y un puntero a un local puede salir de la
función.

| Opción | Qué cambia |
|---|---|
| **C1. Todo dentro de `inseguro { }`.** `c_reservar`, `c_liberar`, `c_leer*`, `c_escribir*` y `*p` solo se pueden escribir dentro de `inseguro`. Fuera, es un error con el arreglo. | Lo que hace Rust con `unsafe`. Quien escribe `inseguro` se hace cargo. |
| **C2. Un tipo dueño para la memoria de C.** `sea m = MemoriaC(16)`: se libera sola al salir del bloque, no se copia, y leer o escribir comprueba los límites. `c_reservar` y `c_liberar` quedan solo para `inseguro`. | Además de C1. Deja a la mayoría del código sin necesidad de `inseguro`. |

**Recomiendo C1 en la 7.0 y C2 como la forma normal de usar memoria de
C.** El costo de C1 es real: 202 usos en 27 módulos de la stdlib (los que
hablan con bibliotecas de C), y hoy solo un módulo usa `inseguro`. Con C2
la mayoría de esos usos pasan a `MemoriaC` y no necesitan `inseguro`; es
más trabajo, pero deja menos código sin revisar. Para los punteros: `*p`
solo dentro de `inseguro`, igual que `@x`; un puntero que sale de la
función sigue siendo responsabilidad de quien escribió `inseguro`, como en
Rust.

## Qué pasa si no se decide

Los nueve casos (R02, R03, R04, X05, Q01, Q02, Q03, O01, O02) más Y01 e
Y02 siguen abiertos y, por la regla de oro, el recolector no se quita.

---

# Proposal: globals, `destruir()` and C memory

December 24, 2026 · **For Javier to decide.** None of this is implemented.

These are the three items of the checker audit that cannot be closed
without changing a language rule. Rust blocks all three. Each change would
be a warning with `--propiedad` and an error only in 7.0, with its entry in
`COMPATIBILIDAD.md` and, where possible, a fix in `cforge migrar`. Numbers
come from the stdlib and `ejemplos/` (486 modules), counted by text
patterns: they show the size, they are not exact.

## a) Global variables (cases R02, R03, R04, X05)

Any function can read, mutate or replace a top-level variable, and the
checker looks at one function at a time.

- **A1. Only through `protegido` or `celda`.** A mutated global is declared
  `celda([…])` or `protegido([…])`; the rest are read-only after their
  first assignment. Simplest to check and explain, and what Rust does; the
  largest code change (about 600 non-scalar globals in 265 stdlib modules,
  about 50 mutated from functions).
- **A2. The function declares which globals it touches**
  (`funcion vaciar() modifica G`). Little code changes; new syntax, longer
  signatures, and dynamic calls must be rejected.
- **A3. The checker infers it.** Nothing to write; the error may show up
  far from its cause.

**Recommendation: A3 now, A1 as the destination.** A3 closes the four
cases in 6.30 without asking anything of anyone; a call whose target is
unknown is assumed to mutate any global. In 7.0 the globals that are
really mutated move to `celda` or `protegido`. A2 is not recommended: it
adds syntax for something the compiler can work out.

## b) `destruir()` (cases Q01, Q02, Q03)

`destruir()` is an ordinary method: it can be called by hand (and runs
again at the end of the block) and it can store `esto` or a field
elsewhere.

- **B1. Forbid calling it by hand; it receives `esto` borrowed.** It may
  read and mutate `esto`, but not store or return it or its fields. A new
  `soltar(x)` closes something early. This is what Rust does (E0040).
- **B2. Allow it and mark the object as destroyed.** Less strict; leaves
  the "stores `esto`" hole open.

**Recommendation: B1.** Cost is close to zero: one class with `destruir()`
and one manual call in the stdlib and examples.

## c) C memory and pointers (cases O01, O02, Y01, Y02)

`c_reservar` and `c_liberar` are used in ordinary code; `*p` can be used
outside `inseguro` and a pointer to a local can leave the function.

- **C1. Everything inside `inseguro { }`**: `c_reservar`, `c_liberar`,
  `c_leer*`, `c_escribir*` and `*p`. What Rust does with `unsafe`.
- **C2. An owning type for C memory** (`MemoriaC(16)`): freed at the end
  of the block, not copyable, bounds-checked. On top of C1.

**Recommendation: C1 in 7.0, with C2 as the normal way to use C memory.**
C1 has a real cost: 202 uses in 27 stdlib modules, and only one module
uses `inseguro` today. With C2 most of them need no `inseguro`.

## If nothing is decided

The eleven cases stay open and, by the golden rule, the collector is not
removed.

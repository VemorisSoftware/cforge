# Ownership and borrowing in C-Forge 7.0 (design)

(Español: [PROPIEDAD.md](PROPIEDAD.md).)

**Status: draft for approval.** No code is written until Vemoris approves
it. Approved on December 17, 2026: question 1 (parameters borrowed for
reading by default); the other four are pending. 7.0 ships on June 16, 2027;
before that, ownership ships as an opt-in preview, without changing the
default mode. Decision of December 16, 2026: 7.0 adopts mandatory ownership and
borrowing and removes the garbage collector (see
[`HOJA-DE-RUTA.en.md`](HOJA-DE-RUTA.en.md)).

**Goal:**

- Memory safety **without a collector**: no pauses, deterministic freeing
  and no over-reserved RAM, so C-Forge works for kernels, microcontrollers
  and real time.
- Without losing what makes C-Forge easy: unannotated code in the common
  cases and errors that teach, in Spanish and English.

## 1. The three rules

1. **Every value has exactly one owner:** the variable, field, list element
   or parameter that holds it.
2. **When the owner ends** (leaves its block, is reassigned, or the object
   that contains it is destroyed), the value is freed right then: its
   `destruir()` runs if it has one, and the memory goes back to the
   allocator.
3. **Lending is not giving:** while there is a `&mut` borrow, nobody else
   reads or writes the value; while there are `&` borrows, nobody modifies
   it. A borrow ends at its last use, not at the end of the block (like
   Rust's "NLL").

## 2. Move and copy

| Type | `sea b = a` | Afterwards, `a`… |
|---|---|---|
| `entero`, `numero`, `booleano`, `nulo`, `i8`…`u64`, `f32`/`f64`, data-less enums | **copy** (they are cheap) | is still usable |
| `texto`, `lista`, `mapa`, `bytes`, objects, closures, tasks | **move** | can no longer be used (error E0026, which already exists) |

```cfv
sea a = [1, 2, 3]
sea b = a            // the list moves to b
mostrar(a)           // error: "a" no longer has its value: it was moved to "b" on line 2
                     //   fix: sea b = copiar(a)   or   mostrar(b)
```

- `copiar(x)` makes an explicit deep copy (like `.clone()` in Rust). The
  cost is visible in the code.
- Text literals (`"hola"`) live in the executable: using them moves
  nothing.
- `mover(x)`, which exists since 6.24, stays as the explicit form.

## 3. Borrows: `&` and `&mut`

```cfv
funcion total(l: &lista): entero {        // borrow to read
    sea s = 0
    para x en l { s = s + x }
    retornar s
}
funcion duplicar(l: &mut lista) {          // borrow to modify
    para i en rango(0, longitud(l)) { l[i] = l[i] * 2 }
}
sea datos = [1, 2, 3]
mostrar(total(&datos))       // 6, datos still belongs to whoever owned it
duplicar(&mut datos)
mostrar(datos)               // [2, 4, 6]
```

**Unannotated parameters:** most C-Forge code doesn't annotate types. To
avoid demanding `&` everywhere:

- **A parameter without `&`, `&mut` or `mover` is borrowed for reading**
  (`&`). This is the common case: the call `f(x)` doesn't move `x`.
- If the function **modifies** the parameter, the compiler asks you to mark
  it: `funcion f(&mut l)` in the definition and `f(&mut datos)` at the call.
  The call-site mark is required so you can see who may change your data.
- If the function **stores** the parameter (in a field, a list or a task),
  it must take ownership: `funcion f(mover x)`, and the call is
  `f(mover datos)`.

The compiler infers which of the three is needed and, if the mark is
missing, the error comes with the exact fix (an LSP quick fix).

**What you can't do (like in Rust):**

```cfv
sea l = [1, 2, 3]
sea p = &l[0]          // borrow of an element
l.agregar(4)           // error: "l" is borrowed (line 2) and agregar may move it in memory
mostrar(p)
```

## 4. Lifetimes: inferred, no annotations

In 7.0 **there is no lifetime syntax**. The compiler infers how long each
borrow lasts with three rules:

1. **A borrow doesn't outlive its owner.** Returning `&x` of a local
   variable is an error, and the proposed fix is to return the value.
2. **Returning a borrow** is allowed only if it comes from a borrowed
   parameter. If there is a single borrowed parameter, the result depends
   on it; in a method, it depends on `esto`. These are Rust's elision rules,
   without writing them.
3. **Borrows are not stored:** a class field, a list element or a task
   capture can't hold a `&`. You store the value (owner) or a `compartido`.

**The honest cost:** Rust lets you store references in structs with `'a`;
C-Forge 7.0 doesn't. Cases that need it (views into a buffer, zero-copy
parsers) are written with indices or with `compartido`. If needed, a 7.x
release can add explicit lifetimes without breaking anything.

## 5. `compartido`: graphs, trees and multiple owners

```cfv
clase Nodo {
    sea valor = 0
    sea hijos = []              // list of compartido(Nodo)
    sea padre = nulo            // debil(Nodo): doesn't keep the parent alive
}
sea raiz = compartido(Nodo())
sea hoja = compartido(Nodo())
hoja.padre = debil(raiz)
raiz.hijos.agregar(hoja)        // hoja now has two owners: the variable and the list
```

- `compartido(x)` is reference counting: the value is freed when the last
  owner goes away. Copying a `compartido` adds 1 to the count (it doesn't
  copy the value).
- **It is read-only by default.** To modify it on one thread use
  `compartido(celda(x))`, which checks at run time that there are never two
  `&mut` at once (like `Rc<RefCell<T>>`). Across threads, use
  `compartido(protegido(x))`.
- `debil(c)` doesn't keep the value alive and is used to break cycles
  (parent ↔ child).
  - A cycle made only of `compartido` **is not freed**, just like in Rust.
  - `cforge revisar` warns about the cycles it can see, and Fuzz Lab tests
    measure leaks with the allocation counter.
- **Atomic or not is up to the compiler:** if a `compartido` never crosses
  to another thread, its count is plain (fast); if it crosses, the count is
  atomic. In Rust you choose between `Rc` and `Arc` by hand.

## 6. Threads, closures, `congelar`, `protegido` and channels

| Today (6.x) | 7.0 |
|---|---|
| Only frozen data, copies or `protegido(…)` cross to another thread, checked at compile time (E0027, E0028) | The same, but now through types too: what crosses must be a **moved owner**, `congelado`, `protegido` or an atomic `compartido` |
| A closure captures outer variables | Captures by **borrow** by default; `mover funcion() { … }` captures by move |
| `tarea(funcion() { … })` | `tarea(mover funcion() { … })`: a task may outlive the block, so it takes what it uses |
| — | `ambito(funcion(a) { a.tarea(…) })`: tasks with borrows that finish before the scope ends (like Rust's `thread::scope`). This is the basis of block 3's structured concurrency |
| `congelar(x)` makes a read-only value | `congelar(x)` **consumes** `x` and gives an immutable value that is shared across threads at no cost (like an immutable `Arc<T>`) |
| `protegido(x)` + `con_bloqueo(p, f)` | The same: `protegido` owns `x`; inside `con_bloqueo` the function receives `&mut` |
| A channel sends a copy | A channel **moves** the value: the sender no longer has it and nothing is copied |
| C pointer across threads: `c_compartido(p)` | The same, inside `inseguro`, and the mark stays in the type |

The internal markers that decide what may cross to another thread (the
equivalent of `Send` and `Sync`) **are not written**: the compiler infers
them from the class, and the error says which field prevents it.

## 7. Classes, lists, maps and `destruir`

- Fields own their values.
- Methods receive `esto` borrowed for reading (`&esto`). A method that
  modifies is declared `mut funcion agregar(x)`, and one that consumes the
  object, `mover funcion cerrar()`.
- `l[i]` borrows the element:
  - `sea x = l[i]` copies if it is a scalar.
  - If it isn't, it is an error that proposes `&l[i]`, `copiar(l[i])` or
    `l.quitar(i)`.
- `para x en l` borrows each element; `para x en mover l` consumes them.
- `destruir()` runs exactly once, in reverse creation order. `finalmente`
  stays the same.

## 8. No collector: what happens to memory

- **Every owned value lives in an allocator block** (by default, C-Forge's
  own size-class allocator, with no pauses) and is freed when its owner
  ends.
- **Arenas:** `arena(funcion(a) { … })` allocates everything in the block
  from one region that is released at once. Useful for servers (one arena
  per request) and compilers.
- **Custom allocators:** the `Asignador` interface (`reservar`, `soltar`,
  `cambiar_tamano`) is passed to `lista_nueva(asig)`, `mapa_nuevo(asig)`,
  etc.
- **On `--target freestanding` there is no default allocator:** without one,
  only fixed values (stack and statics) can be used, and the compiler checks
  it. That is how it runs in 2 KB of RAM.
- `memoria_estadisticas()` counts allocations and live bytes, so tests can
  measure leaks.

## 9. Dynamic code

C-Forge lets you skip types. Ownership works per variable, not per type, so
it still works:

- If the compiler knows the value is a scalar (a literal, arithmetic,
  `longitud(…)`), it copies it.
- If it doesn't know (for example, what `json_parsear` returns), it treats
  it as a value that is **moved**.
- **The honest cost:** very dynamic code needs more `&` or `copiar()` than
  typed code. `cforge migrar` adds them on its own.

## 10. Errors that teach

Every rule has its code in `cforge explain`, an example and an automatic fix
in the LSP. The new codes come after today's:

| Code | Error | Automatic fix |
|---|---|---|
| E0026 | use after move (already exists) | `copiar(x)`, or use the new owner |
| E0036 | `&mut` borrow while another borrow is alive | end the first one earlier, or copy |
| E0037 | modifying something borrowed for reading | change the parameter to `&mut` (and the call) |
| E0038 | a borrow outlives its owner | return the value instead of the borrow |
| E0039 | storing a borrow in a field, list or task | `mover`, or `compartido(…)` |
| E0040 | a value that can't cross threads | `mover`, `congelar`, `protegido` or an atomic `compartido` |
| E0041 | a value moved inside a loop | `copiar`, or move it out of the loop |
| E0042 | using something non-fixed without an allocator (freestanding) | pass an allocator or use a fixed type |

Example message:

```text
[C-Forge] app.cfv:4:11: "datos" is borrowed for reading on line 3 and modified here
    3 | sea primero = &datos[0]
    4 | datos.agregar(5)
      |       ^^^^^^^ agregar may move the list in memory; "primero" would point at nothing
      = fix: use "primero" before agregar, or keep a copy: sea primero = copiar(datos[0])
      = more info: cforge explain E0036
```

## 11. `cforge migrar` (from 6.x to 7.0)

1. **Adds the missing marks**, without changing behavior:
   - `&mut` on parameters and calls that modify.
   - `mover` where a value is stored.
   - `mover funcion` on tasks.
2. **Wherever there is a use after move,** it adds `copiar(…)` with a
   `// migrar: copia agregada; revisa si se puede evitar` comment.
3. **Structures with cycles** (a child pointing to its parent) move to
   `compartido` + `debil`, with a comment.
4. **Test:** it builds and runs the program on 6.29 and on 7.0 and compares
   the output. If it differs, it writes nothing and explains why.

On 6.28 and 6.29, `cforge migrar --revisar` only warns, without changing
files.

Detailed design: [`MIGRAR-DISENO.md`](MIGRAR-DISENO.md) (English summary at
the end). Borrow-checker tests: [`tests/propiedad`](../tests/propiedad).
Stdlib inventory: [`PROPIEDAD-STDLIB.md`](PROPIEDAD-STDLIB.md).

## 12. An honest comparison with Rust

| | Rust | C-Forge 7.0 |
|---|---|---|
| One owner, moves, freed at end of block | Yes | Yes |
| `&` / `&mut`, never both at once | Yes | Yes |
| A borrow ends at its last use (NLL) | Yes | Yes |
| Marks at the call site | `&x` and `&mut x` always | Only `&mut x` and `mover x`; reading is unmarked |
| Explicit lifetimes (`'a`) | Yes | Not in 7.0 (inferred) |
| References stored in structs | Yes, with `'a` | No: store the owner or a `compartido` |
| Reference counting | `Rc` or `Arc`, by hand | `compartido`; atomic only if it crosses threads |
| Interior mutability | `RefCell`, `Mutex` | `celda`, `protegido` |
| `Send` / `Sync` | Traits that can be implemented by hand | Inferred; never written |
| Threads with borrows | `thread::scope` | `ambito` |
| Untyped code | Doesn't exist | Yes; moved by default when the type is unknown |
| Messages | English | Spanish and English, with an automatic fix |
| `unsafe` | Yes | `inseguro` |
| Maturity | Over 10 years, Polonius on the way | New: must be proven with Fuzz Lab and real code |

**In short:**

- C-Forge 7.0 is **simpler to write** than Rust: fewer marks, no lifetimes
  and optional types.
- **It is less expressive:** you can't store references in structs.
- **It is new:** its borrow checker doesn't have Rust's years of use yet.

## 13. How we measure that it works (before 7.0)

- **Pauses:** 0 in a rewritten `benchmarks/10_pausas_recolector.cfv`.
- **Safety:**
  - Fuzz Lab finds no use-after-free, double free or leak in programs
    without `compartido` cycles.
  - This is checked with AddressSanitizer on the runtime, in CI.
- **Memory:** "hello" on freestanding with 2 KB of RAM; the RSS of "hello"
  on Linux equal to or lower than today (2.0 MiB).
- **Performance:** no benchmark in the website table slower than on 6.29.
- **Migration:** `cforge migrar` converts `tests/`, `ejemplos/`, `site/`,
  Atalaya, VSR and the reporting platform, and every program gives the same
  output.

## 14. Questions to approve

1. **Unannotated parameters:** borrowed for reading by default (proposal),
   or require `&` like Rust. **Approved (December 17, 2026): borrowed for
   reading by default.**
2. **The call-site mark:** require `&mut x` and `mover x` at the call
   (proposal), or only in the definition.
3. **Lifetimes:** no syntax in 7.0 and no references stored in structs
   (proposal), or syntax from the start.
4. **`compartido`:** the compiler decides whether it is atomic (proposal), or
   two names like in Rust.
5. **Texts:** moved like in Rust (proposal), or immutable and copied at no
   cost (simpler, but with a hidden counter).

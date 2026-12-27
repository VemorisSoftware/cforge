# Ownership and borrowing in C-Forge 7.0 (design)

(Español: [PROPIEDAD.md](PROPIEDAD.md).)

**Status: approved on December 17, 2026.** All five decisions in §14 (1,
2A, 3A, 4A and 5B) and error code E0043, with two conditions from Vemoris:
- zero-copy views and iterators, with lifetimes inferred internally (§4.1);
- a mutable text builder, `ConstructorTexto` / `TextBuilder` (§2.1).

7.0 has no date; it ships no earlier than June 2027 because of the 6-month
notice rule (`COMPATIBILIDAD.md`, `HOJA-DE-RUTA.en.md`). Before that, ownership ships as an opt-in
preview (`--propiedad`), without changing the default mode; its code
starts on December 18, 2026. Decision of December 16, 2026: 7.0 adopts
mandatory ownership and borrowing and removes the garbage collector (see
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
| `texto` | **shared** (immutable; see §2.1) | is still usable |
| `lista`, `mapa`, `bytes`, objects, closures, tasks | **move** | can no longer be used (error E0026, which already exists) |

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

### 2.1 Texts: immutable and shared (decision 5B)

- **Assigning shares.** `sea b = a` with a text neither copies nor moves:
  both stay usable.
  - A hidden count frees the text when its last owner goes away.
  - The count is atomic only if the text crosses threads (same rule as
    `compartido`, §5).
- **Today's code doesn't change:** in 6.x texts are already immutable
  (`t[0] = "z"` is an error and `s + "!"` makes a new text).
- **`s = s + x` doesn't copy** when `s` has a single owner: it appends in
  place, as today.
- **`ConstructorTexto`** (`TextBuilder` in English) builds a text piece by
  piece without copying at each step:

```cfv
sea c = ConstructorTexto()          // or ConstructorTexto(capacity)
c.agregar("n", 1, ";")              // several values; non-texts are converted
mostrar(c.longitud())               // characters so far
sea t = c.terminar()                // hands over the text without copying it
```

  - It owns its memory and is mutable, so the normal rules apply:
    - it doesn't cross threads without `protegido`;
    - `terminar()` consumes it, and using it afterwards is E0026.
  - `c.vista()` borrows what has been built so far, without finishing.
  - `agregar` takes up to 8 values per call; a `nulo` appends nothing.
- **Measured** with the website's "Textos" test against Rust, before and
  after (§13). If after is slower than today, work stops and Vemoris is told
  before going on.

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
  The call-site mark is required (decision 2A) so you can see who may change your data.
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

> **Replaced on December 24, 2026.** Decision 3A (no lifetime syntax, no
> borrows in classes) is replaced by **named lifetimes** (`de x, y`, in
> English `from x, y`) and mandatory signatures: see §18 and
> [`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md). What follows describes the
> 6.27 to 6.29 preview.

In 7.0 **there is no lifetime syntax**. The compiler infers how long each
borrow lasts with three rules:

1. **A borrow doesn't outlive its owner.** Returning `&x` of a local
   variable is an error, and the proposed fix is to return the value.
2. **Returning a borrow** is allowed only if it comes from a borrowed
   parameter. If there is a single borrowed parameter, the result depends
   on it; in a method, it depends on `esto`. These are Rust's elision rules,
   without writing them.
3. **Borrows are not stored where they could outlive their owner:** a class
   field or a task can't hold a `&` or a view. Store the value (`mover` or
   `copiar`) or a `compartido`.
   - A **local list or map** can hold borrows as long as it doesn't leave
     the function. It may leave only as the result, and only if the borrows
     come from a parameter (rule 2).
   - This is what Rust does inside a function: lifetimes there are inferred
     and not written either.

**The honest cost:** Rust lets you store references in structs with `'a`;
C-Forge 7.0 doesn't (decision 3A).
- **A zero-copy tokenizer or parser is possible:** it uses views (§4.1) and
  returns its pieces as an iterator or in a local list.
- **What isn't possible is a class that stores views** (like
  `struct Token<'a>`): such a class stores indices, a copy or a
  `compartido`.
- **If needed,** a 7.x release can add explicit lifetimes without breaking
  anything.

### 4.1 Views and iterators (zero-copy)

A **view** borrows part of a text, a list or bytes. Internally it is the
original, a start and a length (24 bytes), with no allocation.

```cfv
sea v = [1, 2, 3, 4, 5]
mostrar(suma(v[1..4]))           // 2, 3 and 4, without copying
duplicar(&mut v[0..2])           // a view for modifying
sea t = "año nuevo"
mostrar(t[0..3])                 // "año": counts characters, like subtexto
para linea en lineas(csv) {      // each line is a view of csv
    sea c = partes(linea, ",")   // an iterator of views
    mostrar(c.siguiente())
}
```

- **Syntax:** `x[a..b]` (from `a` up to before `b`), `x[a..]` and `x[..b]`.
  - `&mut x[a..b]` borrows for modifying: lists and bytes, since texts are
    immutable.
  - Out of range is a panic with the index, like `x[i]`.
- **Texts, by character and without O(n) in practice** (decision of
  December 18, 2026: users write in Spanish, with accents and ñ):
  - `t[a..b]` counts characters, like `subtexto`.
  - **A view stores its byte position internally.** Views produced by
    iterators (`lineas`, `partes`, `caracteres`, `ventanas`, `trozos`) and
    views of views are O(1): they never count from the start again.
  - **Direct `t[a..b]`:** a fast path if the text is ASCII (known from a
    flag computed once), and for long accented texts a **character index**
    (the byte position of every 64th character, built the first time it is
    needed): O(1) plus a short step.
  - `longitud(t)` is stored with the text: O(1) with accents too.
  - `bytes(t)[a..b]` is always O(1).
- **A view works wherever the original does.** Unannotated parameters are
  borrowed (decision 1), so every function that takes a text or a list
  accepts a view, with no stdlib changes.
- **Iterators:** `para x en l` borrows each element. These are lazy and
  yield views:
  - `lineas(t)`, `partes(t, sep)` and `caracteres(t)`;
  - `ventanas(l, k)` and `trozos(l, k)`.

  `.siguiente()` gives the next view, or `nulo`. `mapear` and `filtrar` on
  an iterator are lazy too, and `.juntar()` builds an owned list.
- **Lifetimes inferred internally.** A view is a borrow and follows §4:
  1. It doesn't outlive the original (E0038).
  2. While it lives, the original isn't modified (E0036).
  3. It can go in variables, in parameters, in local lists or maps, and in
     the result if it comes from a parameter.
  4. It can't go in a field or a task (E0039): store `copiar(view)` there.
- **Measured** with `benchmarks/vistas` against Rust (§13).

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
- **Atomic or not is up to the compiler** (decision 4A):
  - If a `compartido` never crosses to another thread, its count is plain
    (fast).
  - If it crosses, or if the compiler **can't prove** it doesn't (dynamic
    code, libraries), the count is atomic. It is never unsafe; at worst, a
    bit slower.
  - `cforge perfil` will show which ones ended up atomic.
  - In Rust you choose between `Rc` and `Arc` by hand.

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
  - If it isn't, it is error E0043, which proposes `&l[i]`, `copiar(l[i])`
    or `l.quitar(i)`.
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
| E0043 | taking a non-scalar element out of a list without saying how | `&l[i]`, `copiar(l[i])` or `l.quitar(i)` |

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
| Local lists of references | Yes (inferred lifetimes) | Yes (inferred lifetimes) |
| Zero-copy views (`&str`, `&[T]`) | Yes | Yes: `x[a..b]`, `lineas`, `partes` (§4.1) |
| Texts | `String` moves; `&str` borrows | Immutable and shared; `ConstructorTexto` to build them |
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

**Baselines** (December 17, 2026, C-Forge 6.26.2, this 2-core machine; CPU
time including startup, median of 3 runs of the median of 10):

| Test | Command | C-Forge today | Rust | Target |
|---|---|---:|---:|---|
| Website "Textos" | `bash benchmarks/comparativa/medir.sh textos` | 52 ms | 48 ms | **No more than 52 ms** with 5B and `ConstructorTexto`. If it is slower, work stops and Vemoris is told before going on. |
| Views: a 200,000-line CSV and windows of 16 over a million integers | `bash benchmarks/vistas/medir.sh` | 239 ms (copying: 6.1× Rust) | 39 ms | Within 1.2× of Rust (≤ 47 ms), with no allocation inside the loops |
| "Textos" in Spanish (accents and ñ; all count characters) | `bash benchmarks/comparativa/medir.sh textos_es` | 84 ms (December 18) | 50 ms | No slower than today, and closer to Rust: today counting characters walks the text |
| Views in Spanish | `bash benchmarks/vistas/medir.sh es` | 288 ms (copying) | 29 ms | Within 1.2× of Rust |

This machine's timings vary by up to 20% between batches, so "before" and "after" are measured in the same batch.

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

## 14. Decisions (approved on December 17, 2026)

1. **Unannotated parameters:** borrowed for reading by default.
2. **The call-site mark (2A):** `&mut x` and `mover x` are required at the
   call; reading isn't marked.
3. **Lifetimes (3A, extended):** no syntax in 7.0; explicit ones are left
   for a 7.x release if needed. Borrows aren't stored in fields or
   tasks; local lists and maps can hold them.
   - Vemoris's condition: zero-copy views and iterators with lifetimes
     inferred internally (§4.1).
   - Measured with tests and a benchmark against Rust.
4. **`compartido` (4A):** one name. The compiler picks the atomic count if
   the value crosses threads or if it can't rule that out.
5. **Texts (5B):** immutable and shared with a hidden count.
   - Vemoris's condition: `ConstructorTexto` / `TextBuilder` (§2.1).
   - The "Textos" test is measured against Rust before and after; if it
     ends up slower than today, Vemoris is told before going on.
6. **E0043:** the error code for taking a non-scalar element out of a list
   (§7).
7. **Text views (December 18, 2026):** counted by character, with the byte
   position stored internally, a fast path for ASCII and a character index
   for long texts (§4.1). "Textos" and "Vistas" are also measured with
   Spanish text.

## 15. The preview (6.27 and 6.28): what it does and what is missing

Enable it with `--propiedad` (`--ownership` in English) or with
`memoria = "propiedad"` under `[paquete]` in `cforge.toml`. Without it, the
language behaves as in 6.26.

**What it does:**

- **Borrow checker** on the program's code: E0026 (use after move), E0036
  to E0041 and E0043, with message and fix in Spanish and English and a
  page in `cforge explicar`.
- **Syntax:** `&x`, `&mut x`, `mover x`, `mover funcion`, `mut funcion`,
  `x[a..b]`, `x[a..]` and `x[..b]`.
- **Zero-copy views and iterators:** `lineas`, `partes`, `caracteres`,
  `ventanas`, `trozos`, `.siguiente()` and `juntar`.
- **`ConstructorTexto` / `TextBuilder`:** `agregar` (up to 8 values),
  `longitud`, `vista` and `terminar`, which hands over the text without
  copying it.
- **`compartido`, `celda`, `debil` and `ambito`.**
- **`destruir()`** on leaving the block, in reverse order (since 6.24).

**Without `--propiedad`:**

- `x[a..b]` on a list and `ventanas`/`trozos` **copy**, because nothing
  checks that the original stays unchanged.
- `&mut` is an error (E0037).
- Text views never copy: texts are immutable.

**What 6.28 adds** (December 20, 2026):

- **Every error at once:** `cforge check --propiedad --todos` doesn't stop
  at the first one. Each error is one line with its fix (file, line,
  column and the text to insert), the format used by `cforge migrate` and,
  later, the editor.
- **`cforge migrate --check`** ([guide](guias/migrar-a-7.en.md)): says what
  changes automatically and what needs a look, trying the fixes in rounds
  on a copy. It touches no file.
- **The stdlib joins the model:** functions that modify what they receive
  carry `&mut` (10,004 marks across definitions and calls), and with
  `--propiedad` the program's calls do too. The core (44 modules: memory,
  text, collections, I/O, threads and networking) passes the checker in
  full; 386 of 486 modules pass overall. The 100 remaining ones and their
  465 errors are listed in [`PROPIEDAD-STDLIB.md`](PROPIEDAD-STDLIB.md),
  and the gate does not let the number go up.
- **Inferred types:** the checker reads the `retornar` statements of every
  function (stdlib included) to tell whether it returns a number, a
  string, a new value or a borrow of a parameter; it knows what 372
  runtime functions return; it uses declared types (`sea n: numero = …`,
  `funcion f(): lista`), default values (`x ?? 0`) and `si(c, a, b)`; it
  treats variables and parameters used in arithmetic, in comparisons or
  as an index (`m[x]`) as numbers or strings; and it knows a C function
  (`extern`) returns nothing that has to be moved.
- **Whatever is still unknown is treated as an owner** (what §9 says): it
  is moved on assignment. If it turns out to be a number or a string, you
  declare its type. `--tolerante` (or `CFORGE_PROPIEDAD_ESTRICTO=0`) goes
  back to not tracking it, as in 6.27.
- **Different keys don't clash:** iterating `g["orden"]` while modifying
  `g["ady"]` in the same loop is allowed, like distinct struct fields.
- **Inner mutation** (`p["lista"].agregar(x)`) counts as modifying `p`.
  6.27 didn't see it.
- **7.0 warning** in `cforge build` and `cforge check` when the program
  will need changes (`CFORGE_AVISOS_7=0` turns it off). It costs about 4 %
  of compile time.

**What is missing** (each item is a real limitation of 6.28):

1. **Memory is still freed by the garbage collector.** Freeing at block
   exit without a collector needs the whole stdlib to follow the rules
   (block 2): today a stdlib function may keep a value the program thinks
   it owns. So there are still pauses, and `compartido` has no count.
2. **Unknown types: solved** (this was 6.27's mandatory pending item).
   The checker infers the type of most values, and the rest is treated as
   an owner, as §9 says. In the stdlib 1,851 values remain un-inferred,
   down from 9,006 under the 6.27 rules (79 % fewer); in `ejemplos/`, 19
   of 65. Treating them as owners adds 44 errors in the stdlib (465 versus
   421 with `--tolerante`) and none in `ejemplos/`. **What is still an
   assumption:** `l[i]` and `o.campo` are taken to be scalars unless the
   checker knows the list holds owners (E0043), and a variable that
   started as a number is still taken to be one if it later receives
   something of unknown type.
3. **`mut funcion` is not enforced:** a method can modify `esto` unmarked.
4. **Storing a parameter in a field** (`esto.x = p`) does not require
   `mover` yet, because the type of `p` is unknown.
5. **The body of a function passed to `tarea(…)`** is checked only for
   what it takes from outside.
6. **The stdlib is half ported:** 386 of 486 modules pass (the whole
   core). When a program is compiled only the stdlib's signatures are used
   (the `&mut` marks and what each function returns); its bodies are
   checked by the gate. Missing: 100 modules (465 errors, nearly all
   use-after-move), the redesign of `nodos`, `ensayo`, `analitica` and
   `cosecha` with `compartido` + `debil`, and the runtime, which is
   written in the native dialect and is not checked.
7. **Missing:**
   - views of `bytes`;
   - lazy `mapear` and `filtrar`;
   - `celda` with a run-time check;
   - `debil` that does not keep the value alive;
   - the automatic fix in the editor (today the fix is in the message).
8. **A `&mut` borrow into a task of an `ambito`** is not supported yet.
9. **Assigning another value to a `&mut` parameter** (`p = other`) only
   changes the function's variable, not the caller's.
10. **Dotted calls** (`x.f(y)` to a function `f(&mut x, y)`) and methods do
    not check the call-site `&mut` marks.
11. **`cforge migrate` does not write yet** (6.30); `--check` does not run
    the program before and after.

**6.27 measurements** (December 18, 2026, median of 3 batches of the median
of 10, this machine):

| Test | Before (6.26.2) | 6.27 | Rust | Target | Met? |
|---|---:|---:|---:|---|---|
| "Textos" | 52 ms | 47 ms | 46 ms | ≤ 52 ms | yes |
| "Textos" in Spanish | 84 ms | 80 ms | 50 ms | no slower than before | yes, but 1.6× Rust |
| Views | 237 ms (copying) | 95 ms | 38 ms | ≤ 1.2× Rust | **no: 2.5×** |
| Views in Spanish | 242 ms (copying) | 107 ms | 28 ms | ≤ 1.2× Rust | **no: 3.8×** |

Views no longer copy (2.5× faster than before), but the loop that sums each
window and the creation of each view still go through dynamic values.
Reaching 1.2× of Rust needs the block 4 optimizer and views that do not
allocate: **the 1.2× target moves to block 4** (decision of December 18,
2026), and 6.27 ships with these numbers.

## 16. Decisions of December 20, 2026 (meant for 6.29; they ship in 6.30)

Taken on December 20, 2026 under the rule "pick the recommendation, write
it down and continue":

1. **`l[i]`, `o.campo` and `m["clave"]` are no longer assumed scalar.** If
   they are known to hold a number, a boolean or a text, they are copied. If
   they hold a list, a map or an object, or it is not known, the variable
   that receives them is a **view**: the same as writing `&l[i]`. A view can
   be read; it cannot be stored in another structure (E0043) or used after
   its owner changes, moves or ends (E0038); to modify through it, write
   `&mut l[i]`. There are never two owners, because a view owns nothing. Two
   different literal keys do not clash.
   *Change of December 27, 2026:* the known case (list, map or object) used
   to be E0043 on the same line and asked for `&` or `&mut`. That was
   stricter than the doubtful case without adding safety. The same programs
   are rejected, but where the problem is: when the view is stored or when
   the owner changes. The new checker (stage 4) already follows this rule;
   the previous checker keeps reporting E0043 on the assignment line until
   it is retired.
2. **Declared return types in the stdlib** (2,760 functions). They were
   proposed by observing what each function returns under the tests and
   confirmed this way: the module builds with the type; the checker sees no
   `retornar` returning a list, a map or an object (E0044); no `retornar`
   depends on what the function receives (an element of a parameter could
   have another type with other data); and the type is checked at run time,
   with the stdlib tests passing. They are part of the API:
   [`STDLIB-TIPOS.md`](STDLIB-TIPOS.md), guarded by the gate. The 3,502
   functions no test exercises have no type
   (`tests/propiedad/stdlib_sin_observar.txt`).
3. **The same for local variables** born from an element that later clash
   (`sea s: texto = p["s"]`): 64 declared.
4. **Measured result:** the types removed only part of the errors (1,818 to
   1,609). Of 226 observed declarations where a later-clashing borrow is
   born, 64 were a number or a string and 145 were a list, a map or an
   object: **most clashes are real**. Stdlib code shares and mutates the
   same structures through several variables, and that has to be rewritten
   module by module.
5. **E0044** (new): the declared return type does not match what is
   returned.

## 17. Decision A (December 24, 2026): a complete checker, no counter in every value

When work on removing the collector started, the checker turned out to
accept most ways of having one value in two places. The options were a
complete checker like Rust's (A) or a counter in every value that the
checker would remove wherever it proved a single owner (B). **A was
chosen.**

- **Golden rule:** the collector is not removed while a single known or
  possible hole exists in the checker. If closing them takes more than one
  release, removing the collector waits.
- **The holes are counted** in
  [`AUDITORIA-REVISOR.md`](AUDITORIA-REVISOR.md): 114 cases, each with a
  program that must fail and one that must compile
  (`tests/propiedad/auditoria/`). On December 24, 2026: 37 closed and 77
  open, from eight root causes.
- **Dynamic code (§9)** is never let through "just in case": what the
  checker cannot prove is rejected, with its fix.
- **Before the collector is removed**, all of these must be at zero on
  every platform: the audit table, the Fuzz Lab ownership engine, the
  runtime verification mode and a memory checker on the binaries.
- **The stdlib is ported afterwards**, since closing holes surfaces new
  errors. State when the decision was made: 1,618 errors in 151 modules.
- **New functions** to take a value out with its ownership:
  `intercambiar(list, i, j)` and `sacar_clave(map, key)`. `quitar_clave`
  now counts as a mutation. That hole was hiding real errors, which is why
  the `make propiedad-check` baseline went up in `senal` (1 to 3) and
  `veloz` (20 to 21).
- **"Same as Rust" is not claimed** until it is proven.

## 18. Decisions of December 24, 2026: the new checker, signatures and "C-Forge contains no C"

Vemoris's general rule: where needed, C-Forge does it like Rust, and where
possible, easier without losing safety. Anything that breaks code is a
warning with `--propiedad` and an error in 7.0, has its entry in
[`COMPATIBILIDAD.md`](COMPATIBILIDAD.md) and a fix in `cforge migrar` where
possible.

### 18.1 The checker is rewritten over a tree ("Flujo")

The 6.27 to 6.29 checker reads the program's token list. The new one builds
a tree, lowers it to a graph of blocks like Rust's MIR and checks over that
graph: moves, non-lexical borrows (NLL) and explicit release points. Design:
[`DISENO-REVISOR-ARBOL.md`](DISENO-REVISOR-ARBOL.md).

- **Safe rule:** what is not known to be a number is treated as a list or
  an object.
- Both checkers run side by side (`CFORGE_REVISOR=viejo`, `nuevo`, `ambos`)
  until the new one closes everything; then the old one is deleted.
- **`--verify-memory`** (`--verificar-memoria`): with the collector still
  running, each release point marks the object dead instead of freeing it,
  and the program stops with a message if anything uses it again.
- The golden rule (§17) does not change.

### 18.2 Mandatory signatures and named lifetimes

Approved; details and examples against Rust in
[`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md). Replaces decision 3A.

- **The signature is the contract.** Every function declares the types of
  its parameters and return, and how it takes each parameter: `x: T`
  borrows it for reading, `x: &mut T` for writing and `mover x: T` (`move`)
  keeps it. Numbers, booleans and texts are copied. The return type is
  written with `:`.
- **The checker infers nothing across functions:** it checks each body
  against its signature and each call against the callee's signature.
  Inside a function and in anonymous functions it does infer.
- **Lifetimes:** if a single parameter can be the origin of the returned
  borrow, it comes from it; in a method, it comes from `esto`. Otherwise
  write `from x, y` (`de x, y` in Spanish). `from always` (`de siempre`) is
  what lives for the whole program.
- **Classes with borrows:** `clase Lector { datos: &Datos }` needs nothing
  else. With two origins that must live differently:
  `clase Cruce de izq, der`.
- **Methods:** `funcion` borrows `esto` for reading, `mut funcion` for
  writing and `mover funcion` consumes it.
- **Interfaces and function types** carry the full signature.
- **Bounds between lifetimes (6.33):** `where x outlives y` (in Spanish,
  `donde x sobrevive a y`) says one borrow lasts at least as long as
  another.
- **Known limitations until 6.33:** those bounds and associated types with
  a lifetime. Each gives an error (E0047, E0048) stating the limitation, the
  release that resolves it and, where possible, how to write the code today. Variance is not chosen by
  hand because the default is Rust's.
- **Transition:** with `--propiedad`, an incomplete signature is a warning;
  in 7.0, an error. `cforge migrar` writes the signatures.

### 18.3 Globals, `destruir()` and C memory

The three proposals of
[`PROPUESTA-GLOBALES-DESTRUIR-C.md`](PROPUESTA-GLOBALES-DESTRUIR-C.md),
approved:

- **Globals:** in 6.30 the checker knows which globals each function and
  its callees mutate; a call whose target is unknown may mutate any. In
  7.0, mutated globals become `celda` or `protegido`.
- **`destruir()`**, like Rust's `Drop`: never called by hand; it takes
  `esto` borrowed (it may read and mutate it, but neither `esto` nor its
  fields are stored or returned; they may be copied). **`soltar(x)`**
  closes the object right there, once, and `x` cannot be used afterwards.
- **C memory and pointers:** in 7.0, `c_reservar`, `c_liberar`, `c_leer*`,
  `c_escribir*` and `*p` only inside `inseguro`. The owning type
  **`MemoriaC`** is the normal way: freed on scope exit, not copyable and
  bounds-checked.

### 18.4 "C-Forge contains no C"

> C-Forge contains no C: not one line of C, no third-party C libraries, and
> no libc where the system allows avoiding it. On macOS and Windows it talks
> to the system through the only stable door the system offers (libSystem,
> kernel32 and ws2_32), and only from `runtime/sys_*.cfv`.

- On Linux, a C-Forge program is a static ELF talking straight to the
  kernel. Rust uses libc there.
- **Status today:** the compiler and the runtime have no C. 36 `extern`
  declarations remain in 31 stdlib modules to libraries that are not the
  system door, and the runtime's HTTPS uses OpenSSL or Schannel. They go
  after 6.30, in the order of [`INVENTARIO-C.md`](INVENTARIO-C.md).
- **Checked:** `python3 herramientas/sin_c.py --check` (part of
  `make propiedad-check`) fails on a new `extern` outside the system door,
  a shipped C file or a Linux program asking for libc.
- **For users** nothing is forbidden: calling a C library is still
  possible, inside `inseguro` and with `MemoriaC`.
- `sqlite`, `lua`, `java`, `dotnet` and `puente` move to separate packages.
  `cforge install` and `cforge publicar` keep the system TLS until
  `blindaje` has an external audit; packages are already signed (Ed25519
  and sha256 in the lock), so their integrity does not rest on TLS alone.

### 18.5 Without an operating system

After 6.30. The stdlib is split into three layers, like Rust's `core`,
`alloc` and `std`: **núcleo** (no dynamic memory, no system), **memoria**
(needs an allocator) and **estándar** (needs a system). Using something
from estándar in a program without a system is a compile error (E0050),
with the full call chain. Design:
[`INVENTARIO-SISTEMA.md`](INVENTARIO-SISTEMA.md).

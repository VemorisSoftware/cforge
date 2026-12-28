# Getting your program ready for C-Forge 7.0

Español: [`migrar-a-7.md`](migrar-a-7.md).

**C-Forge 7.0 has no date; it ships no earlier than June 2027 because of the 6-month notice rule** (see
[`COMPATIBILIDAD.md`](../COMPATIBILIDAD.md)). It changes how memory is
managed: every value has an owner, it is freed when the owner ends, and the
garbage collector goes away. It is the one big change in 7.0, and this guide
says what to do today so it doesn't catch you off guard.

Until 7.0 nothing changes unless you ask: 6.x releases keep compiling your
program as always. The new model has been an opt-in preview since 6.27.

## What changes in 7.0

| Today (6.x) | In 7.0 |
|---|---|
| The collector frees memory, with pauses | Each value is freed when its owner ends; no collector, no pauses |
| `sea b = a` leaves two names for the same list | `sea b = a` **moves** the list: `a` can no longer be used. For two, `copiar(a)`; to look without keeping it, `&a` |
| A function may modify what it receives | To modify a parameter you mark it: `funcion f(&mut lista)` and, at the call, `f(&mut datos)` |
| A task may use outer variables | The task takes them: `tarea(mover funcion() { … })` |
| Numbers, booleans and strings are used freely | Same: scalars are copied and strings are shared |

The full design is in [`PROPIEDAD.en.md`](../PROPIEDAD.en.md), and every
error has its page: `cforge explain E0026`.

## What to do now

### 1. See how much has to change

```sh
cforge migrate --check            # the project in this folder
cforge migrate --check src/       # a folder
cforge migrate --check app.cfv    # a file
```

It touches no file. It tries the changes on a temporary copy, in rounds
(marking a parameter forces marking the calls), and answers:

```text
[C-Forge] migrate --check: 2 files
  automatic   8 changes in 2 files (&mut 7 · mover 0 · copiar 1)
  by hand     1 case:
    principal.cfv:30:18  E0036  «datos» is borrowed for modifying on line 29 and is read here
        → use «vista» while the borrow lasts, or finish using it first
```

- **automatic:** the compiler knows the fix. `--details` lists them one by
  one (file, line, column and what to insert). Since 6.30, `cforge migrate`
  writes them for you (see step 2).
- **by hand:** no fix works every time. The message says what clashes and
  what you can do.
- **untyped:** values the checker treats as owners because it doesn't
  know what they are (see below).

`--json` prints the same report for your CI. Exit code: 0 if there is
nothing to change, 1 if there are only automatic changes, 2 if something
needs you or a file doesn't build.

### 2. Let `cforge migrate` write the automatic part (6.30)

```sh
cforge migrate --diff     # shows the lines that change, writes nothing
cforge migrate            # writes them
```

Before writing it builds and runs your original program and the migrated
one, and compares the output and the exit code. **If they differ, it writes
nothing.** That happens when a `copiar(…)` breaks code that relied on two
variables being the same list: `--diff` shows which one. Every new `copiar`
gets a `// migrar:` comment so you can review it.

If it cannot compare (no `principal.cfv` or `main.cfv`, the program doesn't
finish on its own, or your system isn't Linux, for now the only one where a
program's output can be captured), it doesn't write either; `--no-compare`
forces it.

### 2b. Try the new model

For one file:

```sh
cforge --propiedad app.cfv
cforge check --propiedad --todos app.cfv   # every error, not just the first
```

For a project, in `cforge.toml`:

```toml
[paquete]
memoria = "propiedad"
```

### 3. Fix it bit by bit

**The most common change: taking an element and modifying it.** Under the
ownership model, `let c = classes["dog"]` neither copies the map nor takes
it: `c` views it, borrowed for reading. If you then modify it, that is an
E0037:

```cfv
let classes = {"dog": {"docs": 0}}
let c = classes["dog"]
c["docs"] = c["docs"] + 1        // E0037: «c» is borrowed only for reading
print(classes)
```

The fix is to ask for the borrow to modify where `c` is created. The
message shows the corrected line and `cforge migrate` writes it for you:

```cfv
let classes = {"dog": {"docs": 0}}
let c = &mut classes["dog"]
c["docs"] = c["docs"] + 1
print(classes)                   // {"dog": {"docs": 1}}
```

If you only read the element, `&classes["dog"]` is enough.

| Error | What happened | Usual fix |
|---|---|---|
| E0037 | A function modifies a parameter it only borrowed | `&mut` on the parameter and at the call |
| E0026 | You used a variable after moving it | Use the new owner, lend with `&`, or `copiar(…)` if you really need two |
| E0041 | You move the same variable on every loop iteration | Move it before or after the loop, or `copiar(…)` |
| E0036 | You modify something while it is borrowed (for example, while a `para` loop iterates it) | Collect the changes and apply them after the loop |
| E0038, E0039 | A borrow outlives its owner | Return or store the value (`mover`) or a copy |
| E0040 | Something single-threaded crosses to another thread | `compartido(protegido(…))` |
| E0043 | `sea x = lista[i]` with an element that isn't a scalar | `&lista[i]`, `copiar(lista[i])` or `lista.quitar(i)` |

**Careful with `copiar`:** it always compiles, but it costs a copy and it
changes the program if you relied on two variables being the same list.
There is nearly always something better: read before moving, use the new
owner, or lend.

### 4. Tell the checker what it cannot see

C-Forge doesn't force you to declare types, so sometimes the checker cannot
tell whether what a function returns is a number (copied) or a list
(moved). Since 6.28 it works it out in most cases:

- it reads the `retornar` statements of every function, stdlib included;
- it knows what the language's own functions return;
- it uses the types you declare: `sea n: numero = leer(m, "n")` or
  `funcion total(l): numero { … }`;
- default values: `op["limite"] ?? 10` is a number;
- and how you use each variable: if it appears in arithmetic, in a
  comparison or as an index (`m[x]`), it is a number or a string.

**Whatever is still unknown is treated as an owner:** it is moved on
assignment. `cforge migrate --check` tells you how many such values there
are. If you get an E0026 about something that is a number or a string,
declare its type and it goes away:

```cfv
sea total: numero = calcular(datos)
```

While migrating you can turn that rule off with `--tolerante` (unknown
values are not tracked, as in 6.27), but 7.0 will not have it.

### 5. If you use the standard library

Stdlib functions that modify what they receive already carry `&mut`. With
`--propiedad` your calls do too: `cola_encolar(&mut c, 7)`. Without
`--propiedad` everything stays as before.

## Compiler warnings

Since 6.28, `cforge build` and `cforge check` warn in one line if your
program will need changes:

```text
[C-Forge] warning: in 7.0 ownership becomes mandatory and the garbage collector goes away. This program needs at least 3 changes (3 automatic). …
```

It doesn't appear if the program already passes the checker. To silence
it: `CFORGE_AVISOS_7=0`.

## Timeline

| Version | What it brings |
|---|---|
| 6.27 | Preview: `--propiedad` |
| 6.28 | `cforge migrate --check`, 7.0 warnings, the stdlib core ported, inferred types |
| 6.30 (in progress) | `cforge migrate` writes the changes (after checking the program prints the same output); the checker tracks `l[i]` and `o.campo` |
| 7.0 (no date; no earlier than June 2027) | Mandatory ownership, no garbage collector |

## What the preview doesn't do yet

See [`PROPIEDAD.en.md` §15](../PROPIEDAD.en.md). The main points: in 6.x
memory is still freed by the collector (the pauses go away with 7.0), and
the checker doesn't yet look at what a method does to `esto`.

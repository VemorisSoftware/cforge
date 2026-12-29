# `cforge` commands to maintain it and review projects

Every command has a Spanish name and an English name that do the same; the
messages come out in the language of the name you use. Español:
[`ordenes.md`](ordenes.md).

## `cforge update` (`actualizar`)

Downloads and installs the latest C-Forge, or the version you ask for:

```sh
cforge update                    # the latest
cforge update --version 6.25.0   # a specific version (6.25.0 or later)
cforge update --force            # reinstall the same version
```

Before touching anything it checks the signature of `SHA256SUMS` with the
C-Forge public key built into `cforge` (the same one `install.sh` and
`install.ps1` use, RSA-4096 with SHA-256) and the SHA-256 of the package.
Then it tests the new binary, and only then replaces the binary and the
standard library, with the same steps as the installer. If anything fails,
nothing changes and no temporary files are left behind.

- It downloads with `curl` (it ships with macOS and Windows 10 or later).
- It only updates a `cforge` installed with `install.sh` or `install.ps1`.
  If it came from the `.deb` package, use `apt`; if you built it, use `git`.
- If it was installed in `/usr/local` with `sudo`: `sudo cforge update`.
- Versions before 6.25.0 are not signed and are not installed this way; use
  the installer with `CFORGE_VERSION` for those.

## `cforge uninstall` (`desinstalar`)

```sh
cforge uninstall               # shows what it would delete; deletes nothing
cforge uninstall --yes         # deletes cforge, c-forge, the library and the .cfv file types
cforge uninstall --yes --all   # also the package cache (~/.cforge)
```

In Spanish: `cforge desinstalar --si --todo`. On Windows it also removes the
folder from the user PATH and the `.cfv` file association.

## `cforge script`

Runs a standalone file that declares its dependencies in its header, without
creating a project:

```c
#!/usr/bin/env -S cforge script
//! [dependencies]
//! textos = "vemoris/textos@v1.0.0"
import "textos"
print(gritar("hello " + argumentos()[0]))
```

```sh
cforge script greet.cfv world
./greet.cfv world          # on Linux and macOS, after chmod +x
```

The first time it sets up a project in the script's cache
(`~/.cforge/scripts/<hash>/`, with its own `cforge.toml` and `cforge.lock`)
and downloads the dependencies; after that it uses the cache, offline.
Download messages go to standard error, so the script's output can be piped
to another program. A `cforge.toml` in a parent folder is not used. Without a
header, it is the same as `cforge file.cfv`. A first `#!` line is ignored in
any `.cfv` file.

## `cforge watch` (`vigilar`)

```sh
cforge watch main.cfv [program arguments]
```

Builds and runs; every time a `.cfv` in the file's folder (or subfolders) or
`cforge.toml` changes, it stops the program if it is still running, rebuilds
and runs it again. A build error is shown and it waits for the next change.
Ctrl+C ends everything, including the program.

Your programs get three new library functions:
`programa_lanzar(program, arguments)` (returns the process without waiting),
`programa_estado(process)` (`nulo` while it runs; otherwise its exit code) and
`programa_detener(process)`. And `ejecutar_programa(program, arguments)`,
which waits and returns the exit code.

## Project dependencies

They work inside a project (with `cforge.toml`):

| Command | What it does |
|---|---|
| `cforge outdated` (`desactualizados`) | For each dependency: the version in use, the newest one within its range (`^1.2`, `~1.2`) and the latest published; marks with `←` those that have a newer one. |
| `cforge unused` (`sin-usar`) | Dependencies in `cforge.toml` that no `.cfv` in the project imports. Exits with code 1 if there are any, for CI. `--remove` (`--quitar`) removes them. |
| `cforge licenses` (`licencias`) | Each dependency's license: the one its `cforge.toml` declares (`licencia = "MIT"`) or the one in its `LICENSE`/`COPYING` file (MIT, Apache-2.0, BSD, GPL, LGPL, AGPL, MPL, ISC, Unlicense, Zlib). With `--allowed "MIT, Apache-2.0"`, or `[licenses] allowed = "…"` in `cforge.toml`, exits with code 1 if any is not on the list. |
| `cforge cache` (`cache`) | The cache shared by all your projects (`~/.cforge`, or `CFORGE_HOME`): each version of each package is downloaded once. `cforge cache clean [packages\|scripts\|indexes\|all]` deletes it; it is downloaded again when needed. |

C-Forge has no per-project build folder (like Rust's `target/`): it compiles
the whole program in about a second, so only downloads are shared.

## Project: templates, examples and cleaning (6.29)

```sh
cforge new greet --lib           # library: greet.cfv, tests/prueba.cfv and ejemplos/uso.cfv
cforge run --example uso         # runs ejemplos/uso.cfv (or examples/); without a name, lists them
cforge build --example uso
cforge clean [--dry-run]         # removes what cforge build left behind
cforge doc greet.cfv --open      # HTML documentation, opened in the browser
```

`clean` removes, next to each `.cfv` in the project, `ejemplos/`,
`examples/` and `tests/`, the files `name`, `name.exe`, `name.wasm`,
`name.mjs` and `name.d.ts`. Never folders, sources or `cforge.lock`. The
package cache is separate: `cforge cache clean`.

## Path dependencies, `--locked` and `--offline` (6.29)

```sh
cforge add path:../greet               # a package on this machine (also ruta:)
```

`cforge.toml` gets `greet = "path:../greet"`, relative to the project.
Nothing is copied or downloaded. A downloaded package cannot declare path
dependencies.

| Option | What it does |
|---|---|
| `--locked` | `cforge.lock` is not touched. A missing dependency, or any needed change, is an error. |
| `--offline` | No network. A package missing from the cache, or a range not resolved in the lock, is an error. |
| `--frozen` | Both. |

They work with `install`, `build`, `run`, `check` and `test` (before the file).

## `cforge tree` and `cforge metadata`

```sh
cforge tree             # dependency tree (--ascii for plain characters)
cforge metadata         # the project and its dependencies as JSON
```

Neither downloads anything. `(*)` marks a dependency already shown above.
The JSON (`"formato": 1`) has `paquete`, `ejemplos` and `paquetes`; field
names are in Spanish, as in `cforge.toml`.

## `cforge bloat` (`peso`)

```sh
cforge bloat main.cfv --release      # or without --release; --all: every function
```

Compiles (without writing the executable) and shows how much code each file
contributes (the C-Forge runtime, each stdlib module and yours) and the 20
largest functions, with their size and percentage. With `--release` it is the
code that actually ships; without `--release` it includes the whole runtime.

## `cforge asm`

```sh
cforge asm main.cfv                          # the program's functions
cforge asm main.cfv add --release            # one function, as it ships with --release
cforge asm main.cfv add --target linux-arm64
```

Compiles without writing the executable and disassembles the named
functions (or all of the program's) with the `desarma` stdlib: x86-64 in
Intel syntax and ARM64; RISC-V is shown as 32-bit words. Each `call`/`bl` to
another function shows its name. All x86-64 code the compiler generates is
decoded; on ARM64 a few NEON vector instructions from the SIMD module remain
as `.word`.

## `cforge explain` (`explicar`)

```sh
cforge explain E0027         # also: e27, 27
cforge explain --list
```

Common compiler errors end with `= more info: cforge explain E00NN`. The
explanation comes with an example that fails and its fix. Codes are stable:
new ones are added at the end and an existing one never changes meaning.
Editor mode (`cforge check --diagnosticos`) does not carry the code.

## `cforge expand` (`expandir`)

```sh
cforge expand main.cfv
```

Shows the program as the compiler sees it before generating code: each
`comptime(…)` replaced by its value, code written in English turned into the
Spanish dialect (the one that compiles) and module aliases
(`import "json" as j` → `json_serializar`) resolved. Only the program's
files, without runtime, stdlib or comments. The output can be saved and
compiled: it runs the same as the original.

It does not yet show how generics, `async` or `match` are lowered (that
happens while generating code, not in the program text).

## `cforge audit` (`auditar`)

```sh
cforge audit                            # in the project folder (reads cforge.lock)
cforge audit --ignore CFSA-2026-0001
cforge audit --offline                  # with the last verified database
```

Checks each dependency in `cforge.lock` (package and version) against the
C-Forge security advisory database. The database is signed with the same key
as the releases (RSA-4096, SHA-256): if the signature is not valid, it is not
used. The last verified database stays in `~/.cforge/avisos` and is verified
again every time it is used. Exits with 0 when no dependency is affected, 1
when some is and 2 when it could not audit.

Advisories are added to `registry/avisos.json` with a pull request; when it
reaches `main`, `.github/workflows/avisos.yml` signs and publishes it.

## `cforge migrate --check` (`migrar --revisar`)

Says what has to change in a program for 6.30's ownership model, without
touching any file:

```sh
cforge migrate --check              # the project in this folder
cforge migrate --check src/ --details
cforge migrate --check app.cfv --json
```

It runs the borrow checker collecting every error and tries the fixes on a
temporary copy, in rounds. It separates what is **automatic** (the compiler
knows the fix: `&mut`, `mover` or `copiar`) from what needs a look **by
hand**, and counts the values it treats as owners because their type is
unknown. Exit code: 0 if there is nothing to change, 1 if there are only
automatic changes, 2 if something needs you or a file doesn't build.
Writing the changes (`cforge migrate`) arrives in 6.30. Guide:
[`migrar-a-7.en.md`](migrar-a-7.en.md).


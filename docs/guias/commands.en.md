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
`proceso_lanzar(program, arguments)` (returns the process without waiting),
`proceso_estado(process)` (`nulo` while it runs; otherwise its exit code) and
`proceso_detener(process)`. And `ejecutar_programa(program, arguments)`,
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

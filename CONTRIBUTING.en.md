# Contributing to C-Forge

Thanks for wanting to help. C-Forge is a language written 100 % in C-Forge:
the compiler, the runtime and the standard library are written in the
language itself. This guide covers the setup, what a change needs, and where
to start. (Español: [CONTRIBUTING.md](CONTRIBUTING.md).)

## Where to start

- **A bug you found:** open an issue with the "Bug report" template (minimal
  program, real output and version: `cforge --version`).
- **Something small to get started:** issues labelled
  [`buen-primer-issue`](https://github.com/VemorisSoftware/cforge/labels/buen-primer-issue)
  (good first issue) are scoped and say which file to touch.
- **A big idea** (new syntax, a backend): open an issue with the "Proposal"
  template first, so you don't work on something that won't be merged.
- **A vulnerability:** do not open a public issue. Follow
  [SECURITY.md](SECURITY.md).

## Setup

Linux x86-64 is the most comfortable (macOS and Windows with Git Bash also
work). No other compiler is needed: the repository ships a seed.

```sh
git clone https://github.com/VemorisSoftware/cforge
cd cforge
make build          # the seed compiles the compiler → ./cforge
make test           # the language suite (tests/cfv)
./cforge ejemplos/01_hola.cfv
```

The source code, identifiers and most documentation are in Spanish; the
keywords have English aliases and issues and pull requests in English are
welcome.

## Where things live

| Folder | What is there |
|---|---|
| `bootstrap/nativo/` | The compiler (`cforge_self.cfv`), the backends (`gen_*.cfv`) and the command line (`cforge_cli.cfv`) |
| `runtime/` | The runtime: memory and collector, strings, threads, native library |
| `stdlib/` | The standard library (modules used with `importar`) |
| `tests/` | Tests: `tests/cfv` (language), `tests/tipos` (compile-time errors), `tests/ffi`, `tests/interop`… |
| `docs/` | `SPEC.md` (the specification), `BRECHAS.md` (the scoreboard against C++ and Rust) |
| `site/` | c-forge.org (generated with `./cforge site/generar.cfv --sitio site`) |

## What a change needs

1. **A test that fails before and passes after.** A bug fixed without a
   test comes back.
2. **Nothing is "faster" without measuring.** Same algorithm, same machine,
   real output in the pull request. Less than 5 % is a tie.
3. **Error messages that say what to do**, in Spanish and in English.
4. **100 % C-Forge.** The repository does not accept `.c`, `.cpp`, `.h` or
   other-language files as project code (the C sources of the interop tests
   are the exception and live in `tests/`).
5. **No silent breakage.** See [docs/COMPATIBILIDAD.md](docs/COMPATIBILIDAD.md).

## Before opening the pull request

```sh
make build && make test         # always
./cforge lint file.cfv --lang en    # the linter, on what you touched
make release-check              # the full gate (15 to 40 minutes)
```

If you touched `runtime/` or the compiler, the seed and the embedded
runtime must be up to date (CI checks it):

```sh
make embebido && make build && make semilla && make embebido && make build
```

If you touched keywords or built-in functions, regenerate the editor
grammar and the site:

```sh
(cd herramientas/vscode-cforgev && node scripts/generar-gramatica.js ../../cforge)
./cforge site/generar.cfv --sitio site && sh site/verificar.sh
```

## The pull request

- One change per pull request, with a title that says what it does.
- In the description: the problem it solves, how you tested it (real
  output) and what it does not do yet.
- CI runs on Linux, macOS and Windows (x86-64 and ARM64). It must be green
  before review.

## License and CLA

C-Forge is published under the Apache 2.0 license ([LICENSE](LICENSE)).
Before your first pull request is merged you must accept the
[Contributor License Agreement (CLA)](CLA.md): you keep ownership of your
contribution, but you give Vemoris Group S.A. a broad license to publish it
under any license, so Vemoris keeps the rights to all of C-Forge. You accept
it with a comment on the pull request:
`I accept the C-Forge CLA (version 1.0)`.

Add `// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception` as the first line of new source
files (after the `#!`, if any). The C-Forge name and logo have their own
rules: [TRADEMARKS.md](TRADEMARKS.md).

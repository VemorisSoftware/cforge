# C-Forge™

![C-Forge](assets/cforgev-logo.svg)

**[c-forge.org](https://c-forge.org/en/)** · [GitHub](https://github.com/VemorisSoftware/cforge) · [Releases](https://github.com/VemorisSoftware/cforge/releases) · Español: [README.md](README.md)

C-Forge is a programming language created by Vemoris Group. Its goal is a clear syntax, native execution and a standard library written in the language itself.

> **C-Forge 6.29.1** — A **100% self-hosted** language (compiler, runtime and standard library written in C-Forge, with no C or C++), checked on every change with **fuzzing and offensive tests** (hostile input, compression bombs, attacks on HTTP/WebSocket and on the package manager) and **ready for production**: the reproducible gate `make release-check` passes on macOS (ARM64 and Intel), Linux (x64 and ARM64) and Windows x64. The cryptography is tested against official vectors, but it does not have an independent external audit yet.

---

## Quick install

### macOS and Linux (x64 and ARM64)

```sh
curl -fsSL https://c-forge.org/install.sh | sh
```

The installer downloads the official binary from GitHub Releases, checks its
SHA-256 and installs `cforge` in `/usr/local/bin` (or in `~/.local/bin` if
there is no `sudo`). The standard library goes to
`<prefix>/lib/cforge/stdlib` and `cforge` finds it by itself: **there is no
need to set `CFORGE_STDLIB`**.

There are official binaries for macOS (Apple Silicon and Intel), Linux (x64
and ARM64) and Windows x64. C-Forge compiles all of them itself: there is no
C++ in the project.

Options:

```sh
curl -fsSL https://c-forge.org/install.sh | CFORGE_VERSION=6.29.1 sh   # fixed version
curl -fsSL https://c-forge.org/install.sh | CFORGE_PREFIX=$HOME/.local sh   # without sudo
```

> **macOS:** the binary is not signed with an Apple Developer ID; the
> installer removes the quarantine mark so that Gatekeeper does not block it.

### Linux x64 (.deb)

```sh
wget https://github.com/VemorisSoftware/cforge/releases/download/v6.29.1/cforge_6.29.1_amd64.deb
sudo dpkg -i cforge_6.29.1_amd64.deb
```

### Windows x64

1. Download `cforge-6.29.1-windows-x64.zip` from [Releases](https://github.com/VemorisSoftware/cforge/releases/latest).
2. Extract the ZIP to a fixed folder, for example `C:\cforge`.
3. Add that folder to `PATH`. The `stdlib` shipped next to `cforge.exe` is found automatically.
4. Open a new terminal and run `cforge --version`.

### Uninstall

```sh
sudo rm -f /usr/local/bin/cforge /usr/local/bin/c-forge
sudo rm -rf /usr/local/lib/cforge
```

With the `.deb`: `sudo dpkg -r cforge`.

---

## Check the installation

```sh
cforge --version
# → C-Forge 6.29.1

cforge --help
# → shows every available command

cforge doctor
# → diagnosis of the environment
```

---

## Hello World

C-Forge has its keywords in Spanish and in English, and both can be used in
the same program. The examples here use the Spanish ones.

Create a file `hola.cfv`:

```cfv
mostrar("Hola C-Forge")
```

Run it:

```sh
cforge hola.cfv
# → Hola C-Forge
```

Or with the explicit subcommand:

```sh
cforge run hola.cfv
# → Hola C-Forge
```

---

## Example: functions and classes

```cfv
funcion factorial(n: numero): numero {
    si (n <= 1) { retornar 1 }
    retornar n * factorial(n - 1)
}

clase Saludo {
    funcion constructor(nombre: texto): nulo {
        esto.nombre = nombre
    }
    funcion decir(): nulo {
        mostrar("Hola desde " + esto.nombre)
    }
}

mostrar(factorial(6))         // 720
sea s = nuevo Saludo("C-Forge")
s.decir()                     // Hola desde C-Forge
```

---

## CLI: official commands

| Command | What it does |
|---------|---------|
| `cforge archivo.cfv` | Run a program |
| `cforge run archivo.cfv` | Run a program (explicit form) |
| `cforge repl` | Interactive console |
| `cforge check archivo.cfv` | Check syntax |
| `cforge test archivo.cfv` | Run `.cfv` tests |
| `cforge fmt archivo.cfv` | Check formatting without changing the file |
| `cforge new <name>` | Create a new project (also `cforge nuevo`) |
| `cforge init` | Set up a project in the current directory |
| `cforge add user/repo@v1.2.0` | Add a dependency from GitHub (with a lock file) |
| `cforge install` | Download the dependencies in `cforge.lock` |
| `cforge install name[@version]` | Add a package from the registry (`CFORGE_REGISTRO`) |
| `cforge publish` | Register this package; its versions are the GitHub tags |
| `cforge revisar file\|folder [--arreglar] [--idioma en]` | Linter: likely mistakes (unused variable, unreachable code, empty `capturar`…) and safe fixes |
| `cforge perfilar archivo.cfv` | CPU time and memory per function (sampling; Linux x86-64) |
| `cforge pkg keygen \| build \| sign` | Create the key, the reproducible `.tar.gz` and its Ed25519 signature |
| `cforge pkg verify \| install name[@version]` | Verify or install from the signed registry (format 2) |
| `cforge doctor` | Diagnose the environment |
| `cforge --version` | Show the version |
| `cforge --help` | Show help |

---

## Visual Studio Code extension

1. Download `c-forge-6.29.1.vsix` from [Releases](https://github.com/VemorisSoftware/cforge/releases/tag/v6.29.1).
2. In VS Code: **Extensions** (⇧⌘X) → **···** → **Install from VSIX…** → pick the file.
3. `.cfv` files get syntax highlighting, snippets and automatic diagnostics on save.

The extension looks for `cforge` in the system PATH. If the binary is not in the PATH, the *Run* and *Check* commands show a notice.

---

## Create a new project

```sh
cforge new mi-app
cd mi-app
cforge main.cfv
```

This creates:
```
mi-app/
  main.cfv        ← entry program
  cforge.json     ← project manifest
  .gitignore
```

---

## Standard library

The modules are in [`stdlib/`](stdlib/). Import them with:

```cfv
importar "matematica"
mostrar(piso(3.7))   // 3
```

Available modules: `matematica`, `lista`, `mapa`, `colecciones`, `algoritmos`, `texto`, `json`, `errores`, `fecha`, `numero`, `base64`, `regex`, `concurrencia`, `crypto`, `red` (HTTP/HTTPS, TCP, UDP), `tls`, `redis`, `db` and `sqlite`, `sdl`, `gl` (OpenGL 3.3), `apple` (macOS and iOS) and the rest of `stdlib/`: 485 modules; all of them compile with the native compiler and have an automatic test (480 directly and 5 through `cforge bindgen`, HTTPS or `mezcla`).

```cfv
importar "red"
sea r = http_solicitud("GET", "https://example.com/", {})
mostrar(r["estado"])                      // 200

importar "db"
sea db = db_conectar("datos.db")          // the system SQLite
db_consulta_p(db, "INSERT INTO notas (texto) VALUES (?)", ["hola"])
```

---

## Interoperability with other languages

C-Forge uses libraries from other languages without writing glue code:

| Language | How | Example |
|---|---|---|
| **C** | `cforge bindgen cabecera.h --lib nombre` generates the module from the header; `extern` with structs by value (`extern estructura`), `float` and variadic functions | `cforge bindgen /usr/include/zlib.h --lib z` |
| **C++** | `cforge bindgen geo.hpp --fuentes geo.cpp` and then `importar "cpp:geo"`: classes, methods, overloads, templates (`--instancias "Caja<double>"`), `std::string`, `std::vector`, `std::map`, `std::optional`, `std::unique_ptr`, enums and exceptions (clang++) | `sea p = geo_Punto_nuevo_2(3, 4)` |
| **Rust** | `cforge bindgen rust:crate[@version]` (crates.io or a path) and then `importar "rust:crate"`: functions, structs with their methods and fields, generics and generic traits (`--instancias "Pila<i64>"`), `Result`, `Option`, `Vec`, `HashMap`, `String` and panics (cargo) | `cforge bindgen rust:strsim` → `strsim_levenshtein("casa", "cosa")` |
| **Go** | `cforge bindgen go:package[@version]` (a module, the standard library or a path with `go.mod`) and then `importar "go:package"`: functions, structs with methods, slices, `error` and panics (cgo) | `cforge bindgen go:strings` → `strings_Repeat("ab", 3)` |
| **Zig** | `cforge bindgen zig:archivo.zig` and then `importar "zig:archivo"`: `pub` functions, structs with methods, slices, error unions and `Allocator` (zig 0.14+) | `vector_Punto_norma(vector_Punto_nuevo(3, 4))` |
| **Lua / LuaJIT** | `importar "lua"`: the Lua interpreter runs inside the program (C API, Lua 5.1–5.4 and LuaJIT); tables ↔ lists and maps | `lua_llamar(L, "string.upper", ["hola"])` |
| **WebAssembly** (importing a .wasm, experimental) | `cforge bindgen wasm:lib.wasm` and then `importar "wasm:lib"` (the .wasm goes inside the program); `importar "wasi"` runs WASI programs. No external runtime | `wasi_ejecutar(leer_archivo("hola.wasm"), {})` |
| **JavaScript / npm** | `extern "npm:package" funcion f(...)` with `--target wasm` | `extern "npm:lodash" funcion kebabCase(t: texto): texto` |
| **TypeScript** | `cforge bindgen package/index.d.ts --lib package` | `cforge bindgen node_modules/camelcase/index.d.ts --lib camelcase` |
| **Java** | `importar "java"`: the JVM runs inside the program (JNI), all primitive types | `java_estatico("java.lang.Math", "max", "(II)I", [3, 9])` |
| **C# / .NET** | `importar "dotnet"`: `[UnmanagedCallersOnly]` methods (hostfxr); with `dotnet_llamar_firma(f, "(IDF)D", …)`, all primitives | `dotnet_llamar(dotnet_funcion("Calc.dll", "Calc, Calc", "Sumar"), [40, 2])` |
| **HTML / CSS** | `importar "navegador"`: DOM, events, `nav_css`, `--html` | `nav_al_soltar(".tarjeta", ".columna", f)` |

For C++, Rust, Go and Zig, `cforge bindgen` reads the public API (clang's
AST, rustdoc's JSON, go/parser or Zig's `@typeInfo`), generates a layer with
a C interface, compiles it and leaves the module in `~/.cforge/interop` (or
`$CFORGE_INTEROP`). Objects are used as opaque values (`Clase_nuevo`,
`Clase_metodo`, `Clase_liberar`); exceptions, `Err` values and panics arrive
as C-Forge errors. For C++ templates and Rust generics, the instances you
ask for are generated (`--instancias`, or `instancias` in `cforge.toml`);
what cannot be translated (callbacks, templates with no instance) is left
out with a comment in the module. The remaining limits are in
`capabilities.json` and at c-forge.org/estado. Everything is tested in CI
(`tests/herramientas`, `tests/npm`, `tests/interop`, `tests/ffi`).

And the other way around: `cforge build lib.cfv --lib -o libnombre.so`
(Linux x86-64) publishes the functions marked with `#[Exportar]` as a shared
library with its header `nombre.h`, ready for C, C++, Python, Go, Rust or
any language with FFI; `nombre_error()` returns the last error.

For JavaScript and TypeScript, `cforge build lib.cfv --npm -o mi-paquete`
generates an npm package (`.wasm`, loader and `index.d.mts`) that runs in
Node.js and in the browser: the same `#[Exportar]` functions take and return
`string`, `number`, `boolean` and `Uint8Array`, and errors arrive as
`ErrorCForge` (see `ejemplos/typescript`).

Without generating anything, `c_biblioteca("libfoo.so")`,
`c_simbolo(h, "f")` and `c_llamar(f, …)` load and call any dynamic library
at run time (like `ctypes` or `dlopen`).

## Package registry

The registry maps a name to a GitHub repo; its versions are the repo's tags. The server is written in C-Forge:

```sh
REGISTRO_PUERTO=8090 cforge herramientas/registro/registro.cfv   # server
export CFORGE_REGISTRO=http://localhost:8090
cforge publish                 # in your package (with a tag, e.g. v0.1.0)
cforge install saludos@0.1.0   # in another project
```

There is also the **signed registry (format 2)**: `cforge pkg build` + `cforge pkg sign`, and `cforge install name` checks the SHA-256 and the Ed25519 signature before extracting (see [`registry/README.md`](registry/README.md)). Without `CFORGE_REGISTRO`, `cforge install name` uses this registry.

To be clear: the signed registry is **empty** (no reviewed packages yet) and `pkg.c-forge.org` is not hosted yet.

---

## Library ecosystem

[`docs/BIBLIOTECAS.md`](docs/BIBLIOTECAS.md) (in Spanish) defines the 251
libraries of the ecosystem with C-Forge's own names: which already exist,
which are used today through interoperability and which are still to be
built (one per PR, with tests in CI).

## Building from source

C-Forge compiles itself: the seed `bootstrap/semilla/cforge-linux-x64` (a
`cforge` for Linux x64) compiles the sources. All you need is `make`:

```sh
git clone https://github.com/VemorisSoftware/cforge.git
cd C-Forge
make                 # the seed compiles ./cforge
./cforge --version
make release-check   # full gate (Stage 2 = Stage 3, suite, stdlib, CLI)
```

From Linux you can build the binaries for every platform, identical byte for
byte to the ones built on each system: `make windows-cruzado`,
`make macos-cruzado`, `make macos-arm64-cruzado`, `make linux-arm64-cruzado`.

---

## Platforms verified in 6.29.1

| Platform | CI build | Tests | Package |
|-----------|----------|-------|-------------|
| macOS ARM64 (Apple Silicon) | ✅ | ✅ | `.tar.gz` |
| macOS x64 (Intel) | ✅ | ✅ | `.tar.gz` |
| Linux x64 | ✅ | ✅ | `.tar.gz`, `.deb` |
| Linux ARM64 | ✅ (qemu) | ✅ | `.tar.gz`, `.deb` |
| Windows x64 | ✅ | ✅ | `.zip` |
| Windows ARM64 | ✅ | ✅ | `.zip` |
| Linux RISC-V 64 | ✅ (qemu) | ✅ | `.tar.gz` |
| Android ARM64 / x64 (console) | ✅ (qemu) | ✅ | through `cforge build --target android-arm64` |
| iOS ARM64 (`--lib` library) | ✅ (simulator) | ✅ | through `cforge build --lib` |

---

## Security

Report vulnerabilities by following [`SECURITY.en.md`](SECURITY.en.md).

---

## License

C-Forge is open source: **Apache 2.0** license with the Swift runtime
exception (`Apache-2.0 WITH Swift-exception`, see [`LICENSE`](LICENSE) and
[`NOTICE`](NOTICE)). Programs you compile with C-Forge do not have to carry
any C-Forge notice. Copyright © 2025-2026 Vemoris Group S.A.

The name C-Forge™ and the CFv logo are trademarks of Vemoris Group S.A.: see
[`TRADEMARKS.md`](TRADEMARKS.md) ([`MARCA.md`](MARCA.md) in Spanish). To
contribute: [`CONTRIBUTING.en.md`](CONTRIBUTING.en.md) and the [CLA](CLA.md).

The verifiable state of each component is in [`capabilities.json`](capabilities.json).

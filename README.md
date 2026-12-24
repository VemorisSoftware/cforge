# C-Forge™

![C-Forge](assets/cforgev-logo.svg)

**[c-forge.org](https://c-forge.org)** · [GitHub](https://github.com/VemorisSoftware/cforge) · [Releases](https://github.com/VemorisSoftware/cforge/releases)

C-Forge es un lenguaje de programación creado por Vemoris Group. Su objetivo es ofrecer una sintaxis clara, ejecución nativa y una biblioteca estándar escrita en el propio lenguaje.

> **C-Forge 6.29.0** — Lenguaje **100 % autoalojado** (compilador, runtime y biblioteca estándar escritos en C-Forge, sin C ni C++), verificado en cada cambio con **fuzzing y pruebas ofensivas** (entradas hostiles, bombas de compresión, ataques a HTTP/WebSocket y al gestor de paquetes) y **listo para producción**: el gate reproducible `make release-check` pasa en macOS (ARM64 e Intel), Linux (x64 y ARM64) y Windows x64. La criptografía está probada contra vectores oficiales, pero aún no tiene una auditoría externa independiente.

---

## Instalación rápida

### macOS y Linux (x64 y ARM64)

```sh
curl -fsSL https://c-forge.org/install.sh | sh
```

El instalador descarga el binario oficial desde GitHub Releases, verifica su
SHA-256 e instala `cforge` en `/usr/local/bin` (o en `~/.local/bin` si no hay
`sudo`). La biblioteca estándar queda en `<prefijo>/lib/cforge/stdlib` y
`cforge` la encuentra solo: **no hace falta configurar `CFORGE_STDLIB`**.

Hay binarios oficiales para macOS (Apple Silicon e Intel), Linux (x64 y ARM64)
y Windows x64. Todos los compila C-Forge mismo: no hay C++ en el proyecto.

Opciones:

```sh
curl -fsSL https://c-forge.org/install.sh | CFORGE_VERSION=6.29.0 sh   # versión fija
curl -fsSL https://c-forge.org/install.sh | CFORGE_PREFIX=$HOME/.local sh   # sin sudo
```

> **macOS:** el binario no está firmado con Apple Developer ID; el instalador
> quita la marca de cuarentena para que Gatekeeper no lo bloquee.

### Linux x64 (.deb)

```sh
wget https://github.com/VemorisSoftware/cforge/releases/download/v6.29.0/cforge_6.29.0_amd64.deb
sudo dpkg -i cforge_6.29.0_amd64.deb
```

### Windows x64

1. Descarga `cforge-6.29.0-windows-x64.zip` desde [Releases](https://github.com/VemorisSoftware/cforge/releases/latest).
2. Extrae el ZIP en una carpeta fija, por ejemplo `C:\cforge`.
3. Añade esa carpeta al `PATH`. La `stdlib` incluida junto a `cforge.exe` se detecta sola.
4. Abre una nueva terminal y ejecuta `cforge --version`.

### Desinstalar

```sh
sudo rm -f /usr/local/bin/cforge /usr/local/bin/c-forge
sudo rm -rf /usr/local/lib/cforge
```

Con `.deb`: `sudo dpkg -r cforge`.

---

## Verificar la instalación

```sh
cforge --version
# → C-Forge 6.29.0

cforge --help
# → muestra todos los comandos disponibles

cforge doctor
# → diagnóstico del entorno
```

---

## Hello World

Crea un archivo `hola.cfv`:

```cfv
mostrar("Hola C-Forge")
```

Ejecútalo:

```sh
cforge hola.cfv
# → Hola C-Forge
```

O con el subcomando explícito:

```sh
cforge run hola.cfv
# → Hola C-Forge
```

---

## Ejemplo: funciones y clases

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

## CLI — comandos oficiales

| Comando | Función |
|---------|---------|
| `cforge archivo.cfv` | Ejecutar un programa |
| `cforge run archivo.cfv` | Ejecutar un programa (forma explícita) |
| `cforge repl` | Consola interactiva |
| `cforge check archivo.cfv` | Verificar sintaxis |
| `cforge test archivo.cfv` | Ejecutar pruebas `.cfv` |
| `cforge fmt archivo.cfv` | Validar formato sin modificar |
| `cforge nuevo <nombre>` | Crear proyecto nuevo (también `cforge new`) |
| `cforge init` | Inicializar proyecto en directorio actual |
| `cforge add usuario/repo@v1.2.0` | Agregar una dependencia de GitHub (con candado) |
| `cforge install` | Descargar las dependencias de `cforge.lock` |
| `cforge install nombre[@versión]` | Agregar un paquete del registro (`CFORGE_REGISTRO`) |
| `cforge publish` | Registrar este paquete; las versiones son los tags de GitHub |
| `cforge revisar archivo\|carpeta [--arreglar] [--idioma en]` | Linter: errores probables (variable sin usar, código inalcanzable, capturar vacío…) y arreglos seguros |
| `cforge perfilar archivo.cfv` | Tiempo de CPU y memoria por función (muestreo; Linux x86-64) |
| `cforge pkg keygen \| build \| sign` | Crear la clave, el `.tar.gz` reproducible y su firma Ed25519 |
| `cforge pkg verify \| install nombre[@versión]` | Verificar o instalar desde el registro firmado (formato 2) |
| `cforge doctor` | Diagnosticar entorno |
| `cforge --version` | Mostrar versión |
| `cforge --help` | Mostrar ayuda |

---

## Extensión de Visual Studio Code

1. Descarga `c-forge-6.29.0.vsix` desde [Releases](https://github.com/VemorisSoftware/cforge/releases/tag/v6.29.0).
2. En VS Code: **Extensions** (⇧⌘X) → **···** → **Install from VSIX…** → selecciona el archivo.
3. Los archivos `.cfv` tendrán resaltado de sintaxis, snippets y diagnósticos automáticos al guardar.

La extensión busca `cforge` en el PATH del sistema. Si el binario no está en el PATH, los comandos *Ejecutar* y *Comprobar* mostrarán un aviso.

---

## Crear un proyecto nuevo

```sh
cforge nuevo mi-app
cd mi-app
cforge main.cfv
```

Esto genera:
```
mi-app/
  main.cfv        ← programa de entrada
  cforge.json     ← manifiesto del proyecto
  .gitignore
```

---

## Biblioteca estándar

Los módulos están en [`stdlib/`](stdlib/). Importa con:

```cfv
importar "matematica"
mostrar(piso(3.7))   // 3
```

Módulos disponibles: `matematica`, `lista`, `mapa`, `colecciones`, `algoritmos`, `texto`, `json`, `errores`, `fecha`, `numero`, `base64`, `regex`, `concurrencia`, `crypto`, `red` (HTTP/HTTPS, TCP, UDP), `tls`, `redis`, `db` y `sqlite`, `sdl`, `gl` (OpenGL 3.3), `apple` (macOS e iOS) y el resto de `stdlib/`: 485 módulos; todos compilan con el compilador nativo y tienen prueba automática (480 directa y 5 a través de `cforge bindgen`, HTTPS o `mezcla`).

```cfv
importar "red"
sea r = http_solicitud("GET", "https://example.com/", {})
mostrar(r["estado"])                      // 200

importar "db"
sea db = db_conectar("datos.db")          // SQLite del sistema
db_consulta_p(db, "INSERT INTO notas (texto) VALUES (?)", ["hola"])
```

---

## Interoperabilidad con otros lenguajes

C-Forge usa librerías de otros lenguajes sin escribir código puente:

| Lenguaje | Cómo | Ejemplo |
|---|---|---|
| **C** | `cforge bindgen cabecera.h --lib nombre` genera el módulo desde la cabecera; `extern` con structs por valor (`extern estructura`), `float` y variádicas | `cforge bindgen /usr/include/zlib.h --lib z` |
| **C++** | `cforge bindgen geo.hpp --fuentes geo.cpp` y luego `importar "cpp:geo"`: clases, métodos, sobrecargas, plantillas (`--instancias "Caja<double>"`), `std::string`, `std::vector`, `std::map`, `std::optional`, `std::unique_ptr`, enums y excepciones (clang++) | `sea p = geo_Punto_nuevo_2(3, 4)` |
| **Rust** | `cforge bindgen rust:crate[@versión]` (crates.io o una ruta) y luego `importar "rust:crate"`: funciones, structs con sus métodos y campos, genéricos y traits genéricos (`--instancias "Pila<i64>"`), `Result`, `Option`, `Vec`, `HashMap`, `String` y pánicos (cargo) | `cforge bindgen rust:strsim` → `strsim_levenshtein("casa", "cosa")` |
| **Go** | `cforge bindgen go:paquete[@versión]` (un módulo, la biblioteca estándar o una ruta con `go.mod`) y luego `importar "go:paquete"`: funciones, structs con métodos, slices, `error` y pánicos (cgo) | `cforge bindgen go:strings` → `strings_Repeat("ab", 3)` |
| **Zig** | `cforge bindgen zig:archivo.zig` y luego `importar "zig:archivo"`: funciones `pub`, structs con métodos, slices, uniones de error y `Allocator` (zig 0.14+) | `vector_Punto_norma(vector_Punto_nuevo(3, 4))` |
| **Lua / LuaJIT** | `importar "lua"`: el intérprete de Lua corre dentro del programa (API C, Lua 5.1–5.4 y LuaJIT); tablas ↔ listas y mapas | `lua_llamar(L, "string.upper", ["hola"])` |
| **WebAssembly** (importar un .wasm, experimental) | `cforge bindgen wasm:lib.wasm` y luego `importar "wasm:lib"` (el .wasm va dentro del programa); `importar "wasi"` ejecuta programas WASI. Sin runtime externo | `wasi_ejecutar(leer_archivo("hola.wasm"), {})` |
| **JavaScript / npm** | `extern "npm:paquete" funcion f(...)` con `--target wasm` | `extern "npm:lodash" funcion kebabCase(t: texto): texto` |
| **TypeScript** | `cforge bindgen paquete/index.d.ts --lib paquete` | `cforge bindgen node_modules/camelcase/index.d.ts --lib camelcase` |
| **Java** | `importar "java"`: la JVM corre dentro del programa (JNI), todos los tipos primitivos | `java_estatico("java.lang.Math", "max", "(II)I", [3, 9])` |
| **C# / .NET** | `importar "dotnet"`: métodos `[UnmanagedCallersOnly]` (hostfxr); con `dotnet_llamar_firma(f, "(IDF)D", …)`, todos los primitivos | `dotnet_llamar(dotnet_funcion("Calc.dll", "Calc, Calc", "Sumar"), [40, 2])` |
| **HTML / CSS** | `importar "navegador"`: DOM, eventos, `nav_css`, `--html` | `nav_al_soltar(".tarjeta", ".columna", f)` |

Para C++, Rust, Go y Zig, `cforge bindgen` lee la API pública (el AST de
clang, el JSON de rustdoc, go/parser o `@typeInfo` de Zig), genera una capa con interfaz C, la compila y deja el
módulo en `~/.cforge/interop` (o `$CFORGE_INTEROP`). Los objetos se usan
como valores opacos (`Clase_nuevo`, `Clase_metodo`, `Clase_liberar`); las
excepciones, los `Err` y los pánicos llegan como errores de C-Forge. De las
plantillas de C++ y los genéricos de Rust se generan las instancias que se
piden (`--instancias` o `instancias` en `cforge.toml`); lo que no se puede
traducir (callbacks, plantillas sin instancia) se omite con un comentario en
el módulo. Los límites que quedan están en `capabilities.json` y en
c-forge.org/estado. Todo está probado en el CI (`tests/herramientas`,
`tests/npm`, `tests/interop`, `tests/ffi`).

Y al revés: `cforge build lib.cfv --lib -o libnombre.so` (Linux x86-64)
publica las funciones marcadas con `#[Exportar]` como una biblioteca
compartida con su cabecera `nombre.h`, lista para C, C++, Python, Go, Rust o
cualquier lenguaje con FFI; `nombre_error()` devuelve el último error.

Para JavaScript y TypeScript, `cforge build lib.cfv --npm -o mi-paquete`
genera un paquete npm (`.wasm`, cargador e `index.d.mts`) que corre en Node.js
y en el navegador: las mismas funciones `#[Exportar]` reciben y devuelven
`string`, `number`, `boolean` y `Uint8Array`, y los errores llegan como
`ErrorCForge` (ver `ejemplos/typescript`).

Sin generar nada, `c_biblioteca("libfoo.so")`, `c_simbolo(h, "f")` y
`c_llamar(f, …)` cargan y llaman cualquier biblioteca dinámica en tiempo de
ejecución (como `ctypes` o `dlopen`).

## Registro de paquetes

El registro asocia un nombre a un repo de GitHub; las versiones son sus tags. El servidor está escrito en C-Forge:

```sh
REGISTRO_PUERTO=8090 cforge herramientas/registro/registro.cfv   # servidor
export CFORGE_REGISTRO=http://localhost:8090
cforge publish                 # en tu paquete (con un tag, p. ej. v0.1.0)
cforge install saludos@0.1.0   # en otro proyecto
```

Además existe el **registro firmado (formato 2)**: `cforge pkg build` + `cforge pkg sign` y `cforge install nombre` verifican SHA-256 y firma Ed25519 antes de extraer (ver [`registry/README.md`](registry/README.md)). Sin `CFORGE_REGISTRO`, `cforge install nombre` usa este registro.

Honesto: el registro firmado está **vacío** (sin paquetes revisados todavía) y `pkg.c-forge.org` aún no está alojado.

---

## Ecosistema de bibliotecas

[`docs/BIBLIOTECAS.md`](docs/BIBLIOTECAS.md) define las 251 bibliotecas del
ecosistema con nombres propios de C-Forge: cuáles ya existen, cuáles se usan
hoy vía interoperabilidad y cuáles están por construir (una por PR, con
pruebas en el CI).

## C-Forge no contiene C

> C-Forge no contiene C: ni una línea de C, ni bibliotecas de C de terceros,
> ni libc donde el sistema permite evitarla. En macOS y Windows habla con el
> sistema por la única puerta estable que el sistema ofrece (libSystem,
> kernel32 y ws2_32), y solo desde `runtime/sys_*.cfv`.

En Linux, un programa de C-Forge es un ELF estático que habla directo con el
kernel. **Estado hoy:** el compilador y el runtime no tienen C; quedan 36
declaraciones `extern` en 31 módulos de la biblioteca estándar hacia
bibliotecas que no son la puerta del sistema, y el HTTPS del runtime usa
OpenSSL o Schannel. Se quitan después de la 6.30
([`docs/INVENTARIO-C.md`](docs/INVENTARIO-C.md)). Se comprueba en cada
cambio con `python3 herramientas/sin_c.py --check`. Tu programa sí puede
llamar a bibliotecas de C.

*C-Forge contains no C: not one line of C, no third-party C libraries, and
no libc where the system allows avoiding it. On macOS and Windows it talks
to the system through the only stable door the system offers (libSystem,
kernel32 and ws2_32), and only from `runtime/sys_*.cfv`. On Linux a C-Forge
program is a static ELF talking straight to the kernel. Status today: the
compiler and the runtime have no C; 36 `extern` declarations remain in 31
standard-library modules to libraries that are not the system door, and the
runtime's HTTPS uses OpenSSL or Schannel. They go after 6.30
([`docs/INVENTARIO-C.md`](docs/INVENTARIO-C.md)); checked on every change by
`python3 herramientas/sin_c.py --check`. Your own program may still call C
libraries.*

---

## Construir desde el código fuente

C-Forge se compila a sí mismo: la semilla `bootstrap/semilla/cforge-linux-x64`
(un `cforge` para Linux x64) compila las fuentes. Solo hace falta `make`:

```sh
git clone https://github.com/VemorisSoftware/cforge.git
cd C-Forge
make                 # la semilla compila ./cforge
./cforge --version
make release-check   # gate completo (Stage 2 = Stage 3, suite, stdlib, CLI)
```

Desde Linux se generan los binarios de todas las plataformas, idénticos byte
por byte a los compilados en cada sistema: `make windows-cruzado`,
`make macos-cruzado`, `make macos-arm64-cruzado`, `make linux-arm64-cruzado`.

---

## Plataformas verificadas en 6.29.0

| Plataforma | Build CI | Tests | Distribuible |
|-----------|----------|-------|-------------|
| macOS ARM64 (Apple Silicon) | ✅ | ✅ | `.tar.gz` |
| macOS x64 (Intel) | ✅ | ✅ | `.tar.gz` |
| Linux x64 | ✅ | ✅ | `.tar.gz`, `.deb` |
| Linux ARM64 | ✅ (qemu) | ✅ | `.tar.gz`, `.deb` |
| Windows x64 | ✅ | ✅ | `.zip` |
| Windows ARM64 | ✅ | ✅ | `.zip` |
| Linux RISC-V 64 | ✅ (qemu) | ✅ | `.tar.gz` |
| Android ARM64 / x64 (consola) | ✅ (qemu) | ✅ | vía `cforge build --target android-arm64` |
| iOS ARM64 (biblioteca `--lib`) | ✅ (simulador) | ✅ | vía `cforge build --lib` |

---

## Seguridad

Reporta vulnerabilidades siguiendo [`SECURITY.md`](SECURITY.md).

---

## Licencia

C-Forge es código abierto: licencia **Apache 2.0** con la excepción para el
runtime de Swift (`Apache-2.0 WITH Swift-exception`, ver [`LICENSE`](LICENSE)
y [`NOTICE`](NOTICE)). Los programas que compiles con C-Forge no tienen que
incluir ningún aviso de C-Forge. Copyright © 2025-2026 Vemoris Group S.A.

El nombre C-Forge™ y el logo CFv son marcas de Vemoris Group S.A.: ver
[`MARCA.md`](MARCA.md) ([`TRADEMARKS.md`](TRADEMARKS.md) en inglés). Para
contribuir: [`CONTRIBUTING.md`](CONTRIBUTING.md) y el [CLA](CLA.md).

El estado verificable de cada componente está en [`capabilities.json`](capabilities.json).

# Comandos de `cforge` frente a Rust y C++

Análisis, sin código todavía. Compara cada comando de las herramientas de Rust
(`rustup`, `cargo`, `rustc`) y de C++ (`g++`/`clang++`, `cl.exe`, CMake,
LLVM, `vcpkg`, `conan`), más los que esas comunidades piden y no tienen sin
plugins, con lo que hace hoy `cforge` 6.25.0. La meta es que `cforge` lo
tenga integrado, sin plugins ni herramientas aparte.

Revisado contra el código (`bootstrap/nativo/cforge_cli.cfv`,
`bootstrap/nativo/paquetes.cfv`) y contra `cforge --help` de la 6.25.0.

## Ya publicado en la 6.26.0 (PR #223)

Las tablas de abajo describen la 6.25.0. Estos comandos salieron en la 6.26.0,
con pruebas en Linux, macOS y Windows, ayuda en `cforge --help`
y documentación en español e inglés (`docs/guias/ordenes.md`,
`docs/guias/commands.en.md`):

| Comando | Prueba | Queda pendiente |
|---|---|---|
| `actualizar` / `update` | `tests/actualizar/prueba.sh` y `.ps1` (firma real de la 6.25.0) | — |
| `desinstalar` / `uninstall` | `tests/actualizar/prueba.sh` y `.ps1` | — |
| `vigilar` / `watch` | `tests/vigilar/prueba.sh` | — |
| `script` | `tests/script/prueba.sh` | — |
| `desactualizados` / `outdated` | `tests/dependencias/prueba.sh` | — |
| `sin-usar` / `unused` | `tests/dependencias/prueba.sh` | — |
| `licencias` / `licenses` | `tests/dependencias/prueba.sh` | — |
| `cache` (caché compartida) | `tests/dependencias/prueba.sh` | — |
| `peso` / `bloat` | `tests/peso/prueba.sh` | WebAssembly |
| `asm` | `tests/asm/prueba.sh` (todo el código x86-64 del compilador se desensambla) | RISC-V se muestra en palabras; WebAssembly; 56 instrucciones NEON de ARM64 quedan como `.word` |
| `explicar` / `explain` | `tests/explicar/prueba.sh` (35 códigos, los 74 errores de `tests/tipos` llevan código) | Darle código a los errores menos frecuentes |
| `expandir` / `expand` | `tests/expandir/prueba.sh` | Mostrar cómo se bajan genéricos, `async` y `coincidir` |
| `flujo` / `flow` | `tests/arbol/prueba.sh` | Mostrar el grafo de bloques que mira el revisor de préstamos: qué se mueve, qué se presta y dónde se suelta cada valor |
| `auditar` / `audit` | `tests/auditar/prueba.sh` (base firmada, alterada, caché sin red) | La base `registry/avisos.json` empieza vacía |
| `migrar --revisar` / `migrate --check` | `tests/migrar/prueba.sh` (informe en español, inglés y JSON, por vueltas, sin tocar archivos) | Escribir los cambios (`cforge migrar`, 6.29) |

## Cómo leer las tablas

| Marca | Significa |
|---|---|
| ✅ | Ya existe en `cforge` (se indica con qué nombre). |
| 🟡 | Existe a medias: hace parte, solo en algunas plataformas, o con otro nombre. |
| ❌ | Falta. |
| ➖ | No aplica a C-Forge (se explica por qué). |

**Esfuerzo:** chico (horas a 1–2 días), mediano (unos días), grande (una
semana o más, o necesita infraestructura nueva).
**Impacto:** alto (lo usa casi todo el mundo o desbloquea algo importante),
medio, bajo.

## Nombres en español y en inglés

Cada comando tiene un nombre en español y uno en inglés que hacen
exactamente lo mismo. Hoy hay alias solo en algunos (`nuevo`/`new`,
`revisar`/`lint`, `perfilar`/`profile`, `depurar`/`debug`,
`publicar`/`publish`); en los demás falta el nombre en español y está
marcado en la tabla.

Nombres que no se pueden repetir ni confundir:

| Español | Inglés | Qué hace | No confundir con |
|---|---|---|---|
| `comprobar` | `check` | ¿Compila? (tipos y errores, sin generar ejecutable) | `revisar` |
| `revisar` | `lint` | Errores probables y estilo (linter) | `comprobar`, `auditar` |
| `auditar` | `audit` | Vulnerabilidades conocidas en las dependencias | `revisar` |
| `migrar` | `migrate` | Qué cambiar para la 7.0 (propiedad y préstamos) | `revisar`, `actualizar` |
| `probar` | `test` | Ejecutar las pruebas | `comprobar` |
| `medir` | `bench` | Benchmarks | `perfilar` |
| `perfilar` | `profile` | Dónde se va el tiempo de CPU (y flamegraph) | `medir`, `peso` |
| `peso` | `bloat` | Qué ocupa cada función/paquete dentro del binario | `perfilar` |
| `instalar` | `install` | Descargar las dependencias del proyecto (ya existe) | `actualizar` |
| `renovar` | `refresh` | Subir las dependencias dentro de sus rangos (lo que `cargo update`) | `actualizar` |
| `actualizar` | `update` | Actualizar el propio `cforge` (como `rustup update`) | `renovar`, `instalar` |
| `desinstalar` | `uninstall` | Quitar el propio `cforge` del equipo | `quitar` |
| `quitar` | `remove` | Quitar una dependencia del proyecto (ya existe `remove`) | `desinstalar` |

`actualizar` se reserva para el propio `cforge`, como pediste. Por eso lo
que en Cargo es `update` (dependencias) aquí sería `renovar`/`refresh`.

## 1. Rust: `rustup`

| Comando | Qué hace | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|---|
| `rustup show` | Versión activa, destinos, entorno | `cforge doctor` (revisa la instalación) | 🟡 | `cforge doctor` + `--json` | chico | medio |
| `rustup update` | Actualiza las herramientas | Volver a correr `install.sh`/`install.ps1` | ❌ | `actualizar` / `update` | mediano | alto |
| `rustup install stable/beta/nightly` | Instala un canal | Instalador con `CFORGE_VERSION=x.y.z` | 🟡 | `actualizar --version x.y.z` | mediano | bajo |
| `rustup default <toolchain>` | Versión por defecto | — | ❌ | `usar` / `use` | grande | bajo |
| `rustup override set` | Versión fija por carpeta | — | ❌ | `cforge = "6.25"` en `cforge.toml` + aviso si no coincide | mediano | medio |
| `rustup target add <triple>` | Agrega un destino de compilación cruzada | Todos los destinos vienen incluidos (`--target`) | ✅ | — | — | — |
| `rustup target list` | Lista los destinos | Solo dentro de `cforge --help` | 🟡 | `destinos` / `targets` | chico | bajo |
| `rustup component add` | clippy, rustfmt, rust-analyzer… | Todo viene en el mismo binario (`revisar`, `fmt`, `lsp`) | ✅ | — | — | — |
| `rustup doc` | Documentación local sin internet | `cforge doc` genera la de tu código; la de la stdlib no se abre sola | 🟡 | `doc --std` | chico | medio |
| `rustup self uninstall` | Desinstala todo | A mano | ❌ | `desinstalar` / `uninstall` | chico | medio |

## 2. Rust: `cargo` (proyecto y compilación)

| Comando | Qué hace | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|---|
| `cargo new` / `cargo init` | Crea un proyecto | `cforge nuevo` / `new` / `init` | ✅ | — | — | — |
| `cargo new --lib` | Proyecto de biblioteca | `cforge nuevo nombre --lib` (6.29) | ✅ | — | — | — |
| `cargo build` (`-r`) | Compila (release) | `cforge build` (`--release`) | ✅ | falta el nombre en español: `construir` | chico | bajo |
| `cargo run` (`-- args`) | Compila y ejecuta | `cforge run` y `cforge archivo.cfv` | ✅ | falta el nombre en español: `ejecutar` | chico | bajo |
| `cargo check` | Solo verifica, sin ejecutable | `cforge check` | ✅ | falta el nombre en español: `comprobar` | chico | bajo |
| `cargo test` | Pruebas | `cforge test` | ✅ | falta el nombre en español: `probar` | chico | bajo |
| doc-tests | Ejemplos de la documentación como pruebas | — | ❌ | `probar --doc` | mediano | medio |
| `cargo bench` | Benchmarks | Biblioteca `stdlib/bench.cfv`, sin comando | 🟡 | `medir` / `bench` | mediano | medio |
| `cargo clean` | Borra lo compilado | `cforge limpiar` / `clean` (6.29): los ejecutables junto a los fuentes; la caché, con `cache limpiar` | ✅ | — | — | — |
| `cargo fix` | Aplica arreglos del compilador | `cforge revisar --arreglar` | ✅ | — | — | — |

## 3. Rust: `cargo` (dependencias)

| Comando | Qué hace | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|---|
| `cargo add` | Agrega una dependencia | `cforge add usuario/repo[@ref]` | ✅ | falta el nombre en español: `agregar` | chico | bajo |
| `cargo remove` | Quita una dependencia | `cforge remove` / `rm` | ✅ | falta el nombre en español: `quitar` | chico | bajo |
| `cargo update` | Sube versiones dentro de los rangos | Hay rangos `^`/`~` y `cforge.lock`, pero no un comando para refrescarlos | ❌ | `renovar` / `refresh` | chico | alto |
| `cargo tree` | Árbol de dependencias | `cforge arbol` / `tree` (6.29) | ✅ | — | — | — |
| `cargo vendor` | Copia las dependencias al proyecto | — | ❌ | `copiar-deps` / `vendor` | chico | medio |
| `cargo fetch` | Descarga sin compilar | `cforge install` | ✅ | falta el nombre en español: `instalar` | — | — |
| `cargo search` | Busca en el registro | — | ❌ | `buscar` / `search` | chico | medio |
| `cargo metadata` | Proyecto y dependencias en JSON | `cforge metadatos` / `metadata` (6.29) | ✅ | — | — | — |

## 4. Rust: `cargo` (calidad y publicación)

| Comando | Qué hace | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|---|
| `cargo fmt` (`--check`) | Formatea | `cforge fmt` (`--check`) | ✅ | falta el nombre en español: `formatear` | chico | bajo |
| `cargo clippy` (`--fix`) | Linter | `cforge revisar` / `lint` (`--arreglar`) | ✅ | — | — | — |
| `cargo doc --open` | Documentación HTML | `cforge doc archivo\|carpeta [-o x.html] --open` / `--abrir` (6.29) | ✅ | — | — | — |
| `cargo package` | Empaqueta para distribuir | `cforge pkg build` | ✅ | `empaquetar` / `package` como nombre directo | chico | bajo |
| `cargo publish` (`--dry-run`) | Publica en el registro | `cforge publicar` / `publish`; sin ensayo | 🟡 | `publicar --ensayo` / `--dry-run` | chico | medio |
| `cargo login` | Guarda el token para publicar | Firma Ed25519: `cforge pkg keygen` (no usa token) | ✅ | — | — | — |
| `cargo install` / `uninstall` | Instala un programa globalmente | `cforge install` instala dependencias del proyecto, no programas | ❌ | `instalar --global` / `install --global` | mediano | medio |
| `cargo version` | Versión | `cforge --version` / `version` | ✅ | — | — | — |

## 5. Rust: `rustc`

| Comando | Qué hace | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|---|
| `rustc main.rs` | Compila un archivo suelto | `cforge build archivo.cfv` | ✅ | — | — | — |
| `rustc --edition 2024` | Elige la edición del lenguaje | C-Forge no tiene ediciones (ver `docs/COMPATIBILIDAD.md`) | ➖ | — | — | — |
| `rustc --emit=asm` (llvm-ir, mir, obj) | Ensamblador e intermedios | Solo `.o` (`--lib -o x.o`) | 🟡 | `asm` / `asm` | grande | medio |
| `rustc --explain E0382` | Explica un código de error | Los errores no tienen código | ❌ | `explicar` / `explain` | grande | alto |
| `rustc --print cfg` | Datos de la plataforma | `cforge doctor` en parte | 🟡 | `doctor --json` | chico | bajo |

## 6. C++: compiladores (`g++`, `clang++`, `cl.exe`)

| Comando | Qué hace | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|---|
| `g++ main.cpp -o app` | Compila y enlaza | `cforge build archivo.cfv -o app` | ✅ | — | — | — |
| `-std=c++23` | Estándar del lenguaje | Sin ediciones | ➖ | — | — | — |
| `-O0`…`-O3`, `-Os`, `-Ofast` | Niveles de optimización | Solo normal y `--release` | 🟡 | `--release` + `--tamano` / `--size` | mediano | bajo |
| `-g` | Información de depuración | `cforge build -g` (DWARF) | ✅ | — | — | — |
| `-Wall -Wextra -Werror` | Advertencias estrictas, como errores | `revisar` avisa; no hay modo que falle | 🟡 | `revisar --estricto` / `--strict` (sale con error) | chico | medio |
| `-fsanitize=address,undefined` | Detecta memoria inválida y comportamiento indefinido | Viene incorporado: límites, nulos y carreras se comprueban al ejecutar | ✅ | — | — | — |
| `-I -L -l` | Cabeceras y bibliotecas externas | `extern "C"` y `cforge bindgen` | 🟡 | — | — | — |
| `-c` | Solo código objeto | `cforge build --lib -o x.o` | ✅ | — | — | — |
| `-E` | Preprocesador | C-Forge no tiene preprocesador | ➖ | — | — | — |
| `-S` | Ensamblador | — | ❌ | `asm` / `asm` | grande | medio |
| `-shared -fPIC` | `.so`/`.dylib`/`.dll` | `cforge build --lib -o libx.so \| x.dll \| libx.dylib` | ✅ | — | — | — |
| `ar rcs` | Biblioteca estática | `cforge build --lib -o libx.a` | ✅ | — | — | — |
| `cl /EHsc /std:c++20 /O2` | Compilar en Windows | `cforge build` (nativo en Windows x64 y ARM64) | ✅ | — | — | — |
| `cl /Zi /DEBUG` (`.pdb`) | Depurar en Visual Studio | `-g` genera DWARF (gdb/lldb); sin `.pdb` | 🟡 | `.pdb` para Visual Studio | grande | bajo |
| `cl /W4 /WX` | Advertencias como errores | Igual que `-Werror` | 🟡 | `revisar --estricto` | chico | medio |

## 7. C++: CMake, LLVM y paquetes

| Comando | Qué hace | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|---|
| `cmake -B build` | Configura el proyecto | No hace falta: `cforge.toml` | ✅ | — | — | — |
| `-G Ninja` | Motor de compilación | No hace falta | ➖ | — | — | — |
| `-DCMAKE_BUILD_TYPE=Release` | Modo release | `--release` | ✅ | — | — | — |
| `cmake --build build -j` | Compila en paralelo | Un programa compila en ~1 s; no hay paralelismo interno | ➖ | — | — | — |
| `cmake --install --prefix` | Instala el programa compilado | — | ❌ | `instalar --global` (igual que `cargo install`) | mediano | medio |
| `ctest --output-on-failure` | Pruebas | `cforge test` | ✅ | — | — | — |
| `clang-format -i` | Formatea | `cforge fmt` | ✅ | — | — | — |
| `clang-tidy` | Análisis estático | `cforge revisar` | ✅ | — | — | — |
| `gdb` / `lldb` | Depurador | `cforge depurar` / `debug` | ✅ | — | — | — |
| `valgrind --leak-check=full` | Fugas y accesos inválidos | Accesos comprobados al ejecutar y recolector; sin informe de fugas | 🟡 | `perfilar --memoria` | mediano | bajo |
| `nm` / `objdump -d` / `ldd` | Símbolos, desensamblado, bibliotecas dinámicas | — | ❌ | `inspeccionar` / `inspect` | mediano | bajo |
| `vcpkg install` / `conan install` | Instala bibliotecas | `cforge add` + `cforge install` | ✅ | — | — | — |
| `vcpkg search` | Busca paquetes | — | ❌ | `buscar` / `search` | chico | medio |
| `conan profile detect` | Detecta compilador y plataforma | `cforge doctor` | 🟡 | `doctor --json` | chico | bajo |

## 8. Lo que la comunidad de C++ pide (no existe en C++)

| Pedido | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| `cpp new` / `init` | `cforge nuevo` | ✅ | — | — | — |
| `cpp add` / `remove` | `cforge add` / `remove` | ✅ | — | — | — |
| `cpp build` / `run` igual en los 3 sistemas | `cforge build` / `run` (sin compilador externo) | ✅ | — | — | — |
| `cpp test` oficial | `cforge test` | ✅ | — | — | — |
| `cpp bench` oficial | Solo la biblioteca `bench` | 🟡 | `medir` / `bench` | mediano | medio |
| `cpp fmt` / `lint` incluidos | `cforge fmt` / `revisar` | ✅ | — | — | — |
| `cpp doc` oficial | `cforge doc` | ✅ | — | — | — |
| `cpp repl` | `cforge repl` | ✅ | — | — | — |
| `cpp eval "código"` | — | ❌ | `evaluar` / `eval` | chico | medio |
| `cpp clean` | No hay qué limpiar por proyecto | 🟡 | `limpiar` / `clean` | chico | bajo |
| `cpp audit` | — | ❌ | `auditar` / `audit` | grande | alto |
| `cpp tree` | — | ❌ | `arbol` / `tree` | chico | medio |
| `cpp expand` (plantillas y macros) | — | ❌ | `expandir` / `expand` | grande | medio |
| `cpp cross <target>` | `--target` (11 destinos, sin sysroots) | ✅ | — | — | — |
| `cpp modules-graph` | — | ❌ | `arbol --importaciones` / `tree --imports` | chico | medio |

## 9. Lo que la comunidad de Rust pide sin plugins

| Pedido (plugin de hoy) | `cforge` hoy | Estado | Propuesta (es / en) | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| `cargo expand` | — | ❌ | `expandir` / `expand` | grande | medio |
| `cargo audit` | — | ❌ | `auditar` / `audit` | grande | alto |
| `cargo upgrade` (rompe semver a pedido) | — | ❌ | `renovar --mayor` / `refresh --major` | chico | medio |
| `cargo watch` | — | ❌ | `vigilar` / `watch` | mediano | alto |
| `cargo sweep` | Caché global sin limpieza | ❌ | `cache limpiar` / `cache clean` | chico | bajo |
| `cargo bloat` | Solo el tamaño total (`build --bytes`) | 🟡 | `peso` / `bloat` | mediano | medio |
| `cargo script` (archivo suelto con dependencias) | `cforge archivo.cfv` corre un archivo suelto, pero sin dependencias declaradas dentro | 🟡 | `script` / `script` | mediano | alto |
| `cargo llvm-cov` | `cforge test --coverage` (líneas, en la terminal) | 🟡 | `cobertura` / `coverage` (+ HTML y lcov) | chico | medio |
| `cargo outdated` | — | ❌ | `desactualizados` / `outdated` | chico | medio |
| `cargo deny` / `license` | — | ❌ | `licencias` / `licenses` | mediano | medio |
| `cargo machete` / `udeps` | — | ❌ | `sin-usar` / `unused` | chico | medio |
| `cargo flamegraph` | `cforge perfilar` (CPU y memoria por función, solo Linux x86-64; sin flamegraph) | 🟡 | `perfilar --llamas` / `profile --flamegraph` | mediano | medio |
| `cargo asm` / `mir` | — | ❌ | `asm` / `asm` | grande | medio |
| Caché compartida entre proyectos | El código de los paquetes ya se comparte (`~/.cforge/paquetes`); lo compilado no se guarda | 🟡 | `cache` / `cache` | mediano | bajo |

## Resumen

Filas de las tablas 1 a 9 (99 en total; algunos pedidos aparecen en más de
una tabla, como `asm` o `buscar`):

| Estado | Filas |
|---|---|
| ✅ ya existe | 44 |
| 🟡 a medias | 22 |
| ❌ falta | 28 |
| ➖ no aplica | 5 |

Lo que más pesa de lo que falta: `auditar`, `explicar`, `script`, `vigilar`,
`renovar` y `actualizar`.

## Notas para implementar (cuando se apruebe)

- **`explicar`** necesita antes darle un código estable a cada error del
  compilador (hoy hay 74 errores con prueba en `tests/tipos/`) y escribir la
  explicación en español e inglés. Es el más largo de la lista.
- **`auditar`** necesita una base de avisos de seguridad firmada (como
  RustSec), por ejemplo dentro de `registry/` en `pkg.c-forge.org`, con el
  mismo modelo de firma Ed25519 que los paquetes.
- **`expandir`** muestra lo que el compilador genera a partir de `comptime`,
  genéricos, `async` y `coincidir`; hay que decidir qué formas se muestran.
- **`asm`** necesita un desensamblador para los 4 conjuntos de instrucciones
  (x86-64, ARM64, RISC-V, WebAssembly) o que el generador escriba texto
  además de bytes.
- **`actualizar`** debe comprobar la firma igual que `install.sh` (llave
  pública de C-Forge incluida) y reemplazar el binario de forma segura
  también en Windows, donde no se puede sobrescribir un `.exe` en uso.
- **`perfilar`** hoy funciona solo en Linux x86-64; el flamegraph es
  sencillo, pero llevarlo a macOS y Windows es trabajo aparte.

## De qué prueba sale cada ✅

| Comando | Prueba (en `make release-check`) |
|---|---|
| `run`, `build`, `check`, `--target`, `--lib` | `make cabecera-check`, `make cli-check`, CI en 6 plataformas |
| `test` (`--coverage`) | `tests/herramientas/prueba.sh` (`cubierto.cfv`) |
| `nuevo`, `add`, `remove`, `install`, `publish`, `pkg` | `tests/paquetes/prueba.sh`, `registro.sh`, `firmados.sh` |
| `fmt` | `tests/formato/` |
| `revisar` (`--arreglar`) | `make revisar-check` (`tests/revisar/`) |
| `perfilar` | `make perfilar-check` (`tests/perfilar/`) |
| `depurar`, `build -g` | `make depurar-check` (`tests/depurar/`, gdb y lldb) |
| `repl` | `make repl-check` (`tests/repl/`) |
| `lsp` | `tests/lsp/prueba.py` |
| `doc`, `bindgen` | `tests/herramientas/prueba.sh`, `tests/interop/` |
| `doctor`, `--version` | `make install-check` |

## Lo que conviene no copiar

| De | Qué | Por qué |
|---|---|---|
| `rustup` | Varios toolchains (`default`, canales stable/beta/nightly) | Un solo binario sin componentes es más simple de instalar y de soportar. Basta `actualizar` y fijar la versión del proyecto en `cforge.toml`. |
| `rustc`, `g++` | Ediciones y `-std=` | Las versiones siguen `docs/COMPATIBILIDAD.md`; dos dialectos vivos a la vez duplican pruebas y errores. |
| `g++` | `-Ofast` | Rompe IEEE 754 sin avisar. Basta normal y `--release`. |
| `g++` | `-E` (preprocesador) | C-Forge no tiene preprocesador, a propósito: `comptime` lo reemplaza con tipos. |
| `cargo` | `login` con token | Publicar con firma Ed25519 (`pkg keygen`) evita guardar secretos. |
| CMake | Generadores (Ninja, MSBuild) | No hay paso de configuración que generar. |

## Plan (aprobado el 15 de diciembre)

Se programan los 13 que ni Rust ni C++ traen sin plugins, en español e
inglés, cada uno con pruebas, ayuda en `cforge --help` y documentación:

| Bloque | Comandos |
|---|---|
| A | `actualizar`/`update`, `desinstalar`/`uninstall` |
| B | `vigilar`/`watch`, `script` |
| C | `desactualizados`/`outdated`, `sin-usar`/`unused`, `licencias`/`licenses`, caché compartida (`cache`) |
| D | `peso`/`bloat`, `asm` |
| E | `auditar`/`audit`, `explicar`/`explain`, `expandir`/`expand` |

`release-check-rapido` por bloque y una sola publicación al final, con todo
en verde.

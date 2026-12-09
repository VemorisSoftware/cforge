# Brechas de C-Forge frente a C++ y Rust

[Español](#español) · [English](#english)

---

## Español

Análisis del **9 de diciembre de 2026** sobre **C-Forge 6.23.0** (commit
`1c1329d`). Es solo análisis: este documento no cambia código. Go, Zig, Swift,
Java y C# aparecen solo cuando tienen algo que les falta tanto a C++ como a Rust.

**Leyenda.** ✅ mejor que C++ y Rust · 🟰 igual · 🟡 parcial · ❌ falta.
**Esfuerzo:** chico (días), mediano (semanas), grande (meses).
**Impacto:** cuánto nos acerca a ser mejores que C++ y Rust (alto, medio o bajo).

**Sobre la evidencia.** "Prueba" significa un programa de 1 a 3 líneas que
corrí con `cforge` 6.23.0 en Linux x86-64; anoto la salida real. Lo que no
medí dice **sin medir**.

### 1. Lenguaje

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Tipos estáticos | 🟡 | Tipado gradual con inferencia local (SPEC §3.1b): `sea s: texto = 5` → `error de tipos: la variable s espera texto y recibe entero`. Lo que viene de una llamada sin anotación, un índice o un campo sigue siendo dinámico. | grande | alto |
| Enteros de tamaño fijo (`u8`, `i32`…) | ❌ | SPEC §3.2 está marcada 📐 (diseño). Prueba: `sea x: u8 = 300` imprime `300`, y `sea x: i32 = 3000000000` imprime `3000000000`. | mediano | alto |
| Enteros sin desborde | ✅ | `9223372036854775807 + 1` → `9223372036854775808` (pasa solo a entero grande). En C++ es UB y en Rust hace panic o da la vuelta. | — | — |
| Genéricos | 🟡 | `funcion maximo(comptime T, a: T, b: T)` se comprueba en cada llamada: `maximo(entero, "a", 9)` → `error de tipos: el argumento 2 de maximo espera entero`. `clase Caja<T>` compila, pero T no se comprueba. No hay restricciones del tipo `T: Ord`. | mediano | alto |
| Traits e interfaces | ❌ | `interfaz Forma { funcion area() }` + `clase C implementa Forma` **sin** `area` compila y corre (imprime `1`): la interfaz no se exige. | mediano | alto |
| Herencia | 🟰 (C++) | `clase B extends A` hereda `f()` (imprime `1`). Rust no tiene herencia. | — | — |
| Sobrecarga de operadores | ❌ | Un método `sumar` / `operador_mas` en una clase no cambia `+`: `se esperaba un número: valor de tipo mapa`. C++ y Rust la tienen. | chico | medio |
| Sobrecarga de funciones | 🟡 | `función definida dos veces: f`. C++ la tiene; Rust no. | — | bajo |
| Macros | ❌ | `macro doble(x)` → `variable desconocida macro`. Rust tiene macros higiénicas y derive; C++ tiene el preprocesador. `comptime` cubre una parte. | mediano | medio |
| Metaprogramación / comptime | ✅ | `comptime(expr)` y `comptime { }` ejecutan cualquier código del lenguaje al compilar (SPEC §3.3b). Es más general que `constexpr` y `const fn`, al nivel de Zig. No hay reflexión ni `derive` (Rust: serde). | mediano | medio |
| Pattern matching | 🟡 | `coincidir` con variantes, valores y `_`, y exhaustivo en `enum` (SPEC §3.5). **No tiene** guardas (`n si n > 3` → `variable desconocida n`), patrones de lista (`[a, b]`), rangos (`1..10`) ni desestructurar en `sea` (`sea [a, b] = …` → `se esperaba un nombre`). Tampoco hay tuplas. | mediano | medio |
| async | 🟡 | `async`/`await` funciona (prueba: `1`), pero cada tarea es un hilo del sistema (SPEC §9.2): no hay máquina de estados (Rust) ni corrutinas (C++20). Para miles de conexiones pesa más; sin medir. *Go:* goroutines baratas integradas, algo que les falta a C++ y Rust. | grande | medio |
| Manejo de errores | ✅ | `Ok`/`Error`, `?` y `coincidir` (como Rust) **y** `intentar`/`capturar` (como C++), los dos en el mismo lenguaje (SPEC §3.4). | — | — |
| Módulos | 🟡 | Un solo espacio de nombres global. `importar "json" como js` → `variable desconocida como` (SPEC §7, 📐). `privado sea x` no se exige (prueba: `A().x` imprime `1`). | mediano | alto |
| Destructores (RAII) | ❌ | SPEC §6.2 🛠️ dice que falta llevarlos a `cforge`. Prueba: `destruir()` no se llama al salir del bloque. | mediano | alto |
| Textos Unicode | 🟡 | `longitud("ñandú")` → `7` (cuenta bytes) y `texto_mayusculas("ñandú")` → `ñANDú`. `stdlib/unicode.cfv` sí tiene NFC, grafemas y plegado de caso. Rust trabaja en UTF-8 por carácter; C++ cuenta bytes, como nosotros. | chico | medio |
| Palabras clave en español e inglés | ✅ | SPEC §2. Ningún otro lenguaje de sistemas lo tiene. | — | medio |

### 2. Memoria y seguridad

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Seguridad de memoria | ✅ vs C++ · 🟰 vs Rust | Índices comprobados (`l[5]` → `índice de lista inválido`), `*T` nunca nulo y `?T` comprobado (SPEC §3.3), sin UB. | — | — |
| GC frente a ownership | 🟡 | Recolector mark-sweep generacional (`runtime/mem.cfv`). Con hilos detiene a todos y hace recolecciones completas (límite `recolector-hilos`). Las pausas, sin medir. | grande | medio |
| Modo sin GC | ❌ | Solo el dialecto nativo interno (`__reservar`) va sin recolector; un programa de usuario no puede. Esto cierra la puerta a kernels, tiempo real y microcontroladores. | grande | alto |
| `unsafe` | 🟰 | `inseguro { }` con punteros verificados (SPEC §3.3 y §13). | — | — |
| Carreras de datos | 🟡 | Se detectan al compilar. Prueba: `la tarea modifica «x», que también usa quien la lanza` y `la tarea se lanza en un ciclo y modifica «xs»`. Pero los cierres guardados en variables no se siguen (SPEC §9.3); Rust lo garantiza con `Send`/`Sync`. *Go:* detector de carreras en ejecución (`-race`) integrado. | mediano | alto |
| Atómicos | ❌ | No hay atómicos para el usuario (no aparece `atomic`/`atomico` en `stdlib/` fuera de los shaders); solo `protegido`, canales y mutex. | chico | medio |

### 3. Rendimiento

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Código entero y numérico (turbo) | 🟰 | `benchmarks/nativo_vs/README.md` (6.21): fib 61 ms (Rust 87), primos 107 (105), adler 52 (64), bucle_suma 329 (392), ordenar 13 (16). `docs/fuzz/6.23.0.md`: ordenar_200k 3 ms (Rust 2). | — | — |
| Código dinámico (mapas, JSON, closures, objetos) | **sin medir vs Rust** | En `docs/fuzz/6.23.0.md` estas pruebas solo se comparan con C-Forge mismo (columnas "—"). Es la mayor incógnita de rendimiento. | chico (medir) | alto |
| Optimizador general | 🟡 | Registros solo en funciones turbo; inlining solo de funciones de un `retornar` (SPEC §3.2). No hay asignación de registros global, auto-vectorización ni pasadas tipo LLVM. | grande | alto |
| SIMD | 🟡 | Tipo `simd` explícito, solo de decimales, con SSE2/NEON (SPEC §3.6). No hay SIMD de enteros ni AVX, y en WASM es un bucle. | mediano | medio |
| LTO | 🟰 | Programa completo por diseño, y `--release` elimina el código que no se usa. | — | — |
| Tiempo de compilación | ✅ probable | El compilador (20 archivos, 34 292 líneas) se compila a sí mismo en **0,45 s** (`time`, Linux x86-64). La comparación con un proyecto C++/Rust del mismo tamaño está sin medir. | — | alto |
| Tamaño del binario | ✅ | Hola mundo estático: C-Forge `--release` **33 880 B**, C `gcc -O2 -static` 785 328 B, Rust `rustc -O` sin símbolos 342 512 B (dinámico con glibc). Sin `--release`, C-Forge 679 160 B. | — | medio |
| WASM | 🟡 | Enteros < 2× Rust wasm (6.22). Las listas, decimales y objetos van en la máquina emulada: mayúsculas de 300 KB es 13× JS (límite `webassembly`). | grande | medio |

### 4. Plataformas

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Linux, macOS y Windows (x64 y ARM64) | 🟰 | Las 20 comprobaciones de CI del PR #202: Linux x64 y ARM64, macOS Intel y Apple Silicon, Windows x64 y ARM64. | — | — |
| Compilación cruzada | ✅ | `--target` con 11 destinos sin ensamblador ni enlazador externos (`cforge --help`); Stage 2 = Stage 3 byte por byte entre plataformas. C++ y Rust necesitan toolchain y linker de cada destino (*Zig* también lo logra). | — | alto |
| RISC-V 64 | 🟡 | Solo con qemu en CI y sin modo turbo (SPEC §12.2). | mediano | bajo |
| WASM | 🟡 | Sin hilos ni extern de C; `bindgen wasm:` es experimental (límite `webassembly`). | mediano | medio |
| Android | 🟡 | Ejecutables de consola sin APK (SPEC §12.2) y **sin prueba en CI** (no aparece en `.github/workflows/`). | mediano | medio |
| iOS | 🟡 | Bibliotecas `.a` probadas en el simulador; no se generan apps completas. | mediano | medio |
| 32 bits (x86, ARMv7), FreeBSD | ❌ | No están en `--target`. | grande | bajo |
| Embebidos y kernels (sin sistema operativo) | ❌ | No hay destino freestanding ni modo sin GC (punto 2). C++ y Rust (`no_std`) sí. | grande | medio |

### 5. Interoperabilidad

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| C | 🟰 | Structs por valor, variádicas y `float` en 4 ABIs (`tests/ffi`, CI en 6 plataformas). `bindgen` desde `.h`. | — | — |
| Callbacks (C llama a C-Forge) | ❌ | SPEC §8: "📐 Siguiente: … callbacks". `qsort`, eventos de GUI y bibliotecas de audio los necesitan. | mediano | alto |
| Structs anidados, arreglos y uniones por valor | ❌ | Límite `ffi-structs-forma`. | mediano | medio |
| C++ y Rust | ✅ | `cforge bindgen` genera el puente solo: clases, plantillas y genéricos instanciados, map, optional, unique_ptr, HashMap y Option (`tests/interop`). Rust↔C++ necesita `cxx`/`bindgen` a mano. | — | alto |
| Java, C#, Go, Zig, Lua, npm, Objective-C | ✅ | `tests/interop/prueba.sh` y la demo `herramientas/videos/interop/` (CI en Apple Silicon). Ni C++ ni Rust traen esto. | — | medio |
| Puente C++/Rust en Windows | ❌ | Límite `cpp-rust-plataformas`. | mediano | medio |

### 6. Herramientas

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Gestor de paquetes | 🟡 | `cforge add/install` desde GitHub y registro firmado Ed25519 (`cforge pkg`), pero `registry/index.json` tiene `"packages": {}` (0 paquetes). Mejor que C++ (no trae uno estándar), muy lejos de Cargo. | mediano | alto |
| Formateador | 🟰 | `cforge fmt [--check]`, probado por Fuzz Lab (3288 pruebas de formato en la auditoría). | — | — |
| Linter | ❌ | No hay `cforge lint` (`cforge --help`). Rust tiene clippy y C++ clang-tidy. | mediano | medio |
| Depurador | 🟡 | `cforge build -g` (DWARF) y `cforge depurar` con gdb/lldb y scripts para mostrar valores (SPEC §12.1). Con `-g` no se usa turbo. | — | — |
| Profiler | ❌ | No hay comando ni guía. `perf` sobre binarios nativos: sin medir. *Go:* `pprof` integrado. | mediano | medio |
| LSP | 🟡 | Diagnósticos, autocompletado, hover, definición, referencias, renombrado y formato (`docs/LSP.md`). Acciones de código e inlay hints: sin medir. | mediano | medio |
| Extensión de VS Code | 🟰 | `.vsix` en CI (`herramientas.yml`) con depuración. | — | — |
| Documentación generada | 🟡 | `cforge doc` a `.md`/`.html` desde `///`. No hay un sitio público por paquete como docs.rs. | chico | bajo |
| Tests y cobertura | ✅ | `cforge test --coverage` integrado. Rust necesita `llvm-cov` y C++ `gcov`. | — | — |
| Benchmarks | 🟡 | Módulo `stdlib/bench.cfv`, sin comando `cforge bench`. | chico | bajo |

### 7. Biblioteca estándar

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Amplitud | ✅ | 487 módulos en `stdlib/`: HTTP/HTTPS, WebSocket, TCP/UDP/DNS, SQLite y Postgres, JSON, CSV, XML, regex, criptografía propia, imágenes, audio, GUI, hilos y procesos. El `std` de Rust y el de C++ no traen red, JSON, regex (Rust) ni base de datos. | — | alto |
| Calidad pareja | 🟡 | Límite `stdlib-pruebas`: algunas pruebas cubren solo lo principal. Muchos módulos envuelven bibliotecas de C que hay que instalar aparte (opencv, llamacpp…). | grande | medio |
| Zonas horarias | ❌ | `stdlib/fecha.cfv` (10 funciones) no tiene zonas horarias. C++20 sí (`chrono::zoned_time`). | chico | medio |
| Atómicos | ❌ | Ver punto 2. | chico | medio |
| Unicode en las funciones básicas | 🟡 | Ver punto 1. | chico | medio |

### 8. Mensajes de error

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Al compilar | 🟡 | Dan archivo y línea: `tipoerr.cfv:2: error de tipos: el argumento 1 de f espera texto y recibe entero`. No muestran la línea con un marcador `^` ni la columna, y no sugieren nada: `mostrr(1)` → `función desconocida mostrr`, sin "¿quisiste decir mostrar?". Rust es la referencia aquí. | chico | alto |
| En ejecución | ❌ | Sin línea ni traza: `1 / 0` → `[C-Forge] división por cero`, y un `lanzar` no capturado → `error no capturado: boom`. Rust da archivo:línea y backtrace; C++ suele dar solo un cierre. | mediano | alto |

### 9. Ecosistema

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Paquetes de terceros | ❌ | 0 en el registro. crates.io y vcpkg/conan tienen miles. | grande | alto |
| Comunidad y adopción | ❌ | GitHub (API, hoy): 0 estrellas, 0 forks, 1 contribuidor y 996 commits desde el 20 de julio de 2026. | grande | alto |
| Documentación y tutoriales | 🟡 | SPEC, sitio y guía; la documentación completa está solo en español (límite `docs-ingles`). No hay libro ni curso como "The Rust Book". | mediano | alto |
| Estabilidad del lenguaje | ❌ | No hay ediciones ni una garantía de compatibilidad escrita. La 6.23.0 cambió el significado de `float` en `extern` en una versión menor. `SECURITY.md` todavía habla de la rama `3.2.x` y de CodeQL para C++. *Swift:* ABI estable entre versiones, algo que tampoco tienen C++ (de facto) ni Rust. | chico | alto |

### 10. Seguridad del proyecto

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Fuzzing | ✅ | Fuzz Lab de 30 min obligatorio antes de publicar (`release.yml`), uno nocturno de 3 h (`fuzz-nocturno.yml`) y fuzz smoke en cada cambio (`security.yml`). Auditoría de 6.23.0: 262 rondas, 0 fallas. | — | alto |
| Builds reproducibles | ✅ | Stage 2 = Stage 3 byte por byte, y el resultado es idéntico al compilado en otras plataformas (`macos-nativo.yml`, capability `self-hosted-core`). | — | alto |
| Firmas de los binarios publicados | 🟡 | Solo `SHA256SUMS` (`release.yml`). macOS lleva firma ad-hoc, sin Developer ID ni notarización; Windows no tiene Authenticode. No hay Sigstore/minisign, SBOM ni atestación de procedencia. Los paquetes sí se firman con Ed25519. | chico | alto |
| Cadena de suministro | 🟡 | Sin dependencias externas (100 % C-Forge desde una semilla binaria). Falta demostrar que la semilla es honesta (diverse double-compiling). | mediano | medio |
| Auditoría externa | ❌ | Límite `auditoria`. | grande | alto |

### Top 10 de prioridades (impacto ÷ esfuerzo)

| # | Prioridad | Esfuerzo | Impacto |
|---|---|---|---|
| 1 | Errores en ejecución con archivo, línea y traza (la tabla de líneas ya existe para `-g`). | mediano | alto |
| 2 | Política de compatibilidad escrita (ediciones, qué puede romper una versión menor) y `SECURITY.md` al día. | chico | alto |
| 3 | Firmar los binarios publicados (atestación de GitHub/Sigstore + SBOM); después, Authenticode y notarización. | chico | alto |
| 4 | Medir el código dinámico (mapas, JSON, closures, objetos) contra Rust y C++ en el benchmark del CI. | chico | alto |
| 5 | Errores de compilación con columna, marcador `^` y "¿quisiste decir…?". | chico | alto |
| 6 | Exigir `interfaz` (métodos que faltan = error) y `privado`. | mediano | alto |
| 7 | Espacios de nombres: `importar "x" como y`. | mediano | alto |
| 8 | Callbacks de C. | mediano | alto |
| 9 | RAII (`destruir`) en `cforge`. | mediano | alto |
| 10 | Exigir los enteros de tamaño fijo (`u8`…`i64`). | mediano | alto |

Siguen después, por ser grandes: modo sin GC y destino freestanding, un
optimizador general, async sin un hilo por tarea, el registro con paquetes de
terceros, la comunidad y la auditoría externa.

### Lo que no conviene copiar

- **El UB de C++.** No tener comportamiento indefinido (desbordes, índices, nulos) es nuestra ventaja principal frente a C++.
- **El borrow checker completo de Rust para todo el lenguaje.** Es la mayor barrera de aprendizaje de Rust. El GC más la revisión de carreras al compilar nos da casi toda la seguridad práctica. Un modelo de propiedad (`mover`/`prestar`, SPEC §6.2) tiene sentido solo como opción del futuro modo sin GC.
- **Las plantillas de C++ (SFINAE, errores ilegibles) y la explosión de monomorfización.** `comptime T`, como en Zig, es más simple y mantiene la compilación rápida.
- **El preprocesador de C/C++ y las macros procedurales de Rust.** El primero no es higiénico; las segundas ejecutan código arbitrario y alargan la compilación. `comptime` cubre la mayoría de los casos.
- **Cabeceras, ODR y CMake de C++.** Una sola herramienta (`cforge`) y compilación del programa completo es mejor.
- **El "coloreado" de funciones del async de Rust.** Conviene mantener la semántica actual (una tarea es un valor que se espera) y, si hace falta, cambiar por debajo a hilos ligeros, como Go.
- **Los `build.rs` de Cargo y los árboles de dependencias enormes.** Ejecutar código arbitrario al compilar es un riesgo para la cadena de suministro; el registro firmado y sin scripts es mejor.
- **La sobrecarga de funciones con ADL y la herencia múltiple de C++.** Complican los errores y la lectura más de lo que aportan.

---

## English

Analysis as of **December 9, 2026** of **C-Forge 6.23.0** (commit `1c1329d`).
Analysis only: this document changes no code. Go, Zig, Swift, Java and C# are
mentioned only where they have something both C++ and Rust lack.

**Legend.** ✅ better than C++ and Rust · 🟰 same · 🟡 partial · ❌ missing.
**Effort:** small (days), medium (weeks), large (months).
**Impact:** how much it brings us closer to beating C++ and Rust (high, medium or low).

**About the evidence.** "Test" means a 1–3 line program I ran with `cforge`
6.23.0 on Linux x86-64; I record the real output. Anything I did not measure
says **not measured**.

### 1. Language

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Static types | 🟡 | Gradual typing with local inference (SPEC §3.1b): `sea s: texto = 5` → type error. Values from an unannotated call, an index or a field stay dynamic. | large | high |
| Fixed-size integers (`u8`, `i32`…) | ❌ | SPEC §3.2 is marked 📐 (design). Test: `sea x: u8 = 300` prints `300`, and `sea x: i32 = 3000000000` prints `3000000000`. | medium | high |
| Integers that never overflow | ✅ | `9223372036854775807 + 1` → `9223372036854775808` (becomes a big integer automatically). In C++ this is UB; in Rust it panics or wraps. | — | — |
| Generics | 🟡 | `comptime T` functions are checked on every call: `maximo(entero, "a", 9)` → type error. `clase Caja<T>` compiles, but T is not checked. There are no bounds like `T: Ord`. | medium | high |
| Traits and interfaces | ❌ | `interfaz Forma { funcion area() }` + `clase C implementa Forma` **without** `area` compiles and runs (prints `1`): the interface is not enforced. | medium | high |
| Inheritance | 🟰 (C++) | `clase B extends A` inherits `f()` (prints `1`). Rust has no inheritance. | — | — |
| Operator overloading | ❌ | A `sumar` / `operador_mas` method on a class does not change `+`: `se esperaba un número`. C++ and Rust have it. | small | medium |
| Function overloading | 🟡 | `función definida dos veces: f`. C++ has it; Rust does not. | — | low |
| Macros | ❌ | `macro doble(x)` → unknown variable. Rust has hygienic macros and derive; C++ has the preprocessor. `comptime` covers part of this. | medium | medium |
| Metaprogramming / comptime | ✅ | `comptime(expr)` and `comptime { }` run any code of the language at compile time (SPEC §3.3b). That is more general than `constexpr` and `const fn`, on par with Zig. There is no reflection or `derive` (Rust: serde). | medium | medium |
| Pattern matching | 🟡 | `coincidir` with variants, values and `_`, exhaustive on `enum`s (SPEC §3.5). It has **no** guards, list patterns, ranges or destructuring `sea` (`sea [a, b] = …` → error). There are no tuples either. | medium | medium |
| async | 🟡 | `async`/`await` works, but each task is an OS thread (SPEC §9.2): no state machines (Rust) or coroutines (C++20). That is heavier for thousands of connections; not measured. *Go:* cheap built-in goroutines, which both C++ and Rust lack. | large | medium |
| Error handling | ✅ | `Ok`/`Error`, `?` and `coincidir` (like Rust) **and** `intentar`/`capturar` (like C++), both in the same language (SPEC §3.4). | — | — |
| Modules | 🟡 | A single global namespace. `importar "json" como js` → error (SPEC §7, 📐). `privado sea x` is not enforced (`A().x` prints `1`). | medium | high |
| Destructors (RAII) | ❌ | SPEC §6.2 🛠️ says they still have to be brought into `cforge`. Test: `destruir()` is not called when the block ends. | medium | high |
| Unicode text | 🟡 | `longitud("ñandú")` → `7` (counts bytes) and `texto_mayusculas("ñandú")` → `ñANDú`. `stdlib/unicode.cfv` does have NFC, graphemes and case folding. Rust works in UTF-8 per character; C++ counts bytes, like us. | small | medium |
| Spanish and English keywords | ✅ | SPEC §2. No other systems language has this. | — | medium |

### 2. Memory and safety

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Memory safety | ✅ vs C++ · 🟰 vs Rust | Bounds-checked indexing (`l[5]` → error), `*T` never null and `?T` checked (SPEC §3.3), no UB. | — | — |
| GC vs ownership | 🟡 | Generational mark-sweep collector (`runtime/mem.cfv`). With threads it stops every thread and runs only full collections (limit `recolector-hilos`). Pauses not measured. | large | medium |
| GC-free mode | ❌ | Only the internal native dialect (`__reservar`) runs without a GC; user programs cannot. This rules out kernels, real-time and microcontrollers. | large | high |
| `unsafe` | 🟰 | `inseguro { }` with checked pointers. | — | — |
| Data races | 🟡 | Detected at compile time. Tests: "the task modifies «x», which the launcher also uses" and "the task is launched in a loop and modifies «xs»". But closures stored in variables are not followed (SPEC §9.3); Rust guarantees this with `Send`/`Sync`. *Go:* built-in runtime race detector (`-race`). | medium | high |
| Atomics | ❌ | No user-facing atomics; only `protegido`, channels and mutexes. | small | medium |

### 3. Performance

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Integer and numeric code (turbo) | 🟰 | `benchmarks/nativo_vs/README.md` (6.21): fib 61 ms (Rust 87), primes 107 (105), adler 52 (64), loop_sum 329 (392), sort 13 (16). `docs/fuzz/6.23.0.md`: sort_200k 3 ms (Rust 2). | — | — |
| Dynamic code (maps, JSON, closures, objects) | **not measured vs Rust** | In `docs/fuzz/6.23.0.md` these tests are only compared with C-Forge itself ("—" columns). This is the biggest performance unknown. | small (measure) | high |
| General optimizer | 🟡 | Registers only in turbo functions; inlining only of single-`return` functions. No global register allocation, auto-vectorization or LLVM-style passes. | large | high |
| SIMD | 🟡 | Explicit `simd` type, floats only, with SSE2/NEON. No integer SIMD or AVX, and in WASM it is a plain loop. | medium | medium |
| LTO | 🟰 | Whole-program by design, and `--release` removes unused code. | — | — |
| Compile time | ✅ likely | The compiler (20 files, 34,292 lines) compiles itself in **0.45 s** (`time`, Linux x86-64). A same-size C++/Rust comparison is not measured. | — | high |
| Binary size | ✅ | Static hello world: C-Forge `--release` **33,880 B**, C `gcc -O2 -static` 785,328 B, stripped Rust `rustc -O` 342,512 B (dynamic, glibc). Without `--release`, C-Forge is 679,160 B. | — | medium |
| WASM | 🟡 | Integers < 2× Rust wasm (6.22). Lists, floats and objects run in the emulated machine: uppercasing 300 KB is 13× JS. | large | medium |

### 4. Platforms

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Linux, macOS and Windows (x64 and ARM64) | 🟰 | The 20 CI checks on PR #202 cover Linux x64 and ARM64, macOS Intel and Apple Silicon, and Windows x64 and ARM64. | — | — |
| Cross-compilation | ✅ | 11 `--target`s with no external assembler or linker; Stage 2 = Stage 3 byte for byte across platforms. C++ and Rust need a toolchain and linker per target (*Zig* manages this too). | — | high |
| RISC-V 64 | 🟡 | qemu only in CI and no turbo mode. | medium | low |
| WASM | 🟡 | No threads or C extern; `bindgen wasm:` is experimental. | medium | medium |
| Android | 🟡 | Console executables without an APK, and **not tested in CI**. | medium | medium |
| iOS | 🟡 | `.a` libraries tested in the simulator; no full apps are generated. | medium | medium |
| 32-bit (x86, ARMv7), FreeBSD | ❌ | Not among the `--target`s. | large | low |
| Embedded and kernels (no operating system) | ❌ | No freestanding target and no GC-free mode. C++ and Rust (`no_std`) have both. | large | medium |

### 5. Interop

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| C | 🟰 | Structs by value, variadics and `float` on 4 ABIs (`tests/ffi`, CI on 6 platforms). `bindgen` from `.h`. | — | — |
| Callbacks (C calling C-Forge) | ❌ | SPEC §8: "📐 Next: … callbacks". `qsort`, GUI events and audio libraries need them. | medium | high |
| Nested structs, arrays and unions by value | ❌ | Limit `ffi-structs-forma`. | medium | medium |
| C++ and Rust | ✅ | `cforge bindgen` generates the bridge on its own: classes, instantiated templates and generics, map, optional, unique_ptr, HashMap and Option (`tests/interop`). Rust↔C++ needs `cxx`/`bindgen` by hand. | — | high |
| Java, C#, Go, Zig, Lua, npm, Objective-C | ✅ | `tests/interop/prueba.sh` and the `herramientas/videos/interop/` demo (CI on Apple Silicon). Neither C++ nor Rust ships this. | — | medium |
| C++/Rust bridge on Windows | ❌ | Limit `cpp-rust-plataformas`. | medium | medium |

### 6. Tooling

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Package manager | 🟡 | `cforge add/install` from GitHub and an Ed25519-signed registry, but `registry/index.json` has `"packages": {}` (0 packages). Better than C++ (which has no standard one), far behind Cargo. | medium | high |
| Formatter | 🟰 | `cforge fmt [--check]`, tested by Fuzz Lab (3,288 format tests in the audit). | — | — |
| Linter | ❌ | No `cforge lint`. Rust has clippy and C++ has clang-tidy. | medium | medium |
| Debugger | 🟡 | `-g` (DWARF) and `cforge depurar` with gdb/lldb plus value-printing scripts. Turbo is off with `-g`. | — | — |
| Profiler | ❌ | No command or guide. `perf` on native binaries: not measured. *Go:* built-in `pprof`. | medium | medium |
| LSP | 🟡 | Diagnostics, completion, hover, definition, references, rename and formatting (`docs/LSP.md`). Code actions and inlay hints: not measured. | medium | medium |
| VS Code extension | 🟰 | `.vsix` built in CI, with debugging. | — | — |
| Generated docs | 🟡 | `cforge doc` to `.md`/`.html` from `///`. No public per-package site like docs.rs. | small | low |
| Tests and coverage | ✅ | `cforge test --coverage` is built in. Rust needs `llvm-cov` and C++ needs `gcov`. | — | — |
| Benchmarks | 🟡 | `stdlib/bench.cfv` module, but no `cforge bench` command. | small | low |

### 7. Standard library

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Breadth | ✅ | 487 modules: HTTP/HTTPS, WebSocket, TCP/UDP/DNS, SQLite and Postgres, JSON, CSV, XML, regex, in-house crypto, images, audio, GUI, threads and processes. Rust's and C++'s `std` have no networking, JSON, regex (Rust) or databases. | — | high |
| Even quality | 🟡 | Limit `stdlib-pruebas`: some tests cover only the main cases. Many modules wrap C libraries that must be installed separately (opencv, llamacpp…). | large | medium |
| Time zones | ❌ | `stdlib/fecha.cfv` (10 functions) has no time zones. C++20 does (`chrono::zoned_time`). | small | medium |
| Atomics | ❌ | See section 2. | small | medium |
| Unicode in the basic functions | 🟡 | See section 1. | small | medium |

### 8. Error messages

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| At compile time | 🟡 | They give file and line (`tipoerr.cfv:2: error de tipos: …`), but no source snippet, column or `^` marker, and no "did you mean": `mostrr(1)` → unknown function. Rust is the benchmark here. | small | high |
| At run time | ❌ | No line and no trace: `1 / 0` → `[C-Forge] división por cero`, and an uncaught throw → `error no capturado: boom`. Rust gives file:line and a backtrace; C++ often gives only a crash. | medium | high |

### 9. Ecosystem

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Third-party packages | ❌ | 0 in the registry. crates.io and vcpkg/conan have thousands. | large | high |
| Community and adoption | ❌ | GitHub (API, today): 0 stars, 0 forks, 1 contributor and 996 commits since July 20, 2026. | large | high |
| Docs and tutorials | 🟡 | SPEC, site and guide; the full documentation is only in Spanish (limit `docs-ingles`). There is no book or course like "The Rust Book". | medium | high |
| Language stability | ❌ | No editions or written compatibility guarantee. 6.23.0 changed the meaning of `float` in `extern` in a minor version. `SECURITY.md` still mentions the `3.2.x` branch and CodeQL for C++. *Swift:* a stable ABI across versions, which neither C++ (de facto) nor Rust has. | small | high |

### 10. Project security

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Fuzzing | ✅ | A mandatory 30-minute Fuzz Lab before each release (`release.yml`), a 3-hour nightly run (`fuzz-nocturno.yml`) and a fuzz smoke test on every change (`security.yml`). 6.23.0 audit: 262 rounds, 0 failures. | — | high |
| Reproducible builds | ✅ | Stage 2 = Stage 3 byte for byte, and the result is identical to the one built on other platforms. | — | high |
| Release binary signatures | 🟡 | Only `SHA256SUMS`. macOS gets an ad-hoc signature, with no Developer ID or notarization; Windows has no Authenticode. No Sigstore/minisign, SBOM or provenance attestation. Packages are signed with Ed25519. | small | high |
| Supply chain | 🟡 | No external dependencies (100% C-Forge from a binary seed). It still has to be shown that the seed is honest (diverse double-compiling). | medium | medium |
| External audit | ❌ | Limit `auditoria`. | large | high |

### Top 10 priorities (impact ÷ effort)

| # | Priority | Effort | Impact |
|---|---|---|---|
| 1 | Runtime errors with file, line and trace (the line table already exists for `-g`). | medium | high |
| 2 | A written compatibility policy (editions, what a minor version may break) and an up-to-date `SECURITY.md`. | small | high |
| 3 | Sign the release binaries (GitHub/Sigstore attestation + SBOM); later, Authenticode and notarization. | small | high |
| 4 | Measure dynamic code (maps, JSON, closures, objects) against Rust and C++ in the CI benchmark. | small | high |
| 5 | Compile errors with a column, a `^` marker and "did you mean…?". | small | high |
| 6 | Enforce `interfaz` (missing methods are an error) and `privado`. | medium | high |
| 7 | Namespaces: `importar "x" como y`. | medium | high |
| 8 | C callbacks. | medium | high |
| 9 | RAII (`destruir`) in `cforge`. | medium | high |
| 10 | Enforce fixed-size integers (`u8`…`i64`). | medium | high |

The large items come next: a GC-free mode and a freestanding target, a general
optimizer, async without one thread per task, a registry with third-party
packages, the community, and the external audit.

### What not to copy

- **C++ UB.** Having no undefined behavior (overflow, indexing, nulls) is our main advantage over C++.
- **Rust's full borrow checker for the whole language.** It is Rust's biggest learning barrier. The GC plus the compile-time race check gives us nearly all the practical safety. An ownership model (`mover`/`prestar`, SPEC §6.2) only makes sense as an option of the future GC-free mode.
- **C++ templates (SFINAE, unreadable errors) and monomorphization blow-up.** `comptime T`, as in Zig, is simpler and keeps builds fast.
- **The C/C++ preprocessor and Rust procedural macros.** The first is not hygienic; the second run arbitrary code and slow builds down. `comptime` covers most cases.
- **C++ headers, the ODR and CMake.** One tool (`cforge`) and whole-program compilation is better.
- **The function "coloring" of Rust async.** Better to keep the current semantics (a task is a value you await) and, if needed, switch to lightweight threads underneath, as Go does.
- **Cargo `build.rs` scripts and huge dependency trees.** Running arbitrary code at build time is a supply-chain risk; a signed registry with no scripts is better.
- **C++ function overloading with ADL, and multiple inheritance.** They complicate errors and reading more than they help.

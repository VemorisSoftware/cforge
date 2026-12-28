# Lo que empresas y desarrolladores exigen a C++ y Rust, frente a C-Forge

Análisis de la 6.25.0. Cada punto de la lista con su estado en C-Forge, la
prueba que lo respalda, el esfuerzo y el impacto. Los números y las pruebas
vienen de `docs/BRECHAS.md`, `docs/SPEC.md` y `tests/`; nada de lo marcado
✅ se afirma sin una prueba que se pueda correr.

| Marca | Significa |
|---|---|
| ✅ | Lo tenemos, con prueba. |
| 🟡 | A medias (se dice qué falta). |
| ❌ | Falta. |
| ➖ | No aplica a C-Forge, o conviene no copiarlo (se explica). |

**Esfuerzo:** chico (horas a 2 días), mediano (unos días), grande (una
semana o más). **Impacto:** alto, medio o bajo.

Los puntos marcados **[18 dic]** son los difíciles del lenguaje: no se
empiezan ahora. Su plan está al final.

## 1. C++: seguridad de memoria y tipos

| Exigencia | C-Forge | Prueba | Estado | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| Perfiles seguros: sin punteros colgantes ni doble liberación | El recolector libera la memoria; no hay `free` del usuario. `inseguro { }` aísla lo peligroso. | `make gc-check`; `tests/memoria/`; SPEC §3.3 y §13 | ✅ | — | — |
| Sin nulos accidentales | Un tipo anotado no acepta nulo salvo `texto?`; `*T` nunca es nulo | `tests/tipos/` (`make tipos-check`, 74 errores) | ✅ | — | — |
| Comprobación de límites sin perder velocidad | Todo índice se comprueba (`índice de lista inválido`). No está medido cuánto cuesta ni si se quitan las comprobaciones repetidas | `tests/cfv/`, `make cabecera-check` | 🟡 | mediano | medio |
| Inicialización obligatoria | `sea x` sin valor no compila (`se esperaba =`); los campos de clase se declaran con valor | Comprobado con `cforge` 6.25.0 | ✅ | — | — |
| Carreras de datos detectadas al compilar | 87 % al compilar (21 de 24), el resto al ejecutar; nunca pasan en silencio | `tests/carreras/` (`make carreras-check`) | 🟡 | mediano | alto |
| Sin comportamiento indefinido | Desbordar un entero sin tipo fijo pasa a entero grande; con tipo fijo (`u8`, `i32`) es error con línea | `tests/cfv/` (enteros fijos, 6.24); BRECHAS §1 | ✅ | — | — |
| Conversiones estrictas | `sea x: i32 = 300.5` da error y un parámetro `entero` rechaza `2.7`. **Pero** `sea e: entero = 2.7` se acepta e imprime `2.7`, y `u8 + i64` se suma sin aviso | Comprobado con `cforge` 6.25.0 | 🟡 | chico | alto |

## 2. C++: ergonomía del lenguaje

| Exigencia | C-Forge | Prueba | Estado | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| Reflexión estática y generar código al compilar | `comptime` ejecuta código al compilar, pero no puede recorrer los campos de una clase | SPEC §3.3b | 🟡 | mediano | alto |
| Pattern matching exhaustivo | `coincidir` exhaustivo en `enum`; faltan guardas, rangos, listas y desestructurar | SPEC §3.5; `tests/cfv/` | 🟡 | mediano | medio |
| Errores unificados y ligeros (`?`) | `Ok`/`Error` con `?` **y** `intentar`/`capturar` en el mismo lenguaje | `tests/cfv/` (manejo de errores, 6.24) | ✅ | — | — |
| Inmutabilidad por defecto | `sea` es modificable; `congelar` hace inmutable en profundidad | `tests/cfv/69_hilos_compartidos.cfv` | 🟡 | — | — |
| Destructores asíncronos | `destruir` corre al salir del bloque, pero es síncrono | `tests/cfv/67_lo_que_escribes.cfv` | 🟡 | mediano | bajo |
| Metaclases | No hay | — | ❌ | grande | bajo |

**Hallazgo de este análisis:** una variable anotada `entero` acepta un
decimal (`sea e: entero = 2.7` imprime `2.7`), aunque un parámetro `entero`
lo rechaza y `i32` también. Arreglarlo es chico, pero puede romper código
que hoy funciona: va en el plan del 18, con aviso de `cforge revisar` en la
versión anterior.

**No copiar tal cual: inmutabilidad por defecto.** Cambiar `sea` a
inmutable rompería todo el código existente (ver `docs/COMPATIBILIDAD.md`).
Si se quiere, que sea con una palabra nueva (por ejemplo `fijo x = 1`) y un
aviso de `cforge revisar` cuando una variable nunca cambia, no cambiando el
significado de `sea`.

**No copiar: metaclases.** Reflexión estática + `comptime` cubren los mismos
casos (serializar, interfaces, singletons) con menos reglas nuevas. Mejor
invertir en reflexión.

## 3. C++: compilación, módulos y ecosistema

| Exigencia | C-Forge | Prueba | Estado | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| Módulos sin `.h` | `importar` sin cabeceras; falta que el módulo tenga su propio espacio de nombres | `tests/cfv/75_importar_como.cfv` | 🟡 | mediano | medio |
| Sin preprocesador | No hay preprocesador; compilación condicional con `comptime` | SPEC §3.3b | ✅ | — | — |
| Construcción y paquetes unificados | `cforge` compila, prueba, formatea y maneja paquetes, sin CMake ni Conan | `tests/paquetes/`; `docs/COMANDOS.md` | ✅ | — | — |
| Compilación cruzada trivial | `--target` con 11 destinos, sin toolchains ni sysroots | CI en 6 plataformas; `make cabecera-check` | ✅ | — | — |
| Sanitizadores en producción a bajo costo | Límites, nulos y carreras siempre comprobados, también en `--release` | `tests/carreras/`; BRECHAS §2 | ✅ | — | — |

## 4. Rust: velocidad del compilador y recursos

| Exigencia | C-Forge | Prueba | Estado | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| Recompilación incremental rápida | Compila el programa entero en ~1 s (2 000 funciones) | `benchmarks/tiempo_compilacion` | 🟡 | grande | medio |
| Menos monomorfización | No medido cuántas copias genera un genérico con `comptime T` | — | 🟡 | chico | bajo |
| Compilación paralela del frontend | Un solo hilo | — | ❌ | grande | bajo |
| Backend rápido para desarrollo | `cforge build` 0,98 s contra `rustc` 3,3 s del mismo proyecto | `benchmarks/tiempo_compilacion` | ✅ | — | — |
| Poca RAM y sin `target/` gigante | No hay carpeta de compilación; la RAM al compilar no está medida | — | 🟡 | chico | medio |
| Binarios pequeños | Hola mundo `--release` 44 512 B (Rust sin símbolos ~342 KB) | `make release-modo-check`; BRECHAS §3 | ✅ | — | — |

**Incremental:** con ~1 s por compilación completa no vale la pena todavía.
Conviene medir primero con un proyecto de 100 000 líneas y decidir con ese
número.

## 5. Rust: interoperabilidad, ABI y despliegue

| Exigencia | C-Forge | Prueba | Estado | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| Interoperabilidad bidireccional con C++ | `cforge bindgen` usa clases y plantillas de C++; no se hereda de una clase C++ ni se capturan sus excepciones | `tests/interop/` | 🟡 | grande | medio |
| ABI estable para plugins | `--lib` exporta con ABI de C y genera la cabecera `.h`: estable entre versiones | `tests/herramientas/`, `make cabecera-check` | ✅ | — | — |
| Especificación formal | `docs/SPEC.md` y la gramática `docs/*.ebnf`; sin certificación | `docs/SPEC.md` | 🟡 | grande | bajo |
| Biblioteca estándar modular sin sistema operativo | No hay destino sin sistema operativo | — | ❌ | grande | medio |

**ABI propia de C-Forge: no copiarla.** Exportar siempre por ABI de C (como
hoy) es lo que pide quien hace plugins, y no ata a C-Forge a mantener una
ABI interna estable.

## 6. Rust: ergonomía y capacidades avanzadas

| Exigencia | C-Forge | Prueba | Estado | Esfuerzo | Impacto |
|---|---|---|---|---|---|
| Borrow checker más permisivo (Polonius) | No hay borrow checker: el recolector maneja la memoria | — | ➖ | — | — |
| async sin `Pin`/`Unpin` | No existe `Pin` | `tests/cfv/32_async_await.cfv` | ✅ | — | — |
| async en interfaces | No probado | — | 🟡 | chico | medio |
| Un runtime único | `async` viene incluido; no hay que elegir entre `tokio` y `async-std` | `tests/cfv/32_async_await.cfv` | ✅ | — | — |
| Concurrencia estructurada y cancelación **[18 dic]** | Cada tarea es un hilo; no hay ámbitos ni cancelación | — | ❌ | grande | alto |
| Reflexión en vez de macros | Igual que en C++ (punto 2) | SPEC §3.3b | 🟡 | mediano | alto |
| Estructuras autorreferenciales | El recolector permite referencias a uno mismo y ciclos: `esto.sig = esto` y una lista que se contiene funcionan | Comprobado con `cforge` 6.25.0; falta la prueba en el repo | 🟡 | chico | medio |
| Asignadores personalizados **[18 dic]** | Un solo asignador (`runtime/mem.cfv`) | SPEC (montículo propio) | ❌ | grande | alto |
| SIMD portable **[18 dic]** | Tipo `simd` solo de decimales (SSE2/NEON); sin enteros ni AVX | SPEC §3.6 | 🟡 | mediano | medio |
| Recarga en caliente | No hay | — | ❌ | grande | medio |
| Tipos menos verbosos | Tipado gradual: no hace falta escribir `Arc<Mutex<…>>` | SPEC §3.1 | ✅ | — | — |

## 7. Lo que pide cada perfil

| Perfil | Lo que pide | C-Forge hoy |
|---|---|---|
| Indie | Empezar sin configurar; errores claros; compilar rápido | ✅ `cforge nuevo`, mensajes con línea y arreglo, ~1 s |
| Startups | Sin fugas ni crashes en producción; aprender rápido | ✅ memoria segura y sin UB; sintaxis en español e inglés |
| Grandes empresas | Seguridad verificable, CI rápido, ABI para plugins, poca RAM | 🟡 seguridad y ABI sí; RAM al compilar sin medir |
| Videojuegos | Reflexión, asignadores, hot-reload, iteración rápida | 🟡 iteración rápida sí; faltan reflexión, asignadores y hot-reload; pausas del recolector de hasta 53 ms con 1 M de objetos |
| Embebido / defensa | Sin UB, análisis estricto, binarios diminutos, certificación | 🟡 sin UB y binarios chicos; falta el destino sin sistema operativo y el modo sin GC |

## Resumen

Puntos de las tablas 1 a 6 (39 en total):

| Estado | Puntos |
|---|---|
| ✅ | 15 |
| 🟡 | 17 |
| ❌ | 6 |
| ➖ | 1 |

## Crítica externa (verificada el 16 de diciembre de 2026, con la 6.26.1)

Cada punto de la crítica externa, comprobado contra el repositorio con una
prueba que se puede repetir. **✅ falso/viejo** (con la prueba), **🟡 a
medias** o **❌ cierto**. Máquina de las mediciones: Linux x86-64, Xeon
2,3 GHz, 2 núcleos; gcc 13, rustc 1.97, Java 21. El orden en que se
eliminan los frenos está en [`HOJA-DE-RUTA.md`](HOJA-DE-RUTA.md).

**Decisión del 16 de diciembre de 2026:** C-Forge 7.0 adopta ownership y
préstamos obligatorios, como Rust, y elimina el recolector de basura, con
`cforge migrar` para el código de la 6.x. La 6.x recibe parches de
seguridad durante 12 meses (`COMPATIBILIDAD.md`). Con eso desaparecen de
raíz los frenos del GC: pausas, tiempo real y RAM mínima.

**Cambio del 27 y 28 de diciembre de 2026:** eso se adelanta a la 6.30, y
la serie 6.29 recibe arreglos solo para fallas graves de seguridad, hasta 6
meses después de que salga la 6.30 (`COMPATIBILIDAD.md`).

### Ecosistema, comunidad y mercado

| Afirmación | Estado | Prueba |
|---|---|---|
| Pocas librerías; los SDKs (Stripe, AWS, Firebase, IA) se hacen a mano | 🟡 | 486 módulos (`ls stdlib/*.cfv \| wc -l`); `cforge bindgen` para C, C++, Rust, Go, Zig y WebAssembly. `contrato`/`openapi` **genera** documentación OpenAPI, pero no hay generador de clientes **desde** OpenAPI: cierto. Bloque 5. |
| Depurar fallas que cruzan lenguajes es difícil | ❌ | No hay pila de llamadas que cruce C-Forge ↔ C/C++/Rust: un panic de Rust o una fuga de C se ven solo del lado de C-Forge. Bloque 4. |
| Sin demanda laboral | ❌ | Cierto. No se arregla con código: depende de adopción (bloques 5 y 6). |
| Poca documentación de terceros | ❌ | Cierto: no hay hilos de Stack Overflow ni cursos externos. |

### Rendimiento, compilador y concurrencia

| Afirmación | Estado | Prueba |
|---|---|---|
| «~3 veces más lento que C/C++ (73 ms vs 25 ms)» | 🟡 | El número es viejo y mezcla dos cosas. Medido hoy con `benchmarks/primos_fib/medir.sh` (mediana de 10 corridas, arranque incluido, enteros de 64 bits en todos): con el código **dentro de funciones**, C-Forge 15 ms; C con clang 15 ms; Rust 15 ms; C con gcc 23 ms (gcc no usa la división de 32 bits; `-O3 -march=native` da lo mismo); Java 63 ms. Con el mismo código **suelto en el nivel superior** (variables globales), 37 ms: 2,4× más lento, eso sí es un freno. `benchmarks/nativo_vs` (con gcc y clang, mediana de 10): a la par o mejor en 4 de 5; fib pierde con g++ (56 ms vs 62: 1,11×). `benchmarks/comparativa`: pierde con objetos (267 ms vs C++ 97: 2,8×), cierres (105 vs 66: 1,6×), textos y árboles frente a Rust (1,25× y 1,15×). |
| Sin optimizador industrial: ni vectorización automática, ni desenrollado, ni reordenamiento | ❌ | Cierto: el compilador genera código desde el árbol, sin IR en forma SSA, sin SIMD automático, sin PGO. Bloque 2. |
| Sin GPU (CUDA/ROCm/shaders) | 🟡 | `gpu`/`wgpu`: API al estilo wgpu con shaders escritos en C-Forge, pero el backend es **de software** (corre en la CPU). OpenGL 3.3 por SDL2. Sin GPU real para cómputo: cierto. Bloque 5. |
| Concurrencia con hilos del sistema operativo | ❌ | Cierto: `marea` (al estilo Tokio) corre «sobre los hilos reales de C-Forge» (`stdlib/marea.cfv`, línea 2). Sin tareas M:N ni work-stealing. Bloque 3. |
| Sin verificación de hilos al compilar (como Rust) | ✅ falso desde la 6.25 | `cforge check` rechaza carreras de datos al compilar: una tarea que modifica una variable de fuera da `carrera de datos … (E0027)`; también punteros de C entre hilos (E0028). 27 casos en `tests/carreras/` (en el gate). Lo que sí falta: un sistema de tipos completo como Send/Sync, que cubra lo que se pasa por parámetros y canales. Bloque 3. |

### Web, móvil y videojuegos

| Afirmación | Estado | Prueba |
|---|---|---|
| Sin frameworks web maduros | 🟡 | Hay servidor HTTP/HTTPS/WebSocket (`web`), rutas con documentación automática (`api_rapida`/`fastapi`), ORM (`modelo_db`/`orm`) y migraciones (`db_migrar_lista` en `stdlib/db.cfv`). Falta el panel de administración y el despliegue serverless. Bloque 5. |
| Móvil muy limitado | ❌ | Cierto: `--target ios` da bibliotecas `.a` y `--target android` ejecutables de consola; no hay interfaz nativa. Bloque 5. |
| Gráficos básicos, sin Vulkan/DX12/Metal | ❌ | Cierto: 2D/3D por software y OpenGL 3.3. Bloque 5. |

### Licencia y gobernanza

| Afirmación | Estado | Prueba |
|---|---|---|
| Licencia propietaria, prohíbe forks | ✅ resuelto en la 6.26.1 | `LICENSE`: Apache 2.0 con la excepción para el runtime de Swift; GitHub la muestra como Apache-2.0 (`gh api repos/VemorisSoftware/cforge -q .license.spdx_id`). Un fork es legal; solo necesita otro nombre (`MARCA.md`). |
| Bus factor = 1 | ❌ | Cierto: no hay `GOBERNANZA.md` ni más de un mantenedor. Bloque «Confianza». |

### Hardware, sistema operativo y bajo nivel

| Afirmación | Estado | Prueba |
|---|---|---|
| Depende de un sistema operativo; no sirve para kernels ni bare-metal | ❌ | Cierto: los 21 nombres que acepta `--target` (`fijar_destino` en `bootstrap/nativo/cforge_cli.cfv`) son Linux, Android, Windows, macOS, iOS o WebAssembly; el runtime usa syscalls. Bloque 1. |
| GC mark-sweep, sin tiempo real | ❌ | Cierto. Medido (`benchmarks/10_pausas_recolector.cfv`, `--release`): pausa más larga 4 ms con objetos que mueren pronto, **49 ms** con 1 millón de objetos vivos y **107 ms** con 4 hilos. `destruir`, `mover` y `finalmente` (RAII, 6.24) existen, pero el GC siempre está. Bloque 1 (la 7.0 elimina el GC). |
| Solo 64 bits | ❌ | Cierto: x86-64, ARM64, RISC-V 64 y WebAssembly. Bloque 1. |
| Necesita varios MB de RAM | 🟡 | En Linux, «hola» (`--release`, 44 512 bytes) usa **2,0 MiB** de RSS máximo; C 1,6 MiB, Rust 2,1 MiB (medido con `posix_spawn` + `wait4`). No es «varios MB» frente a C o Rust, pero sí impide un microcontrolador de 2–520 KB: cierto en ese sentido. Bloque 1. |
| Sin acceso a registros físicos (volatile, MMIO) | 🟡 | `inseguro { }` con punteros verificados existe (`docs/SPEC.md`); no hay `volatil`, direcciones físicas ni ensamblador en línea. Bloque 1. |
| Sin auditorías ni certificaciones | ❌ | Cierto (ver `docs/EXTERNAL-AUDIT-SCOPE.md`). Bloque «Confianza». |

### Diseño del lenguaje

| Afirmación | Estado | Prueba |
|---|---|---|
| El GC le quita identidad de lenguaje de sistemas | 🟡 | Hay RAII con `destruir`/`mover`/`finalmente` (6.24), pero el GC siempre está. **Decisión del 16 de diciembre:** la 7.0 adopta ownership y préstamos obligatorios, como Rust, y elimina el GC (diseño en `docs/PROPIEDAD.md`). |
| Errores solo con excepciones (`intentar`/`capturar`) | ✅ falso desde la 5.0 | `Ok`/`Error`, `Alguno`/`Ninguno`, el operador `?` y `coincidir` (`docs/SPEC.md` §3.4): `sea q = dividir(a, b)?` retorna el `Error` sin desenrollar la pila. `intentar`/`capturar` es opcional. Bloque 3 los pule (tipos `Resultado<T, E>`). |

### Compilador y herramientas

| Afirmación | Estado | Prueba |
|---|---|---|
| Sin DWARF ni PDB | 🟡 | `cforge build -g` emite DWARF y `cforge depurar` abre gdb/lldb con puntos de parada y variables (`make depurar-check`, en el gate). Falta PDB en Windows y un adaptador DAP para VS Code. Bloque 4. |
| Sin IR maduro (alias, inlining entre módulos, escape analysis, PGO) | ❌ | Cierto. Bloque 2. |
| GC stop-the-world | ❌ | Cierto (ver las pausas medidas arriba). Bloque 1: la 7.0 elimina el GC. |
| LSP básico | 🟡 | `cforge lsp` tiene diagnósticos, autocompletado, ir a la definición, hover y formato. Faltan renombrar, referencias, acciones rápidas, extraer función e inlay hints. Bloque 4. |
| Sin profiler | 🟡 | `cforge perfilar` mide CPU y memoria por función (solo Linux x86-64, `make perfilar-check`). Falta flamegraph, pausas del GC, contención de hilos y las demás plataformas. Bloque 4. |
| Sin compilación incremental | 🟡 | El compilador entero (39 434 líneas con el runtime) se compila en **1,16 s** desde cero, así que hoy no se nota. Sin caché por módulo ni función; con 200 000 líneas no está medido. Bloque 4. |

### Interoperabilidad y foco

| Afirmación | Estado | Prueba |
|---|---|---|
| 486 módulos propios son deuda técnica | ❌ | Cierto como riesgo: un equipo chico no puede seguir a MySQL, PostgreSQL, TLS, PNG y JPEG a la vez. Bloque 5 propone un núcleo chico y paquetes oficiales aparte. |
| Interop amplia pero poco profunda | 🟡 | `bindgen` cubre C, C++, Rust, Go, Zig y WebAssembly con pruebas (`make ffi-check`), pero los callbacks de C solo funcionan en x86-64 y no hay pruebas con librerías grandes de Rust o C++, ni puente con el GC de la JVM o .NET. Bloque 5. |
| Sin casos reales en producción | ❌ | Cierto: Atalaya, VSR y la plataforma de informes son internos y no tienen métricas publicadas. Bloque «Confianza». |

**Resumen de la crítica (31 afirmaciones):** ✅ 3 falsas o ya resueltas ·
🟡 12 a medias · ❌ 16 ciertas.

## Plan para el 18 de diciembre (lo difícil del lenguaje)

Este plan quedó reemplazado por [`HOJA-DE-RUTA.md`](HOJA-DE-RUTA.md): la 7.0 elimina el GC (ownership obligatorio), así que el «modo sin GC» ya no es un modo aparte.

Estos cinco no se empiezan antes del 18. Para cada uno: qué se hace, cómo
se mide y qué se prueba.

### Modo sin GC

- **Qué:** que un programa pueda compilarse sin recolector (`--sin-gc` /
  `--no-gc`), con memoria por zonas (`zona { … }` libera todo al salir) y
  dueño único con `mover`. Lo que necesite el recolector da un error al
  compilar con la línea.
- **Por qué primero:** desbloquea tiempo real, juegos sin pausas,
  embebidos y kernels (puntos 5 y 7).
- **Medición:** pausas (hoy hasta 53 ms con 1 M de objetos vivos,
  `benchmarks/10_pausas_recolector.cfv`) deben ser 0; mismo programa con y
  sin GC, tiempo y memoria.
- **Pruebas:** usar memoria después de soltarla y soltar dos veces deben
  ser errores al compilar; Fuzz Lab con un motor de zonas.

### Asignadores personalizados

- **Qué:** listas, mapas, textos y objetos con un asignador elegido (zona,
  pool, memoria compartida), como la Allocator API que Rust no estabiliza.
- **Depende de:** el modo sin GC (comparten las zonas).
- **Medición:** reservar 1 M de objetos en zona contra el recolector y
  contra C++ con arena.

### Caché de métodos por sitio de llamada

- **Qué:** que el modo turbo acepte llamadas a métodos y cierres, con caché
  en cada sitio de llamada.
- **Medición:** objetos 266 ms contra 97,5 de C++ (2,7×) y cierres 108
  contra 68 de Rust (1,6×), en `benchmarks/`. Meta: ≤ 1,2×. No se anuncia
  otra cifra que la medida.

### SIMD

- **Qué:** SIMD de enteros y AVX2 en x86-64 (además de SSE2/NEON), y el
  camino de WebAssembly SIMD.
- **Medición:** sumas, mínimos y búsquedas en arreglos de 10 M elementos
  contra C++ `-O3` y Rust `std::simd`.

### Concurrencia estructurada y cancelación

- **Qué:** un ámbito (`grupo { … }`) que espera a sus tareas al salir,
  propaga el primer error y cancela las demás; cancelación cooperativa
  con un token.
- **Depende de:** tareas más livianas que un hilo del sistema (hoy cada
  `async` es un hilo).
- **Medición:** 100 000 tareas cortas contra Rust con tokio y Go.
- **Pruebas:** ninguna tarea queda viva al salir del ámbito (también con
  errores); Fuzz Lab con el motor de hilos.

Orden propuesto para el 18: arreglo de `sea e: entero = 2.7` (chico) →
modo sin GC → asignadores → caché de métodos → concurrencia estructurada →
SIMD. Cada uno sale como versión completa,
con las reglas de siempre.

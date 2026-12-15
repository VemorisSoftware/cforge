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

## Plan para el 18 de diciembre (lo difícil del lenguaje)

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

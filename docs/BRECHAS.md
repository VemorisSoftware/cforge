# Brechas de C-Forge frente a C++ y Rust

[Español](#español) · [English](#english)

---

## Español

Mapa y marcador oficial de lo que le falta a C-Forge. Análisis original del
**9 de diciembre de 2026** sobre la 6.23.0; **actualizado con la 6.24.0 y con la 6.25.0**
(las filas que cambiaron dicen "6.24" o "6.25"). Go, Zig, Swift,
Java y C# aparecen solo cuando tienen algo que les falta tanto a C++ como a Rust.

**Leyenda.** ✅ mejor que C++ y Rust · 🟰 igual · 🟡 parcial · ❌ falta.
**Esfuerzo:** chico (días), mediano (semanas), grande (meses).
**Impacto:** cuánto nos acerca a ser mejores que C++ y Rust (alto, medio o bajo).

**Sobre la evidencia.** "Prueba" significa un programa de 1 a 3 líneas que
corrí con `cforge` 6.23.0 en Linux x86-64; anoto la salida real. Lo que no
medí dice **sin medir**.

### Marcador contra Rust (plan «Ganarle a Rust en todo», 24 de diciembre de 2026)

Decisión de Vemoris: en cada fila donde C-Forge pierde o empata con Rust,
tiene que pasar a ganar. **Una fila cuenta como ganada solo con evidencia:**
una prueba en el repositorio y un número medido contra Rust (`--release`) en
las 6 plataformas del CI. La columna «Prueba» lleva el archivo de prueba o
el benchmark, y nunca queda vacía en una fila marcada como ganada; sin
prueba no se anuncia. Ningún empate se anuncia sin decir qué mide. Si una meta no se puede cumplir, se dice
con números y se propone la alternativa.

**Hoy: 43 filas — 4 ganadas, 5 empatadas y 34 perdidas.** Las ganadas
vienen del marcador de la 6.25 y se vuelven a medir al cerrar la 6.30 (sin
recolector cambian todos los números). Se actualiza con cada versión.

| Área | Fila | Hoy | Qué nos hace mejores | Versión | Prueba |
|---|---|---|---|---|---|
| Memoria | Liberación y pausas | Pierde: recolector, pausas de hasta 53 ms (84 ms con 4 hilos) | 0 pausas, liberación determinista | 6.30 | — |
| Memoria | Revisor de préstamos | Pierde: 70 de 122 casos abiertos; 2.016 errores en la stdlib | 0 huecos y 0 errores; errores que dicen qué escribir y `cforge migrar` lo escribe; vidas por nombre en vez de `'a` | 6.30 | — |
| Memoria | Destructores | Pierde: `destruir()` solo en variables | `destruir()` en todo valor dueño (campos, elementos), como `Drop` | 6.30 | — |
| Memoria | Comprobación al ejecutar | Pierde: no hay (Rust tiene Miri) | `--verificar-memoria` dentro de `cforge test`; medir su costo contra Miri | 6.30 | — |
| Memoria | Globales | Pierde: sin control | Deducidas en la 6.30; `celda` o `protegido` en la 7.0, sin el `unsafe` de `static mut` | 6.30 · 7.0 | — |
| Concurrencia | Carreras al compilar | Pierde: 87 % (21 de 24); pruebas solo en Linux | 100 %, con mensajes que dicen dónde se creó y dónde se cruzó el dato; pruebas en 5 plataformas; campaña nocturna que bloquea publicar | 6.30 | — |
| Concurrencia | Atómicos | Pierde: no hay | `atomico<T>` con el orden más seguro por defecto | 6.34 | — |
| Concurrencia | Async | Pierde: un hilo por tarea | Máquinas de estado, sin `Pin`, planificador en la stdlib; 100.000 tareas con menos memoria y tiempo que tokio (por medir) | 6.34 · 6.35 | — |
| Concurrencia | Compartir entre hilos | Gana en facilidad: `protegido` y `congelar` en vez de `Arc<Mutex<T>>` | Mantener | — | — |
| Lenguaje | Tipos | Pierde: graduales | Firmas obligatorias e inferencia completa dentro de funciones: se escribe menos que en Rust | 6.30 · 7.0 | — |
| Lenguaje | Decimales | Empata: 0,50–0,84 ulp | CORE-MATH: 0,5 ulp garantizado en todas las funciones (Rust depende de la libm del sistema) | 6.33 | — |
| Lenguaje | Genéricos | Pierde: sin comprobar | Restricciones, const y `comptime`; el error dice qué restricción falta en una línea | 6.33 | — |
| Lenguaje | Traits | Pierde: interfaces sin métodos por defecto ni tipos asociados | Todo eso, despacho estático por defecto y una regla de coherencia que cabe en el error | 6.33 | — |
| Lenguaje | Patrones y tuplas | Pierde: sin guardas, rangos, listas ni tuplas | Todo eso y `sea … sino`; el error escribe el caso que falta | 6.33 | — |
| Lenguaje | Operadores | Pierde: no hay sobrecarga | Por interfaces (`Sumable`…) | 6.33 | — |
| Lenguaje | Macros y derivar | Pierde: no hay | Macros higiénicas en C-Forge normal sobre `comptime`, sin segundo lenguaje ni paquete aparte | 6.34 | — |
| Lenguaje | Módulos y visibilidad | Pierde: todo público | `publico`, `paquete`, `privado` | 6.33 · 7.0 | — |
| Lenguaje | Reflexión al compilar | Empata: ninguno la tiene | `campos_de(T)`: Rust no la tiene | 6.34 | — |
| Lenguaje | Ediciones y estabilidad | Pierde | Ediciones desde la 7.0, promesa de estabilidad y prueba sobre todo el código público antes de cada versión | 7.0 | — |
| Lenguaje | Especificación | Pierde: informal | Formal, con cada regla enlazada a sus pruebas | 7.0 | — |
| Lenguaje | Bilingüe, enteros sin desborde, dos modelos de errores, valores por defecto, textos por caracteres, `comptime` | Gana | Mantener | — | — |
| Rendimiento | Armar JSON (mapas y JSON dentro del lenguaje) | Empata: 408 ms contra 375–451 de serde | Menos de 1,0× | 6.35 | `benchmarks/comparativa/json` (empate, no ganada) |
| Rendimiento | Leer archivos JSON (twitter, citm, canada) | Pierde: entre 2,6× y 212× más lento que `serde_json` (medido por el equipo de bibliotecas; falta traer el benchmark a este repositorio) | Menos de 1,0× de `serde_json` | 6.35 | — |
| Rendimiento | Cierres | Pierde: 1,6× de Rust | Menos de 1,0× | 6.35 | — |
| Rendimiento | Vistas de texto | Pierde: 2,5× (3,8× con español) | Menos de 1,0×, también con texto en español | 6.35 | — |
| Rendimiento | Objetos | Pierde: 2,7× de C++ | Menos de 1,0× de Rust | 6.35 | — |
| Rendimiento | Optimizador, SIMD, asignadores, PGO | Pierde: sin optimizador global | IR SSA propia, autovectorización, arenas y `--perfil-guiado` integrado | 6.35 | — |
| Rendimiento | Tiempo de compilación y tamaño | Gana según el plan (unas 3× en compilar y unas 8× en tamaño); se vuelve a medir contra `rustc` al cerrar la 6.30 | Mantener después del optimizador | — | — |
| Errores | Notas secundarias y arreglos | Pierde | «declarado aquí», «prestado aquí», arreglo aplicable con `cforge revisar --arreglar`; errores en el idioma del programa; `--explicar-simple` | 6.30 · 6.31 | — |
| Errores | Compilación incremental | Pierde: no hay | Por función, en build y LSP: menos de 100 ms por cambio | 6.31 | — |
| Herramientas | Workspaces, features, perfiles | Pierde | Igualar y caché incremental | 6.31 | — |
| Herramientas | Resto de Cargo | Pierde: Git fuera de GitHub, `[patch]`, vendor, search, yank, scripts, bench, doctests | Todo eso; scripts de compilación con permisos declarados; `cforge bench` con estadística incluida | 6.32 | — |
| Herramientas | Documentación por paquete, linter, LSP, profiler | Pierde | pkg.c-forge.org; linter por categorías con arreglo automático; acciones de código; profiler en todas las plataformas | 6.32 | — |
| Herramientas | Cobertura, auditar, licencias, sin-usar, firma Ed25519, terminal bilingüe | Gana | Mantener | — | — |
| Plataformas | Sin sistema operativo | Pierde: no hay | Tres capas, E0050, QEMU en el CI, Pi Pico 2; compilar para cualquier destino sin instalar nada | 6.36 | — |
| Plataformas | 32 bits, FreeBSD, móviles, RISC-V turbo | Pierde | Todos, con CI; APK firmado y app de iOS desde `cforge` | 6.36 | — |
| Plataformas | WebAssembly | Pierde: sin hilos ni `extern` | Hilos, `extern` y menos de 1,0× de Rust wasm | 6.36 | — |
| Plataformas | Callbacks de C | Pierde: solo x86-64 | ARM64 y RISC-V | 6.36 | — |
| Seguridad del proyecto | Tiempo constante | Empata: medido con dudect en 6 plataformas | Comprobado por tipo, no solo por medición | continuo | — |
| Seguridad del proyecto | Auditoría externa, avisos, firma de binarios | Pierde | Alcance listo para pedir presupuestos; base de avisos que lee `cforge auditar`; Authenticode y notarización | continuo | — |
| Seguridad del proyecto | Semilla honesta | Empata | Diverse double-compiling (Rust no lo hace) | continuo | — |
| Ecosistema | Paquetes, libro, propuestas públicas, colores del código | Pierde | Paquetes oficiales en el registro; libro ES/EN; proceso de propuestas; gramáticas TextMate y tree-sitter | 7.0 | — |
| Ecosistema | Años de uso, comunidad, adopción | Pierde | No se programa: no se marca hasta que los números lo digan | — | — |

### Marcador de la 6.25.0

Categoría por categoría, con lo medido en esta versión (la salida real está en `docs/avance/6.25.0.md`). ✅ mejor que C++ y Rust · 🟰 igual · 🟡 parcial · ❌ falta.

| Categoría | ✅ | 🟰 | 🟡 | ❌ | Lo que cambió en la 6.25 y lo que falta |
|---|---:|---:|---:|---:|---|
| 1. Lenguaje | 6 | 5 | 7 | 2 | Textos por caracteres y matemática a ≤ 0,84 ulp (🟰). Faltan sobrecarga de operadores y macros. |
| 2. Memoria y seguridad | 0 | 3 | 2 | 2 | Sin carreras de datos, 87 % al compilar. Pausas del recolector medidas (hasta 53 ms con 1 M de objetos vivos); sin modo sin GC ni atómicos. |
| 3. Rendimiento | 2 | 2 | 4 | 0 | Armar JSON dentro del lenguaje empata con Rust (408 ms contra 375–451); **leer archivos JSON estándar, no: entre 2,6× y 212× más lento que `serde_json`** (corrección del 24-12-2026). Objetos 2,7× más lentos que C++ y cierres 1,6× más lentos que Rust (quedan para la 6.26.0). Compila 3,4–3,8× más rápido que `g++ -O0` y `rustc`. |
| 4. Plataformas | 1 | 1 | 4 | 2 | 6 plataformas en CI. WASM sin cambios en la 6.25. |
| 5. Interoperabilidad | 2 | 2 | 2 | 0 | Structs anidados y arreglos en todas las ABI. Callbacks solo en x86-64. `--lib` con varios hilos si no hay estado modificable. Puente de C++ y Rust también en Windows x64. |
| 6. Herramientas | 1 | 2 | 7 | 0 | Linter (10 reglas) y profiler (Linux x86-64) nuevos, los dos 🟡. Registro de paquetes vacío. |
| 7. Biblioteca estándar | 1 | 1 | 1 | 2 | Sin cambios, salvo Unicode en las funciones básicas. |
| 8. Mensajes de error | 2 | 0 | 0 | 0 | Sin cambios. |
| 9. Ecosistema | 0 | 0 | 2 | 2 | Política de compatibilidad escrita y aprobada; guías y plantillas para contribuir. 0 paquetes de terceros. |
| 10. Seguridad del proyecto | 2 | 0 | 2 | 1 | Atestaciones de Sigstore y SBOM, por estrenar con esta publicación. |
| **Total** | **17** | **16** | **31** | **11** | |

**Queda para la 6.26.0** (con los números de hoy; nada de esto se anuncia como hecho):

| Tema | Hoy (medido en la 6.25.0) | Qué falta |
|---|---|---|
| Objetos y métodos | 266 ms contra 97,5 ms de C++: 2,7× más lento (en la 6.24.2: 11,8×) | Que el modo turbo acepte llamadas a métodos |
| Cierres | 108 ms contra 68 ms de Rust: 1,6× más lento | Que el modo turbo acepte llamadas a cierres |
| WebAssembly | Listas y decimales en la máquina emulada; `mayusculas` de 300 KB: 2,4 ms contra 0,1 ms de JavaScript (ASCII), 3,2 contra 0,6 con tildes | Rehacer el backend; el cruce del texto (1,1 ms ida y vuelta) pone un piso |
| Matemática | 0,50–0,84 ulp con la adaptación de musl | CORE-MATH (0,5 ulp garantizado) |
| Normalización NFC | `unicode_nfc`, no automática | Decidir si comparar textos normaliza |
| Callbacks de C | Solo x86-64; en ARM64 (también Apple Silicon) y RISC-V, error claro al compilar | Guardar la pila del lenguaje por hilo en cada llamada a C |
| Punteros de C entre hilos | Al compilar, cuando el puntero está en una variable | Un tipo puntero propio al ejecutar |
| Profiler | Solo Linux x86-64 | macOS, Windows y ARM64 |
| Paquetes en el registro | 2 de ejemplo listos, sin publicar | Firmarlos con una clave de publicador |
| Carreras al compilar | 87 % (21 de 24) | Los 3 casos que llegan por parámetros |

### 1. Lenguaje

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Tipos estáticos | 🟡 | Tipado gradual con inferencia local. **6.24:** los parámetros y resultados anotados también se comprueban al ejecutar (`tests/cfv/67_lo_que_escribes.cfv`: `el parámetro t espera texto y recibe numero`), un tipo que no existe es un error (`tipo desconocido: entro`) y `x: Clase` es un tipo. Sigue siendo gradual: sin anotación, dinámico; `nulo` cabe en casi todo tipo anotado; `lista<u8>` no comprueba los elementos. | grande | alto |
| Enteros de tamaño fijo (`u8`, `i32`…) | ✅ (6.24) | `sea x: u8 = 300` → `300 no cabe en u8 (de 0 a 255)` al compilar; `x = x + 10` con 250 → `desbordamiento: 260 no cabe en u8` con línea; `envolver`, `saturar`, `cabe` (`tests/cfv/67`, `tests/tipos/error_40`). Mejor que C++ (UB o da la vuelta) y que Rust en release (da la vuelta): aquí siempre es error, y los intermedios no desbordan. Costo: una comprobación al guardar; sin medir contra `u8` de Rust. | — | — |
| Enteros sin desborde | ✅ | Sin tipo de tamaño fijo, `9223372036854775807 + 1` → `9223372036854775808` (pasa solo a entero grande). En C++ es UB y en Rust hace panic o da la vuelta. Con tipo fijo, error (fila anterior). | — | — |
| Genéricos | 🟡 | `funcion maximo(comptime T, a: T, b: T)` se comprueba en cada llamada: `maximo(entero, "a", 9)` → `error de tipos: el argumento 2 de maximo espera entero`. `clase Caja<T>` compila, pero T no se comprueba. No hay restricciones del tipo `T: Ord`. | mediano | alto |
| Traits e interfaces | 🟡 (6.24) | `interfaz` se exige: `la clase Circulo implementa Forma pero le falta el método escalar (1 parámetro)` (`tests/tipos/error_37`, `error_38`). Falta frente a Rust: métodos por defecto en la interfaz, interfaces como restricción de genéricos (`T: Forma`) e implementar una interfaz para un tipo ajeno. | mediano | alto |
| Herencia | 🟰 (C++) | `clase B extends A` hereda `f()` (imprime `1`). Rust no tiene herencia. | — | — |
| Sobrecarga de operadores | ❌ | Un método `sumar` / `operador_mas` en una clase no cambia `+`: `se esperaba un número: valor de tipo mapa`. C++ y Rust la tienen. | chico | medio |
| Sobrecarga de funciones | 🟡 | `función definida dos veces: f`. C++ la tiene; Rust no. | — | bajo |
| Macros | ❌ | `macro doble(x)` → `variable desconocida macro`. Rust tiene macros higiénicas y derive; C++ tiene el preprocesador. `comptime` cubre una parte. | mediano | medio |
| Metaprogramación / comptime | ✅ | `comptime(expr)` y `comptime { }` ejecutan cualquier código del lenguaje al compilar (SPEC §3.3b). Es más general que `constexpr` y `const fn`, al nivel de Zig. No hay reflexión ni `derive` (Rust: serde). | mediano | medio |
| Pattern matching | 🟡 | `coincidir` con variantes, valores y `_`, y exhaustivo en `enum` (SPEC §3.5). **No tiene** guardas, patrones de lista, rangos ni desestructurar en `sea`. Tampoco hay tuplas. | mediano | medio |
| async | 🟡 | `async`/`await` funciona (prueba: `1`), pero cada tarea es un hilo del sistema (SPEC §9.2): no hay máquina de estados (Rust) ni corrutinas (C++20). Para miles de conexiones pesa más; sin medir. *Go:* goroutines baratas integradas, algo que les falta a C++ y Rust. | grande | medio |
| Manejo de errores | ✅ | `Ok`/`Error`, `?` y `coincidir` (como Rust) **y** `intentar`/`capturar`/`finalmente` (como C++/Java), los dos en el mismo lenguaje. **6.24:** `finalmente` corre también con `retornar`, `romper` y `continuar` (antes se saltaba: era un fallo silencioso). | — | — |
| Módulos | 🟡 (6.25) | `importar "json" como js` y `js.json_parsear(…)` funcionan (`tests/cfv/75_importar_como.cfv`), pero es un alias para llamar: los nombres del módulo siguen en el espacio global. `privado` se exige (`tests/tipos/error_39`). Falta frente a Rust: módulos con nombres privados entre sí. | mediano | medio |
| Destructores (RAII) | ✅ (6.24) | `destruir` corre al salir del bloque, en orden inverso, con `retornar`, `romper`, `continuar` y errores, una vez por objeto; `mover(x)` y `retornar x` entregan (`tests/cfv/67`, en x86-64, ARM64, RISC-V y WASM). Diferencia con C++/Rust: solo las variables `sea x = Clase(…)` / `x: Clase` son dueñas (no los campos ni los elementos de una lista), y un objeto compartido sin `mover` se destruye igual (no hay borrow checker que lo impida). | — | — |
| Textos Unicode | 🟰 (6.25) | `longitud("ñandú")` → `5` y `"año"[1]` → `ñ`: longitud, índice, `para`, `subtexto` y `texto_indice` cuentan caracteres (`tests/cfv/73_textos_caracteres.cfv`). Costo medido con 205 000 caracteres: 10 ms con ASCII y 12–15 ms con tildes, contra 6–7 ms por bytes. Igual que Rust (`chars()`), no mejor: un carácter es un punto de código, no un grafema; NFC no es automático; `mayusculas` solo cambia ASCII (límite `textos-caracteres`). | mediano | medio |
| Palabras clave en español e inglés | ✅ | SPEC §2. Ningún otro lenguaje de sistemas lo tiene. | — | medio |
| Argumentos que faltan | 🟰 (6.25) | `f(1)` con `funcion f(a, b)` es un error al compilar (`faltan argumentos: f espera 2 y recibe 1`), salvo que el parámetro declare `= valor`, también en métodos y constructores (`tests/cfv/71_metodos_defecto.cfv`). `make argumentos-check`: 11 900 funciones y 13 000 llamadas de ejemplos, documentos, recetas y pruebas, 0 con argumentos de menos. | — | — |
| Campos sin declarar | 🟰 (6.25) | Leer o escribir un campo que la clase no declara es un error; `claves(objeto)` no muestra los privados. | — | — |
| Precisión de la matemática | 🟰 (6.25) | 5 000 entradas por función contra el resultado correctamente redondeado: `exp` 99,9 % exactas y 0,50 ulp de error máximo (antes 1,0 % y 711 ulp), `ln` 100 % · 0,50, `sin` 97,0 % · 0,71, `cos` 96,8 % · 0,70, `tan` 96,2 % · 0,69, `atan` 98,8 % · 0,69, `potencia` 99,9 % · 0,50; C (glibc) y Rust: 99,7–100 % · 0,50–0,53 (`tests/cfv/72_matematica.cfv`, adaptado de musl). Queda 0,2 ulp por detrás en las trigonométricas; CORE-MATH (0,5 ulp garantizado) no está. | mediano | medio |

### 2. Memoria y seguridad

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Seguridad de memoria | ✅ vs C++ · 🟰 vs Rust | Índices comprobados (`l[5]` → `índice de lista inválido`), `*T` nunca nulo y `?T` comprobado (SPEC §3.3), sin UB. | — | — |
| GC frente a ownership | 🟡 | Recolector mark-sweep generacional (`runtime/mem.cfv`). Con hilos detiene a todos (límite `recolector-hilos`). **Pausas medidas (6.25, `benchmarks/10_pausas_recolector.cfv`):** 3 000 000 de objetos de vida corta, 6,8 ms detenido en total (máxima 3,5 ms); 1 000 000 de objetos vivos, pausa máxima 46–53 ms; con 4 hilos, 74–84 ms. Rust y C++ no tienen pausas: para tiempo real esto sigue siendo una brecha. | grande | alto |
| Modo sin GC | ❌ | Solo el dialecto nativo interno (`__reservar`) va sin recolector; un programa de usuario no puede. Esto cierra la puerta a kernels, tiempo real y microcontroladores. | grande | alto |
| `unsafe` | 🟰 | `inseguro { }` con punteros verificados (SPEC §3.3 y §13). | — | — |
| Carreras de datos | ✅ vs C++ · 🟡 vs Rust (6.25) | Sin carreras de datos, **comprobado al ejecutar** (y al compilar cuando se puede). A otro hilo solo cruza un dato congelado en profundidad (`congelar`), copiado (canales, capturas de la tarea) o dentro de `protegido`; lo demás es un error con la línea de la tarea y la línea donde se creó el dato. Los alias, los cierres guardados en variables y los métodos que modifican `esto` se rechazan al compilar (`tests/tipos/error_59` a `61`; `tests/cfv/69_hilos_compartidos.cfv`; Fuzz Lab con el motor `hilos`). **6.25:** de los 24 casos prohibidos que genera Fuzz Lab, 21 se rechazan al compilar (87 %; antes 37 %) y 3 al ejecutar (`make carreras-check`). Un puntero de C no pasa a una tarea ni a un canal sin `c_compartido(p)` (al compilar; `tests/tipos/error_70` a `72`). Diferencia con Rust: Rust lo garantiza todo al compilar con `Send`/`Sync`; aquí una parte se descubre al ejecutar, así que el error puede aparecer recién cuando esa línea corre. Fuera de la garantía: un puntero de C guardado dentro de una lista o un mapa, y lo que haga una función `extern`. | — | — |
| Paralelismo real | 🟰 (6.25) | Los hilos usan todos los núcleos otra vez. 2 núcleos, mediana de 7: 4 tareas de cálculo puro, 44,9 ms (Rust 44,0: empate; C++ 68,3); 10 000 tareas cortas, 160 ms (C++ 250, Rust 431 con hilos del sistema; la 6.24.1 hacía 140: perdemos un 14 % por comprobar y copiar las capturas). Límite: una biblioteca `--lib` llamada desde varios hilos atiende de a uno. Sin medir: más de 2 núcleos. | — | — |
| Atómicos | ❌ | No hay atómicos para el usuario (no aparece `atomic`/`atomico` en `stdlib/` fuera de los shaders); solo `protegido`, canales y mutex. | chico | medio |

### 3. Rendimiento

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Código entero y numérico (turbo) | 🟰 | `benchmarks/nativo_vs/README.md` (6.21): fib 61 ms (Rust 87), primos 107 (105), adler 52 (64), bucle_suma 329 (392), ordenar 13 (16). `docs/fuzz/6.23.0.md`: ordenar_200k 3 ms (Rust 2). | — | — |
| Código dinámico (mapas, JSON, closures, objetos) | 🟡 (6.25, medido) | Mismo algoritmo, 2 núcleos: **Armar JSON** (mapas y JSON armados dentro del lenguaje, `benchmarks/comparativa/json`) 408 ms (Rust con serde 375–451: empate; antes 708). **Leer archivos JSON** estándar (twitter, citm, canada): entre 2,6× y 212× más lento que `serde_json`, medido por el equipo de bibliotecas el 24-12-2026 y todavía sin benchmark en este repositorio; el empate de arriba no dice nada de esto. **Objetos y métodos** 266 ms contra 97,5 de C++ (2,7×; antes 1 150 ms, 11,8×). **Cierres** 108 ms contra 68 de Rust (1,6×; antes 125). JSON queda a la par; objetos y cierres siguen por detrás y quedan para la 6.26.0 (falta que el modo turbo acepte llamadas a métodos y a cierres). | mediano | alto |
| Optimizador general | 🟡 | Registros solo en funciones turbo; inlining solo de funciones de un `retornar` (SPEC §3.2). No hay asignación de registros global, auto-vectorización ni pasadas tipo LLVM. | grande | alto |
| SIMD | 🟡 | Tipo `simd` explícito, solo de decimales, con SSE2/NEON (SPEC §3.6). No hay SIMD de enteros ni AVX, y en WASM es un bucle. | mediano | medio |
| LTO | 🟰 | Programa completo por diseño, y `--release` elimina el código que no se usa. | — | — |
| Tiempo de compilación | ✅ (6.25, medido) | El mismo proyecto generado en los tres lenguajes (2 000 funciones, 22 000 líneas, `benchmarks/tiempo_compilacion`), mejor de 3: `cforge build` 0,98 s y `--release` 1,5 s; `g++ -O0` 3,7 s y `-O2` 22,7 s; `rustc` sin optimizar 3,3 s y `opt-level=3` 25,1 s. 3,4–3,8× más rápido que los modos sin optimizar; contra los optimizados la comparación no es pareja (optimizan más y su código corre más rápido). Proyecto sintético de un archivo. | — | medio |
| Tamaño del binario | ✅ | Hola mundo estático: C-Forge `--release` **44 448 B** en la 6.24 (33 880 en la 6.23: la tabla de la pila de llamadas suma ~10 KB), C `gcc -O2 -static` 785 328 B, Rust `rustc -O` sin símbolos 342 512 B (dinámico con glibc). | — | medio |
| WASM | 🟡 | Enteros < 2× Rust wasm (6.22). Las listas, decimales y objetos siguen en la máquina emulada (no entró en la 6.25). Medido en la 6.25 con 300 KB de texto: `mayusculas` 3,2 ms contra 0,6 de JavaScript con tildes (5×) y 2,4 contra 0,1 con ASCII (24–34× aquí, 13× en CI); solo cruzar el texto de ida y vuelta cuesta 1,1 ms, así que 2× con ASCII no es alcanzable mientras el texto se copie. | grande | medio |

### 4. Plataformas

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Linux, macOS y Windows (x64 y ARM64) | 🟰 | Las 20 comprobaciones de CI del PR #202: Linux x64 y ARM64, macOS Intel y Apple Silicon, Windows x64 y ARM64. | — | — |
| Compilación cruzada | ✅ | `--target` con 11 destinos sin ensamblador ni enlazador externos (`cforge --help`); Stage 2 = Stage 3 byte por byte entre plataformas. C++ y Rust necesitan toolchain y linker de cada destino (*Zig* también lo logra). | — | alto |
| RISC-V 64 | 🟡 | Solo con qemu en CI y sin modo turbo (SPEC §12.2). | mediano | bajo |
| WASM | 🟡 | Sin hilos ni extern de C; `bindgen wasm:` es experimental (límite `webassembly`). Sin cambios en la 6.25. | mediano | medio |
| Android | 🟡 | Ejecutables de consola sin APK (SPEC §12.2) y **sin prueba en CI** (no aparece en `.github/workflows/`). | mediano | medio |
| iOS | 🟡 | Bibliotecas `.a` probadas en el simulador; no se generan apps completas. | mediano | medio |
| 32 bits (x86, ARMv7), FreeBSD | ❌ | No están en `--target`. | grande | bajo |
| Embebidos y kernels (sin sistema operativo) | ❌ | No hay destino freestanding ni modo sin GC (punto 2). C++ y Rust (`no_std`) sí. | grande | medio |

### 5. Interoperabilidad

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| C | 🟰 | Structs por valor (también anidados y con arreglos, 6.25), variádicas y `float` en 4 ABIs (`tests/ffi`, CI en 6 plataformas). `bindgen` desde `.h`. **6.25:** en Linux las tareas de un programa con `extern` son hilos de `pthread_create` (antes `malloc` desde 4 tareas rompía el programa en 5 de 5 corridas); las bibliotecas `--lib` sin estado modificable atienden varios hilos a la vez (2 hilos: 896 → 452 ms). | — | — |
| Callbacks (C llama a C-Forge) | 🟡 (6.25) | `c_callback(f)`: `qsort` de libc con una función de C-Forge, desde el hilo principal y desde 4 tareas, 60 corridas sin fallas (`tests/ffi/callback.cfv`). **Solo x86-64** (Linux, macOS Intel, Windows x64): en ARM64 (Apple Silicon incluido) y RISC-V es un error al compilar. Hasta 4 enteros o punteros; sin decimales ni cierres. | mediano | alto |
| Structs anidados, arreglos y uniones por valor | 🟡 (6.25) | Anidados y arreglos `tipo[n]` por valor: 10 structs nuevos en System V, AAPCS64 y RISC-V (`tests/ffi`), Windows x64 y macOS en CI. Faltan las uniones y sigue el tope de 64 bytes (límite `ffi-structs-forma`). | chico | medio |
| C++ y Rust | ✅ | `cforge bindgen` genera el puente solo: clases, plantillas y genéricos instanciados, map, optional, unique_ptr, HashMap y Option (`tests/interop`). Rust↔C++ necesita `cxx`/`bindgen` a mano. | — | alto |
| Java, C#, Go, Zig, Lua, npm, Objective-C | ✅ | `tests/interop/prueba.sh` y la demo `herramientas/videos/interop/` (CI en Apple Silicon). Ni C++ ni Rust traen esto. | — | medio |
| Puente C++/Rust en Windows | 🟰 (6.25) | `cforge bindgen` con clang++ y cargo en Windows x64, con las mismas pruebas que en Linux y macOS (`tests/interop`, paso "Interoperabilidad con C#, C++ y Rust (Windows x64)" del CI). Necesita el `sh` de Git para Windows en el PATH. Windows ARM64: sin probar. | — | — |

### 6. Herramientas

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Gestor de paquetes | 🟡 | `cforge add/install` desde GitHub y registro firmado Ed25519 (`cforge pkg`), pero `registry/index.json` tiene `"packages": {}` (0 paquetes; desde la 6.25 hay 2 paquetes de ejemplo listos en `registry/ejemplos/` y la guía `docs/guias/publicar-paquete.md`, sin firmar ni publicar). Mejor que C++ (no trae uno estándar), muy lejos de Cargo. | mediano | alto |
| Formateador | 🟰 | `cforge fmt [--check]`, probado por Fuzz Lab (3288 pruebas de formato en la auditoría). | — | — |
| Linter | 🟡 (6.25) | `cforge lint` (`cforge revisar`): 10 rules in Spanish and English, 4 with automatic fixes. On the 516 files of `stdlib/` and `ejemplos/`: 103 warnings in 3 s. Far from clippy (700+ rules, type-aware): token-based, no types or cross-file analysis, no configuration or LSP. | medium | medium |
| Depurador | 🟡 | `cforge build -g` (DWARF) y `cforge depurar` con gdb/lldb y scripts para mostrar valores (SPEC §12.1). Con `-g` no se usa turbo. | — | — |
| Profiler | 🟡 (6.25) | `cforge profile` (`cforge perfilar`): self and total CPU time per function and approximate memory, by sampling, no measurable cost. Linux x86-64 only; one sample every 1 to 4 ms; no flame graph. *Go:* built-in `pprof` on every platform. | medium | medium |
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
| Unicode en las funciones básicas | 🟰 (6.25) | Ver punto 1: textos por caracteres. | chico | medio |

### 8. Mensajes de error

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Al compilar | ✅ (6.24) | `c_variable.cfv:3:13: variable desconocida totl`, la línea de código, `^^^^` y `¿quisiste decir «total»?` (`tests/errores/`, en CI en Linux, macOS y Windows). Al nivel de Rust en lo básico; le faltan las notas secundarias ("declarada aquí") y los arreglos automáticos de rustc. Los errores de carreras de datos aún van sin columna. | chico | medio |
| En ejecución | ✅ (6.24) | Archivo, línea, función y pila de llamadas en todos los ejecutables, sin costo hasta que hay un error (`tests/errores/division.esperado`); mensajes con los datos (`índice 7 fuera de rango: la lista tiene 2 elementos`); un fallo dentro de C dice desde qué línea de C-Forge se llamó (`tests/ffi/fallo.cfv`), probado en runners reales de Linux, macOS, Windows x64 y Windows ARM64 (`tests/ffi/fallo_windows.cfv`); en inglés si el programa está en inglés. Rust necesita `RUST_BACKTRACE=1` y símbolos; C++ no lo trae. Límite: sin pila en WASM. | — | — |

### 9. Ecosistema

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Paquetes de terceros | ❌ | 0 en el registro. crates.io y vcpkg/conan tienen miles. | grande | alto |
| Comunidad y adopción | ❌ | GitHub (API, hoy): 0 estrellas, 0 forks, 1 contribuidor y 996 commits desde el 20 de julio de 2026. | grande | alto |
| Documentación y tutoriales | 🟡 | SPEC, sitio y guía; la documentación completa está solo en español (límite `docs-ingles`). No hay libro ni curso como "The Rust Book". | mediano | alto |
| Estabilidad del lenguaje | 🟡 (6.25) | `docs/COMPATIBILIDAD.md` escribe qué puede romper cada tipo de versión y cómo se avisa (aprobada con la 6.25). Sin ediciones como Rust. La 6.25 misma rompe programas (textos por caracteres, reglas estrictas): trae tabla de migración. | chico | alto |

### 10. Seguridad del proyecto

| Tema | Estado | Evidencia | Esfuerzo | Impacto |
|---|---|---|---|---|
| Fuzzing | ✅ | Fuzz Lab de 30 min obligatorio antes de publicar (`release.yml`), uno nocturno de 3 h (`fuzz-nocturno.yml`) y fuzz smoke en cada cambio (`security.yml`). Auditoría de 6.23.0: 262 rondas, 0 fallas. | — | alto |
| Builds reproducibles | ✅ | Stage 2 = Stage 3 byte por byte, y el resultado es idéntico al compilado en otras plataformas (`macos-nativo.yml`, capability `self-hosted-core`). | — | alto |
| Firmas de los binarios publicados | 🟡 (6.25) | `release.yml` firma cada binario con una atestación de procedencia de Sigstore (`gh attestation verify`) y publica un SBOM en SPDX 2.3 (`herramientas/sbom/sbom.cfv`), además de `SHA256SUMS`. Se estrena con la publicación de la 6.25. Sigue faltando Developer ID y notarización en macOS y Authenticode en Windows. | chico | alto |
| Cadena de suministro | 🟡 | Sin dependencias externas (100 % C-Forge desde una semilla binaria). Falta demostrar que la semilla es honesta (diverse double-compiling). | mediano | medio |
| Auditoría externa | ❌ | Límite `auditoria`. | grande | alto |

### Top 10 de prioridades (impacto ÷ esfuerzo)

| # | Prioridad | Esfuerzo | Impacto |
|---|---|---|---|
| 1 | ~~Errores en ejecución con archivo, línea y traza.~~ ✅ 6.24 | — | — |
| 2 | ~~Política de compatibilidad escrita y `SECURITY.md` al día.~~ ✅ 6.25 | chico | alto |
| 3 | ~~Firmar los binarios publicados (atestación de Sigstore + SBOM)~~ 🟡 6.25; después, Authenticode y notarización. | chico | alto |
| 4 | ~~Medir el código dinámico contra Rust y C++.~~ ✅ 6.25: armar JSON empata (leer archivos JSON, no: ver §3); objetos 2,7× C++ y cierres 1,6× Rust. Siguiente: turbo para métodos y cierres. | chico | alto |
| 5 | ~~Errores de compilación con columna, marcador `^` y "¿quisiste decir…?".~~ ✅ 6.24 | — | — |
| 6 | ~~Exigir `interfaz` y `privado`.~~ ✅ 6.24 | — | — |
| 7 | ~~`importar "x" como y`.~~ 🟡 6.25 (alias; faltan nombres privados por módulo) | mediano | alto |
| 8 | ~~Callbacks de C.~~ 🟡 6.25 (x86-64); falta ARM64. | mediano | alto |
| 9 | ~~RAII (`destruir`) en `cforge`.~~ ✅ 6.24 | — | — |
| 10 | ~~Exigir los enteros de tamaño fijo (`u8`…`i64`).~~ ✅ 6.24 | — | — |

Quedan del top 10: 2 (compatibilidad), 3 (firmas), 4 (medir lo dinámico),
7 (`importar … como`) y 8 (callbacks de C). Nuevos, encontrados en la 6.24:
textos por caracteres en vez de bytes, argumentos que faltan sin valor por
defecto, campos sin declarar y la precisión de las funciones matemáticas.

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

The official map and scoreboard of what C-Forge is missing. Original
analysis of 6.23.0 on **December 9, 2026**; **updated with 6.24.0** (rows
that changed say "6.24"). Go, Zig, Swift, Java and C# are
mentioned only where they have something both C++ and Rust lack.

**Legend.** ✅ better than C++ and Rust · 🟰 same · 🟡 partial · ❌ missing.
**Effort:** small (days), medium (weeks), large (months).
**Impact:** how much it brings us closer to beating C++ and Rust (high, medium or low).

**About the evidence.** "Test" means a 1–3 line program I ran with `cforge`
6.23.0 on Linux x86-64; I record the real output. Anything I did not measure
says **not measured**.

### Scoreboard against Rust ("Beat Rust at everything" plan, December 24, 2026)

Vemoris's decision: on every row where C-Forge loses to or ties with Rust,
it must come to win. **A row counts as won only with evidence:** a test in
the repository and a number measured against Rust (`--release`) on the 6 CI
platforms. The "Evidence" column stays empty until that exists; nothing is
announced without it. If a goal cannot be met, that is said with numbers and
an alternative is proposed.

**Today: 43 rows — 4 won, 5 tied and 34 lost.** The won rows come from the
6.25 scoreboard and are measured again when 6.30 closes (without a collector
every number changes). Updated with every release.

| Area | Row | Today | What makes us better | Release | Evidence |
|---|---|---|---|---|---|
| Memory | Freeing and pauses | Loses: collector, pauses up to 53 ms (84 ms with 4 threads) | 0 pauses, deterministic freeing | 6.30 | — |
| Memory | Borrow checker | Loses: 70 of 122 cases open; 2,016 stdlib errors | 0 holes and 0 errors; errors that say what to write and `cforge migrar` writes it; named lifetimes instead of `'a` | 6.30 | — |
| Memory | Destructors | Loses: `destruir()` only on variables | `destruir()` on every owned value (fields, elements), like `Drop` | 6.30 | — |
| Memory | Run-time checking | Loses: none (Rust has Miri) | `--verify-memory` inside `cforge test`; cost measured against Miri | 6.30 | — |
| Memory | Globals | Loses: unchecked | Inferred in 6.30; `celda` or `protegido` in 7.0, without the `unsafe` of `static mut` | 6.30 · 7.0 | — |
| Concurrency | Races at compile time | Loses: 87 % (21 of 24); tests only on Linux | 100 %, with messages saying where the data was created and where it crossed; tests on 5 platforms; nightly campaign blocking releases | 6.30 | — |
| Concurrency | Atomics | Loses: none | `atomic<T>` with the safest ordering by default | 6.34 | — |
| Concurrency | Async | Loses: one thread per task | State machines, no `Pin`, scheduler in the stdlib; 100,000 tasks with less memory and time than tokio (to be measured) | 6.34 · 6.35 | — |
| Concurrency | Sharing across threads | Wins on ease: `protegido` and `congelar` instead of `Arc<Mutex<T>>` | Keep | — | — |
| Language | Types | Loses: gradual | Mandatory signatures and full inference inside functions: less to write than Rust | 6.30 · 7.0 | — |
| Language | Floats | Ties: 0.50–0.84 ulp | CORE-MATH: 0.5 ulp guaranteed in every function (Rust depends on the system libm) | 6.33 | — |
| Language | Generics | Loses: unchecked | Bounds, const and `comptime`; the error names the missing bound in one line | 6.33 | — |
| Language | Traits | Loses: interfaces without default methods or associated types | All of that, static dispatch by default and a coherence rule that fits in the error | 6.33 | — |
| Language | Patterns and tuples | Loses: no guards, ranges, lists or tuples | All of that and `let … else`; the error writes the missing case | 6.33 | — |
| Language | Operators | Loses: no overloading | Through interfaces (`Sumable`…) | 6.33 | — |
| Language | Macros and derive | Loses: none | Hygienic macros in plain C-Forge over `comptime`, no second language or separate package | 6.34 | — |
| Language | Modules and visibility | Loses: everything public | `public`, `package`, `private` | 6.33 · 7.0 | — |
| Language | Compile-time reflection | Ties: neither has it | `campos_de(T)`: Rust has none | 6.34 | — |
| Language | Editions and stability | Loses | Editions from 7.0, stability promise and a test over all public code before each release | 7.0 | — |
| Language | Specification | Loses: informal | Formal, every rule linked to its tests | 7.0 | — |
| Language | Bilingual, overflow-free integers, two error models, default values, texts by character, `comptime` | Wins | Keep | — | — |
| Performance | Building JSON (maps and JSON inside the language) | Ties: 408 ms vs 375–451 for serde | Below 1.0× | 6.35 | `benchmarks/comparativa/json` (a tie, not a win) |
| Performance | Reading JSON files (twitter, citm, canada) | Loses: between 2.6× and 212× slower than `serde_json` (measured by the libraries team; the benchmark is not in this repository yet) | Below 1.0× of `serde_json` | 6.35 | — |
| Performance | Closures | Loses: 1.6× Rust | Below 1.0× | 6.35 | — |
| Performance | Text views | Loses: 2.5× (3.8× with Spanish) | Below 1.0×, also with Spanish text | 6.35 | — |
| Performance | Objects | Loses: 2.7× C++ | Below 1.0× Rust | 6.35 | — |
| Performance | Optimizer, SIMD, allocators, PGO | Loses: no global optimizer | Own SSA IR, autovectorization, arenas and built-in `--perfil-guiado` | 6.35 | — |
| Performance | Compile time and size | Wins according to the plan (about 3× on compile time, about 8× on size); measured again against `rustc` when 6.30 closes | Keep after the optimizer | — | — |
| Errors | Secondary notes and fixes | Loses | "declared here", "borrowed here", fix applied by `cforge revisar --arreglar`; errors in the program's language; `--explicar-simple` | 6.30 · 6.31 | — |
| Errors | Incremental compilation | Loses: none | Per function, in build and LSP: under 100 ms per change | 6.31 | — |
| Tooling | Workspaces, features, profiles | Loses | Match, plus incremental cache | 6.31 | — |
| Tooling | Rest of Cargo | Loses: Git outside GitHub, `[patch]`, vendor, search, yank, scripts, bench, doctests | All of that; build scripts with declared permissions; `cforge bench` with built-in statistics | 6.32 | — |
| Tooling | Per-package docs, linter, LSP, profiler | Loses | pkg.c-forge.org; linter categories with autofix; code actions; profiler on every platform | 6.32 | — |
| Tooling | Coverage, audit, licenses, unused, Ed25519 signing, bilingual terminal | Wins | Keep | — | — |
| Platforms | No operating system | Loses: none | Three layers, E0050, QEMU in CI, Pi Pico 2; build for any target with nothing to install | 6.36 | — |
| Platforms | 32-bit, FreeBSD, mobile, RISC-V turbo | Loses | All, with CI; signed APK and iOS app from `cforge` | 6.36 | — |
| Platforms | WebAssembly | Loses: no threads or `extern` | Threads, `extern` and below 1.0× Rust wasm | 6.36 | — |
| Platforms | C callbacks | Loses: x86-64 only | ARM64 and RISC-V | 6.36 | — |
| Project security | Constant time | Ties: measured with dudect on 6 platforms | Checked by type, not only by measurement | ongoing | — |
| Project security | External audit, advisories, binary signing | Loses | Scope ready for quotes; advisory database read by `cforge auditar`; Authenticode and notarization | ongoing | — |
| Project security | Trustworthy seed | Ties | Diverse double-compiling (Rust does not) | ongoing | — |
| Ecosystem | Packages, book, public proposals, syntax colors | Loses | Official packages in the registry; ES/EN book; proposal process; TextMate and tree-sitter grammars | 7.0 | — |
| Ecosystem | Years of use, community, adoption | Loses | Cannot be programmed: not marked until the numbers say so | — | — |

### 1. Language

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Static types | 🟡 | Gradual typing with local inference. **6.24:** annotated parameters and results are also checked at run time (`tests/cfv/67_lo_que_escribes.cfv`), a type that does not exist is an error (`tipo desconocido: entro`) and `x: Clase` is a type. Still gradual: unannotated means dynamic; `nulo` fits almost every annotated type; `lista<u8>` does not check its elements. | large | high |
| Fixed-size integers (`u8`, `i32`…) | ✅ (6.24) | `sea x: u8 = 300` → compile error `300 no cabe en u8 (de 0 a 255)`; `x = x + 10` at 250 → run-time `desbordamiento: 260 no cabe en u8` with its line; `envolver` (wrap), `saturar` (saturate), `cabe` (fits) (`tests/cfv/67`, `tests/tipos/error_40`). Better than C++ (UB or wraps) and than Rust in release (wraps): always an error here, and intermediates never overflow. Cost: one check per store; not measured against Rust `u8`. | — | — |
| Integers that never overflow | ✅ | Without a fixed-size type, `9223372036854775807 + 1` → `9223372036854775808` (becomes a big integer automatically). In C++ this is UB; in Rust it panics or wraps. With a fixed-size type it is an error (previous row). | — | — |
| Generics | 🟡 | `comptime T` functions are checked on every call: `maximo(entero, "a", 9)` → type error. `clase Caja<T>` compiles, but T is not checked. There are no bounds like `T: Ord`. | medium | high |
| Traits and interfaces | 🟡 (6.24) | `interfaz` is enforced: `la clase Circulo implementa Forma pero le falta el método escalar (1 parámetro)` (`tests/tipos/error_37`, `error_38`). Still missing vs Rust: default methods, interfaces as generic bounds (`T: Forma`) and implementing an interface for a foreign type. | medium | high |
| Inheritance | 🟰 (C++) | `clase B extends A` inherits `f()` (prints `1`). Rust has no inheritance. | — | — |
| Operator overloading | ❌ | A `sumar` / `operador_mas` method on a class does not change `+`: `se esperaba un número`. C++ and Rust have it. | small | medium |
| Function overloading | 🟡 | `función definida dos veces: f`. C++ has it; Rust does not. | — | low |
| Macros | ❌ | `macro doble(x)` → unknown variable. Rust has hygienic macros and derive; C++ has the preprocessor. `comptime` covers part of this. | medium | medium |
| Metaprogramming / comptime | ✅ | `comptime(expr)` and `comptime { }` run any code of the language at compile time (SPEC §3.3b). That is more general than `constexpr` and `const fn`, on par with Zig. There is no reflection or `derive` (Rust: serde). | medium | medium |
| Pattern matching | 🟡 | `coincidir` with variants, values and `_`, exhaustive on `enum`s (SPEC §3.5). It has **no** guards, list patterns, ranges or destructuring `sea` (`sea [a, b] = …` → error). There are no tuples either. | medium | medium |
| async | 🟡 | `async`/`await` works, but each task is an OS thread (SPEC §9.2): no state machines (Rust) or coroutines (C++20). That is heavier for thousands of connections; not measured. *Go:* cheap built-in goroutines, which both C++ and Rust lack. | large | medium |
| Error handling | ✅ | `Ok`/`Error`, `?` and `coincidir` (like Rust) **and** `intentar`/`capturar`/`finalmente` (like C++/Java), both in the same language. **6.24:** `finalmente` also runs on `retornar`, `romper` and `continuar` (it used to be skipped: a silent bug). | — | — |
| Modules | 🟡 (6.25) | `importar "json" como js` and `js.json_parsear(…)` work (`tests/cfv/75_importar_como.cfv`), but it is a call alias: the module's names stay in the global namespace. `privado` is enforced. Missing vs Rust: modules with names private from each other. | medium | medium |
| Destructors (RAII) | ✅ (6.24) | `destruir` runs on scope exit, in reverse order, on `retornar`, `romper`, `continuar` and errors, once per object; `mover(x)` and `retornar x` hand the object over (`tests/cfv/67`, on x86-64, ARM64, RISC-V and WASM). Difference from C++/Rust: only `sea x = Clase(…)` / `x: Clase` variables are owners (not fields or list elements), and an object shared without `mover` is still destroyed (no borrow checker prevents it). | — | — |
| Unicode text | 🟰 (6.25) | `longitud("ñandú")` → `5` and `"año"[1]` → `ñ`: length, index, `para`, `subtexto` and `texto_indice` count characters (`tests/cfv/73_textos_caracteres.cfv`). Measured cost on 205,000 characters: 10 ms with ASCII and 12–15 ms with accents, vs 6–7 ms by bytes. Same as Rust (`chars()`), not better: a character is a code point, not a grapheme; NFC is not automatic; `mayusculas` only changes ASCII. | medium | medium |
| Spanish and English keywords | ✅ | SPEC §2. No other systems language has this. | — | medium |
| Missing arguments | 🟰 (6.25) | `f(1)` with `funcion f(a, b)` is a compile error unless the parameter declares `= value`, also in methods and constructors. `make argumentos-check`: 11,900 functions and 13,000 calls in examples, docs, recipes and tests, 0 with missing arguments. | — | — |
| Undeclared fields | 🟰 (6.25) | Reading or writing a field the class does not declare is an error; `claves(objeto)` does not list private fields. | — | — |
| Math precision | 🟰 (6.25) | 5,000 inputs per function against the correctly rounded result: `exp` 99.9 % exact and 0.50 ulp max error (was 1.0 % and 711 ulp), `ln` 100 % · 0.50, `sin` 97.0 % · 0.71, `cos` 96.8 % · 0.70, `tan` 96.2 % · 0.69, `atan` 98.8 % · 0.69, `potencia` 99.9 % · 0.50; C (glibc) and Rust: 99.7–100 % · 0.50–0.53 (adapted from musl). Still 0.2 ulp behind on trigonometric functions; CORE-MATH (guaranteed 0.5 ulp) is not in. | medium | medium |

### 2. Memory and safety

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Memory safety | ✅ vs C++ · 🟰 vs Rust | Bounds-checked indexing (`l[5]` → error), `*T` never null and `?T` checked (SPEC §3.3), no UB. | — | — |
| GC vs ownership | 🟡 | Generational mark-sweep collector. With threads it stops all of them. **Measured pauses (6.25):** 3,000,000 short-lived objects, 6.8 ms stopped in total (max 3.5 ms); 1,000,000 live objects, max pause 46–53 ms; with 4 threads, 74–84 ms. Rust and C++ have no pauses: for real time this is still a gap. | large | high |
| GC-free mode | ❌ | Only the internal native dialect (`__reservar`) runs without a GC; user programs cannot. This rules out kernels, real-time and microcontrollers. | large | high |
| `unsafe` | 🟰 | `inseguro { }` with checked pointers. | — | — |
| Data races | ✅ vs C++ · 🟡 vs Rust (6.25) | No data races, **checked at run time** (and at compile time when possible). Only a deeply frozen value (`congelar`), a copy (channels, a task's captures) or a value inside `protegido` crosses to another thread; anything else is an error with the line of the task and the line where the value was created. Aliases, closures stored in variables and methods that modify `esto` are rejected at compile time (`tests/tipos/error_59` to `61`; `tests/cfv/69_hilos_compartidos.cfv`; Fuzz Lab with the `hilos` engine). Difference with Rust: Rust guarantees all of it at compile time with `Send`/`Sync`; here part of it is found at run time, so the error may only show up when that line runs. Outside the guarantee: C pointers (they cross as numbers) and whatever an `extern` function does. **6.25:** of the 24 forbidden cases Fuzz Lab generates, 21 are rejected at compile time (87 %; was 37 %) and 3 at run time (`make carreras-check`). A C pointer does not go to a task or a channel without `c_compartido(p)` (compile time). | — | — |
| Real parallelism | 🟰 (6.25) | Threads use every core again. 2 cores, median of 7: 4 compute tasks, 44.9 ms (Rust 44.0: a tie; C++ 68.3); 10,000 short tasks, 160 ms (C++ 250, Rust 431 with OS threads; 6.24.1 took 140: we lose 14 % to checking and copying captures). Limit: a `--lib` library called from several threads serves one at a time. Not measured: more than 2 cores. | — | — |
| Atomics | ❌ | No user-facing atomics; only `protegido`, channels and mutexes. | small | medium |

### 3. Performance

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Integer and numeric code (turbo) | 🟰 | `benchmarks/nativo_vs/README.md` (6.21): fib 61 ms (Rust 87), primes 107 (105), adler 52 (64), loop_sum 329 (392), sort 13 (16). `docs/fuzz/6.23.0.md`: sort_200k 3 ms (Rust 2). | — | — |
| Dynamic code (maps, JSON, closures, objects) | 🟡 (6.25, measured) | Same algorithm, 2 cores: **Building JSON** (maps and JSON built inside the language, `benchmarks/comparativa/json`) 408 ms (Rust with serde 375–451: tie; was 708). **Reading standard JSON files** (twitter, citm, canada): between 2.6× and 212× slower than `serde_json`, measured by the libraries team on 2026-12-24 and not yet a benchmark in this repository; the tie above says nothing about this. **Objects and methods** 266 ms vs 97.5 for C++ (2.7×; was 1,150 ms). **Closures** 108 ms vs 68 for Rust (1.6×; was 125). JSON is on par; objects and closures are still behind and are left for 6.26.0 (turbo mode must accept method and closure calls). | medium | high |
| General optimizer | 🟡 | Registers only in turbo functions; inlining only of single-`return` functions. No global register allocation, auto-vectorization or LLVM-style passes. | large | high |
| SIMD | 🟡 | Explicit `simd` type, floats only, with SSE2/NEON. No integer SIMD or AVX, and in WASM it is a plain loop. | medium | medium |
| LTO | 🟰 | Whole-program by design, and `--release` removes unused code. | — | — |
| Compile time | ✅ (6.25, measured) | The same project generated in the three languages (2,000 functions, 22,000 lines), best of 3: `cforge build` 0.98 s and `--release` 1.5 s; `g++ -O0` 3.7 s and `-O2` 22.7 s; unoptimized `rustc` 3.3 s and `opt-level=3` 25.1 s. 3.4–3.8× faster than the unoptimized modes; against the optimized ones the comparison is not even (they optimize more and their code runs faster). Synthetic single-file project. | — | medium |
| Binary size | ✅ | Static hello world: C-Forge `--release` **44,448 B** in 6.24 (33,880 in 6.23: the call-stack table adds ~10 KB), C `gcc -O2 -static` 785,328 B, stripped Rust `rustc -O` 342,512 B (dynamic, glibc). | — | medium |
| WASM | 🟡 | Integers < 2× Rust wasm (6.22). Lists, floats and objects still run in the emulated machine (not in 6.25). Measured in 6.25 on 300 KB of text: `mayusculas` 3.2 ms vs 0.6 for JavaScript with accents (5×) and 2.4 vs 0.1 with ASCII; just crossing the text both ways costs 1.1 ms, so 2× with ASCII is not reachable while the text is copied. | large | medium |

### 4. Platforms

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Linux, macOS and Windows (x64 and ARM64) | 🟰 | The 20 CI checks on PR #202 cover Linux x64 and ARM64, macOS Intel and Apple Silicon, and Windows x64 and ARM64. | — | — |
| Cross-compilation | ✅ | 11 `--target`s with no external assembler or linker; Stage 2 = Stage 3 byte for byte across platforms. C++ and Rust need a toolchain and linker per target (*Zig* manages this too). | — | high |
| RISC-V 64 | 🟡 | qemu only in CI and no turbo mode. | medium | low |
| WASM | 🟡 | No threads or C extern; `bindgen wasm:` is experimental. No change in 6.25. | medium | medium |
| Android | 🟡 | Console executables without an APK, and **not tested in CI**. | medium | medium |
| iOS | 🟡 | `.a` libraries tested in the simulator; no full apps are generated. | medium | medium |
| 32-bit (x86, ARMv7), FreeBSD | ❌ | Not among the `--target`s. | large | low |
| Embedded and kernels (no operating system) | ❌ | No freestanding target and no GC-free mode. C++ and Rust (`no_std`) have both. | large | medium |

### 5. Interop

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| C | 🟰 | Structs by value (also nested and with arrays, 6.25), variadics and `float` on 4 ABIs (`tests/ffi`, CI on 6 platforms). `bindgen` from `.h`. **6.25:** on Linux the tasks of a program that uses `extern` are `pthread_create` threads (before, `malloc` from 4 tasks crashed the program in 5 of 5 runs); `--lib` libraries without mutable state serve several threads at once (2 threads: 896 → 452 ms). | — | — |
| Callbacks (C calling C-Forge) | 🟡 (6.25) | `c_callback(f)`: libc `qsort` with a C-Forge function, from the main thread and from 4 tasks, 60 runs without failures. **x86-64 only** (Linux, macOS Intel, Windows x64): on ARM64 (Apple Silicon included) and RISC-V it is a compile error. Up to 4 integers or pointers; no floats or closures. | medium | high |
| Nested structs, arrays and unions by value | 🟡 (6.25) | Nested structs and `type[n]` arrays by value: 10 new structs on System V, AAPCS64 and RISC-V, Windows x64 and macOS in CI. Unions are missing and the 64-byte cap remains. | small | medium |
| C++ and Rust | ✅ | `cforge bindgen` generates the bridge on its own: classes, instantiated templates and generics, map, optional, unique_ptr, HashMap and Option (`tests/interop`). Rust↔C++ needs `cxx`/`bindgen` by hand. | — | high |
| Java, C#, Go, Zig, Lua, npm, Objective-C | ✅ | `tests/interop/prueba.sh` and the `herramientas/videos/interop/` demo (CI on Apple Silicon). Neither C++ nor Rust ships this. | — | medium |
| C++/Rust bridge on Windows | 🟰 (6.25) | `cforge bindgen` with clang++ and cargo on Windows x64, with the same tests as on Linux and macOS (CI step "Interoperabilidad con C#, C++ y Rust (Windows x64)"). It needs the `sh` from Git for Windows on the PATH. Windows ARM64: untested. | — | — |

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
| Unicode in the basic functions | 🟰 (6.25) | See section 1: strings by characters. | small | medium |

### 8. Error messages

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| At compile time | ✅ (6.24) | `c_variable.cfv:3:13: variable desconocida totl`, the source line, `^^^^` and `¿quisiste decir «total»?` (`tests/errores/`, in CI on Linux, macOS and Windows; in English for programs written in English). On par with Rust for the basics; it lacks rustc's secondary notes ("declared here") and automatic fixes. Data-race errors still have no column. | small | medium |
| At run time | ✅ (6.24) | File, line, function and call stack in every executable, at no cost until an error happens (`tests/errores/division.esperado`); messages carry the data (`índice 7 fuera de rango: la lista tiene 2 elementos`); a crash inside C says which C-Forge line called it (`tests/ffi/fallo.cfv`), tested on real Linux, macOS, Windows x64 and Windows ARM64 runners (`tests/ffi/fallo_windows.cfv`); in English when the program is in English. Rust needs `RUST_BACKTRACE=1` and symbols; C++ ships nothing. Limit: no stack in WASM. | — | — |

### 9. Ecosystem

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Third-party packages | ❌ | 0 in the registry. crates.io and vcpkg/conan have thousands. | large | high |
| Community and adoption | ❌ | GitHub (API, today): 0 stars, 0 forks, 1 contributor and 996 commits since July 20, 2026. | large | high |
| Docs and tutorials | 🟡 | SPEC, site and guide; the full documentation is only in Spanish (limit `docs-ingles`). There is no book or course like "The Rust Book". | medium | high |
| Language stability | 🟡 (6.25) | `docs/COMPATIBILIDAD.md` states what each kind of version may break and how it is announced (approved with 6.25). No editions like Rust. 6.25 itself breaks programs (strings by characters, strict rules): it ships a migration table. | small | high |

### 10. Project security

| Topic | Status | Evidence | Effort | Impact |
|---|---|---|---|---|
| Fuzzing | ✅ | A mandatory 30-minute Fuzz Lab before each release (`release.yml`), a 3-hour nightly run (`fuzz-nocturno.yml`) and a fuzz smoke test on every change (`security.yml`). 6.23.0 audit: 262 rounds, 0 failures. | — | high |
| Reproducible builds | ✅ | Stage 2 = Stage 3 byte for byte, and the result is identical to the one built on other platforms. | — | high |
| Release binary signatures | 🟡 (6.25) | `release.yml` signs every binary with a Sigstore provenance attestation (`gh attestation verify`) and publishes an SPDX 2.3 SBOM, besides `SHA256SUMS`. First used with the 6.25 release. Still missing: Developer ID and notarization on macOS, Authenticode on Windows. | small | high |
| Supply chain | 🟡 | No external dependencies (100% C-Forge from a binary seed). It still has to be shown that the seed is honest (diverse double-compiling). | medium | medium |
| External audit | ❌ | Limit `auditoria`. | large | high |

### Top 10 priorities (impact ÷ effort)

| # | Priority | Effort | Impact |
|---|---|---|---|
| 1 | ~~Runtime errors with file, line and trace.~~ ✅ 6.24 | — | — |
| 2 | ~~A written compatibility policy and an up-to-date `SECURITY.md`.~~ ✅ 6.25 | small | high |
| 3 | ~~Sign the release binaries (Sigstore attestation + SBOM)~~ 🟡 6.25; later, Authenticode and notarization. | small | high |
| 4 | ~~Measure dynamic code against Rust and C++.~~ ✅ 6.25: building JSON ties (reading JSON files does not: see §3); objects 2.7× C++ and closures 1.6× Rust. Next: turbo for methods and closures. | small | high |
| 5 | ~~Compile errors with a column, a `^` marker and "did you mean…?".~~ ✅ 6.24 | — | — |
| 6 | ~~Enforce `interfaz` and `privado`.~~ ✅ 6.24 | — | — |
| 7 | ~~`importar "x" como y`.~~ 🟡 6.25 (alias; per-module private names missing) | medium | high |
| 8 | ~~C callbacks.~~ 🟡 6.25 (x86-64); ARM64 missing. | medium | high |
| 9 | ~~RAII (`destruir`) in `cforge`.~~ ✅ 6.24 | — | — |
| 10 | ~~Enforce fixed-size integers (`u8`…`i64`).~~ ✅ 6.24 | — | — |

Left from the top 10: 2 (compatibility), 3 (signatures), 4 (measuring dynamic
code), 7 (`importar … como`) and 8 (C callbacks). New, found in 6.24: text by
characters instead of bytes, missing arguments without a default, undeclared
fields, and the precision of the math functions.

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

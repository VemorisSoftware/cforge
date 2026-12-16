# Hoja de ruta de C-Forge: de la 6.26 a «mejor que C++ y Rust, medido»

(English: [HOJA-DE-RUTA.en.md](HOJA-DE-RUTA.en.md).)

Esta hoja de ruta elimina los frenos de la crítica externa verificada en
[`EXIGENCIAS.md`](EXIGENCIAS.md#crítica-externa-verificada-el-16-de-diciembre-de-2026-con-la-6261).
La meta es que C-Forge sea mejor que C++ y Rust en todo, medido de forma
honesta. Hay una prioridad por encima de todo: que C-Forge deje de depender
de un sistema operativo.

**Reglas para todas las versiones:**

- Cada bloque grande sale en su propia versión. Las versiones de abajo
  pueden correrse según lo que se mida, pero el orden se mantiene.
- Antes de publicar: CI en verde en las 6 plataformas, `release-check`
  completo, Fuzz Lab de 30 minutos e instalar encima de la versión anterior.
- Nada se anuncia sin medirlo, y cada medición dice en qué máquina y con
  qué versión se hizo.
- No se rompe código existente sin seguir [`COMPATIBILIDAD.md`](COMPATIBILIDAD.md).
- Al terminar cada fase hay un reporte con números reales: qué frenos se
  eliminaron y cuáles quedan.

## Resumen

| Fase | Versión | Qué elimina | Hecho cuando… |
|---|---|---|---|
| 0 | 6.26.2 | Números viejos en la web; crítica sin verificar | `EXIGENCIAS.md` verificado y la web con números medidos hoy ✅ |
| 1a | 6.27.0 | GC obligatorio | Modo sin GC con RAII, arenas y asignadores; el compilador rechaza lo que necesite el GC |
| 1b | 6.28.0 | Dependencia del SO | `--target freestanding`: kernel mínimo que arranca en QEMU (x86-64 y RISC-V64) e imprime por serial |
| 1c | 6.29.0 | Solo 64 bits | Cortex-M (Thumb-2) y RISC-V 32: LED en QEMU, `.bin`/`.hex`/`.uf2`, 2 KB / 64 KB / 264 KB de RAM |
| 1d | 6.30.0 | Sin tiempo real | Latencia determinista medida en modo sin GC; luego `MIT OR Apache-2.0 WITH Swift-exception` |
| 2 | 6.31 – 6.34 | Optimizador, GC, objetos | IR en forma SSA; objetos ≤ 1,2× de C++; GC con pausas < 1 ms; dentro de 1,1× de C en cómputo |
| 3 | 6.35 – 6.37 | Concurrencia | Tareas M:N con work-stealing; concurrencia estructurada; carreras al compilar por tipos |
| 4 | 6.38 – 6.41 | Herramientas | DAP y PDB; `cforge perfil`; incremental medido en 200 000 líneas; LSP completo |
| 5 | 6.42 en adelante | Ecosistema | Núcleo chico + paquetes oficiales; registro firmado; SDKs desde OpenAPI; web, móvil y GPU |
| 6 | en paralelo | Confianza | Perfil seguro tipo MISRA; casos reales con métricas; `GOBERNANZA.md` |

## Fase 0 — Verificar y planificar (6.26.2)

- ✅ Cada afirmación de la crítica verificada en `EXIGENCIAS.md`: 3 falsas
  o ya resueltas, 12 a medias y 16 ciertas.
- ✅ Benchmarks de la web medidos de nuevo con la 6.26.1. El «73 ms vs
  25 ms» era viejo: con el código en funciones son 16 ms (Rust 16, C 32).
  Lo que sí es cierto quedó escrito en la web: objetos 2,7× y cierres 1,6×
  más lentos que C++, y las variables globales sin optimizar (64 ms).
- ✅ Esta hoja de ruta.
- Arreglos de la 6.26.2:
  - Compilación lenta.
  - RISC-V (`asm` en palabras).
  - Instrucciones NEON sin desensamblar.
  - Mascota.
  - Instalador de macOS en el CI (espera fija de 2 s).
  - Variables del nivel superior tan rápidas como las locales: es el freno
    más barato de todos.

**Hecho cuando:** `primos + fib(30)` suelto en el nivel superior queda a
≤ 1,1× de la versión en funciones (hoy 64 ms frente a 16 ms).

## Fase 1 — Independencia del sistema operativo 🔥

### 1a. Modo sin GC (6.27.0)

- `// modo sin_gc` (o `cforge build --sin-gc`): ni recolector ni
  asignaciones ocultas. Memoria con RAII (`destruir`, `mover`,
  `finalmente`, que ya existen), arenas (`arena_nueva`, `arena_soltar`) y
  asignadores propios (interfaz `Asignador`: `reservar`, `soltar`,
  `cambiar_tamano`).
- El compilador rechaza en ese modo todo lo que necesite el GC: listas y
  mapas dinámicos sin asignador, cierres que capturan, textos concatenados
  sin destino. El error dice qué usar en su lugar (código nuevo en
  `cforge explicar`).
- Tipos de tamaño fijo obligatorios en ese modo: `i8`…`u64`, `f32`/`f64`,
  estructuras y arreglos de largo fijo.

**Hecho cuando:**

- Un programa en modo sin GC enlaza **sin** el código del recolector (`cforge peso` no muestra `gc_*`).
- Ninguna asignación pasa por el heap del GC: un contador en `--debug` lo comprueba en las pruebas.
- Fuzz Lab con un objetivo nuevo de programas sin GC.

**Riesgo:** dividir el lenguaje en dos. **Mitigación:** el modo sin GC es un
subconjunto estricto; todo programa sin GC también compila en modo normal.

### 1b. Destino sin sistema operativo (6.28.0)

- `--target freestanding-x86_64` y `freestanding-riscv64`: sin syscalls,
  punto de entrada propio (`#[Entrada]`), script de enlazado generado (o
  `--enlazado archivo.ld`) y sin runtime obligatorio.
- Biblioteca `nucleo`, como `core` de Rust: enteros, decimales, textos de
  largo fijo, rebanadas, `Opción`/`Resultado`, formato sin asignar y
  aritmética con desborde controlado. No depende de nada del sistema
  operativo.
- Bajo nivel, solo dentro de `inseguro { }`:
  - `volatil<T>` en una dirección física (MMIO).
  - Ensamblador en línea (`asm("…", entradas, salidas)`, reusando el
    ensamblador Yunque).
  - Atributos `#[Interrupcion]`, `#[Alinear(n)]` y `#[Seccion(".x")]`.

**Hecho cuando** (pruebas en CI con QEMU):

- Un kernel mínimo propio arranca en `qemu-system-x86_64` (Multiboot2) y en `qemu-system-riscv64` (OpenSBI) e imprime `Hola desde C-Forge` por el puerto serial.
- Toma una interrupción del temporizador y la cuenta.
- El ELF no tiene ninguna syscall: se revisa con `cforge asm`.

**Riesgo:** el runtime actual mezcla GC, textos y E/S. **Mitigación:**
separarlo en `nucleo` (sin SO) y `sistema` (con SO), y medir el tamaño de
cada uno con `cforge peso`.

### 1c. Arquitecturas de 32 bits (6.29.0)

- **Primero:**
  - ARM Cortex-M (Thumb-2): Raspberry Pi Pico/RP2040 (Cortex-M0+) y STM32 (Cortex-M3/M4).
  - RISC-V 32 (RV32IMC): ESP32-C3.
  - Backends nuevos sobre la misma estructura de los de 64 bits.
- **Formatos de salida:** ELF bare-metal, `.bin`, `.hex` (Intel HEX) y `.uf2` (para la Pico).

**Hecho cuando** (en CI con QEMU):

- Un LED parpadea en Cortex-M (`qemu-system-arm -M mps2-an385` o `microbit`, mirando el registro GPIO).
- El mismo programa funciona con **2 KB, 64 KB y 264 KB** de RAM (QEMU con memoria limitada, más un tope en el script de enlazado).
- El `.uf2` pasa la validación del formato.
- **Medido y publicado:** tamaño del binario y RAM estática en cada placa, frente a C (`arm-none-eabi-gcc -Os`) y Rust (`thumbv6m-none-eabi`).

**Después (evaluación honesta, no compromiso):**

- **Xtensa (ESP32 clásico):**
  - **Se puede.** Es un backend nuevo con registros en ventana y un ABI
    propio, más el formato de imagen del ESP-IDF.
  - **Costo:** grande, similar a un backend de 64 bits nuevo. El soporte
    de LLVM para Xtensa recién se está estabilizando.
  - **Recomendación:** hacerlo solo si la demanda lo justifica; el ESP32-C3
    (RISC-V) cubre WiFi/BLE.
- **AVR de 8 bits (Arduino Uno, ATmega328P):**
  - **Se puede, pero solo para el modo sin GC** y con tipos fijos.
  - **Por qué cuesta:**
    - Hay 2 KB de RAM.
    - Los punteros son de 16 bits.
    - Arquitectura Harvard: la flash y la RAM tienen espacios de
      direcciones separados (`PROGMEM`).
    - No hay división por hardware.
  - **Costo:** grande, con un beneficio bajo frente a C.
  - **Recomendación:** después de Cortex-M y RISC-V 32, y solo como
    demostración medida.

### 1d. Tiempo real y licencia MIT (6.30.0)

- **En modo sin GC:**
  - Ninguna asignación oculta, comprobada por el compilador.
  - Latencia de interrupción y de bucle de control medida en QEMU y en una
    placa real (Pico), con el peor caso publicado (no solo el promedio).
- Cuando 1a, 1b, 1c y la latencia estén en verde: `MIT OR Apache-2.0 WITH
  Swift-exception` en todo el repositorio, el sitio y los paquetes
  (`LICENSE-MIT`, cabeceras SPDX, winget, Homebrew, `.deb`), igual que Rust.

## Fase 2 — Rendimiento igual o mejor que C++ (6.31 – 6.34)

- **IR en forma SSA** entre el árbol y el código de máquina:
  - Inlining entre módulos.
  - Escape analysis (sacar asignaciones del heap).
  - Análisis de alias.
  - Desenrollado de bucles.
  - Vectorización automática (AVX2, AVX-512, NEON) y PGO.
- **Caché de métodos por sitio de llamada:** objetos de 2,7× a **≤ 1,2× de
  C++** (`benchmarks/comparativa/objetos`), y cierres de 1,6× a ≤ 1,2×.
- **GC moderno** (cuando se usa el GC):
  - Generacional, e incremental o concurrente.
  - **Pausa máxima < 1 ms con gigabytes en uso.** Hoy son 49 ms con 1 millón
    de objetos vivos y 107 ms con 4 hilos (`benchmarks/10_pausas_recolector.cfv`).
- **Benchmarks públicos y reproducibles** contra C, C++ y Rust, al estilo
  Benchmarks Game, corridos en el CI y publicados en c-forge.org con la
  máquina, la versión y el compilador de cada lenguaje.

**Hecho cuando:**

- Cómputo puro (nbody, spectral-norm, fannkuch, mandelbrot, fasta y binary-trees en modo sin GC) **dentro de 1,1× de C**.
- Ninguna prueba de la tabla de la web peor que 1,2× de C++ o Rust.

**Riesgo:** un optimizador nuevo trae fallos de código. **Mitigación:** cada
pase tiene interruptor (`--sin-pase X`), y Fuzz Lab compara el resultado
con y sin optimizar.

## Fase 3 — Concurrencia mejor que Rust (6.35 – 6.37)

- **Tareas M:N** con work-stealing sobre un grupo de hilos.
  - **Meta:** 1 millón de tareas vivas con < 1 GB de RAM, y conexiones por
    segundo al nivel de Tokio y de las goroutines de Go, medido con el mismo
    servidor.
- **Concurrencia estructurada:** ninguna tarea queda huérfana al salir de
  su ámbito, y la cancelación es segura (los bloques `finalmente` corren).
- **Carreras al compilar con tipos:** marcas al estilo Send/Sync, que
  cubren lo que se pasa por parámetros y canales (hoy se revisan las
  capturas, las globales y los punteros de C), con mensajes en español e
  inglés.
- **`Resultado<T, E>` con `?`**, con tipos (hoy `Ok`/`Error` y `?` no
  tienen tipo), junto a `intentar` para quien lo prefiera.

## Fase 4 — Herramientas de primer nivel (6.38 – 6.41)

- **Depurador:**
  - DWARF completo (variables locales y tipos) en Linux y macOS.
  - PDB en Windows.
  - Adaptador DAP para VS Code, más GDB y LLDB.
  - **Hecho cuando:** una prueba en el CI pone un punto de parada, lee una
    variable y muestra la pila en las 3 plataformas.
- **`cforge perfil` / `profile`:** CPU, asignaciones, pausas del GC y
  contención de hilos, con flamegraph; en las 3 plataformas.
- **Compilación incremental** por módulo y por función.
  - **Hecho cuando:** en un proyecto de 200 000 líneas, cambiar una
    función recompila en < 200 ms.
- **LSP al nivel de rust-analyzer:**
  - Renombrar en todo el proyecto y referencias.
  - Extraer función y acciones rápidas.
  - Inlay hints.
  - Navegación en < 50 ms en el proyecto de 200 000 líneas.
- **Pila de llamadas entre lenguajes:** un panic de Rust o una falla de C
  llamados desde C-Forge muestran la pila completa, de los dos lados.

## Fase 5 — Ecosistema (6.42 en adelante)

- **Stdlib en dos niveles:**
  - **Núcleo oficial chico,** mantenido por Vemoris: memoria, texto,
    colecciones, E/S, hilos, red y crypto.
  - **Paquetes oficiales separados** para el resto (bases de datos,
    formatos de imagen, física…), cada uno con su versión.
  - **Riesgo:** romper programas que hoy importan esos módulos.
    **Mitigación:** un período de transición con avisos, siguiendo
    `COMPATIBILIDAD.md`.
- **Registro oficial de paquetes:** firmado, con búsqueda y avisos de
  seguridad (`cforge auditar` ya existe).
- **Bindgen profundo:**
  - Tipos complejos de Rust y C++.
  - Callbacks en todas las arquitecturas (hoy solo x86-64) y callbacks
    asíncronos.
  - La frontera con el ownership de Rust, la JVM y .NET.
  - Pruebas con librerías reales grandes.
- **SDKs desde OpenAPI:** generar el cliente de Stripe, AWS, Firebase y
  APIs de IA (hoy `contrato` solo genera la documentación).
- **Web:** panel de administración y despliegue serverless sobre lo que ya
  hay (`web`, `api_rapida`, `modelo_db` y migraciones).
- **Móvil:** apps nativas con interfaz en iOS y Android.
- **GPU real:** Vulkan, Metal y DirectX 12, y cómputo con shaders escritos
  en C-Forge (hoy `gpu` corre en la CPU).

## Fase 6 — Confianza (en paralelo, desde ya)

- **Perfil seguro al estilo MISRA** (`cforge revisar --perfil seguro`):
  reglas comprobadas por el compilador, como base para ISO 26262 o
  IEC 61508. Documentar qué haría falta para una auditoría externa
  (ampliar `EXTERNAL-AUDIT-SCOPE.md`).
- **Casos reales:** Atalaya, VSR y la plataforma de informes, con métricas
  publicadas (tráfico, memoria, latencia y tiempo sin caídas).
- **`GOBERNANZA.md`:** cómo se decide, quién mantiene, el compromiso de
  continuidad y qué pasa si Vemoris deja de mantener C-Forge. La licencia
  Apache 2.0 ya permite un fork con otro nombre.

## Cómo se reporta

Al cerrar cada fase:

- Una tabla «antes / después» con los mismos benchmarks y la misma máquina.
- La lista de frenos de `EXIGENCIAS.md` con su estado nuevo.
- Lo que quedó pendiente.

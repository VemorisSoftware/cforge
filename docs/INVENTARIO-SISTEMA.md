# Inventario y diseño: C-Forge sin sistema operativo

*English below: [Inventory and design: C-Forge without an operating system](#inventory-and-design-c-forge-without-an-operating-system).*

Estado: **aprobado el 24 de diciembre de 2026**, sin programar; va en la
6.36. Medido sobre la rama `v630-recolector` (`4d107fd`).

Decidido: la stdlib se divide en **tres capas**, como `core`, `alloc` y
`std` de Rust: **núcleo** (sin memoria dinámica ni sistema: números, textos
fijos, matemáticas, interfaces, errores), **memoria** (necesita un asignador:
listas, mapas, textos, JSON, criptografía, compresión) y **estándar**
(necesita sistema: archivos, red, hilos, procesos, tiempo real). Un programa
sin sistema lo declara y solo usa núcleo y memoria; usar algo de estándar es
el error E0050. Las capacidades del §2 quedan dentro de estándar y «Suelo»
es lo que implementa cada destino debajo. Primer destino: kernel x86-64 en
QEMU, en el CI. Placa de referencia: Raspberry Pi Pico 2 (RP2350, con
núcleos ARM Cortex-M33 y RISC-V en el mismo chip, acepta `.uf2`).

## 1. Qué le pide C-Forge al sistema hoy

Todo pasa por `runtime/sys_*.cfv` (3.289 líneas en 8 archivos): 82
funciones `sys_*` con el mismo nombre en cada plataforma.

| Plataforma | Cómo habla con el sistema | Cuánto |
|---|---|---|
| Linux x86-64 y ARM64 | Llamadas directas al kernel, sin libc | 44 llamadas distintas |
| macOS (Intel y Apple Silicon) | `libSystem` (obligatorio: Apple no garantiza los números) | 54 funciones |
| Windows x64 | `kernel32`, `ws2_32`, `secur32`, `bcrypt` | 69 funciones |
| WebAssembly | Funciones del anfitrión (`puente_js`) | sin sistema |

### Por área

| Área | Funciones `sys_*` | Linux | macOS | Windows |
|---|---|---|---|---|
| **Memoria** | `mapear`, `mapear_grande`, `remapear`, `desmapear` | `mmap`, `mremap`, `munmap` | `mmap`, `munmap` | `VirtualAlloc`, `VirtualFree` |
| **Salida y fin** | `escribir`, `leer`, `salir`, `argc`, `argv`, `entorno` | `read`, `write`, `exit_group`, pila inicial | `read`, `write`, `exit`, `getenv` | `ReadFile`, `WriteFile`, `ExitProcess`, `GetCommandLineA` |
| **Archivos** | `abrir*`, `cerrar`, `borrar`, `listar`, `crear_directorio`, `estado_archivo`, `permisos`, `leer_enlace`, `directorio_actual`, `ruta_*` | `open`, `close`, `stat`, `getdents64`, `mkdir`, `unlink`, `readlink`, `getcwd`, `chmod` | lo mismo por `libSystem`, `opendir`/`readdir` | `CreateFileA`, `FindFirstFileA`, `DeleteFileA`, `GetFileAttributesA`… |
| **Red** | `red_*` (7), `udp_*` (3), `resolver`, `dir_ipv4` | `socket`, `connect`, `bind`, `listen`, `accept`, `sendto`, `recvfrom`, `poll`; DNS propio | lo mismo, y `getaddrinfo` | `ws2_32`: `WSAStartup`, `socket`, `getaddrinfo`… |
| **TLS** | `tls_*` (6) | OpenSSL | OpenSSL | Schannel |
| **Tiempo** | `reloj_ns`, `reloj_gc`, `dormir_ms`, `term_reloj_ms` | `clock_gettime`, `nanosleep` | `clock_gettime_nsec_np`, `usleep` | `GetSystemTimePreciseAsFileTime`, `GetTickCount64`, `Sleep` |
| **Hilos** | `hilo_crear`, `futex_esperar`, `futex_despertar`, `ceder`, `nucleos` | `clone`, `futex`, `sched_yield` | `pthread_create`, `pthread_detach` | `CreateThread`, `WaitForSingleObject`, `SwitchToThread` |
| **Procesos** | `ejecutar*`, `proceso_*`, `bifurcar`, `esperar` | `fork`, `execve`, `wait4`, `pipe`, `dup2`, `kill` | lo mismo | `CreateProcessA`, `CreatePipe`, `TerminateProcess` |
| **Señales** | `senales_instalar`, `senal_*` (8) | `rt_sigaction`, `sigaltstack` | `sigaction`, `sigaltstack` | `AddVectoredExceptionHandler` |
| **Azar** | `aleatorio` | `getrandom` | `getentropy` | `BCryptGenRandom` |
| **Terminal** | `es_terminal`, `term_vt`, `term_ancho`, `term_utf8` | `ioctl` | `isatty`, `ioctl` | `GetConsoleMode`, `SetConsoleMode` |
| **Bibliotecas** | `cargar_biblioteca`, `simbolo`, `dl_disponible` | `dlopen`, `dlsym` (solo si el programa usa `extern`; ahí el binario pasa a pedir libc) | `dlopen`, `dlsym` | `LoadLibraryA`, `GetProcAddress` |

Además, 33 módulos de la stdlib llaman al sistema por su cuenta (ver
`INVENTARIO-C.md`).

## 2. La capa propia: «Suelo»

Una sola interfaz, pequeña, que el runtime usa para todo. Cada destino la
implementa; el resto del runtime y la stdlib no saben en qué corren.

**Obligatorio (todo destino):**

| Función | Qué hace |
|---|---|
| `suelo_memoria(inicio, fin)` | Entrega el trozo de memoria disponible. Con sistema: lo pide con `mmap`. Sin sistema: lo fija el guion de enlace. |
| `suelo_escribir(bytes)` | Salida de texto. Con sistema: `write`. Sin sistema: puerto serie. |
| `suelo_reloj_ns()` | Tiempo que solo avanza. |
| `suelo_detener(codigo)` | Fin del programa o pánico. |

**Capacidades (cada una puede faltar):** `archivos`, `red`, `hilos`,
`procesos`, `azar`, `leer` (entrada), `senales`, `bibliotecas`.

### Modo 1: con sistema operativo

- **Linux:** ya es directo al kernel. Falta: que los 15 módulos del grupo A
  dejen de pedir libc.
- **macOS y Windows:** hasta donde se puede. El límite es el del §2 de
  `INVENTARIO-C.md`: las llamadas directas no son estables ahí. Se puede
  reducir la puerta (menos funciones, sin `getaddrinfo`, sin OpenSSL ni
  Schannel), no eliminarla.

### Modo 2: sin sistema operativo

| Destino | Arranque | Memoria | Salida | Reloj | Formato |
|---|---|---|---|---|---|
| Cortex-M (ARMv7-M, Thumb-2) | Tabla de vectores, copiar `.data`, limpiar `.bss` | RAM del guion de enlace | UART | SysTick | `.elf`, `.bin`, `.uf2` |
| RISC-V 32 (RV32IMAC) | `_start`, puntero de pila | lo mismo | UART | `mtime` | `.elf`, `.bin`, `.uf2` |
| Kernel x86-64 en QEMU | Multiboot2 o Limine, modo largo | Mapa de memoria del cargador | Puerto serie 0x3F8 | HPET o TSC | `.elf`, imagen ISO |

Hace falta programar: dos generadores de código nuevos (Thumb-2 y RV32; hoy
hay x86-64, ARM64 y WebAssembly), un enlazador con guion de memoria, y un
runtime mínimo. **Enteros de 64 bits en máquinas de 32:** hoy todo valor es
de 64 bits. Es la parte más cara del modo 2 y la primera que hay que medir.

Por qué va después del recolector: un recolector necesita recorrer pilas,
detener hilos y pedir memoria al sistema. Con propiedad, la memoria es un
asignador simple sobre un trozo fijo, que cabe en un microcontrolador.

## 3. Qué partes de la stdlib sirven sin sistema

Conteo por búsqueda de nombres en los 486 módulos, **sin seguir
importaciones**; la clasificación exacta la dará la herramienta del final de
esta sección.

| Necesita | Módulos que lo mencionan | Sin sistema |
|---|---|---|
| Archivos | 98 | No, salvo con un sistema de archivos propio sobre flash |
| Procesos, entorno | 52 | No |
| Red | 49 | No de entrada; sí con un controlador y pila TCP/IP propios |
| Tiempo | 39 | Sí (reloj del chip) |
| Hilos, canales | 16 | No de entrada; tareas cooperativas sí |
| Nada de lo anterior | el resto | Sí: textos, listas, mapas, matemáticas, JSON, criptografía, compresión, formatos |

### Cómo avisa el compilador

- Cada función `sys_*` y cada módulo declara la capacidad que necesita:
  `// requiere: archivos`.
- El compilador la propaga por las importaciones y las llamadas.
- Al compilar para un destino sin esa capacidad, es un **error al
  compilar**, con la cadena completa:

```
error[E0050]: «leer_archivo» necesita archivos y el destino cortex-m0 no tiene
  --> main.cfv:12
   = llega por: main → cargar_config → leer_archivo
   = arreglo: pasa los datos como texto en el programa, o compila con --target linux
```

- `cforge check --target cortex-m0` dice qué módulos sirven, sin compilar.
- `cforge capacidades archivo.cfv` lista lo que un programa necesita. Esa
  misma herramienta produce la tabla exacta de la stdlib.

## 4. Orden propuesto (después de la 6.30)

1. Capacidades declaradas y el error E0050, sobre los destinos de hoy
   (WebAssembly ya es un destino sin archivos ni hilos: sirve de prueba).
2. «Suelo» en Linux, macOS y Windows, sin cambiar lo que hacen.
3. Kernel x86-64 en QEMU: reusa el generador x86-64 que ya existe, así que
   es el primer destino sin sistema y el más barato.
4. RISC-V 32 y Cortex-M, con `.uf2`.
5. Asignador para memoria fija y tareas cooperativas.

## 5. Decidido

1. Primer destino sin sistema: kernel x86-64 en QEMU.
2. Placa de referencia: Raspberry Pi Pico 2, para ARM y RISC-V.
3. Orden: capas y E0050 sobre los destinos de hoy → «Suelo» en Linux, macOS
   y Windows → QEMU → RISC-V 32 y Cortex-M → asignador de memoria fija y
   tareas cooperativas.

---

# Inventory and design: C-Forge without an operating system

Status: **approved on December 24, 2026**, not implemented; it goes in
6.36. Measured on branch `v630-recolector` (`4d107fd`).

Decided: the stdlib is split into **three layers**, like Rust's `core`,
`alloc` and `std`: **núcleo** (no dynamic memory, no system: numbers, fixed
texts, math, interfaces, errors), **memoria** (needs an allocator: lists,
maps, texts, JSON, cryptography, compression) and **estándar** (needs a
system: files, network, threads, processes, real time). A program without a
system declares it and uses only núcleo and memoria; using something from
estándar is error E0050. The capabilities of §2 live inside estándar and
"Suelo" is what each target implements underneath. First target: x86-64
kernel in QEMU, in CI. Reference board: Raspberry Pi Pico 2 (RP2350, with
ARM Cortex-M33 and RISC-V cores on the same chip, accepts `.uf2`).

## 1. What C-Forge asks of the system today

Everything goes through `runtime/sys_*.cfv` (3,289 lines in 8 files): 82
`sys_*` functions with the same name on every platform.

| Platform | How it talks to the system | How much |
|---|---|---|
| Linux x86-64 and ARM64 | Direct kernel calls, no libc | 44 distinct calls |
| macOS (Intel and Apple Silicon) | `libSystem` (mandatory: Apple does not guarantee the numbers) | 54 functions |
| Windows x64 | `kernel32`, `ws2_32`, `secur32`, `bcrypt` | 69 functions |
| WebAssembly | Host functions (`puente_js`) | no system |

### By area

| Area | `sys_*` functions | Linux | macOS | Windows |
|---|---|---|---|---|
| **Memory** | `mapear`, `mapear_grande`, `remapear`, `desmapear` | `mmap`, `mremap`, `munmap` | `mmap`, `munmap` | `VirtualAlloc`, `VirtualFree` |
| **Output and exit** | `escribir`, `leer`, `salir`, `argc`, `argv`, `entorno` | `read`, `write`, `exit_group`, initial stack | `read`, `write`, `exit`, `getenv` | `ReadFile`, `WriteFile`, `ExitProcess`, `GetCommandLineA` |
| **Files** | `abrir*`, `cerrar`, `borrar`, `listar`, `crear_directorio`, `estado_archivo`, `permisos`, `leer_enlace`, `directorio_actual`, `ruta_*` | `open`, `close`, `stat`, `getdents64`, `mkdir`, `unlink`, `readlink`, `getcwd`, `chmod` | the same through `libSystem`, `opendir`/`readdir` | `CreateFileA`, `FindFirstFileA`, `DeleteFileA`, `GetFileAttributesA`… |
| **Network** | `red_*` (7), `udp_*` (3), `resolver`, `dir_ipv4` | `socket`, `connect`, `bind`, `listen`, `accept`, `sendto`, `recvfrom`, `poll`; own DNS | the same, plus `getaddrinfo` | `ws2_32`: `WSAStartup`, `socket`, `getaddrinfo`… |
| **TLS** | `tls_*` (6) | OpenSSL | OpenSSL | Schannel |
| **Time** | `reloj_ns`, `reloj_gc`, `dormir_ms`, `term_reloj_ms` | `clock_gettime`, `nanosleep` | `clock_gettime_nsec_np`, `usleep` | `GetSystemTimePreciseAsFileTime`, `GetTickCount64`, `Sleep` |
| **Threads** | `hilo_crear`, `futex_esperar`, `futex_despertar`, `ceder`, `nucleos` | `clone`, `futex`, `sched_yield` | `pthread_create`, `pthread_detach` | `CreateThread`, `WaitForSingleObject`, `SwitchToThread` |
| **Processes** | `ejecutar*`, `proceso_*`, `bifurcar`, `esperar` | `fork`, `execve`, `wait4`, `pipe`, `dup2`, `kill` | the same | `CreateProcessA`, `CreatePipe`, `TerminateProcess` |
| **Signals** | `senales_instalar`, `senal_*` (8) | `rt_sigaction`, `sigaltstack` | `sigaction`, `sigaltstack` | `AddVectoredExceptionHandler` |
| **Randomness** | `aleatorio` | `getrandom` | `getentropy` | `BCryptGenRandom` |
| **Terminal** | `es_terminal`, `term_vt`, `term_ancho`, `term_utf8` | `ioctl` | `isatty`, `ioctl` | `GetConsoleMode`, `SetConsoleMode` |
| **Libraries** | `cargar_biblioteca`, `simbolo`, `dl_disponible` | `dlopen`, `dlsym` (only if the program uses `extern`; the binary then asks for libc) | `dlopen`, `dlsym` | `LoadLibraryA`, `GetProcAddress` |

In addition, 33 stdlib modules call the system on their own (see
`INVENTARIO-C.md`).

## 2. Our own layer: "Suelo"

One small interface the runtime uses for everything. Each target implements
it; the rest of the runtime and the stdlib do not know where they run.

**Mandatory (every target):**

| Function | What it does |
|---|---|
| `suelo_memoria(inicio, fin)` | Hands over the available memory. With a system: asks with `mmap`. Without: fixed by the linker script. |
| `suelo_escribir(bytes)` | Text output. With a system: `write`. Without: serial port. |
| `suelo_reloj_ns()` | Monotonic time. |
| `suelo_detener(codigo)` | Program end or panic. |

**Capabilities (each may be missing):** `archivos`, `red`, `hilos`,
`procesos`, `azar`, `leer` (input), `senales`, `bibliotecas`.

### Mode 1: with an operating system

- **Linux:** already straight to the kernel. Missing: the 15 group A
  modules must stop asking for libc.
- **macOS and Windows:** as far as possible. The limit is §2 of
  `INVENTARIO-C.md`: direct calls are not stable there. The door can be
  narrowed (fewer functions, no `getaddrinfo`, no OpenSSL or Schannel), not
  removed.

### Mode 2: without an operating system

| Target | Boot | Memory | Output | Clock | Format |
|---|---|---|---|---|---|
| Cortex-M (ARMv7-M, Thumb-2) | Vector table, copy `.data`, clear `.bss` | RAM from the linker script | UART | SysTick | `.elf`, `.bin`, `.uf2` |
| RISC-V 32 (RV32IMAC) | `_start`, stack pointer | the same | UART | `mtime` | `.elf`, `.bin`, `.uf2` |
| x86-64 kernel in QEMU | Multiboot2 or Limine, long mode | Loader's memory map | Serial port 0x3F8 | HPET or TSC | `.elf`, ISO image |

To be written: two new code generators (Thumb-2 and RV32; today there are
x86-64, ARM64 and WebAssembly), a linker with a memory script, and a minimal
runtime. **64-bit integers on 32-bit machines:** today every value is 64
bits. That is the most expensive part of mode 2 and the first to measure.

Why it comes after the collector: a collector must walk stacks, stop threads
and ask the system for memory. With ownership, memory is a simple allocator
over a fixed region, which fits in a microcontroller.

## 3. Which parts of the stdlib work without a system

Counted by name search over the 486 modules, **without following imports**;
the exact classification will come from the tool at the end of this section.

| Needs | Modules mentioning it | Without a system |
|---|---|---|
| Files | 98 | No, unless with our own file system on flash |
| Processes, environment | 52 | No |
| Network | 49 | Not at first; yes with our own driver and TCP/IP stack |
| Time | 39 | Yes (chip clock) |
| Threads, channels | 16 | Not at first; cooperative tasks yes |
| None of the above | the rest | Yes: text, lists, maps, math, JSON, cryptography, compression, formats |

### How the compiler warns

- Every `sys_*` function and every module declares the capability it needs:
  `// requiere: archivos`.
- The compiler propagates it through imports and calls.
- Compiling for a target without that capability is a **compile error**,
  with the full chain:

```
error[E0050]: "leer_archivo" needs files and target cortex-m0 has none
  --> main.cfv:12
   = reached through: main → cargar_config → leer_archivo
   = fix: embed the data as text in the program, or build with --target linux
```

- `cforge check --target cortex-m0` tells which modules work, without
  building.
- `cforge capacidades file.cfv` lists what a program needs. The same tool
  produces the exact stdlib table.

## 4. Proposed order (after 6.30)

1. Declared capabilities and error E0050, on today's targets (WebAssembly
   is already a target without files or threads: it serves as the test).
2. "Suelo" on Linux, macOS and Windows, without changing behaviour.
3. x86-64 kernel in QEMU: reuses the existing x86-64 generator, so it is
   the first and cheapest target without a system.
4. RISC-V 32 and Cortex-M, with `.uf2`.
5. Fixed-memory allocator and cooperative tasks.

## 5. Decided

1. First target without a system: x86-64 kernel in QEMU.
2. Reference board: Raspberry Pi Pico 2, for ARM and RISC-V.
3. Order: layers and E0050 on today's targets → "Suelo" on Linux, macOS and
   Windows → QEMU → RISC-V 32 and Cortex-M → fixed-memory allocator and
   cooperative tasks.

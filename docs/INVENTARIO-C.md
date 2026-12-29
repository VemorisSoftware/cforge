# Inventario: C dentro de C-Forge y plan para quitarlo

*English below: [Inventory: C inside C-Forge and the plan to remove it](#inventory-c-inside-c-forge-and-the-plan-to-remove-it).*

Estado: **aprobado el 24 de diciembre de 2026**, sin programar; se hace
después de la 6.30. Medido sobre la rama `v630-recolector` (`4d107fd`).

Decidido: la redacción de la regla del §2; `sqlite`, `lua`, `java`,
`dotnet` y `puente` salen a paquetes aparte; `cforge install` y
`cforge publicar` siguen con OpenSSL o Schannel hasta que `blindaje` tenga
auditoría externa (mientras, `CFORGE_TLS=blindaje` para probarlo, y medir
cuántos servidores reales funcionan solo con TLS 1.3); las herramientas en
Python y shell se quedan, y las nuevas se escriben en C-Forge cuando se
pueda. La regla se comprueba con `python3 herramientas/sin_c.py --check`.

## 1. Resumen

| Dónde | Qué hay hoy |
|---|---|
| Compilador (`bootstrap/nativo`, 40.808 líneas) | 0 líneas de C y 0 bibliotecas de C. |
| Runtime (`runtime/`, 26.998 líneas) | 0 líneas de C. Usa bibliotecas ajenas en 3 lugares: TLS (OpenSSL en Linux y macOS, Schannel en Windows), SDL2 y los puentes a otros lenguajes. |
| Stdlib (486 módulos) | 0 líneas de C. 33 módulos llaman a funciones externas; 31 usan memoria de C (416 usos de `c_reservar`, `c_liberar`, `c_leer*`, `c_escribir*`). |
| Archivos `.c` del repositorio | 8, todos en `benchmarks/` y `tests/`: comparaciones de velocidad y pruebas de que un usuario puede llamar a C. Ninguno se distribuye. |
| Herramientas | 29 guiones en Python, 55 en shell y la extensión de VS Code en JavaScript. No son C, pero tampoco C-Forge. |

Corrección: en la propuesta anterior escribí 202 usos en 27 módulos. Con
todas las variantes de `c_leer*` y `c_escribir*` son **416 usos en 31
módulos**.

## 2. Un límite que hay que conocer

En Linux, C-Forge ya habla directo con el kernel, sin libc (44 llamadas al
sistema distintas). En macOS y Windows eso no se puede hacer de forma
estable:

- **macOS:** Apple no garantiza los números de las llamadas al sistema; la
  única interfaz estable es `libSystem`. C-Forge usa 54 funciones de ahí.
- **Windows:** los números cambian entre versiones; la interfaz estable es
  `kernel32.dll` y `ws2_32.dll`. C-Forge usa 69 funciones.

Esas bibliotecas **son** el sistema operativo en esas plataformas, no una
dependencia de C que C-Forge traiga. Propongo que la regla se escriba así:

> C-Forge no contiene C: ni una línea de C, ni bibliotecas de C de terceros,
> ni libc donde el sistema permite evitarla. En macOS y Windows habla con el
> sistema por la única puerta estable que el sistema ofrece, y solo desde
> `runtime/sys_*.cfv`.

Si prefieres llamadas directas también en macOS y Windows, se puede, pero
los programas dejarían de funcionar con cada actualización del sistema. No
lo recomiendo.

## 3. Runtime

| Qué | Biblioteca | Para qué | Reemplazo | Costo |
|---|---|---|---|---|
| TLS del runtime (15 funciones `tls_*`) | `libssl` (OpenSSL) en Linux y macOS; `secur32.dll` (Schannel) en Windows | HTTPS de `http_*`, `cforge install`, `cforge publicar` | `stdlib/blindaje.cfv`: TLS 1.3 propio, ya escrito. Hay que subirlo al runtime o hacer que el runtime lo importe. | Medio. Es la dependencia más importante: hoy la descarga de paquetes confía en OpenSSL. Pierde TLS 1.2: hay que medir cuántos servidores lo exigen. |
| Azar | `getentropy` (macOS), `BCryptGenRandom` (Windows), llamada 318 (Linux) | Claves, nonces | Ninguno: es el sistema. | — |
| Nombres de red | `getaddrinfo` en macOS y Windows; en Linux ya hay resolvedor propio | DNS | Resolvedor propio en las tres. | Bajo. |
| `runtime/sdl.cfv` (222 líneas) | SDL2 | Ventana, teclado, sonido de `juego` y `audio` | Ver §4, grupo F. | Alto. |
| `c_biblioteca`, `extern` | `dlopen` / `LoadLibraryA` | Que el usuario llame a C | Se queda: es la función para usuarios (C1, solo en `inseguro`). | — |
| Puentes Lua, Java, .NET | `liblua`, JVM, `hostfxr` | Llamar a esos lenguajes | Fuera del núcleo: paquetes aparte. | Bajo (mover). |

## 4. Stdlib: los 33 módulos

**Grupo A — llaman a libc para lo que el runtime ya sabe hacer (15
módulos).** Reemplazo: usar las funciones `sys_*` del runtime (en Linux,
directo al kernel). Costo bajo y mecánico.

| Módulo | Funciones de libc |
|---|---|
| `anillo` | `socket bind listen getsockname setsockopt close mmap munmap syscall` |
| `blindaje`, `cristal`, `malla` | `socket bind listen accept setsockopt close` |
| `bus`, `contenedor` | `socket connect read write close getuid` |
| `buzon`, `latido` | sockets, `poll pipe fcntl getsockopt` |
| `sonda` | `socket bind sendto recvfrom setsockopt if_nametoindex close` |
| `archivo_kv`, `cofre` | `open close pread pwrite fsync mkdir rename rmdir unlink` |
| `sistema`, `terminal`, `piloto` | `popen pclose fread system statvfs sysconf` |
| `recolector` | `read` |

**Grupo B — dispositivos (5 módulos).** `serie` (termios: 14 funciones),
`pines`, `usb`, `mando` (`ioctl`), `vigia` (`inotify_*`). Reemplazo: `ioctl`
y las llamadas de inotify directas. En macOS y Windows, por la puerta del
sistema. Costo bajo a medio.

**Grupo C — `jit`.** `mmap mprotect munmap memcpy`. Reemplazo: `sys_*` y
una copia propia. Costo bajo.

**Grupo D — el sistema mismo (3 módulos).** `ventanas_api` (kernel32,
user32, advapi32, shell32, ole32, ntdll), `apple` (libobjc, Foundation),
`navegador` (56 funciones del navegador, en WebAssembly). No son C de
terceros: son la interfaz del sistema o del navegador. Se quedan, dentro de
`inseguro` y con `MemoriaC`.

**Grupo E — `sqlite`.** `libsqlite3`, 29 funciones. Es la única biblioteca
de C de terceros con lógica propia que usa la stdlib. Dos caminos:

1. Sacarla del núcleo a un paquete aparte (`cforge install sqlite`), que
   use C dentro de `inseguro` como cualquier usuario. Costo bajo.
2. Escribir un motor compatible con el formato de SQLite en C-Forge. Costo
   muy alto (SQLite tiene unas 150.000 líneas de C).

Recomiendo 1, y que `archivo_kv` y `cofre` (ya en C-Forge) sean el
almacenamiento del núcleo.

**Grupo F — ventana, teclado y sonido (4 módulos y `runtime/sdl.cfv`).**
`audio`, `juego` (SDL2), `teclado` (Xlib, XTest, xcb; ApplicationServices;
user32). Reemplazo: hablar con cada sistema sin biblioteca intermedia.
Linux: protocolo X11 por socket y ALSA por `ioctl`. macOS: Cocoa y
CoreAudio por la puerta del sistema. Windows: user32 y WASAPI. Costo alto:
es el grupo más grande.

**Grupo G — puentes (5 módulos).** `lua`, `java`, `dotnet`, `tls`, `puente`
(`msvcrt.dll`). Llamar a otro lenguaje es, por definición, usar código
ajeno. Reemplazo: paquetes aparte, fuera del núcleo. `tls` desaparece
cuando el runtime use `blindaje`.

## 5. Orden propuesto

1. TLS del runtime sobre `blindaje` (quita OpenSSL y Schannel).
2. Grupo A (15 módulos) y C.
3. `MemoriaC` y pasar los 416 usos a `MemoriaC` o a `inseguro`.
4. Grupo B.
5. Grupos E y G fuera del núcleo.
6. Resolvedor de nombres propio en macOS y Windows.
7. Grupo F.
8. Herramientas de Python y shell a C-Forge, si quieres que "100 %
   C-Forge" cubra también el repositorio. Es aparte de "nada de C".

Una prueba nueva en el gate: ningún módulo de la stdlib ni del runtime
declara `extern` hacia una biblioteca fuera de una lista corta (la puerta
del sistema), y ningún binario de Linux pide `libc`.

## 6. Decidido

1. La regla del §2, con libSystem, kernel32 y ws2_32 como la puerta del
   sistema.
2. `sqlite` y los puentes: paquetes aparte.
3. Las herramientas de Python y shell se quedan.

---

# Inventory: C inside C-Forge and the plan to remove it

Status: **approved on December 24, 2026**, not implemented; done after
6.30. Measured on branch `v630-recolector` (`4d107fd`).

Decided: the wording of the §2 rule; `sqlite`, `lua`, `java`, `dotnet` and
`puente` move to separate packages; `cforge install` and `cforge publicar`
keep OpenSSL or Schannel until `blindaje` has an external audit (meanwhile
`CFORGE_TLS=blindaje` to test it, and measuring how many real servers work
with TLS 1.3 only); Python and shell tooling stays, and new tools are
written in C-Forge when possible. The rule is checked by
`python3 herramientas/sin_c.py --check`.

## 1. Summary

| Where | What is there today |
|---|---|
| Compiler (`bootstrap/nativo`, 40,808 lines) | 0 lines of C and 0 C libraries. |
| Runtime (`runtime/`, 26,998 lines) | 0 lines of C. Uses foreign libraries in 3 places: TLS (OpenSSL on Linux and macOS, Schannel on Windows), SDL2 and the bridges to other languages. |
| Stdlib (486 modules) | 0 lines of C. 33 modules call external functions; 31 use C memory (416 uses of `c_reservar`, `c_liberar`, `c_leer*`, `c_escribir*`). |
| `.c` files in the repository | 8, all under `benchmarks/` and `tests/`: speed comparisons and tests that a user can call C. None is shipped. |
| Tooling | 29 Python scripts, 55 shell scripts and the VS Code extension in JavaScript. Not C, but not C-Forge either. |

Correction: the earlier proposal said 202 uses in 27 modules. Counting every
`c_leer*` and `c_escribir*` variant it is **416 uses in 31 modules**.

## 2. A limit to be aware of

On Linux, C-Forge already talks straight to the kernel, without libc (44
distinct system calls). On macOS and Windows that cannot be done stably:

- **macOS:** Apple does not guarantee system call numbers; the only stable
  interface is `libSystem`. C-Forge uses 54 functions from it.
- **Windows:** numbers change between releases; the stable interface is
  `kernel32.dll` and `ws2_32.dll`. C-Forge uses 69 functions.

Those libraries **are** the operating system on those platforms, not a C
dependency C-Forge brings along. I propose wording the rule like this:

> C-Forge contains no C: not one line of C, no third-party C libraries, and
> no libc where the system allows avoiding it. On macOS and Windows it talks
> to the system through the only stable door the system offers, and only
> from `runtime/sys_*.cfv`.

Direct calls on macOS and Windows are possible, but programs would break
with every system update. I do not recommend it.

## 3. Runtime

| What | Library | Purpose | Replacement | Cost |
|---|---|---|---|---|
| Runtime TLS (15 `tls_*` functions) | `libssl` (OpenSSL) on Linux and macOS; `secur32.dll` (Schannel) on Windows | HTTPS for `http_*`, `cforge install`, `cforge publicar` | `stdlib/blindaje.cfv`: our own TLS 1.3, already written. It must move into the runtime or be imported by it. | Medium. The most important dependency: package downloads trust OpenSSL today. TLS 1.2 is lost: how many servers require it must be measured. |
| Randomness | `getentropy` (macOS), `BCryptGenRandom` (Windows), syscall 318 (Linux) | Keys, nonces | None: it is the system. | — |
| Name resolution | `getaddrinfo` on macOS and Windows; Linux already has its own resolver | DNS | Own resolver on all three. | Low. |
| `runtime/sdl.cfv` (222 lines) | SDL2 | Window, keyboard, sound for `juego` and `audio` | See §4, group F. | High. |
| `c_biblioteca`, `extern` | `dlopen` / `LoadLibraryA` | Letting users call C | Stays: it is the user-facing feature (C1, only inside `inseguro`). | — |
| Lua, Java, .NET bridges | `liblua`, JVM, `hostfxr` | Calling those languages | Out of the core: separate packages. | Low (move). |

## 4. Stdlib: the 33 modules

**Group A — call libc for what the runtime already does (15 modules).**
Replacement: use the runtime's `sys_*` functions (on Linux, straight to the
kernel). Low, mechanical cost. Modules: `anillo`, `blindaje`, `cristal`,
`malla`, `bus`, `contenedor`, `buzon`, `latido`, `sonda` (sockets, `poll`,
`pipe`, `fcntl`); `archivo_kv`, `cofre` (`open pread pwrite fsync rename`…);
`sistema`, `terminal`, `piloto` (`popen system statvfs sysconf`);
`recolector` (`read`).

**Group B — devices (5 modules).** `serie` (termios: 14 functions), `pines`,
`usb`, `mando` (`ioctl`), `vigia` (`inotify_*`). Replacement: direct `ioctl`
and inotify calls. On macOS and Windows, through the system door. Low to
medium cost.

**Group C — `jit`.** `mmap mprotect munmap memcpy`. Replacement: `sys_*`
and our own copy. Low cost.

**Group D — the system itself (3 modules).** `ventanas_api` (kernel32,
user32, advapi32, shell32, ole32, ntdll), `apple` (libobjc, Foundation),
`navegador` (56 browser functions, in WebAssembly). Not third-party C: the
system's or the browser's interface. They stay, inside `inseguro` and with
`MemoriaC`.

**Group E — `sqlite`.** `libsqlite3`, 29 functions. The only third-party C
library with its own logic used by the stdlib. Two paths:

1. Move it out of the core into a separate package (`cforge install
   sqlite`) that uses C inside `inseguro` like any user. Low cost.
2. Write an engine compatible with the SQLite format in C-Forge. Very high
   cost (SQLite is about 150,000 lines of C).

I recommend 1, with `archivo_kv` and `cofre` (already C-Forge) as the core
storage.

**Group F — window, keyboard and sound (4 modules and `runtime/sdl.cfv`).**
`audio`, `juego` (SDL2), `teclado` (Xlib, XTest, xcb; ApplicationServices;
user32). Replacement: talk to each system with no library in between. Linux:
the X11 protocol over a socket and ALSA through `ioctl`. macOS: Cocoa and
CoreAudio through the system door. Windows: user32 and WASAPI. High cost:
the largest group.

**Group G — bridges (5 modules).** `lua`, `java`, `dotnet`, `tls`, `puente`
(`msvcrt.dll`). Calling another language is by definition using foreign
code. Replacement: separate packages outside the core. `tls` disappears once
the runtime uses `blindaje`.

## 5. Proposed order

1. Runtime TLS over `blindaje` (removes OpenSSL and Schannel).
2. Groups A (15 modules) and C.
3. `MemoriaC`, and moving the 416 uses to `MemoriaC` or `inseguro`.
4. Group B.
5. Groups E and G out of the core.
6. Own name resolver on macOS and Windows.
7. Group F.
8. Python and shell tooling to C-Forge, if "100 % C-Forge" should also
   cover the repository. That is separate from "no C".

A new gate test: no stdlib or runtime module declares an `extern` to a
library outside a short list (the system door), and no Linux binary asks
for `libc`.

## 6. Decided

1. The §2 rule, with libSystem, kernel32 and ws2_32 as the system door.
2. `sqlite` and the bridges: separate packages.
3. Python and shell tooling stays.

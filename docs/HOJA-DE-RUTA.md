# Hoja de ruta de C-Forge: de la 6.26 a «mejor que C++ y Rust, medido»

(English: [HOJA-DE-RUTA.en.md](HOJA-DE-RUTA.en.md).)

Esta hoja de ruta elimina todos los frenos de C-Forge, hasta los más chicos.
Están verificados en
[`EXIGENCIAS.md`](EXIGENCIAS.md#crítica-externa-verificada-el-16-de-diciembre-de-2026-con-la-6261).
La meta es que C-Forge sea mejor que C++ y Rust en todo, medido de forma
honesta.

**Decisión del 16 de diciembre de 2026:**

- C-Forge adopta **ownership y préstamos como Rust, y son obligatorios. El
  recolector de basura se elimina.**
- Sale como **C-Forge 7.0**, con la herramienta de migración `cforge migrar`.
- La 6.x recibe parches de seguridad durante 12 meses, según
  [`COMPATIBILIDAD.md`](COMPATIBILIDAD.md).

**Decisión del 27 y 28 de diciembre de 2026, que reemplaza los dos últimos
puntos:**

- La propiedad obligatoria y el fin del recolector **se adelantan a la
  6.30**, para todos los programas. La 6.30 no tiene fecha: sale cuando pase
  todas las pruebas de memoria. La 7.0 tampoco tiene fecha.
- La serie 6.29 termina en la 6.29.2 y recibe arreglos solo para fallas
  graves de seguridad, hasta 6 meses después de que salga la 6.30 (antes:
  12 meses). La serie 6.28 terminó con la 6.28.4 y ya no recibe arreglos.
- Es un cambio de lo prometido y está dicho así en
  [`COMPATIBILIDAD.md`](COMPATIBILIDAD.md).

**Reglas para todas las versiones:**

- Cada bloque sale en su propia versión, en el orden de abajo. Las
  versiones de cada bloque pueden correrse según lo que se mida, pero el
  orden se mantiene.
- Antes de publicar: CI en verde en las 6 plataformas, `release-check`
  completo, Fuzz Lab de 30 minutos e instalar encima de la versión anterior.
- Nada se anuncia sin medirlo, y cada medición dice en qué máquina y con
  qué versión se hizo.
- Al terminar cada bloque hay un reporte con números reales: qué frenos se
  eliminaron y cuáles quedan.

## Lo que pedía `COMPATIBILIDAD.md` para la 7.0 (plan anterior, reemplazado)

*Esta sección describe el plan del 16 y 17 de diciembre de 2026. La
propiedad obligatoria ya no espera a la 7.0: llega en la 6.30 (decisión de
arriba), y los plazos de soporte son los de `COMPATIBILIDAD.md`.*

La 7.0 rompe programas, así que sigue las reglas de «La versión mayor»:

1. **Anuncio al menos 6 meses antes**, con dos versiones menores de por
   medio. El anuncio es esta hoja de ruta (16 de diciembre de 2026), así que
   la 7.0 no sale antes del **16 de junio de 2027**, y esa es su fecha
   (decisión del 17 de diciembre de 2026). El ownership se programa desde el
   18 de diciembre y se publica antes como **vista previa opcional**, sin
   cambiar el modo por defecto hasta la 7.0.
2. **La última 6.x avisa de todo lo que cambia.** La 6.28 y la 6.29 corren
   la revisión de préstamos de la 7.0 como **avisos**, con `cforge migrar
   --revisar`: un programa que compila sin avisos en la 6.29 compila en la
   7.0.
3. **Guía de migración completa** (`docs/MIGRAR-A-7.md`, en español e
   inglés) el día que sale la 7.0.
4. **La 6.29 recibe arreglos de seguridad durante 12 meses** desde que sale
   la 7.0. *(Reemplazado: solo fallas graves, hasta 6 meses después de la
   6.30.)*

## Plan vigente (18 de diciembre de 2026, con el cambio del 27 y 28)

Vemoris reordenó el plan el 18 de diciembre de 2026: cada bloque es su
propia versión 6.x y todo llega como vista previa opcional. Ese plan ponía
la propiedad obligatoria y el fin del recolector en la 7.0, con fecha; desde
el 27 de diciembre llegan en la 6.30, sin fecha (última fila). Esta
tabla reemplaza los números de versión del resumen de abajo; el detalle de
cada bloque sigue valiendo.

| Bloque | Versión | Qué trae | Estado |
|---|---|---|---|
| 1 | 6.27 | Propiedad y préstamos, vista previa (`--propiedad`): revisor, vistas, iteradores, `ConstructorTexto` | Publicada (18 de diciembre de 2026); límites en `PROPIEDAD.md` §15 |
| 2 | 6.28 | Núcleo de la stdlib al modelo nuevo (386 de 486 módulos pasan el revisor); `cforge migrar --revisar`; tipos deducidos, y lo desconocido como dueño; avisos de la 7.0; guía de migración | Hecho (20 de diciembre de 2026) |
| 2 | 6.29 | `cforge migrar` completo; los 100 módulos de la stdlib que faltan y el rediseño de `nodos`, `ensayo`, `analitica` y `cosecha`; después, quitar el recolector del runtime | Pendiente |
| 3 | 6.29 – 6.30 | Sin sistema operativo: freestanding, `nucleo`, 32 bits, `.bin`/`.hex`/`.uf2`, QEMU en el CI; después, licencia MIT OR Apache-2.0 | Pendiente |
| 4 | 6.31+ | Rendimiento: IR SSA, nivel superior, WASM, callbacks en ARM64 y RISC-V | Pendiente |
| 5 | — | Concurrencia: tareas M:N, concurrencia estructurada | Pendiente |
| 6 | — | Herramientas: DWARF/PDB y DAP, `cforge perfil`, incremental, LSP, pila entre lenguajes | Pendiente |
| 7 | — | Ecosistema: núcleo chico, registro firmado, bindgen, SDKs, web, móvil, GPU | Pendiente |
| — | 6.30 (sin fecha) | Propiedad obligatoria y sin recolector (antes anunciada para la 7.0) | En curso |

## Resumen

| Bloque | Versión | Qué elimina | Hecho cuando… |
|---|---|---|---|
| 0 | 6.26.2 | Los frenos chicos (29–34) | Ver abajo |
| 1 | 6.27 – 6.29, 7.0 | El GC y sus pausas | Ownership obligatorio; 0 pausas; stdlib sin GC; `cforge migrar` |
| 1 | 7.1 | La dependencia del SO | Kernel mínimo propio que arranca en QEMU (x86-64 y RISC-V64) |
| 1 | 7.2 | Solo 64 bits | LED en Cortex-M con 2 KB de RAM en QEMU; `.bin`/`.hex`/`.uf2` |
| 1 | 7.3 | Solo Apache | `MIT OR Apache-2.0 WITH Swift-exception` |
| 2 | 7.4 – 7.6 | Rendimiento | IR SSA; objetos ≤ 1,2× de C++; cierres ≤ 1,1×; dentro de 1,1× de C |
| 3 | 7.7 – 7.8 | Concurrencia | Tareas M:N con work-stealing; concurrencia estructurada |
| 4 | 7.9 – 7.12 | Herramientas | DAP y PDB; `cforge perfil`; incremental; LSP completo; pila entre lenguajes |
| 5 | 7.13 en adelante | Ecosistema | Núcleo chico; registro firmado; SDKs; web; móvil; GPU |

## 6. Los chicos — 6.26.2 (ya en curso)

Van primero porque ya están empezados:

29. Compilación igual o más rápida que la 6.24.2, con una prueba de tiempo
    en el gate.
30. Prueba de instalar encima de la anterior en RISC-V.
31. Las 56 instrucciones NEON que `cforge asm` todavía no desensambla.
32. ✅ El benchmark de C, verificado: mismo algoritmo y enteros de 64 bits;
    gcc y clang con `-O2`, `-O3` y `-march=native`; mediana de 10 corridas;
    el arranque del proceso contado igual en todos. Resultado: C con clang
    15 ms, Rust 15 ms y C-Forge 15 ms; C con gcc 23 ms, porque gcc no usa
    la división de 32 bits. La tabla de la web muestra el compilador más
    rápido de C y C++ en cada prueba (`benchmarks/primos_fib`,
    `benchmarks/nativo_vs`, `benchmarks/comparativa`).
33. La salida de `install.sh` y de `--help` sin la mascota vieja, mostrada.
34. De dónde sale el pie «Generated by Claude Code» en los PR.

## 🥇 1. Sin GC y sin depender del sistema operativo

### Ownership (6.27 – 6.29 y 7.0)

1. **Diseño primero:** [`PROPIEDAD.md`](PROPIEDAD.md) (español e inglés),
   que tiene que aprobar Vemoris antes de escribir código. Cubre:
   - Dueño, movimiento y préstamos (`&` para leer, `&mut` para modificar).
   - Lifetimes deducidos sin anotaciones en los casos comunes.
   - `compartido` (conteo de referencias) para grafos y árboles.
   - Hilos, closures, `congelar`, `protegido` y canales.
   - Una comparación honesta con Rust.
2. **Revisión de préstamos y liberación determinista (RAII).**
   - **6.28:** la revisión corre como avisos.
   - **6.29:** avisa de todo lo que cambia en la 7.0.
   - **7.0:** los avisos pasan a ser errores.
   - **Hecho cuando:**
     - `benchmarks/10_pausas_recolector.cfv` reescrito da **0 pausas**
       (hoy 49 ms con 1 millón de objetos vivos y 107 ms con 4 hilos).
     - Fuzz Lab no encuentra un uso después de liberar ni una doble
       liberación con AddressSanitizer en los programas de prueba.
3. **El runtime sin GC, y toda la stdlib** (486 módulos) pasa al modelo
   nuevo.
   - **Hecho cuando** `cforge peso` no muestra ninguna función `gc_*` en
     ningún programa.
4. **`cforge migrar`:** convierte el código de la 6.x. Agrega `&`, `&mut`,
   `mover` y `compartido` donde hace falta y deja comentado lo que no puede
   decidir solo.
   - **Hecho cuando:**
     - Migra `tests/`, `ejemplos/`, `site/` y los proyectos internos
       (Atalaya, VSR y la plataforma de informes).
     - Cada programa migrado da la misma salida que en la 6.29.
5. **Errores que enseñan:** cada error de préstamos tiene explicación,
   ejemplo y arreglo automático en el LSP (acción rápida), en español e
   inglés, y su código en `cforge explicar`.
   - **Hecho cuando** la prueba de `explicar` compila todos los ejemplos (ya
     existe para E0001–E0035) y cada arreglo automático deja el programa
     compilando.

**Riesgos:**

- La migración es el cambio más grande desde la 1.0. **Mitigación:** 6
  meses de avisos y `cforge migrar` probado contra todo el código propio
  antes de la 7.0.
- La revisión de préstamos puede frenar la compilación. **Mitigación:** la
  prueba de tiempo del gate (punto 29) también vigila la 7.0.

### Sin sistema operativo (7.1 y 7.2)

6. **Destino freestanding (7.1):** `--target freestanding-x86_64` y
   `freestanding-riscv64`.
   - Sin syscalls y con un punto de entrada propio (`#[Entrada]`).
   - Script de enlazado generado, o uno propio con `--enlazado archivo.ld`.
   - Biblioteca `nucleo`, como `core` de Rust: enteros, decimales,
     rebanadas, textos fijos, `Opción`/`Resultado` y formato sin asignar.
7. **Bajo nivel (7.1), siempre dentro de `inseguro { }`:**
   - Registros `volatil` en direcciones físicas (MMIO).
   - Ensamblador en línea (reusando el ensamblador Yunque).
   - Atributos `#[Interrupcion]`, `#[Alinear(n)]` y `#[Seccion(".x")]`.
8. **32 bits (7.2):**
   - **Primero:** Cortex-M (Thumb-2: RP2040 y STM32) y RISC-V 32 (RV32IMC:
     ESP32-C3).
   - **Después, evaluación honesta:**
     - **Xtensa (ESP32 clásico):** se puede, pero es un backend grande
       (registros en ventana y un ABI propio). Solo si hay demanda: el
       ESP32-C3 ya cubre WiFi y BLE.
     - **AVR de 8 bits (Arduino Uno):** se puede con tipos fijos y sin
       asignación dinámica, pero cuesta mucho. Hay 2 KB de RAM, punteros de
       16 bits y memoria Harvard (flash y RAM separadas), y no hay división
       por hardware. Sería una demostración medida, después de Cortex-M y
       RISC-V 32.
9. **Formatos (7.2):** `.bin`, `.hex` (Intel HEX) y `.uf2`.
10. **Pruebas en QEMU dentro del CI:**
    - Un LED en Cortex-M con 2 KB de RAM (`qemu-system-arm`, mirando el
      registro GPIO).
    - Un kernel mínimo propio que arranca en `qemu-system-x86_64`
      (Multiboot2) y en `qemu-system-riscv64` (OpenSBI), imprime por el
      puerto serial y atiende una interrupción del temporizador.
11. **Licencia MIT (7.3):** cuando 1 a 10 estén en verde, pasar a `MIT OR
    Apache-2.0 WITH Swift-exception`, como Rust, en el repositorio, el sitio
    y los paquetes.

## 🥈 2. Rendimiento (7.4 – 7.6)

12. **Optimizador con IR en forma SSA:**
    - Inlining (también entre módulos).
    - Escape analysis.
    - Análisis de alias.
    - Desenrollado de bucles.
    - Vectorización automática (AVX2, AVX-512 y NEON).
    - PGO.
    - Cada pase tiene un interruptor, y Fuzz Lab compara el resultado con y
      sin optimizar.
13. **Variables del nivel superior optimizadas.** Hoy son 2,4× más lentas
    que las locales: primos + fib(30) tarda 37 ms suelto en el nivel
    superior y 15 ms dentro de funciones (mediana de 10 corridas).
14. **Metas**, con las tablas de `benchmarks/` y medidas como en el punto 32:
    - Objetos ≤ 1,2× de C++ (hoy 2,8×).
    - Cierres ≤ 1,1× (hoy 1,6×).
    - En general, dentro de 1,1× de C: fib, textos y árboles incluidos.
      Hoy C++ es 11 % más rápido en fib, y Rust 15–25 % más rápido en
      árboles y textos.

## 🥉 3. Concurrencia (7.7 – 7.8)

15. **Async liviano:** tareas M:N con work-stealing.
    - **Hecho cuando:**
      - 1 millón de tareas vivas caben en < 1 GB.
      - Las conexiones por segundo están al nivel de Tokio y de Go, con el
        mismo servidor.
16. **Concurrencia estructurada:** ninguna tarea queda huérfana, y la
    cancelación es segura (los `finalmente` corren y los dueños liberan).

## 4. Herramientas (7.9 – 7.12)

17. **Depurador:** DWARF (Linux y macOS) y PDB (Windows), con puntos de
    parada y variables en VS Code (DAP), GDB y LLDB, probado en el CI en las
    3 plataformas.
18. **`cforge perfil` / `profile`:** CPU, asignaciones y contención de
    hilos, con flamegraph, en las 3 plataformas.
19. **Compilación incremental.**
    - **Hecho cuando:** en un proyecto de 200 000 líneas, cambiar una
      función recompila en < 200 ms.
20. **LSP al nivel de rust-analyzer:** renombrar, referencias, extraer
    función, acciones rápidas e inlay hints.
21. **Pila de llamadas que cruza lenguajes** (C-Forge ↔ C/C++/Rust).

## 5. Ecosistema (7.13 en adelante)

22. **Núcleo oficial chico de la stdlib:** memoria, texto, colecciones, E/S,
    hilos, red y crypto. El resto pasa a paquetes oficiales.
23. **Registro de paquetes firmado,** con búsqueda y avisos
    (`cforge auditar` ya existe).
24. **Bindgen más profundo:** tipos complejos de Rust y C++, callbacks en
    todas las arquitecturas y callbacks asíncronos.
25. **Generador de SDKs desde OpenAPI** (Stripe, AWS, Firebase e IA).
26. **Framework web completo:** panel y serverless, sobre las rutas, el ORM
    y las migraciones que ya existen.
27. **Apps móviles con interfaz** (iOS y Android).
28. **GPU real:** Vulkan, Metal y DX12, y cómputo en GPU.

## Confianza (en paralelo)

- **Perfil seguro al estilo MISRA,** como base para ISO 26262.
- **Casos reales con métricas publicadas:** Atalaya, VSR y la plataforma
  de informes.
- **`GOBERNANZA.md`:** cómo se decide, quién mantiene y el compromiso de
  continuidad.
- **Criptografía con las instrucciones del procesador:** AES-NI y
  PCLMULQDQ en x86-64 y las extensiones de criptografía de ARMv8, con el
  AES por software de la 6.28.1 como respaldo donde no existan. Pide que el
  compilador sepa emitirlas y detectar el procesador al arrancar. Meta
  medida: AES-GCM más rápido que en la 6.28.0 (4 539 KiB/s) y `make dudect`
  sin evidencia de fuga.

## Cómo trabajamos

- **Ahora:** terminar la 6.26.2 y escribir `PROPIEDAD.md`.
- **Desde el 18 de diciembre:** el código del ownership y del destino sin
  sistema operativo.
- **Al cerrar cada bloque:** una tabla «antes / después» con los mismos
  benchmarks y la misma máquina, y la lista de `EXIGENCIAS.md` con su
  estado nuevo.

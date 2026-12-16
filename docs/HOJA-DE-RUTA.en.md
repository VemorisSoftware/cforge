# C-Forge roadmap: from 6.26 to "better than C++ and Rust, measured"

(Español: [HOJA-DE-RUTA.md](HOJA-DE-RUTA.md).)

This roadmap removes the limitations from the external critique verified in
[`EXIGENCIAS.md`](EXIGENCIAS.md#crítica-externa-verificada-el-16-de-diciembre-de-2026-con-la-6261).
The goal is for C-Forge to be better than C++ and Rust at everything,
measured honestly. One priority comes before everything else: C-Forge must
stop depending on an operating system.

**Rules for every version:**

- Every large block ships in its own version. The version numbers below may
  shift depending on what gets measured, but the order stays.
- Before publishing: green CI on all 6 platforms, full `release-check`, a
  30-minute Fuzz Lab run and an install over the previous version.
- Nothing is announced without measuring it, and every measurement says
  which machine and which version it was taken on.
- Existing code is not broken without following
  [`COMPATIBILIDAD.md`](COMPATIBILIDAD.md).
- Each phase ends with a report with real numbers: which limitations were
  removed and which remain.

## Summary

| Phase | Version | What it removes | Done when… |
|---|---|---|---|
| 0 | 6.26.2 | Old numbers on the website; unverified critique | `EXIGENCIAS.md` verified and the website shows numbers measured today ✅ |
| 1a | 6.27.0 | Mandatory GC | No-GC mode with RAII, arenas and allocators; the compiler rejects whatever needs the GC |
| 1b | 6.28.0 | OS dependency | `--target freestanding`: a minimal kernel boots in QEMU (x86-64 and RISC-V64) and prints over serial |
| 1c | 6.29.0 | 64-bit only | Cortex-M (Thumb-2) and RISC-V 32: an LED in QEMU, `.bin`/`.hex`/`.uf2`, 2 KB / 64 KB / 264 KB of RAM |
| 1d | 6.30.0 | No real time | Deterministic latency measured in no-GC mode; then `MIT OR Apache-2.0 WITH Swift-exception` |
| 2 | 6.31 – 6.34 | Optimizer, GC, objects | SSA IR; objects ≤ 1.2× C++; GC pauses < 1 ms; within 1.1× of C on pure compute |
| 3 | 6.35 – 6.37 | Concurrency | M:N tasks with work-stealing; structured concurrency; compile-time race checks through types |
| 4 | 6.38 – 6.41 | Tooling | DAP and PDB; `cforge profile`; incremental builds measured on 200,000 lines; full LSP |
| 5 | 6.42 onward | Ecosystem | Small core + official packages; signed registry; SDKs from OpenAPI; web, mobile and GPU |
| 6 | in parallel | Trust | MISRA-style safe profile; real-world cases with metrics; `GOBERNANZA.md` |

## Phase 0 — Verify and plan (6.26.2)

- ✅ Every claim in the critique verified in `EXIGENCIAS.md`: 3 false or
  already resolved, 12 partly true and 16 true.
- ✅ Website benchmarks measured again with 6.26.1. The "73 ms vs 25 ms" was
  stale: with the code inside functions it is 16 ms (Rust 16, C 32). What
  is true is now written on the website: objects 2.7× and closures 1.6×
  slower than C++, and unoptimized global variables (64 ms).
- ✅ This roadmap.
- Fixes for 6.26.2:
  - Slow compilation.
  - RISC-V (`asm` shows raw words).
  - NEON instructions not disassembled.
  - Mascot.
  - macOS installer step in CI (fixed 2 s wait).
  - Top-level variables as fast as locals: the cheapest limitation of all.

**Done when:** `primes + fib(30)` written at the top level runs within
1.1× of the version inside functions (64 ms vs 16 ms today).

## Phase 1 — Independence from the operating system 🔥

### 1a. No-GC mode (6.27.0)

- `// modo sin_gc` (or `cforge build --sin-gc`): no collector and no hidden
  allocations. Memory through RAII (`destruir`, `mover`, `finalmente`,
  which already exist), arenas and custom allocators (an `Asignador`
  interface: reserve, free, resize).
- In that mode the compiler rejects anything that needs the GC: dynamic
  lists and maps without an allocator, capturing closures, concatenated
  strings with no destination. The error says what to use instead (a new
  code in `cforge explain`).
- Fixed-size types are mandatory in that mode: `i8`…`u64`, `f32`/`f64`,
  structs and fixed-length arrays.

**Done when:**

- A no-GC program links **without** the collector's code (`cforge bloat` shows no `gc_*`).
- No allocation goes through the GC heap: a counter in `--debug` checks it in the tests.
- Fuzz Lab has a new target of no-GC programs.

**Risk:** splitting the language in two. **Mitigation:** no-GC mode is a
strict subset; every no-GC program also compiles in normal mode.

### 1b. Target without an operating system (6.28.0)

- `--target freestanding-x86_64` and `freestanding-riscv64`: no syscalls,
  a custom entry point (`#[Entrada]`), a generated linker script (or
  `--enlazado file.ld`) and no mandatory runtime.
- A `nucleo` library, like Rust's `core`: integers, floats, fixed-length
  strings, slices, `Opción`/`Resultado`, allocation-free formatting and
  controlled-overflow arithmetic. It depends on nothing from the operating
  system.
- Low level, only inside `inseguro { }` blocks:
  - `volatil<T>` at a physical address (MMIO).
  - Inline assembly (`asm("…", inputs, outputs)`, reusing the Yunque
    assembler).
  - `#[Interrupcion]`, `#[Alinear(n)]` and `#[Seccion(".x")]` attributes.

**Done when** (tests in CI with QEMU):

- A minimal kernel of our own boots on `qemu-system-x86_64` (Multiboot2) and on `qemu-system-riscv64` (OpenSBI) and prints `Hola desde C-Forge` over the serial port.
- It takes a timer interrupt and counts it.
- The ELF contains no syscall: checked with `cforge asm`.

**Risk:** today's runtime mixes GC, strings and I/O. **Mitigation:** split
it into `nucleo` (no OS) and `sistema` (with OS), and measure each one's
size with `cforge bloat`.

### 1c. 32-bit architectures (6.29.0)

- **First:**
  - ARM Cortex-M (Thumb-2): Raspberry Pi Pico/RP2040 (Cortex-M0+) and STM32 (Cortex-M3/M4).
  - RISC-V 32 (RV32IMC): ESP32-C3.
  - New backends on the same structure as the 64-bit ones.
- **Output formats:** bare-metal ELF, `.bin`, `.hex` (Intel HEX) and `.uf2` (for the Pico).

**Done when** (in CI with QEMU):

- An LED blinks on Cortex-M (`qemu-system-arm -M mps2-an385` or `microbit`, by watching the GPIO register).
- The same program runs with **2 KB, 64 KB and 264 KB** of RAM (QEMU with limited memory, plus a cap in the linker script).
- The `.uf2` passes format validation.
- **Measured and published:** binary size and static RAM on each board, against C (`arm-none-eabi-gcc -Os`) and Rust (`thumbv6m-none-eabi`).

**Afterwards (an honest assessment, not a commitment):**

- **Xtensa (classic ESP32):**
  - **Possible.** It is a new backend with windowed registers and its own
    ABI, plus the ESP-IDF image format.
  - **Cost:** large, similar to a new 64-bit backend. LLVM's Xtensa support
    is only now stabilizing.
  - **Recommendation:** do it only if demand justifies it; the ESP32-C3
    (RISC-V) already covers WiFi/BLE.
- **8-bit AVR (Arduino Uno, ATmega328P):**
  - **Possible, but only for no-GC mode** with fixed types.
  - **Why it is costly:**
    - There are 2 KB of RAM.
    - Pointers are 16-bit.
    - Harvard architecture: flash and RAM have separate address spaces
      (`PROGMEM`).
    - There is no hardware division.
  - **Cost:** large, with little benefit over C.
  - **Recommendation:** after Cortex-M and RISC-V 32, and only as a
    measured demo.

### 1d. Real time and the MIT license (6.30.0)

- **In no-GC mode:**
  - No hidden allocations, checked by the compiler.
  - Interrupt and control-loop latency measured in QEMU and on a real board
    (Pico), with the worst case published (not just the average).
- Once 1a, 1b, 1c and latency are green: `MIT OR Apache-2.0 WITH
  Swift-exception` across the repository, the website and the packages
  (`LICENSE-MIT`, SPDX headers, winget, Homebrew, `.deb`), just like Rust.

## Phase 2 — Performance equal to or better than C++ (6.31 – 6.34)

- **An SSA IR** between the tree and machine code:
  - Cross-module inlining.
  - Escape analysis (moving allocations off the heap).
  - Alias analysis.
  - Loop unrolling.
  - Auto-vectorization (AVX2, AVX-512, NEON) and PGO.
- **Per-call-site method cache:** objects from 2.7× to **≤ 1.2× of C++**
  (`benchmarks/comparativa/objetos`), and closures from 1.6× to ≤ 1.2×.
- **A modern GC** (when the GC is used):
  - Generational, and incremental or concurrent.
  - **Longest pause < 1 ms with gigabytes in use.** Today it is 49 ms with
    1 million live objects and 107 ms with 4 threads
    (`benchmarks/10_pausas_recolector.cfv`).
- **Public, reproducible benchmarks** against C, C++ and Rust, Benchmarks
  Game style, run in CI and published on c-forge.org with each language's
  machine, version and compiler.

**Done when:**

- Pure compute (nbody, spectral-norm, fannkuch, mandelbrot, fasta and binary-trees in no-GC mode) is **within 1.1× of C**.
- No benchmark in the website table is worse than 1.2× of C++ or Rust.

**Risk:** a new optimizer brings codegen bugs. **Mitigation:** every pass
has a switch (`--sin-pase X`), and Fuzz Lab compares results with and
without optimization.

## Phase 3 — Concurrency better than Rust (6.35 – 6.37)

- **M:N tasks** with work-stealing on a thread pool.
  - **Target:** 1 million live tasks in < 1 GB of RAM, and connections per
    second on par with Tokio and Go's goroutines, measured with the same
    server.
- **Structured concurrency:** no task is left orphaned when its scope
  ends, and cancellation is safe (`finalmente` blocks run).
- **Compile-time race checks through types:** Send/Sync-style markers that
  cover what is passed through parameters and channels (today captures,
  globals and C pointers are checked), with messages in Spanish and
  English.
- **Typed `Resultado<T, E>` with `?`** (today `Ok`/`Error` and `?` are
  untyped), alongside `intentar` for those who prefer it.

## Phase 4 — First-class tooling (6.38 – 6.41)

- **Debugger:**
  - Full DWARF (local variables and types) on Linux and macOS.
  - PDB on Windows.
  - A DAP adapter for VS Code, plus GDB and LLDB.
  - **Done when:** a CI test sets a breakpoint, reads a variable and shows
    the stack on all 3 platforms.
- **`cforge profile` / `perfil`:** CPU, allocations, GC pauses and thread
  contention, with a flamegraph; on all 3 platforms.
- **Incremental compilation** per module and per function.
  - **Done when:** in a 200,000-line project, changing one function
    rebuilds in < 200 ms.
- **An LSP on par with rust-analyzer:**
  - Project-wide rename and references.
  - Extract function and quick fixes.
  - Inlay hints.
  - Navigation in < 50 ms on the 200,000-line project.
- **Cross-language stack traces:** a Rust panic or a C fault called from
  C-Forge shows the full stack, on both sides.

## Phase 5 — Ecosystem (6.42 onward)

- **A two-tier stdlib:**
  - **A small official core,** maintained by Vemoris: memory, text,
    collections, I/O, threads, networking and crypto.
  - **Separate official packages** for the rest (databases, image formats,
    physics…), each with its own version.
  - **Risk:** breaking programs that import those modules today.
    **Mitigation:** a transition period with warnings, following
    `COMPATIBILIDAD.md`.
- **An official package registry:** signed, searchable and with security
  advisories (`cforge audit` already exists).
- **Deeper bindgen:**
  - Complex Rust and C++ types.
  - Callbacks on every architecture (today only x86-64) and async
    callbacks.
  - The boundary with Rust ownership, the JVM and .NET.
  - Tests with large real-world libraries.
- **SDKs from OpenAPI:** generate the client for Stripe, AWS, Firebase and
  AI APIs (today `contrato` only generates the documentation).
- **Web:** an admin panel and serverless deployment on top of what already
  exists (`web`, `api_rapida`, `modelo_db` and migrations).
- **Mobile:** native apps with a UI on iOS and Android.
- **Real GPU:** Vulkan, Metal and DirectX 12, plus compute with shaders
  written in C-Forge (today `gpu` runs on the CPU).

## Phase 6 — Trust (in parallel, starting now)

- **A MISRA-style safe profile** (`cforge revisar --perfil seguro`): rules
  checked by the compiler, as a basis for ISO 26262 or IEC 61508. Document
  what an external audit would need (extend `EXTERNAL-AUDIT-SCOPE.md`).
- **Real-world cases:** Atalaya, VSR and the reporting platform, with
  published metrics (traffic, memory, latency and uptime).
- **`GOBERNANZA.md`:** how decisions are made, who maintains C-Forge, the
  continuity commitment and what happens if Vemoris stops maintaining it.
  The Apache 2.0 license already allows a fork under another name.

## How progress is reported

At the end of each phase:

- A "before / after" table with the same benchmarks on the same machine.
- The list of limitations from `EXIGENCIAS.md` with their new status.
- What is still pending.

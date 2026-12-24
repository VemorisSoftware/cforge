# C-Forge roadmap: from 6.26 to "better than C++ and Rust, measured"

(Español: [HOJA-DE-RUTA.md](HOJA-DE-RUTA.md).)

This roadmap removes every limitation of C-Forge, down to the smallest ones.
They are verified in
[`EXIGENCIAS.md`](EXIGENCIAS.md#crítica-externa-verificada-el-16-de-diciembre-de-2026-con-la-6261).
The goal is for C-Forge to be better than C++ and Rust at everything,
measured honestly.

**Decision of December 16, 2026:**

- C-Forge adopts **ownership and borrowing like Rust, and they are
  mandatory. The garbage collector is removed.**
- It ships as **C-Forge 7.0**, with the `cforge migrar` migration tool.
- 6.x gets security patches for 12 months, as
  [`COMPATIBILIDAD.md`](COMPATIBILIDAD.md) requires.

**Rules for every version:**

- Each block ships in its own version, in the order below. The version
  numbers within a block may shift depending on what gets measured, but the
  order stays.
- Before publishing: green CI on all 6 platforms, full `release-check`, a
  30-minute Fuzz Lab run and an install over the previous version.
- Nothing is announced without measuring it, and every measurement says
  which machine and which version it was taken on.
- Each block ends with a report with real numbers: which limitations were
  removed and which remain.

## What `COMPATIBILIDAD.md` requires for 7.0

7.0 breaks programs, so it follows the "major release" rules:

1. **Announced at least 6 months ahead**, with two minor releases in
   between. This roadmap is the announcement (December 16, 2026). **7.0 has
   no date** (decision of December 24, 2026): it ships once the releases
   preparing it are done and 6 months have passed since the last announced
   breaking change. Today that gives a floor: no earlier than June 24, 2027.
   Ownership work starts on December 18 and ships earlier as an **opt-in
   preview**, without changing the default mode until
   7.0.
2. **The last 6.x warns about everything that changes.** 6.28 and 6.29 run
   the 7.0 borrow checker as **warnings**, with `cforge migrar --revisar`: a
   program that compiles without warnings on 6.29 compiles on 7.0.
3. **A full migration guide** (`docs/MIGRAR-A-7.md`, in Spanish and English)
   on the day 7.0 ships.
4. **6.29 gets security fixes for 12 months** after 7.0 ships.

## Current plan (December 24, 2026)

Vemoris's decisions of December 24, 2026. **This order replaces the version
numbers in the tables below.** Work is continuous: when a release ships the
next one starts; if one grows too large it is split into two complete
releases. Safety is not rushed: the golden rule and the closing tests hold
even if they delay 7.0.

| Release | What it brings |
|---|---|
| 6.30 | Memory without a collector: new checker over a tree ("Flujo"), signatures as the contract and named lifetimes, `--verify-memory`, race-free threads at compile time, diagnostics. The collector is removed only once the golden rule holds (`PROPIEDAD.en.md` §17 and §18) |
| 6.31 | Big Cargo: workspaces, features, profiles and incremental cache (also in the LSP) |
| 6.32 | Rest of Cargo and tooling: Git from any server, `[patch]`, vendor, search, yank, build scripts with permissions, `cforge bench`, doctests, linter categories, per-package documentation |
| 6.33 | Language I: types, bounded generics, interfaces as traits, operators, patterns, tuples, modules; bounds between lifetimes and associated types with a lifetime |
| 6.34 | Language II: macros and `derivar`, async tasks without a thread per task, atomics, compile-time reflection |
| 6.35 | Performance: own SSA IR and optimizer (escape analysis, inlining, SIMD, short strings) |
| 6.36 | Platforms: no C and no operating system (three layers, E0050, "Suelo", QEMU kernel, Raspberry Pi Pico 2), 32-bit, FreeBSD, mobile, WebAssembly with threads |
| 7.0 | Everything mandatory (ownership, signatures, globals as `celda` or `protegido`, C memory only inside `inseguro`), editions, syntax grammars (TextMate and tree-sitter) and the VS Code extension, specification and stability promise. **No date; no earlier than June 2027 because of the 6-month notice rule** |

- **"Beat Rust at everything":** on every row of the comparison where
  C-Forge loses or ties, it must come to win, with a test in the repository
  and a number measured against Rust (`--release`). The scoreboard is in
  [`BRECHAS.md`](BRECHAS.md) and is updated with every release. A row
  without evidence is not announced as won.
- **The design of the new language** is in
  [`PROPUESTA-TIPOS.md`](PROPUESTA-TIPOS.md): part 1 (signatures and
  lifetimes) is approved and goes into 6.30; part 2 has its direction
  approved and each item gets its detail before implementation.
- **"C-Forge contains no C"** and **no operating system**: rules and order
  in [`INVENTARIO-C.md`](INVENTARIO-C.md) and
  [`INVENTARIO-SISTEMA.md`](INVENTARIO-SISTEMA.md).

## Plan of December 18, 2026 (order superseded)

Vemoris reordered the plan on December 18, 2026: each block is its own 6.x
release, everything ships as an opt-in preview, and 7.0
makes ownership mandatory and removes the garbage collector. This table
replaces the version numbers in the summary below; the detail of each block
still holds.

| Block | Version | What it brings | Status |
|---|---|---|---|
| 1 | 6.27 | Ownership and borrowing preview (`--propiedad`): checker, views, iterators, `ConstructorTexto` | Released (December 18, 2026); limits in `PROPIEDAD.en.md` §15 |
| 2 | 6.28 | Stdlib core on the new model (386 of 486 modules pass the checker); `cforge migrate --check`; inferred types, unknown values as owners; 7.0 warnings; migration guide | Done (December 20, 2026) |
| 2 | 6.29 | Full `cforge migrate`; the 100 remaining stdlib modules and the redesign of `nodos`, `ensayo`, `analitica` and `cosecha`; then remove the collector from the runtime | Pending |
| 3 | 6.29 – 6.30 | No operating system: freestanding, `nucleo`, 32-bit, `.bin`/`.hex`/`.uf2`, QEMU in CI; then the MIT OR Apache-2.0 license | Pending |
| 4 | 6.31+ | Performance: SSA IR, top level, WASM, callbacks on ARM64 and RISC-V | Pending |
| 5 | — | Concurrency: M:N tasks, structured concurrency | Pending |
| 6 | — | Tooling: DWARF/PDB and DAP, `cforge profile`, incremental builds, LSP, cross-language stacks | Pending |
| 7 | — | Ecosystem: small core, signed registry, bindgen, SDKs, web, mobile, GPU | Pending |
| — | 7.0 (no date; no earlier than June 2027) | Mandatory ownership, no garbage collector | Announced |

## Summary

| Block | Version | What it removes | Done when… |
|---|---|---|---|
| 0 | 6.26.2 | The small limitations (29–34) | See below |
| 1 | 6.27 – 6.29, 7.0 | The GC and its pauses | Mandatory ownership; 0 pauses; GC-free stdlib; `cforge migrar` |
| 1 | 7.1 | OS dependency | A minimal kernel of our own boots in QEMU (x86-64 and RISC-V64) |
| 1 | 7.2 | 64-bit only | An LED on Cortex-M with 2 KB of RAM in QEMU; `.bin`/`.hex`/`.uf2` |
| 1 | 7.3 | Apache only | `MIT OR Apache-2.0 WITH Swift-exception` |
| 2 | 7.4 – 7.6 | Performance | SSA IR; objects ≤ 1.2× C++; closures ≤ 1.1×; within 1.1× of C |
| 3 | 7.7 – 7.8 | Concurrency | M:N tasks with work-stealing; structured concurrency |
| 4 | 7.9 – 7.12 | Tooling | DAP and PDB; `cforge profile`; incremental builds; full LSP; cross-language stacks |
| 5 | 7.13 onward | Ecosystem | Small core; signed registry; SDKs; web; mobile; GPU |

## 6. The small ones — 6.26.2 (in progress)

These come first because they are already underway:

29. Compilation as fast as 6.24.2 or faster, with a timing test in the gate.
30. An install-over-the-previous-version test on RISC-V.
31. The 56 NEON instructions that `cforge asm` doesn't disassemble yet.
32. ✅ The C benchmark, verified: same algorithm and 64-bit integers; gcc and
    clang with `-O2`, `-O3` and `-march=native`; median of 10 runs; process
    startup counted the same way for all. Result: C with clang 15 ms, Rust
    15 ms and C-Forge 15 ms; C with gcc 23 ms, because gcc doesn't use
    32-bit division. The website table shows the fastest C and C++ compiler
    for each benchmark (`benchmarks/primos_fib`, `benchmarks/nativo_vs`,
    `benchmarks/comparativa`).
33. The output of `install.sh` and `--help` without the old mascot, shown.
34. Where the "Generated by Claude Code" footer on PRs comes from.

## 🥇 1. No GC and no operating-system dependency

### Ownership (6.27 – 6.29 and 7.0)

1. **Design first:** [`PROPIEDAD.md`](PROPIEDAD.md) (Spanish and English),
   which Vemoris must approve before any code is written. It covers:
   - Owner, moves and borrows (`&` to read, `&mut` to modify).
   - Lifetimes inferred without annotations in the common cases.
   - `compartido` (reference counting) for graphs and trees.
   - Threads, closures, `congelar`, `protegido` and channels.
   - An honest comparison with Rust.
2. **Borrow checking and deterministic freeing (RAII).**
   - **6.28:** the checker runs as warnings.
   - **6.29:** it warns about everything that changes in 7.0.
   - **7.0:** the warnings become errors.
   - **Done when:**
     - A rewritten `benchmarks/10_pausas_recolector.cfv` shows **0 pauses**
       (today 49 ms with 1 million live objects and 107 ms with 4 threads).
     - Fuzz Lab finds no use-after-free or double free under
       AddressSanitizer in the test programs.
3. **A GC-free runtime, with the whole stdlib** (486 modules) moved to the
   new model.
   - **Done when** `cforge bloat` shows no `gc_*` function in any program.
4. **`cforge migrar`:** converts 6.x code. It adds `&`, `&mut`, `mover` and
   `compartido` where needed and leaves a comment wherever it can't decide on
   its own.
   - **Done when:**
     - It migrates `tests/`, `ejemplos/`, `site/` and the internal projects
       (Atalaya, VSR and the reporting platform).
     - Every migrated program gives the same output as on 6.29.
5. **Errors that teach:** every borrow error comes with an explanation, an
   example and an automatic fix in the LSP (quick fix), in Spanish and
   English, plus its code in `cforge explain`.
   - **Done when** the `explain` test compiles every example (it already
     does for E0001–E0035) and every automatic fix leaves the program
     compiling.

**Risks:**

- The migration is the biggest change since 1.0. **Mitigation:** 6 months
  of warnings, and `cforge migrar` tested against all our own code before
  7.0.
- Borrow checking may slow compilation. **Mitigation:** the gate's timing
  test (item 29) watches 7.0 too.

### No operating system (7.1 and 7.2)

6. **Freestanding target (7.1):** `--target freestanding-x86_64` and
   `freestanding-riscv64`.
   - No syscalls, and a custom entry point (`#[Entrada]`).
   - A generated linker script, or your own with `--enlazado file.ld`.
   - A `nucleo` library, like Rust's `core`: integers, floats, slices,
     fixed strings, `Opción`/`Resultado` and allocation-free formatting.
7. **Low level (7.1), always inside `inseguro { }`:**
   - `volatil` registers at physical addresses (MMIO).
   - Inline assembly (reusing the Yunque assembler).
   - `#[Interrupcion]`, `#[Alinear(n)]` and `#[Seccion(".x")]` attributes.
8. **32 bits (7.2):**
   - **First:** Cortex-M (Thumb-2: RP2040 and STM32) and RISC-V 32
     (RV32IMC: ESP32-C3).
   - **Afterwards, an honest assessment:**
     - **Xtensa (classic ESP32):** possible, but it is a large backend
       (windowed registers and its own ABI). Only if there is demand: the
       ESP32-C3 already covers WiFi and BLE.
     - **8-bit AVR (Arduino Uno):** possible with fixed types and no dynamic
       allocation, but costly. There are 2 KB of RAM, 16-bit pointers and a
       Harvard memory layout (separate flash and RAM), and there is no
       hardware division. It would be a measured demo, after Cortex-M and
       RISC-V 32.
9. **Formats (7.2):** `.bin`, `.hex` (Intel HEX) and `.uf2`.
10. **QEMU tests in CI:**
    - An LED on Cortex-M with 2 KB of RAM (`qemu-system-arm`, by watching
      the GPIO register).
    - A minimal kernel of our own that boots on `qemu-system-x86_64`
      (Multiboot2) and on `qemu-system-riscv64` (OpenSBI), prints over the
      serial port and handles a timer interrupt.
11. **MIT license (7.3):** once 1 to 10 are green, move to `MIT OR
    Apache-2.0 WITH Swift-exception`, like Rust, across the repository, the
    website and the packages.

## 🥈 2. Performance (7.4 – 7.6)

12. **An optimizer with an SSA IR:**
    - Inlining (cross-module too).
    - Escape analysis.
    - Alias analysis.
    - Loop unrolling.
    - Auto-vectorization (AVX2, AVX-512 and NEON).
    - PGO.
    - Every pass has a switch, and Fuzz Lab compares results with and
      without optimization.
13. **Optimized top-level variables.** Today they are 2.4× slower than
    locals: primes + fib(30) takes 37 ms written at the top level and 15 ms
    inside functions (median of 10 runs).
14. **Targets**, using the `benchmarks/` tables and measured as in item 32:
    - Objects ≤ 1.2× of C++ (2.8× today).
    - Closures ≤ 1.1× (1.6× today).
    - Overall, within 1.1× of C, fib, strings and trees included. Today C++
      is 11% faster on fib, and Rust 15–25% faster on trees and strings.

## 🥉 3. Concurrency (7.7 – 7.8)

15. **Lightweight async:** M:N tasks with work-stealing.
    - **Done when:**
      - 1 million live tasks fit in < 1 GB.
      - Connections per second are on par with Tokio and Go, using the same
        server.
16. **Structured concurrency:** no task is left orphaned, and cancellation
    is safe (`finalmente` blocks run and owners free their values).

## 4. Tooling (7.9 – 7.12)

17. **Debugger:** DWARF (Linux and macOS) and PDB (Windows), with
    breakpoints and variables in VS Code (DAP), GDB and LLDB, tested in CI on
    the 3 platforms.
18. **`cforge profile` / `perfil`:** CPU, allocations and thread contention,
    with a flamegraph, on the 3 platforms.
19. **Incremental compilation.**
    - **Done when:** in a 200,000-line project, changing one function
      rebuilds in < 200 ms.
20. **An LSP on par with rust-analyzer:** rename, references, extract
    function, quick fixes and inlay hints.
21. **Call stacks that cross languages** (C-Forge ↔ C/C++/Rust).

## 5. Ecosystem (7.13 onward)

22. **A small official stdlib core:** memory, text, collections, I/O,
    threads, networking and crypto. The rest moves to official packages.
23. **A signed package registry,** with search and advisories
    (`cforge audit` already exists).
24. **Deeper bindgen:** complex Rust and C++ types, callbacks on every
    architecture and async callbacks.
25. **An SDK generator from OpenAPI** (Stripe, AWS, Firebase and AI).
26. **A complete web framework:** an admin panel and serverless, on top of
    the routes, ORM and migrations that already exist.
27. **Mobile apps with a UI** (iOS and Android).
28. **Real GPU:** Vulkan, Metal and DX12, and GPU compute.

## Trust (in parallel)

- **A MISRA-style safe profile,** as a basis for ISO 26262.
- **Real-world cases with published metrics:** Atalaya, VSR and the
  reporting platform.
- **`GOBERNANZA.md`:** how decisions are made, who maintains C-Forge and the
  continuity commitment.
- **Cryptography with processor instructions:** AES-NI and PCLMULQDQ on
  x86-64 and the ARMv8 cryptography extensions, with the software AES from
  6.28.1 as the fallback where they are missing. It requires the compiler to
  emit them and to detect the processor at startup. Measured goal: AES-GCM
  faster than in 6.28.0 (4,539 KiB/s) and `make dudect` with no evidence of
  a leak.

## How we work

- **Now:** finish 6.26.2 and write `PROPIEDAD.md`.
- **From December 18:** the code for ownership and the target with no
  operating system.
- **At the end of each block:** a "before / after" table with the same
  benchmarks on the same machine, and the `EXIGENCIAS.md` list with its new
  status.

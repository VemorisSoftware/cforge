# ── C-Forge Makefile ───────────────────────────────────────────────────────────
# C-Forge es 100 % C-Forge: el compilador, el runtime y las herramientas están
# escritos en C-Forge y se construyen a sí mismos. La raíz de confianza es la
# semilla bootstrap/semilla/cforge-linux-x64 (un cforge para Linux x86-64),
# que compila las fuentes; no hace falta C++, libc ni enlazador.
#
#   make                 cforge (Linux x86-64) desde la semilla
#   make release-check   gate completo antes de publicar
#   make install         instalar en $(PREFIX)
#   make help            todas las órdenes

TARGET   := cforge
PREFIX   ?= /usr/local
VERSION  := 6.29.1
# Las pruebas comparan lo que sale por stderr: sin el aviso de la 7.0 (lo
# prueba tests/migrar/prueba.sh, que lo vuelve a encender).
export CFORGE_AVISOS_7 ?= 0
# Sin betas: cada versión que pasa los gates (CI, release-check, Fuzz Lab de
# 30 min con 0 fallas en docs/fuzz/VERSION.md y actualizar encima de la
# anterior en macOS, Linux y Windows) se publica como Latest.
# VERSION_ESTABLE es la última versión publicada: la usan el sitio y el
# README, y la actualiza el workflow de release al publicar.
VERSION_ESTABLE := 6.29.1
UNAME    := $(shell uname -s)
ARCH     := $(shell uname -m)

# ── Fuentes ────────────────────────────────────────────────────────────────────
RUNTIME_NATIVO := runtime/sys_linux.cfv runtime/mem.cfv runtime/str.cfv \
	runtime/vec.cfv runtime/io.cfv runtime/f64.cfv
RUNTIME_LENGUAJE := $(RUNTIME_NATIVO) runtime/sys_linux_ext.cfv runtime/map.cfv --puente runtime/dyn.cfv runtime/biblioteca.cfv runtime/cripto.cfv runtime/medios.cfv runtime/puente_js.cfv --lenguaje runtime/lenguaje.cfv
PRUEBAS_LENGUAJE_NATIVAS := $(basename $(notdir $(wildcard tests/cfv/*.cfv)))
FUENTES_COMPILADOR := $(RUNTIME_NATIVO) bootstrap/nativo/lexer.cfv bootstrap/nativo/terminal.cfv bootstrap/nativo/cforge_self.cfv bootstrap/nativo/arbol.cfv bootstrap/nativo/nombres.cfv bootstrap/nativo/clases.cfv bootstrap/nativo/flujo.cfv bootstrap/nativo/movimientos.cfv bootstrap/nativo/gen.cfv bootstrap/nativo/gen_x64.cfv bootstrap/nativo/gen_a64.cfv bootstrap/nativo/gen_rv64.cfv bootstrap/nativo/gen_wasm.cfv bootstrap/nativo/biblioteca_c.cfv
FUENTES_CFORGE := $(FUENTES_COMPILADOR) bootstrap/nativo/embebido.cfv bootstrap/nativo/paquetes.cfv bootstrap/nativo/formato.cfv bootstrap/nativo/lsp.cfv bootstrap/nativo/xcode.cfv bootstrap/nativo/cforge_cli.cfv
EMBEBIDO_ARGS := --nativo $(RUNTIME_NATIVO) runtime/sys_linux_ext.cfv runtime/sys_linux_arm64.cfv runtime/sys_linux_arm64_ext.cfv runtime/sys_windows.cfv runtime/sys_windows_ext.cfv runtime/sys_macos.cfv runtime/sys_macos_ext.cfv runtime/map.cfv --puente runtime/dyn.cfv runtime/biblioteca.cfv runtime/cripto.cfv runtime/medios.cfv runtime/puente_js.cfv --lenguaje runtime/lenguaje.cfv --opcional runtime/sdl.cfv runtime/gl3d.cfv runtime/propiedad.cfv --recurso runtime/wasm_cargador.js herramientas/gdb/cforge_gdb.py herramientas/gdb/cforge_lldb.py herramientas/pkg/pkg.cfv herramientas/ordenes/actualizar.cfv herramientas/ordenes/vigilar.cfv herramientas/ordenes/asm.cfv herramientas/ordenes/explicar.cfv herramientas/ordenes/auditar.cfv herramientas/ordenes/migrar.cfv
SEMILLA := bootstrap/semilla/cforge-linux-x64


.PHONY: argumentos-check carreras-check ordenes-check ensamblado ensamblado-check cabecera-check
.PHONY: all build install uninstall check test stdlib-load-check cli-check \
	malformed-check install-check smoke-test release-check bench clean help tiempo-compilacion-check propiedad-check \
	cforge-nativo embebido semilla semilla-check cforge-desde-semilla nativo-check \
	autoalojado-check windows-cruzado macos-cruzado macos-arm64-cruzado linux-arm64-cruzado linux-arm64-check linux-riscv64-check

## ── Construcción ───────────────────────────────────────────────────────────────

all: build

## cforge (Linux x86-64) compilado por la semilla.
build: cforge-desde-semilla

# (Dentro del gate en paralelo ya están compilados: herramientas/gate/gate.sh
# pone GATE_YA_COMPILADO=1 para que cada comprobación no los rehaga a la vez.)
ifdef GATE_YA_COMPILADO
cforge-desde-semilla: ;
cforge-nativo: ;
else
cforge-desde-semilla:
	@cp $(SEMILLA) ./.semilla && chmod +x ./.semilla
	@CFORGE_STDLIB=stdlib ./.semilla -o $(TARGET) $(FUENTES_CFORGE) >/dev/null && rm -f ./.semilla
	@echo "  ✓ cforge compilado por la semilla: $$(./$(TARGET) --version)"

## ./cforge-nativo verificado: semilla → s1 → s2 → s3, con s2 = s3.
cforge-nativo:
	@set -e; dir=$$(mktemp -d /tmp/cforge-nativo.XXXXXX); \
	cp $(SEMILLA) "$$dir/semilla"; chmod +x "$$dir/semilla"; \
	env -i PATH=/nonexistent CFORGE_STDLIB=stdlib "$$dir/semilla" -o "$$dir/s1" $(FUENTES_CFORGE) >/dev/null; \
	env -i PATH=/nonexistent "$$dir/s1" -o "$$dir/s2" $(FUENTES_CFORGE) >/dev/null; \
	env -i PATH=/nonexistent "$$dir/s2" -o "$$dir/s3" $(FUENTES_CFORGE) >/dev/null; \
	cmp "$$dir/s2" "$$dir/s3"; \
	cp "$$dir/s3" cforge-nativo; rm -rf "$$dir"; \
	echo "  ✓ cforge-nativo: Stage 2 = Stage 3, $$(wc -c < cforge-nativo) bytes, sin libc ni C++"
endif

## Regenera el runtime incrustado (tras cambiar runtime/*.cfv o VERSION).
embebido:
	@set -e; dir=$$(mktemp -d /tmp/cforge-emb.XXXXXX); \
	cp $(SEMILLA) "$$dir/semilla"; chmod +x "$$dir/semilla"; \
	CFORGE_STDLIB=stdlib "$$dir/semilla" -o "$$dir/embeber" $(RUNTIME_NATIVO) bootstrap/nativo/embeber.cfv >/dev/null; \
	"$$dir/embeber" bootstrap/nativo/embebido.cfv $(VERSION) $(EMBEBIDO_ARGS); rm -rf "$$dir"

## Actualiza la semilla con el cforge actual (tras cambiar el compilador).
semilla: cforge-nativo
	@mkdir -p bootstrap/semilla
	@cp cforge-nativo $(SEMILLA)
	@sha256sum $(SEMILLA) | sed 's#bootstrap/semilla/##' > $(SEMILLA).sha256
	@echo "  ✓ semilla actualizada: $$(cat $(SEMILLA).sha256)"

## La semilla reproduce exactamente al compilador actual (y a sí misma).
semilla-check: cforge-nativo
	@set -e; (cd bootstrap/semilla && sha256sum -c cforge-linux-x64.sha256 >/dev/null); \
	if ! cmp -s cforge-nativo $(SEMILLA); then echo "  ✗ la semilla está desactualizada: ejecuta make semilla"; exit 1; fi; \
	echo "  ✓ semilla → cforge: idéntico byte por byte (s1 = s2 = s3 = semilla)"

## Dialecto nativo: ejecutables ELF estáticos sin libc ni enlazador.
nativo-check: cforge-nativo
	@set -e; dir=$$(mktemp -d /tmp/cforge-n.XXXXXX); \
	for prueba in 01_memoria 02_textos 03_listas 04_prueba_de_fuego 05_lexer; do \
		extra=""; [ "$$prueba" = 05_lexer ] && extra=bootstrap/nativo/lexer.cfv; \
		env PATH=/nonexistent ./cforge-nativo -o "$$dir/$$prueba" $(RUNTIME_NATIVO) $$extra tests/nativo/$$prueba.cfv >/dev/null; \
		if ldd "$$dir/$$prueba" >/dev/null 2>&1; then echo "  ✗ $$prueba enlaza librerías dinámicas"; exit 1; fi; \
	done; \
	for prueba in 01_memoria 02_textos 03_listas; do "$$dir/$$prueba" | diff -u tests/nativo/$$prueba.salida -; done; \
	"$$dir/04_prueba_de_fuego" tests/nativo/fixtures/entrada.cfv "$$dir/reporte" > "$$dir/04.real"; \
	diff -u tests/nativo/04_prueba_de_fuego.salida "$$dir/04.real"; \
	diff -u tests/nativo/fixtures/reporte.esperado "$$dir/reporte"; \
	"$$dir/05_lexer" runtime/str.cfv "$$dir/lex" >/dev/null; test -s "$$dir/lex"; \
	rm -rf "$$dir"; \
	echo "  ✓ Dialecto nativo ELF sin libc: memoria, textos, listas, archivos, f64 y lexer"

## Pruebas del cforge nativo: dialecto nativo, lenguaje completo y CLI.
autoalojado-check: cforge-nativo
	@set -e; dir=$$(mktemp -d /tmp/cforge-self.XXXXXX); C=./cforge-nativo; \
	for prueba in 01_memoria 02_textos 03_listas; do \
		env -i $$C -o "$$dir/$$prueba" $(RUNTIME_NATIVO) tests/nativo/$$prueba.cfv >/dev/null; \
		"$$dir/$$prueba" | diff -u tests/nativo/$$prueba.salida -; \
	done; \
	env -i $$C -o "$$dir/fuego" $(RUNTIME_NATIVO) tests/nativo/04_prueba_de_fuego.cfv >/dev/null; \
	"$$dir/fuego" tests/nativo/fixtures/entrada.cfv "$$dir/reporte" >/dev/null; \
	diff -u tests/nativo/fixtures/reporte.esperado "$$dir/reporte"; \
	env -i $$C -o "$$dir/mapa" $(RUNTIME_NATIVO) runtime/map.cfv tests/nativo/07_mapa.cfv >/dev/null; \
	"$$dir/mapa" | diff -u tests/nativo/07_mapa.salida -; \
	for prueba in 06_colecciones 08_clases 09_cierres_errores 10_biblioteca 11_extern 12_hilos; do \
		env -i CFORGE_STDLIB=stdlib $$C tests/nativo/$$prueba.cfv | diff -u tests/nativo/$$prueba.salida -; \
	done; \
	for prueba in $(PRUEBAS_LENGUAJE_NATIVAS); do \
		env -i CFORGE_STDLIB=stdlib $$C tests/cfv/$$prueba.cfv | grep -q '^\[OK\]' || { echo "  ✗ tests/cfv/$$prueba.cfv"; exit 1; }; \
	done; \
	for ejemplo in site/ejemplos/*.cfv site/ejemplos/en/*.cfv; do \
		env -i CFORGE_STDLIB=stdlib $$C $$ejemplo | diff -u $${ejemplo%.cfv}.salida - || { echo "  ✗ $$ejemplo"; exit 1; }; \
	done; \
	env -i CFORGE_STDLIB=stdlib $$C build tests/cfv/01_nucleo.cfv -o "$$dir/nucleo" >/dev/null; "$$dir/nucleo" | grep -q '^\[OK\]'; \
	env -i $$C check tests/cfv/08_clases.cfv >/dev/null; \
	env -i $$C --version | grep -q "$(VERSION)"; \
	sh tests/nativo/ejemplos.sh $$C; \
	sh tests/paquetes/prueba.sh $$C; \
	sh tests/paquetes/registro.sh $$C; \
	sh tests/paquetes/firmados.sh $$C; \
	sh tests/herramientas/prueba.sh $$C; \
	$$C fmt --stdout tests/formato/entrada.cfv | cmp - tests/formato/esperado.cfv; \
	$$C fmt --check tests/formato/esperado.cfv; \
	echo "  ✓ cforge fmt: salida esperada e idempotente"; \
	echo "  ✓ Suite del lenguaje con cforge nativo: $(words $(PRUEBAS_LENGUAJE_NATIVAS)) pruebas, ejemplos del sitio, ejemplos/ y CLI (run, build, check)"

## ── Windows x86-64 (PE64), compilado de forma cruzada desde Linux ───────
RUNTIME_WINDOWS := runtime/sys_windows.cfv runtime/mem.cfv runtime/str.cfv runtime/vec.cfv runtime/io.cfv runtime/f64.cfv
FUENTES_CFORGE_WINDOWS := $(RUNTIME_WINDOWS) bootstrap/nativo/lexer.cfv bootstrap/nativo/terminal.cfv bootstrap/nativo/cforge_self.cfv bootstrap/nativo/arbol.cfv bootstrap/nativo/nombres.cfv bootstrap/nativo/clases.cfv bootstrap/nativo/flujo.cfv bootstrap/nativo/movimientos.cfv bootstrap/nativo/gen.cfv bootstrap/nativo/gen_x64.cfv bootstrap/nativo/gen_a64.cfv bootstrap/nativo/gen_rv64.cfv bootstrap/nativo/gen_wasm.cfv bootstrap/nativo/biblioteca_c.cfv bootstrap/nativo/embebido.cfv bootstrap/nativo/paquetes.cfv bootstrap/nativo/formato.cfv bootstrap/nativo/lsp.cfv bootstrap/nativo/xcode.cfv bootstrap/nativo/cforge_cli.cfv
windows-cruzado: cforge-nativo
	@set -e; rm -rf dist-windows; mkdir -p dist-windows/pruebas; \
	./cforge-nativo -o dist-windows/cforge.exe --target windows --icono herramientas/iconos/cforge.ico $(FUENTES_CFORGE_WINDOWS) >/dev/null; \
	for prueba in 01_memoria 02_textos 03_listas 04_prueba_de_fuego; do \
		./cforge-nativo -o dist-windows/pruebas/$$prueba.exe --target windows $(RUNTIME_WINDOWS) tests/nativo/$$prueba.cfv >/dev/null; \
	done; \
	sha256sum dist-windows/cforge.exe; \
	echo "  ✓ cforge.exe (PE64) y pruebas compiladas para Windows desde Linux"

## ── Windows ARM64 (PE32+ reubicable), compilado de forma cruzada ─────────
windows-arm64-cruzado: cforge-nativo
	@set -e; rm -rf dist-windows-arm64; mkdir -p dist-windows-arm64/pruebas; \
	./cforge-nativo -o dist-windows-arm64/cforge.exe --target windows-arm64 --icono herramientas/iconos/cforge.ico $(FUENTES_CFORGE_WINDOWS) >/dev/null; \
	for prueba in 01_memoria 02_textos 03_listas 04_prueba_de_fuego; do \
		./cforge-nativo -o dist-windows-arm64/pruebas/$$prueba.exe --target windows-arm64 $(RUNTIME_WINDOWS) tests/nativo/$$prueba.cfv >/dev/null; \
	done; \
	sha256sum dist-windows-arm64/cforge.exe; \
	echo "  ✓ cforge.exe (PE ARM64) y pruebas compiladas para Windows ARM64 desde Linux"

## ── macOS x86-64 (Mach-O), compilado de forma cruzada ───────────────────
RUNTIME_MACOS := runtime/sys_macos.cfv runtime/mem.cfv runtime/str.cfv runtime/vec.cfv runtime/io.cfv runtime/f64.cfv
FUENTES_CFORGE_MACOS := $(RUNTIME_MACOS) bootstrap/nativo/lexer.cfv bootstrap/nativo/terminal.cfv bootstrap/nativo/cforge_self.cfv bootstrap/nativo/arbol.cfv bootstrap/nativo/nombres.cfv bootstrap/nativo/clases.cfv bootstrap/nativo/flujo.cfv bootstrap/nativo/movimientos.cfv bootstrap/nativo/gen.cfv bootstrap/nativo/gen_x64.cfv bootstrap/nativo/gen_a64.cfv bootstrap/nativo/gen_rv64.cfv bootstrap/nativo/gen_wasm.cfv bootstrap/nativo/biblioteca_c.cfv bootstrap/nativo/embebido.cfv bootstrap/nativo/paquetes.cfv bootstrap/nativo/formato.cfv bootstrap/nativo/lsp.cfv bootstrap/nativo/xcode.cfv bootstrap/nativo/cforge_cli.cfv
macos-cruzado: cforge-nativo
	@set -e; rm -rf dist-macos; mkdir -p dist-macos/pruebas; \
	./cforge-nativo -o dist-macos/cforge --target macos $(FUENTES_CFORGE_MACOS) >/dev/null; \
	for prueba in 01_memoria 02_textos 03_listas 04_prueba_de_fuego; do \
		./cforge-nativo -o dist-macos/pruebas/$$prueba --target macos $(RUNTIME_MACOS) tests/nativo/$$prueba.cfv >/dev/null; \
	done; \
	sha256sum dist-macos/cforge; \
	echo "  ✓ cforge (Mach-O x86-64) y pruebas compiladas para macOS desde Linux"

## ── macOS ARM64 (Mach-O PIE firmado), compilado de forma cruzada ─────────
macos-arm64-cruzado: cforge-nativo
	@set -e; rm -rf dist-macos-arm64; mkdir -p dist-macos-arm64/pruebas; \
	./cforge-nativo -o dist-macos-arm64/cforge --target macos-arm64 $(FUENTES_CFORGE_MACOS) >/dev/null; \
	for prueba in 01_memoria 02_textos 03_listas 04_prueba_de_fuego; do \
		./cforge-nativo -o dist-macos-arm64/pruebas/$$prueba --target macos-arm64 $(RUNTIME_MACOS) tests/nativo/$$prueba.cfv >/dev/null; \
	done; \
	sha256sum dist-macos-arm64/cforge; \
	echo "  ✓ cforge (Mach-O ARM64 firmado) y pruebas compiladas para Apple Silicon desde Linux"

## ── Linux ARM64: cforge compilado de forma cruzada ──────────────────────
linux-arm64-cruzado: cforge-nativo
	@set -e; rm -rf dist-linux-arm64; mkdir -p dist-linux-arm64; \
	./cforge-nativo -o dist-linux-arm64/cforge --target linux-arm64 $(RUNTIME_LINUX_ARM64) bootstrap/nativo/lexer.cfv $(filter-out $(RUNTIME_NATIVO) bootstrap/nativo/lexer.cfv,$(FUENTES_CFORGE)) >/dev/null; \
	sha256sum dist-linux-arm64/cforge; \
	echo "  ✓ cforge (ELF AArch64) compilado para Linux ARM64 desde Linux x64"

## ── Linux ARM64: compilación cruzada y pruebas con qemu-aarch64 ──────────
RUNTIME_LINUX_ARM64 := runtime/sys_linux_arm64.cfv runtime/mem.cfv runtime/str.cfv runtime/vec.cfv runtime/io.cfv runtime/f64.cfv
linux-arm64-check: cforge-nativo
	@set -e; command -v qemu-aarch64 >/dev/null || { echo "  (falta qemu-aarch64)"; exit 1; }; \
	dir=$$(mktemp -d); \
	for prueba in 01_memoria 02_textos 03_listas; do \
		./cforge-nativo -o $$dir/$$prueba --target linux-arm64 $(RUNTIME_LINUX_ARM64) tests/nativo/$$prueba.cfv >/dev/null; \
		qemu-aarch64 $$dir/$$prueba | diff -u tests/nativo/$$prueba.salida -; \
	done; \
	F="$(RUNTIME_LINUX_ARM64) bootstrap/nativo/lexer.cfv $(filter-out $(RUNTIME_NATIVO) bootstrap/nativo/lexer.cfv,$(FUENTES_CFORGE))"; \
	./cforge-nativo -o $$dir/cforge --target linux-arm64 $$F >/dev/null; \
	qemu-aarch64 $$dir/cforge -o $$dir/stage2 $$F >/dev/null; \
	qemu-aarch64 $$dir/stage2 -o $$dir/stage3 $$F >/dev/null; \
	cmp $$dir/cforge $$dir/stage2; cmp $$dir/stage2 $$dir/stage3; \
	if [ -f /usr/aarch64-linux-gnu/lib/ld-linux-aarch64.so.1 ]; then \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build tests/cfv/24_extern_c.cfv --target linux-arm64 -o $$dir/e >/dev/null; \
		(cd tests/cfv && qemu-aarch64 -L /usr/aarch64-linux-gnu $$dir/e) | grep -q '^\[OK\]' || { echo "  ✗ ARM64: extern C"; exit 1; }; \
		echo "  ✓ Linux ARM64: extern C"; \
	fi; \
	rm -rf $$dir; echo "  ✓ Linux ARM64 (qemu): pruebas nativas y Stage 2 = Stage 3 = compilación cruzada"


## ── Linux RISC-V 64: cforge compilado de forma cruzada ───────────────────
linux-riscv64-cruzado: cforge-nativo
	@set -e; rm -rf dist-linux-riscv64; mkdir -p dist-linux-riscv64; \
	./cforge-nativo -o dist-linux-riscv64/cforge --target linux-riscv64 $(RUNTIME_LINUX_ARM64) bootstrap/nativo/lexer.cfv $(filter-out $(RUNTIME_NATIVO) bootstrap/nativo/lexer.cfv,$(FUENTES_CFORGE)) >/dev/null; \
	sha256sum dist-linux-riscv64/cforge; \
	echo "  ✓ cforge (ELF RISC-V 64) compilado para Linux RISC-V desde Linux x64"

## ── Linux RISC-V 64: compilación cruzada y pruebas con qemu-riscv64 ──────
linux-riscv64-check: cforge-nativo build
	@set -e; command -v qemu-riscv64 >/dev/null || { echo "  - RISC-V: sin qemu-riscv64, se omite"; exit 0; }; \
	dir=$$(mktemp -d); \
	for prueba in 01_memoria 02_textos 03_listas; do \
		./cforge-nativo -o $$dir/$$prueba --target linux-riscv64 $(RUNTIME_LINUX_ARM64) tests/nativo/$$prueba.cfv >/dev/null; \
		qemu-riscv64 $$dir/$$prueba | diff -u tests/nativo/$$prueba.salida -; \
	done; \
	for prueba in 01_nucleo 03_colecciones 08_clases 21_tareas_async 36_enteros_sin_limite 47_enums 48_hilos_seguros 49_simd; do \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build tests/cfv/$$prueba.cfv --target linux-riscv64 -o $$dir/p >/dev/null; \
		(cd tests/cfv && qemu-riscv64 $$dir/p) | grep -q '^\[OK\]' || { echo "  ✗ RISC-V: $$prueba"; exit 1; }; \
	done; \
	raiz=$${CFORGE_RISCV_SYSROOT:-/usr/riscv64-linux-gnu}; \
	if [ -f "$$raiz/lib/ld-linux-riscv64-lp64d.so.1" ]; then \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build tests/cfv/24_extern_c.cfv --target linux-riscv64 -o $$dir/e >/dev/null; \
		(cd tests/cfv && qemu-riscv64 -L $$raiz $$dir/e) | grep -q '^\[OK\]' || { echo "  ✗ RISC-V: extern C"; exit 1; }; \
		echo "  ✓ RISC-V: extern C (libc y libm con el cargador del sistema)"; \
	fi; \
	F="$(RUNTIME_LINUX_ARM64) bootstrap/nativo/lexer.cfv $(filter-out $(RUNTIME_NATIVO) bootstrap/nativo/lexer.cfv,$(FUENTES_CFORGE))"; \
	./cforge-nativo -o $$dir/cforge --target linux-riscv64 $$F >/dev/null; \
	qemu-riscv64 $$dir/cforge -o $$dir/stage2 $$F >/dev/null; \
	qemu-riscv64 $$dir/stage2 -o $$dir/stage3 $$F >/dev/null; \
	cmp $$dir/cforge $$dir/stage2; cmp $$dir/stage2 $$dir/stage3; \
	rm -rf $$dir; echo "  ✓ Linux RISC-V 64 (qemu): pruebas y Stage 2 = Stage 3 = compilación cruzada"

## ── Pruebas ────────────────────────────────────────────────────────────────────

## Verificar que compilan la stdlib, las pruebas, los ejemplos y los benchmarks.
check: build
	@set -e; \
	for file in tests/cfv/*.cfv main.cfv ejemplos/*.cfv benchmarks/*.cfv; do \
		CFORGE_STDLIB=./stdlib ./$(TARGET) check "$$file" >/dev/null || { echo "  ✗ $$file"; exit 1; }; \
	done; \
	echo "  ✓ pruebas, ejemplos y benchmarks compilan"

## Ejecutar las pruebas escritas en C-Forge (cada una imprime [OK]).
test: build
	@set -e; total=0; \
	for file in tests/cfv/*.cfv; do \
		CFORGE_STDLIB=./stdlib ./$(TARGET) "$$file" | grep -q '^\[OK\]' || { echo "  ✗ $$file"; exit 1; }; \
		total=$$((total + 1)); \
	done; \
	echo "  ✓ $$total archivos de prueba C-Forge aprobados"

## Importar y ejecutar cada módulo publicado de la biblioteca estándar.
stdlib-load-check: build
	@set -e; total=0; \
	for file in stdlib/*.cfv; do \
		module=$$(basename "$$file" .cfv); \
		if [ "$$module" = apple ] && [ "$(UNAME)" != Darwin ]; then continue; fi; \
		printf 'importar "%s"\n' "$$module" > /tmp/cforge-load-$$module.cfv; \
		CFORGE_STDLIB=./stdlib ./$(TARGET) /tmp/cforge-load-$$module.cfv >/dev/null || { echo "  ✗ stdlib/$$module.cfv"; exit 1; }; \
		total=$$((total + 1)); \
	done; \
	echo "  ✓ $$total módulos de la stdlib cargados (todos)"

## Módulos de la stdlib con salida esperada (SQLite del sistema).
stdlib-check: build
	@set -e; dir=$$(mktemp -d /tmp/cforge-db.XXXXXX); \
	(cd $$dir && CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) $(CURDIR)/tests/db/prueba.cfv) | diff -u tests/db/prueba.salida - || { echo "  ✗ tests/db"; exit 1; }; \
	(cd $$dir && CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) $(CURDIR)/tests/db/completa.cfv) | grep -q '^\[OK\]' || { echo "  ✗ tests/db/completa"; exit 1; }; \
	rm -rf $$dir; \
	echo "  ✓ db: SQLite (CRUD, ?N y :nombre, BLOB, transacciones anidadas, pool, inyección bloqueada)"; \
	for b in tests/bibliotecas/*.cfv; do \
		CFORGE_STDLIB=./stdlib ./$(TARGET) $$b | grep -q '^\[OK\]' || { echo "  ✗ $$b"; exit 1; }; \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build $$b --release -o /tmp/cforge-biblioteca >/dev/null; \
		/tmp/cforge-biblioteca | grep -q '^\[OK\]' || { echo "  ✗ $$b (--release)"; exit 1; }; \
	done; rm -f /tmp/cforge-biblioteca; \
	echo "  ✓ bibliotecas del ecosistema: $$(ls tests/bibliotecas/*.cfv | wc -l | tr -d ' ') módulos (normal y --release)"; \
	for suite in graficos juego; do \
		CFORGE_STDLIB=./stdlib ./$(TARGET) tests/$$suite/prueba.cfv | diff -u tests/$$suite/prueba.salida - || { echo "  ✗ tests/$$suite"; exit 1; }; \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build tests/$$suite/prueba.cfv --release -o /tmp/cforge-$$suite >/dev/null; \
		(cd tests/$$suite && /tmp/cforge-$$suite) | diff -u tests/$$suite/prueba.salida - || { echo "  ✗ tests/$$suite (--release)"; exit 1; }; \
		CFORGE_GC_ESTRES=1 CFORGE_STDLIB=./stdlib ./$(TARGET) tests/$$suite/prueba.cfv | diff -u tests/$$suite/prueba.salida - >/dev/null || { echo "  ✗ tests/$$suite (GC en estrés)"; exit 1; }; \
	done; \
	echo "  ✓ gráficos: PNG/JPEG/BMP, zlib, TrueType, render 2D/3D y audio idénticos bit a bit"; \
	echo "  ✓ juego: física 2D/3D, colisiones, entrada y partículas"; \
	(cd tests/seguridad && CFORGE_STDLIB=../../stdlib ../../$(TARGET) prueba.cfv) | diff -u tests/seguridad/prueba.salida - || { echo "  ✗ tests/seguridad"; exit 1; }; \
	(cd tests/wycheproof && CFORGE_PRUEBAS_INTERNAS=1 CFORGE_STDLIB=../../stdlib ../../$(TARGET) prueba.cfv) | grep '^\[OK\]' | sed 's/^\[OK\]/  ✓/' | sed 's/ ·.*//' | grep . || { echo "  ✗ tests/wycheproof"; exit 1; }; \
	(cd tests/wycheproof && CFORGE_PRUEBAS_INTERNAS=1 CFORGE_STDLIB=../../stdlib ../../$(TARGET) prueba.cfv respaldo) | grep '^\[OK\]' | sed 's/^\[OK\]/  ✓ (camino de respaldo)/' | sed 's/ ·.*//' | grep . || { echo "  ✗ tests/wycheproof (respaldo)"; exit 1; }; \
	sh tests/cripto_hw/prueba.sh ./$(TARGET) || exit 1; \
	(cd tests/seguridad && CFORGE_GC_ESTRES=1 CFORGE_STDLIB=../../stdlib ../../$(TARGET) prueba.cfv) | diff -u tests/seguridad/prueba.salida - >/dev/null || { echo "  ✗ tests/seguridad (GC en estrés)"; exit 1; }; \
	(cd tests/seguridad && CFORGE_STDLIB=../../stdlib ../../$(TARGET) fuzzlab_regresiones.cfv) | diff -u tests/seguridad/fuzzlab_regresiones.salida - || { echo "  ✗ tests/seguridad (regresiones del Fuzz Lab)"; exit 1; }; \
	printf 'mostrar("antes")\nretornar 5\n' > /tmp/cforge_retornar.cfv; \
	if ./$(TARGET) check /tmp/cforge_retornar.cfv 2>&1 | grep -q "retornar fuera de una función"; then :; else echo "  ✗ retornar fuera de una función se aceptó"; exit 1; fi; \
	printf 'funcion f() { mientras (verdadero) { } }\nsea x = f()\nsea y = comptime(1 + 1)\n' > /tmp/cforge_comptime_tope.cfv; \
	if timeout 60 ./$(TARGET) check /tmp/cforge_comptime_tope.cfv 2>&1 | grep -q "no terminó en 10 s"; then :; else echo "  ✗ comptime sin fin colgó el compilador"; exit 1; fi; \
	printf 'funcion p(n: i64): i64 {\n    si (n == 0) { retornar 0 }\n    retornar p(n - 1) * 1 + 1\n}\nsea m = ""\nintentar { p(100000000) } capturar (e) { m = e }\nmostrar(p(100000))\nmostrar(texto_contiene(m, "pila"))\n' > /tmp/cforge_pila_i64.cfv; \
	if [ "$$(./$(TARGET) /tmp/cforge_pila_i64.cfv 2>&1 | tr '\n' ' ')" = "100000 verdadero " ]; then :; else echo "  ✗ recursión i64 sin control de pila"; exit 1; fi; \
	echo "  ✓ seguridad: imágenes y fuentes hostiles, bombas de compresión, lecturas fuera de rango y secretos"

## Recolector de basura: memoria acotada en un programa largo y la suite
## completa recolectando cada 64 KiB (CFORGE_GC_ESTRES) para detectar raíces
## perdidas.
gc-check: build
	@set -e; CFORGE_STDLIB=./stdlib ./$(TARGET) tests/memoria/prueba.cfv | grep -q '^\[OK\]' || { echo "  ✗ tests/memoria"; exit 1; }; \
	CFORGE_STDLIB=./stdlib ./$(TARGET) tests/memoria/arena_llena.cfv | grep -q '^\[OK\]' || { echo "  ✗ tests/memoria/arena_llena"; exit 1; }; \
	for file in tests/cfv/*.cfv; do \
		CFORGE_GC_ESTRES=1 CFORGE_STDLIB=./stdlib ./$(TARGET) "$$file" | grep -q '^\[OK\]' || { echo "  ✗ $$file (GC en estrés)"; exit 1; }; \
		CFORGE_GC_ESTRES=1 CFORGE_GC_VERIFICAR=1 CFORGE_STDLIB=./stdlib ./$(TARGET) "$$file" | grep -q '^\[OK\]' || { echo "  ✗ $$file (generaciones verificadas)"; exit 1; }; \
		CFORGE_GC_ESTRES=1 CFORGE_GC_GENERACIONAL=0 CFORGE_STDLIB=./stdlib ./$(TARGET) "$$file" | grep -q '^\[OK\]' || { echo "  ✗ $$file (sin generaciones)"; exit 1; }; \
	done; \
	echo "  ✓ recolector: 2 M iteraciones con arena < 50 MB, arenas llenas sin corrupción y suite completa en modo estrés (con generaciones verificadas y sin ellas)"

## Verificador de tipos: 74 errores detectados al compilar y un programa
## con tipos anotados e inferidos que se acepta y ejecuta.
## Código máquina escrito a mano (bootstrap/nativo/ens/*.ens): Yunque, el
## ensamblador de C-Forge (herramientas/yunque), genera sus bytes dentro del
## compilador. `ensamblado` los regenera; `ensamblado-check` prueba el
## ensamblador (cada forma de instrucción, contra bytes esperados) y falla si
## los bytes del compilador no son los de su fuente.
ensamblado: build
	@CFORGE_STDLIB=./stdlib ./$(TARGET) herramientas/yunque/yunque.cfv --poner bootstrap/nativo/gen_x64.cfv

ensamblado-check: build
	@set -e; CFORGE_STDLIB=./stdlib ./$(TARGET) herramientas/yunque/yunque.cfv tests/yunque/instrucciones.ens | diff -q - tests/yunque/instrucciones.esperado >/dev/null || { echo "  ✗ yunque: tests/yunque/instrucciones.ens no da los bytes esperados"; exit 1; }; \
	for f in tests/yunque/error_*.ens; do \
		if CFORGE_STDLIB=./stdlib ./$(TARGET) herramientas/yunque/yunque.cfv "$$f" >/dev/null 2>&1; then echo "  ✗ yunque: $$f debía fallar"; exit 1; fi; \
	done; \
	echo "  ✓ yunque: 86 formas de instrucción con los bytes esperados y 2 errores detectados"; \
	CFORGE_STDLIB=./stdlib ./$(TARGET) herramientas/yunque/yunque.cfv --check bootstrap/nativo/gen_x64.cfv

## Cabecera de los bloques (docs/CABECERA.md): el mapa de bits del código,
## el del documento y las cabeceras reales coinciden, y el identificador de
## hilo termina con un error claro al agotarse.
cabecera-check: build cforge-nativo
	@set -e; dir=$$(mktemp -d /tmp/cforge-cab.XXXXXX); \
	./cforge-nativo -o "$$dir/cabecera" $(RUNTIME_NATIVO) tests/nativo/13_cabecera.cfv >/dev/null; \
	"$$dir/cabecera" > "$$dir/salida"; \
	grep -qx '\[OK\] cabecera' "$$dir/salida" || { cat "$$dir/salida"; echo "  ✗ cabecera: el mapa de bits"; exit 1; }; \
	grep -qxF "$$(grep '^mapa: ' "$$dir/salida")" docs/CABECERA.md || { echo "  ✗ cabecera: docs/CABECERA.md no coincide con runtime/mem.cfv"; exit 1; }; \
	[ "$$(CFORGE_STDLIB=./stdlib CFORGE_HILOS_DESDE=549755813884 ./$(TARGET) tests/nativo/limite_hilos.cfv)" = 3000 ] || { echo "  ✗ cabecera: los últimos 3 identificadores de hilo"; exit 1; }; \
	for vuelta in 1 2 3 4 5; do [ "$$(CFORGE_STDLIB=./stdlib CFORGE_HILOS_DESDE=549755813884 ./$(TARGET) tests/nativo/limite_hilos_reuso.cfv)" = 3000 ] || { echo "  ✗ cabecera: un hilo en una pila reusada gastó más de un identificador"; exit 1; }; done; \
	if CFORGE_STDLIB=./stdlib CFORGE_HILOS_DESDE=549755813885 ./$(TARGET) tests/nativo/limite_hilos.cfv > "$$dir/limite" 2>&1; then echo "  ✗ cabecera: pasar el límite de hilos debía fallar"; exit 1; fi; \
	grep -q 'se agotaron los identificadores de hilo' "$$dir/limite" || { cat "$$dir/limite"; echo "  ✗ cabecera: falta el error claro al agotar los hilos"; exit 1; }; \
	rm -rf "$$dir"; \
	echo "  ✓ cabecera: mapa de 64 bits sin choques, igual a docs/CABECERA.md, y error claro al agotar los identificadores de hilo"

tipos-check: build
	@set -e; cd tests/tipos; \
	for f in error_*.cfv; do CFORGE_STDLIB=../../stdlib ../../$(TARGET) check $$f 2>&1 | head -1 | sed 's|^\[C-Forge\] ||'; done | diff -u errores.esperados - || { echo "  ✗ tests/tipos"; exit 1; }; \
	CFORGE_STDLIB=../../stdlib ../../$(TARGET) valido.cfv | grep -q '^\[OK\]'; \
	echo "  ✓ tipos: 74 errores detectados antes de ejecutar y un programa válido"

## extern con structs de C por valor (1 a 64 bytes, en registros y en
## memoria), float de 32 bits y variádicas contra una biblioteca de C
## (tests/ffi). Con riscv64-linux-gnu-gcc y qemu-riscv64, también en RISC-V.
ffi-check: build
	@if ! command -v cc >/dev/null 2>&1; then echo "  - ffi: sin compilador de C, se omite"; exit 0; fi; \
	sh tests/ffi/prueba.sh ./$(TARGET) >/dev/null || { sh tests/ffi/prueba.sh ./$(TARGET); exit 1; }; \
	echo "  ✓ ffi: structs de C por valor, float y variádicas ($$(uname -m))"; \
	if command -v riscv64-linux-gnu-gcc >/dev/null 2>&1 && command -v qemu-riscv64 >/dev/null 2>&1; then \
		CC=riscv64-linux-gnu-gcc CFORGE_TARGET=linux-riscv64 QEMU="qemu-riscv64 -L $${CFORGE_RISCV_SYSROOT:-/usr/riscv64-linux-gnu}" sh tests/ffi/prueba.sh ./$(TARGET) >/dev/null || { CC=riscv64-linux-gnu-gcc CFORGE_TARGET=linux-riscv64 QEMU="qemu-riscv64 -L $${CFORGE_RISCV_SYSROOT:-/usr/riscv64-linux-gnu}" sh tests/ffi/prueba.sh ./$(TARGET); exit 1; }; \
		echo "  ✓ ffi: lo mismo en RISC-V 64 (qemu)"; \
	fi; \
	if command -v aarch64-linux-gnu-gcc >/dev/null 2>&1 && command -v qemu-aarch64 >/dev/null 2>&1 && [ "$$(uname -m)" != aarch64 ]; then \
		CC=aarch64-linux-gnu-gcc CFORGE_TARGET=linux-arm64 QEMU="qemu-aarch64 -L /usr/aarch64-linux-gnu" sh tests/ffi/prueba.sh ./$(TARGET) >/dev/null || { CC=aarch64-linux-gnu-gcc CFORGE_TARGET=linux-arm64 QEMU="qemu-aarch64 -L /usr/aarch64-linux-gnu" sh tests/ffi/prueba.sh ./$(TARGET); exit 1; }; \
		echo "  ✓ ffi: lo mismo en Linux ARM64 (qemu)"; \
	fi

## WebAssembly (--target wasm): la suite del lenguaje en Node.js (menos
## extern C), extern "js" y llamadas desde JavaScript, el .wasm publicado de
## la forja de c-forge.org igual al que sale de su fuente, y #[Exportar] con
## tipos desde JavaScript y TypeScript (--wasm, --npm: tests/js).
wasm-check: build
	@if ! command -v node >/dev/null 2>&1; then echo "  - wasm: sin Node.js, se omite"; exit 0; fi; \
	set -e; dir=$$(mktemp -d /tmp/cforge-wasm.XXXXXX); n=0; \
	for file in tests/cfv/*.cfv; do \
		case "$$file" in *24_extern_c*|*61_servidor_hilos*|*69_hilos_compartidos*|*63_archivo_estado*|*76_ejecutar_programa*|*77_procesos*) continue ;; esac; \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build "$$file" --target wasm --release -o $$dir/p >/dev/null; \
		node tests/wasm/validar.mjs $$dir/p.wasm || { echo "  ✗ $$file: módulo .wasm inválido"; exit 1; }; \
		(cd tests/cfv && node $$dir/p.mjs) | grep -q '^\[OK\]' || { echo "  ✗ $$file en WebAssembly"; exit 1; }; \
		n=$$((n + 1)); \
	done; \
	for suite in graficos juego; do \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build tests/$$suite/prueba.cfv --target wasm --release -o $$dir/s >/dev/null; \
		node tests/wasm/validar.mjs $$dir/s.wasm; \
		(cd tests/$$suite && node $$dir/s.mjs) | diff -u tests/$$suite/prueba.salida - >/dev/null || { echo "  ✗ tests/$$suite en WebAssembly"; exit 1; }; \
	done; \
	mkdir -p tests/wasm/salida; \
	CFORGE_STDLIB=./stdlib ./$(TARGET) build tests/wasm/interop.cfv --target wasm -o tests/wasm/salida/interop >/dev/null; \
	node tests/wasm/prueba.mjs; \
	./$(TARGET) build site/forja/forja.cfv --target wasm --release -o $$dir/forja >/dev/null; \
	cmp -s $$dir/forja.wasm site/assets/forja/forja.wasm && cmp -s $$dir/forja.mjs site/assets/forja/forja.mjs || { echo "  ✗ site/assets/forja desactualizado (cforge build site/forja/forja.cfv --target wasm --release -o site/assets/forja/forja)"; exit 1; }; \
	CFORGE_STDLIB=./stdlib ./$(TARGET) build ejemplos/web/particulas/particulas.cfv --target wasm --release -o $$dir/particulas >/dev/null; \
	CFORGE_STDLIB=./stdlib ./$(TARGET) build ejemplos/web/cubo3d/cubo3d.cfv --target wasm --release -o $$dir/cubo3d >/dev/null; \
	node tests/wasm/validar.mjs $$dir/particulas.wasm $$dir/cubo3d.wasm $$dir/forja.wasm; \
	rm -rf $$dir; \
	echo "  ✓ wasm: $$n suites del lenguaje + gráficos y juego en Node.js (módulos validados), interop con JavaScript y la forja del sitio"; \
	sh tests/js/prueba.sh ./$(TARGET)

## --release: "hola" < 60 KB, la suite completa sin el código muerto y el
## benchmark de enteros (holgura para máquinas lentas del CI).
release-modo-check: build
	@set -e; dir=$$(mktemp -d /tmp/cforge-rel.XXXXXX); \
	echo 'mostrar("hola")' > $$dir/hola.cfv; \
	./$(TARGET) build $$dir/hola.cfv --release -o $$dir/hola >/dev/null; \
	tam=$$(wc -c < $$dir/hola); [ "$$($$dir/hola)" = hola ]; \
	[ $$tam -lt 61440 ] || { echo "  ✗ hola --release: $$tam bytes"; exit 1; }; \
	for file in tests/cfv/*.cfv; do \
		CFORGE_STDLIB=./stdlib ./$(TARGET) build "$$file" --release -o $$dir/p >/dev/null; \
		(cd tests/cfv && $$dir/p) | grep -q '^\[OK\]' || { echo "  ✗ $$file con --release"; exit 1; }; \
	done; \
	./$(TARGET) build benchmarks/07_enteros_primos_fib.cfv --release -o $$dir/b >/dev/null; \
	ini=$$(date +%s%N); $$dir/b > $$dir/b.txt; ms=$$(( ($$(date +%s%N) - ini) / 1000000 )); \
	grep -q '^17984$$' $$dir/b.txt; grep -q '^832040$$' $$dir/b.txt; \
	[ $$ms -lt 250 ] || { echo "  ✗ benchmark de enteros: $$ms ms"; exit 1; }; \
	rm -rf $$dir; \
	echo "  ✓ --release: hola $$tam bytes, suite completa, benchmark de enteros $$ms ms"

## Errores con ubicación: pila de llamadas al ejecutar, columna y ^ al compilar.
errores-check: build
	@sh tests/errores/prueba.sh ./$(TARGET)

## cforge repl: sesión guardada (sin la línea de versión).
repl-check: build
	@set -e; CFORGE_STDLIB=./stdlib ./$(TARGET) repl < tests/repl/entrada.txt 2>&1 | tail -n +2 | diff -u tests/repl/esperado.txt - || { echo "  ✗ cforge repl"; exit 1; }; \
	echo "  ✓ cforge repl: expresiones, funciones de varias líneas, errores y estado"

## Contrato público mínimo del CLI.
cli-check: build
	@set -e; \
	./$(TARGET) --version | grep -q "C-Forge $(VERSION)"; \
	./$(TARGET) --help | grep -q "cforge check"; \
	./$(TARGET) check tests/cfv/01_nucleo.cfv >/dev/null; \
	if ./$(TARGET) check /tmp/no-existe-cforge.cfv >/tmp/cforge-cli-out 2>/tmp/cforge-cli-err; then \
		echo "  ERROR el CLI aceptó un archivo inexistente"; exit 1; \
	fi; \
	grep -q "C-Forge" /tmp/cforge-cli-err; \
	echo "  ✓ contrato CLI verificado"

## Entradas dañadas deben fallar limpiamente, sin colgarse ni abortar.
malformed-check: build
	@set -e; total=0; \
	for source in '}{' '@@@@' 'sea =' 'mostrar("sin cerrar)' 'si (verdadero) {'; do \
		printf '%s\n' "$$source" > /tmp/cforge-malformed.cfv; \
		if timeout 20 ./$(TARGET) /tmp/cforge-malformed.cfv >/tmp/cforge-malformed-out 2>/tmp/cforge-malformed-err; then \
			echo "  ERROR entrada inválida aceptada: $$source"; exit 1; \
		fi; \
		grep -q "C-Forge" /tmp/cforge-malformed-err; \
		total=$$((total + 1)); \
	done; \
	echo "  ✓ $$total entradas dañadas rechazadas limpiamente"

## Probar una instalación aislada sin modificar el sistema.
install-check: build
	@set -e; prefix=/tmp/cforge-install-check; \
	rm -rf "$$prefix"; \
	$(MAKE) install PREFIX="$$prefix" >/dev/null; \
	"$$prefix/bin/cforge" --version | grep -q "C-Forge $(VERSION)"; \
	"$$prefix/bin/cforge" tests/cfv/01_nucleo.cfv >/dev/null; \
	echo "  ✓ instalación aislada verificada en $$prefix"

## Smoke test de instalación (simula un usuario nuevo).
smoke-test: build
	@CFORGE_STDLIB=$(PWD)/stdlib bash tests/install-smoke/run_smoke.sh $(PWD)/$(TARGET)

## Gate único exigido antes de publicar una versión.
GATE = ensamblado-check cabecera-check argumentos-check carreras-check nativo-check autoalojado-check semilla-check check test stdlib-load-check stdlib-check repl-check errores-check gc-check tipos-check perfilar-check revisar-check ordenes-check paquetes-ejemplo-check release-modo-check wasm-check cli-check malformed-check install-check depurar-check ffi-check tiempo-compilacion-check propiedad-check smoke-test

## Gate completo. Compila una vez y reparte las comprobaciones entre todos
## los núcleos; las que ya pasaron con las mismas entradas salen de la caché
## (.cache-gate/, ver herramientas/gate/gate.sh). GATE_SIN_CACHE=1 las
## corre todas; make release-check-serie es el de antes, una tras otra.
release-check: build cforge-nativo
	@sh herramientas/gate/gate.sh $(GATE)
	@echo "  ✓ GATE DE ESTABILIDAD C-FORGE COMPLETO (100 % C-Forge)"

## Gate rápido para el trabajo de cada bloque (unos 5 minutos sin caché):
## compilar, la suite del lenguaje, hilos y fronteras, la cabecera de los
## bloques y los errores al compilar. No reemplaza al completo.
release-check-rapido: build cforge-nativo
	@sh herramientas/gate/gate.sh test cabecera-check carreras-check tipos-check nativo-check ffi-check errores-check ordenes-check
	@echo "  ✓ gate rápido (el completo: make release-check)"

release-check-serie: build $(GATE)
	@echo "  ✓ GATE DE ESTABILIDAD C-FORGE COMPLETO (100 % C-Forge)"

## El revisor de préstamos (--propiedad, vista previa): casos que deben
## compilar y casos que deben fallar con su mensaje en español e inglés.
# Lo que corre antes de cada commit del revisor: la compuerta rápida, las
# pruebas de propiedad (con sus mensajes en español y en inglés), la
# auditoría y la prueba del árbol.
revisor-check: build
	@$(MAKE) --no-print-directory release-check-rapido
	@sh tests/arbol/prueba.sh ./$(TARGET)
	@python3 herramientas/propiedad/auditoria.py --check
	@sh tests/propiedad/prueba.sh ./$(TARGET)

propiedad-check: build
	@python3 herramientas/propiedad/tabla_runtime.py --check
	@timeout 300 python3 herramientas/sin_c.py --check
	@timeout 1800 python3 herramientas/propiedad/arbol_corpus.py --check
	@sh tests/arbol/prueba.sh ./$(TARGET)
	@python3 herramientas/propiedad/observar_tipos.py --api --check
	@python3 herramientas/propiedad/auditoria.py --check
	@python3 herramientas/propiedad/combinar.py --check
	@sh tests/propiedad/prueba.sh ./$(TARGET)   # (lee ejemplos)

## Compilar no puede ser más lento que en la 6.24.2 (instrucciones contadas
## con valgrind; ver tests/tiempo_compilacion).
tiempo-compilacion-check: build
	@sh tests/tiempo_compilacion/prueba.sh ./$(TARGET)   # (lee ejemplos)

## cforge perfilar (muestreo de la CPU, Linux x86-64): la función que más
## gasta sale primera y el informe trae memoria y muestras.
perfilar-check: build
	@if [ "$$(uname -s)-$$(uname -m)" != "Linux-x86_64" ]; then echo "  - perfilar: solo Linux x86-64, se omite"; exit 0; fi; \
	r=$$(CFORGE_STDLIB=./stdlib ./$(TARGET) perfilar tests/perfilar/primos.cfv 2>&1); \
	echo "$$r" | grep -q "muestras ──" || { echo "$$r"; echo "  ✗ perfilar: falta el informe"; exit 1; }; \
	echo "$$r" | grep -A1 "propio    total" | tail -1 | grep -q "es_primo" || { echo "$$r"; echo "  ✗ perfilar: es_primo no sale primera"; exit 1; }; \
	echo "$$r" | grep "armar_textos" | grep -q "MiB" || { echo "$$r"; echo "  ✗ perfilar: falta la memoria de armar_textos"; exit 1; }; \
	echo "  ✓ perfilar: tiempo de CPU y memoria por función ($$(echo "$$r" | grep -o '[0-9][0-9]* muestras' | head -1))"

## cforge revisar (linter): las 10 reglas en español y en inglés, los
## arreglos automáticos y un archivo limpio sin avisos.
## Órdenes nuevas de cforge (herramientas/ordenes/ y paquetes.cfv).
ordenes-check: build
	@sh tests/actualizar/prueba.sh ./$(TARGET)
	@sh tests/script/prueba.sh ./$(TARGET)
	@sh tests/vigilar/prueba.sh ./$(TARGET)
	@sh tests/dependencias/prueba.sh ./$(TARGET)
	@sh tests/peso/prueba.sh ./$(TARGET)
	@sh tests/asm/prueba.sh ./$(TARGET)
	@sh tests/explicar/prueba.sh ./$(TARGET)
	@sh tests/expandir/prueba.sh ./$(TARGET)
	@sh tests/auditar/prueba.sh ./$(TARGET)
	@sh tests/migrar/prueba.sh ./$(TARGET)
	@sh tests/obsoletas/prueba.sh ./$(TARGET)
	@sh tests/terminal/prueba.sh ./$(TARGET)
	@sh tests/proyecto/prueba.sh ./$(TARGET)
	@sh tests/instalar/sigstore.sh

revisar-check: build
	@set -e; dir=$$(mktemp -d /tmp/cforge-rev.XXXXXX); cp tests/revisar/*.cfv $$dir/; \
	(cd $$dir && CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) revisar malo.cfv > es.txt || true; \
	 CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) lint malo.cfv --lang en > en.txt || true; \
	 CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) revisar limpio.cfv > limpio.txt; \
	 CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) revisar malo.cfv --arreglar > arreglado.txt || true); \
	diff -u tests/revisar/malo.es.esperado $$dir/es.txt || { echo "  ✗ revisar (español)"; exit 1; }; \
	diff -u tests/revisar/malo.en.esperado $$dir/en.txt || { echo "  ✗ revisar (inglés)"; exit 1; }; \
	diff -u tests/revisar/malo.arreglado.esperado $$dir/arreglado.txt || { echo "  ✗ revisar --arreglar"; exit 1; }; \
	diff -u tests/revisar/malo.cfv.arreglado $$dir/malo.cfv || { echo "  ✗ revisar --arreglar (archivo)"; exit 1; }; \
	grep -q "^sin avisos en 1 archivo" $$dir/limpio.txt || { cat $$dir/limpio.txt; echo "  ✗ revisar: avisos en un archivo limpio"; exit 1; }; \
	rm -rf $$dir; \
	echo "  ✓ revisar: 10 reglas en español e inglés, 4 arreglos automáticos y un archivo limpio sin avisos"

## Paquetes de ejemplo del registro (registry/ejemplos): sus pruebas pasan,
## el linter no les encuentra nada y cforge pkg build da dos veces el mismo
## archivo (reproducible).
paquetes-ejemplo-check: build
	@set -e; n=0; for p in registry/ejemplos/*/; do \
		dir=$$(mktemp -d /tmp/cforge-paq.XXXXXX); cp $$p* $$dir/; \
		(cd $$dir && CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) test prueba.cfv | grep -q '^\[OK\]' || { echo "  ✗ $$p: prueba.cfv"; exit 1; }; \
		 CFORGE_STDLIB=$(CURDIR)/stdlib $(CURDIR)/$(TARGET) revisar . > revisar.txt || { cat revisar.txt; echo "  ✗ $$p: cforge revisar"; exit 1; }; rm -f revisar.txt; \
		 a=$$($(CURDIR)/$(TARGET) pkg build | grep sha256); rm -f *.tar.gz; b=$$($(CURDIR)/$(TARGET) pkg build | grep sha256); \
		 [ -n "$$a" ] && [ "$$a" = "$$b" ] || { echo "  ✗ $$p: cforge pkg build no es reproducible"; exit 1; }); \
		rm -rf $$dir; n=$$((n + 1)); \
	done; \
	echo "  ✓ paquetes de ejemplo: $$n con pruebas, linter limpio y empaquetado reproducible"

## Auditoría de argumentos: ningún programa, ejemplo, prueba, página ni
## documento llama a una función de la biblioteca estándar con menos
## argumentos de los que exige (herramientas/auditoria/argumentos.cfv).
## Con CFORGE_DEV=/ruta/a/c-forge-dev revisa también las recetas y páginas
## de c-forge.dev.
argumentos-check: build
	@set -e; dir=$$(mktemp -d /tmp/cforge-arg.XXXXXX); \
	{ find ejemplos tests site benchmarks docs README.md -type f \( -name '*.cfv' -o -name '*.md' -o -name '*.html' \); find stdlib -name '*.cfv'; \
	  if [ -n "$$CFORGE_DEV" ]; then find "$$CFORGE_DEV" -type f \( -name '*.cfv' -o -name '*.md' -o -name '*.html' -o -name '*.json' \) -not -path '*/.git/*' -not -path '*/assets/fragua/stdlib*'; fi; } > "$$dir/lista"; \
	CFORGE_STDLIB=./stdlib ./$(TARGET) herramientas/auditoria/argumentos.cfv stdlib "$$dir/lista" > "$$dir/salida" || { cat "$$dir/salida"; echo "  ✗ argumentos: llamadas a la biblioteca con argumentos de menos"; exit 1; }; \
	echo "  ✓ $$(tail -1 "$$dir/salida")"; rm -rf "$$dir"

## Carreras de datos: los casos prohibidos del motor de hilos de Fuzz Lab
## (tests/carreras): ninguno pasa sin error, y los que frena el compilador
## no retroceden.
carreras-check: build
	@sh tests/carreras/prueba.sh ./$(TARGET) > /tmp/cforge-carreras.txt || { cat /tmp/cforge-carreras.txt; exit 1; }; \
	echo "  ✓ $$(tail -1 /tmp/cforge-carreras.txt)"
	@sh tests/carreras/tiempo.sh ./$(TARGET)

## Depuración: cforge build -g da DWARF, símbolos y el script de gdb; con
## gdb instalado se comprueban puntos de parada, la pila y las variables.
depurar-check: build
	@set -e; dir=$$(mktemp -d /tmp/cforge-depurar.XXXXXX); cd tests/depurar; \
	../../$(TARGET) build -g programa.cfv -o $$dir/p >/dev/null; \
	test "$$($$dir/p)" = "30" || { echo "  ✗ depurar: el ejecutable con -g da otro resultado"; exit 1; }; \
	../../$(TARGET) build -g --target linux-arm64 programa.cfv -o $$dir/a >/dev/null; \
	if command -v qemu-aarch64 >/dev/null 2>&1; then test "$$(qemu-aarch64 $$dir/a)" = "30" || { echo "  ✗ depurar: ARM64 con -g"; exit 1; }; fi; \
	if command -v gdb >/dev/null 2>&1; then \
		gdb -q -batch -iex "add-auto-load-safe-path $$dir" -ex "break area" -ex "break programa.cfv:19" -ex run -ex "bt 2" -ex next -ex next -ex "info locals" -ex continue -ex "p suma" -ex "delete" -ex continue $$dir/p > $$dir/salida 2>&1; \
		while IFS= read -r linea; do grep -qF -- "$$linea" $$dir/salida || { echo "  ✗ depurar: falta en gdb: $$linea"; cat $$dir/salida; exit 1; }; done < esperado.txt; \
		echo "  ✓ depurar: DWARF en x86-64 y ARM64, gdb con puntos de parada, pila y variables"; \
	else echo "  ✓ depurar: DWARF en x86-64 y ARM64 (sin gdb: no se prueba la sesión)"; fi; \
	rm -rf $$dir

## ── Instalación ────────────────────────────────────────────────────────────────

install: build
	@install -d $(PREFIX)/bin $(PREFIX)/lib/cforge/stdlib
	@install -m 755 $(TARGET) $(PREFIX)/bin/cforge
	@install -m 644 stdlib/*.cfv $(PREFIX)/lib/cforge/stdlib/
	@install -d $(PREFIX)/share/cforge/completions
	@install -m 644 completions/* $(PREFIX)/share/cforge/completions/ 2>/dev/null || true
	@echo "  ✓ C-Forge instalado en $(PREFIX) (añade $(PREFIX)/bin al PATH)"

uninstall:
	@rm -f $(PREFIX)/bin/cforge
	@rm -rf $(PREFIX)/lib/cforge $(PREFIX)/share/cforge
	@echo "  ✓ C-Forge desinstalado"

## ── Varios ─────────────────────────────────────────────────────────────────────

bench: build
	@for b in benchmarks/*.cfv; do echo "  BENCH $$b"; CFORGE_STDLIB=./stdlib ./$(TARGET) "$$b" >/dev/null; done

clean:
	@rm -f $(TARGET) cforge-nativo .semilla
	@rm -rf dist-windows dist-macos dist-macos-arm64 dist-linux-arm64 pkg dist
	@echo "  ✓ limpio"

help:
	@echo "C-Forge $(VERSION) — 100 % C-Forge"
	@echo ""
	@echo "  make                    cforge desde la semilla"
	@echo "  make install            instalar en $(PREFIX)"
	@echo "  make release-check      gate completo"
	@echo "  make test | check       pruebas del lenguaje"
	@echo "  make semilla            actualizar la semilla tras cambiar el compilador"
	@echo "  make embebido           regenerar el runtime incrustado"
	@echo "  make windows-cruzado    cforge.exe (Windows x64) desde Linux"
	@echo "  make macos-cruzado      cforge para macOS Intel desde Linux"
	@echo "  make macos-arm64-cruzado  cforge para Apple Silicon desde Linux"
	@echo "  make linux-arm64-check  Linux ARM64 con qemu-aarch64"

# Medición al estilo dudect: ¿el tiempo del AES, de las curvas, de RSA y de
# X25519/Ed25519 depende de los datos o del secreto? Es una
# medición estadística (depende de la máquina y de su carga), así que no va
# en el gate: se corre a mano y antes de cada versión que toque criptografía.
.PHONY: dudect
dudect: $(TARGET)
	@CFORGE_PRUEBAS_INTERNAS=1 CFORGE_AVISOS_7=0 CFORGE_AVISOS_OBSOLETAS=0 CFORGE_STDLIB=stdlib timeout 300 ./$(TARGET) build tests/seguridad/dudect/dudect.cfv -o /tmp/cforge-dudect >/dev/null
	@sh tests/seguridad/dudect/correr.sh /tmp/cforge-dudect

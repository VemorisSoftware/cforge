# Cómo se publica una versión de C-Forge

Desde la 6.17.0 no hay betas: cada versión se publica como **Latest**, pero
solo si pasa todo esto. Si algo falla, no se publica: se arregla y se vuelve
a probar.

1. **CI completo en verde** en el commit que sube la versión, y
   `make release-check` (el job `ci-verde` del workflow de release espera a
   todos los workflows del commit; el job `build` corre `release-check`).
2. **Fuzz Lab de 30 minutos con 0 fallas** sobre esa misma versión. El
   `REPORTE.md` completo se guarda aquí como `docs/fuzz/VERSIÓN.md`; el
   workflow comprueba la versión, la duración (≥ 30 min) y
   `Fallas únicas: 0`.
   **Reglas de Fuzz Lab (desde la 6.25.0, sin excepciones):**
   - Cada programa corre con límite de memoria, de procesos y de tiempo.
     Agotarlos tiene que dar un error de C-Forge, no una señal.
   - Un fallo dentro del runtime de C-Forge o en un programa de `tests/ffi`
     bloquea siempre.
   - Un fallo dentro de una biblioteca de C de terceros (SDL…) deja de
     bloquear solo si la versión anterior (`CFORGE_ANTERIOR`) falla igual
     con el mismo programa y los mismos límites. Si es nuevo, bloquea.
   - Esos fallos aparecen siempre en el reporte, en una sección aparte.
   - La 6.24.2 es la única versión publicada con una falla en su reporte
     (externa, igual en la 6.24.1): está explicada en `6.24.2.md`.
3. **Actualizar encima de la versión anterior** con el instalador oficial en
   macOS (Apple Silicon), Linux (x64) y Windows (x64):
   `tests/instalar/actualizar.sh` y `tests/instalar/actualizar.ps1`
   instalan la Latest publicada, la ejecutan e instalan encima el paquete
   nuevo; el binario nuevo tiene que arrancar con su versión (y en macOS,
   con firma válida).

Al publicar, el workflow pone `VERSION_ESTABLE` (Makefile), el README y el
sitio en la versión publicada. La extensión de VS Code sale con la misma
versión.

Lo que todavía no está maduro sale dentro de la versión, marcado como
**experimental** en `cforge --help` y en la documentación (por ahora,
WebAssembly: `--target wasm`, `--wasm`, `--npm` y `bindgen wasm:`).

```sh
# Fuzz Lab (repositorio VemorisSoftware/FuzzLab) sobre una copia de cforge
CFORGE_DIR=/ruta/a/copia CFORGE_ANTERIOR=/ruta/a/la/versión/publicada \
    sh objetivos/cforge/fuzzlab.sh 30 salida
cp salida/REPORTE.md docs/fuzz/6.17.0.md
```

## Fuzz Lab nocturno

Además, cada noche (03:17 en Chile) el workflow `fuzz-nocturno.yml` ataca
`main` con Fuzz Lab durante **3 horas**. El `REPORTE.md` y los reproductores
quedan como artefacto de la corrida (30 días). Si hay fallas, abre un issue
con la etiqueta `fuzz-nocturno` con la semilla y el reproductor de cada una
(o comenta en el que ya esté abierto). También se puede lanzar a mano con
otra duración (`workflow_dispatch`).

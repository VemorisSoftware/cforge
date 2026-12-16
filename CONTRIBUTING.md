# Cómo contribuir a C-Forge

Gracias por querer ayudar. C-Forge es un lenguaje hecho 100 % en C-Forge:
el compilador, el runtime y la biblioteca estándar están escritos en el
propio lenguaje. Esta guía dice cómo preparar el entorno, qué se espera de
un cambio y por dónde empezar. (English: [CONTRIBUTING.en.md](CONTRIBUTING.en.md).)

## Por dónde empezar

- **Un error que encontraste:** abre un issue con la plantilla "Reporte de
  error" (programa mínimo, salida real y versión: `cforge --version`).
- **Algo pequeño para estrenarte:** los issues con la etiqueta
  [`buen-primer-issue`](https://github.com/VemorisSoftware/cforge/labels/buen-primer-issue)
  están acotados y dicen qué archivo tocar.
- **Una idea grande** (sintaxis nueva, un backend): primero un issue con la
  plantilla "Propuesta". Así no trabajas en algo que no va a entrar.
- **Una vulnerabilidad:** no abras un issue público. Sigue
  [SECURITY.md](SECURITY.md).

## Preparar el entorno

Linux x86-64 es lo más cómodo (también sirve macOS y Windows con Git Bash).
No hace falta ningún otro compilador: el repositorio trae una semilla.

```sh
git clone https://github.com/VemorisSoftware/cforge
cd cforge
make build          # la semilla compila el compilador → ./cforge
make test           # la suite del lenguaje (tests/cfv)
./cforge ejemplos/01_hola.cfv
```

## Dónde está cada cosa

| Carpeta | Qué hay |
|---|---|
| `bootstrap/nativo/` | El compilador (`cforge_self.cfv`), los backends (`gen_*.cfv`) y la línea de órdenes (`cforge_cli.cfv`) |
| `runtime/` | El runtime: memoria y recolector, textos, hilos, biblioteca nativa |
| `stdlib/` | La biblioteca estándar (módulos que se usan con `importar`) |
| `tests/` | Pruebas: `tests/cfv` (lenguaje), `tests/tipos` (errores al compilar), `tests/ffi`, `tests/interop`… |
| `docs/` | `SPEC.md` (la especificación), `BRECHAS.md` (el marcador contra C++ y Rust) |
| `site/` | c-forge.org (se genera con `./cforge site/generar.cfv --sitio site`) |

## Qué se espera de un cambio

1. **Una prueba que falle antes y pase después.** Un error arreglado sin
   prueba vuelve.
2. **Nada es "más rápido" sin medir.** Mismo algoritmo y misma máquina, con
   la salida real en el pull request. Menos de 5 % de diferencia es empate.
3. **Mensajes de error que digan qué hacer**, en español y en inglés.
4. **100 % C-Forge.** El repositorio no acepta archivos `.c`, `.cpp`, `.h`
   ni de otros lenguajes como código del proyecto (las fuentes de C de las
   pruebas de interoperabilidad son la excepción y viven en `tests/`).
5. **Sin romper a nadie sin avisar.** Mira
   [docs/COMPATIBILIDAD.md](docs/COMPATIBILIDAD.md).

## Antes de abrir el pull request

```sh
make build && make test         # siempre
./cforge revisar archivo.cfv    # el linter, sobre lo que tocaste
make release-check              # el gate completo (15 a 40 minutos)
```

Si tocaste `runtime/` o el compilador, la semilla y el runtime embebido
tienen que quedar al día (el CI lo comprueba):

```sh
make embebido && make build && make semilla && make embebido && make build
```

Si tocaste palabras clave o funciones integradas, regenera la gramática del
editor y el sitio:

```sh
(cd herramientas/vscode-cforgev && node scripts/generar-gramatica.js ../../cforge)
./cforge site/generar.cfv --sitio site && sh site/verificar.sh
```

## El pull request

- Un cambio por pull request, con un título que diga qué hace.
- En la descripción: qué problema resuelve, cómo lo probaste (salida real) y
  qué no hace todavía.
- El CI corre en Linux, macOS y Windows (x86-64 y ARM64). Tiene que quedar
  verde antes de la revisión.

## Licencia y CLA

C-Forge se publica con la licencia Apache 2.0 ([LICENSE](LICENSE)). Antes de
que tu primer pull request se fusione tienes que aceptar el
[acuerdo de licencia para contribuidores (CLA)](CLA.md): sigues siendo
dueño de tu aporte, pero le das a Vemoris Group S.A. un permiso amplio para
publicarlo con cualquier licencia, para que Vemoris mantenga los derechos de
todo C-Forge. Se acepta con un comentario en el pull request:
`Acepto el CLA de C-Forge (versión 1.0)`.

Agrega `// SPDX-License-Identifier: Apache-2.0 WITH Swift-exception` en la primera línea de los
archivos fuente nuevos (después del `#!`, si lo hay). El nombre y el logo
de C-Forge tienen sus propias reglas: [MARCA.md](MARCA.md).

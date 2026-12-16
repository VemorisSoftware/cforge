# Cambio de licencia a Apache 2.0: lo que hay que cambiar al publicar

Este PR deja listos `LICENSE` (Apache 2.0 con la excepción para el runtime),
`NOTICE`, `MARCA.md`/`TRADEMARKS.md`, `CLA.md`, la sección de licencia de
`CONTRIBUTING.md`/`CONTRIBUTING.en.md` y la cabecera SPDX en los archivos
fuente. Además agrega `NOTICE` a los paquetes que publica `release.yml`.

Lo de abajo todavía dice "licencia propietaria" o "de uso libre", o prohíbe
modificar y redistribuir. Se cambia **el día que se publique**, junto con
este PR.

## Sitio c-forge.org (se genera desde `site/plantillas/`)

| Archivo | Dice hoy | Cambiar a |
|---|---|---|
| `site/plantillas/es/parciales/pie.html` (pie de todas las páginas) | «Licencia de uso libre» | «Licencia Apache 2.0» |
| `site/plantillas/en/parciales/pie.html` | "Free-use license" | "Apache 2.0 license" |
| `site/plantillas/es/parciales/preguntas.html` y `preguntas-lista.html` | «C-Forge es gratis y de uso libre… sin pedir permiso» | Libre y de código abierto (Apache 2.0); el nombre y el logo siguen `MARCA.md` |
| `site/plantillas/en/parciales/preguntas.html` y `preguntas-lista.html` | "C-Forge is free to use…" | Free and open source (Apache 2.0); name and logo follow `TRADEMARKS.md` |
| `site/plantillas/en/index.html` (meta `og:description` y la cifra "GitHub") | "Source available on GitHub", "source available to read and learn from" | "Open source (Apache 2.0)" |
| `site/plantillas/es/index.html` y `en/index.html` (JSON-LD `"license"`) | URL de `LICENSE` | `https://www.apache.org/licenses/LICENSE-2.0` (o mantener la URL del repo) |
| `site/generar.cfv` → `site/data/releases.json` | `"license": "C-Forge (uso libre)"` | `"license": "Apache-2.0"` |

Después: `./cforge site/generar.cfv --sitio site` regenera `site/*.html`.

## Repositorio

| Archivo | Dice hoy | Cambiar a |
|---|---|---|
| `README.md` (sección Licencia, línea ~317) | «Consulta LICENSE. Copyright © 2026 Vemoris Group.» | Apache 2.0, enlace a `NOTICE` y a `MARCA.md` |
| `PUBLISHING.md` (línea 11) | «C-Forge License, uso libre» | Apache 2.0 |
| `herramientas/vscode-cforgev/LICENSE` | «Proprietary License… Vemoris Group and Javier. All rights reserved» (lleva un nombre de persona) | Apache 2.0 (o la licencia que se decida para la extensión) |
| `herramientas/vscode-cforgev/package.json` | `"license": "SEE LICENSE IN LICENSE"` | `"license": "Apache-2.0"` |
| `herramientas/vscode-cforgev/README.md` (línea 57) | «Todos los derechos reservados» | Apache 2.0 |
| `capabilities.json` | no dice la licencia | (opcional) agregar `"license": "Apache-2.0"` |
| `CHANGELOG.md` | entradas viejas (líneas ~2072 y ~2154) hablan de la licencia anterior | No se tocan (es historia); se agrega una entrada nueva |

## Paquetes e instaladores

| Archivo | Dice hoy | Cambiar a |
|---|---|---|
| `packaging/winget/generar.sh` (líneas 63 y 90) | `License: Uso libre (C-Forge License)` / `Freeware (C-Forge License)` | `License: Apache-2.0` |
| `packaging/homebrew/Formula/cforge.rb.template` | `license :cannot_represent` | `license "Apache-2.0"` |
| `packaging/debian/build-deb.sh` | el `.deb` no trae `/usr/share/doc/cforge/copyright` | agregar `copyright` (formato DEP-5, `License: Apache-2.0`) |
| `install.sh`, `install.ps1` | no dicen nada de la licencia | nada que cambiar |
| `cforge --version` / `cforge --help` | no dicen nada de la licencia | nada que cambiar |

## Fuera del repositorio

- Descripción del repositorio y "About" en GitHub (GitHub detecta Apache 2.0
  solo con el `LICENSE` nuevo).
- Ficha de la extensión en el Marketplace de VS Code y en Open VSX.
- c-forge.dev y vemorissoftware.com, si mencionan la licencia.

## Para revisar con el abogado

- **Excepción del runtime:** se usó el texto de la «Swift-exception» de SPDX
  (Swift la usa igual). La cabecera de los archivos dice solo `Apache-2.0`,
  como se pidió; la forma SPDX exacta sería `Apache-2.0 WITH Swift-exception`.
- **CLA:** hoy es una licencia amplia con derecho a relicenciar (el aportante
  sigue siendo dueño). La otra opción es la cesión de derechos.
- **NOTICE:** dice 2025-2026; el repositorio empieza el 20 de julio de 2026.
- **Ley aplicable del CLA:** Chile.

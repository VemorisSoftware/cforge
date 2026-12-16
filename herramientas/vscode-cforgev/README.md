# C-Forge para VS Code

Soporte oficial del lenguaje **C-Forge** (`.cfv`) — [c-forge.org](https://c-forge.org)

## Funciones

- **Servidor de lenguaje** (`cforge lsp`, escrito en C-Forge): diagnósticos
  mientras escribes, autocompletado (tu código, lo que importas, la biblioteca
  estándar y las palabras clave), ir a la definición (F12), información al
  pasar el cursor y formateo (`cforge fmt`, Shift+Alt+F).
- **Resaltado generado desde el compilador** (`cforge vocabulario`): lo
  nuevo del lenguaje aparece sin tocar la extensión. Incluye palabras clave en español e
  inglés, interpolación `"Hola {nombre}"`, comentarios de documentación `///`,
  atributos `#[Exportar]`, `coincidir` / `Ok` / `Error`, `enum`, `estructura`,
  tipos (`entero`, `i32`, `f64`, `?T`…), `async` / `await`, `comptime`,
  `extern` y llamadas a funciones.
- **Depuración** (Linux, macOS y Windows): puntos de parada en los `.cfv`, paso
  a paso, pila y variables con valores de C-Forge. En Linux usa gdb (extensión
  C/C++); en macOS y Windows, lldb (CodeLLDB).
- **Compilar para cada plataforma** desde un menú: este sistema, `--release`,
  WebAssembly, Linux, Windows, macOS, Android y bibliotecas (`--lib`).
- **Pruebas** (`cforge test`, también con cobertura) y documentación
  (`cforge doc`).
- **Proyectos** (`cforge.toml`): nuevo proyecto, ejecutar e instalar
  dependencias.
- **Barra de estado** con la versión de `cforge`; avisa si no coincide con la
  de la extensión.
- Fragmentos para funciones, clases, `estructura`, `enum`, `coincidir`, hilos,
  `async`, `#[Exportar]`, `extern`, servidor web y más.

## Comandos y atajos

| Comando | Atajo |
|---|---|
| C-Forge: Ejecutar archivo (botón ▶ del editor) | Ctrl+F5 · Cmd+F5 |
| C-Forge: Depurar archivo | F5 |
| C-Forge: Compilar archivo | Ctrl+Shift+B · Cmd+Shift+B |
| C-Forge: Compilar para… | |
| C-Forge: Ejecutar pruebas del archivo | Ctrl+Alt+T · Cmd+Alt+T |
| C-Forge: Pruebas con cobertura | |
| C-Forge: Comprobar archivo · Formatear · Documentación | |
| C-Forge: Nuevo proyecto… · Ejecutar proyecto · Instalar dependencias | |
| C-Forge: Abrir consola interactiva (REPL) · Revisar la instalación | |

## Requisitos

Instala C-Forge (`cforge --version`) desde [c-forge.org](https://c-forge.org).
Si `cforge` no está en el `PATH`, indica su ruta en el ajuste `cforge.ruta`.

## Ajustes

| Ajuste | Por defecto | Descripción |
|---|---|---|
| `cforge.ruta` | `cforge` | Ejecutable de C-Forge |
| `cforge.lsp.habilitado` | `true` | Iniciar el servidor de lenguaje |

## Licencia

Apache 2.0 ([LICENSE](LICENSE)). Copyright © 2025-2026 Vemoris Group S.A.
Ver [NOTICE](NOTICE). El nombre «C-Forge» y el logo CFv son marcas de
Vemoris Group S.A.

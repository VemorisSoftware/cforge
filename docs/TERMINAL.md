# Lo que cforge escribe en la terminal

*English below.*

Desde la 6.29, `cforge` escribe de dos maneras según dónde lo lea alguien.

**En una terminal**, con estilo: un verbo de estado alineado a la derecha en
12 columnas, una barra de progreso que se redibuja en la misma línea y un
resumen al final.

```
  Compilando hola (hola.cfv)
  Compilando [==================>           ]  60,00 %   9/15 módulos · cripto
   Terminado hola · 44,5 KB · nativo · 15 módulos en 0,26 s
```

**Sin terminal** (CI, una tubería, `> archivo`), llano: las mismas líneas de
antes de la 6.29, byte por byte. Sin colores, sin retorno de carro y sin
barra.

```
✓ hola · 44,5 KB · nativo
```

## Reglas

| Qué | Cómo |
|---|---|
| ¿Hay terminal? | Se mira **stderr**. `TERM=dumb` cuenta como sin terminal. |
| A dónde va | Los estados, la barra y el resumen van a **stderr**. La salida estándar es del programa: `cforge run x.cfv > salida.txt` deja en el archivo solo lo que escribió el programa. |
| `--color=auto\|always\|never` | `auto` (por defecto): colores solo en una terminal. `always`: también sin terminal (verbos y colores, pero nunca barra). `never`: nunca. |
| `NO_COLOR` | Con cualquier valor, sin colores. La barra sigue. Gana a `CLICOLOR_FORCE`; `--color` gana a las dos. |
| `CLICOLOR_FORCE` | Distinto de `0`: como `--color=always`. |
| `--quiet`, `-q`, `--silencioso` | Sin estados, sin barra y sin resumen. Los errores salen igual. |
| `--verbose`, `--detallado` | Una línea por cada módulo compilado. |
| `--lang en\|es`, `--idioma` | Idioma. También `CFORGE_IDIOMA`. `LANG`, `LC_MESSAGES` y `LC_ALL` (si empiezan con `en`) valen solo para las líneas con estilo: sin terminal, nada cambia por el idioma del sistema. |
| Ancho | El de la terminal. La barra se acorta, después se quita el nombre del módulo y al final el dibujo; una línea nunca pasa del ancho. |
| UTF-8 | Si la terminal no está en UTF-8 (`LANG`, `LC_CTYPE`, `LC_ALL`; en Windows, la página de códigos 65001), el giro y los separadores son ASCII. |
| `--json`, `--diagnosticos` | Solo lo pedido: sin estados ni colores. |

En `cforge run archivo.cfv …`, `cforge test archivo.cfv …` y
`cforge archivo.cfv …`, lo que va después del archivo es del programa:
`cforge run x.cfv --quiet` le pasa `--quiet` a `x.cfv`.

## Colores

| Color | Para qué |
|---|---|
| Verde, negrita | Verbos de estado: `Compilando`, `Verificando`, `Descargando`, `Descargado`, `Limpiando`, `Limpiado`, `Terminado` |
| Rojo, negrita | `error` y el `^` que marca el lugar |
| Amarillo, negrita | `aviso` |
| Cian, negrita | `nota` y la línea `= más información: cforge explicar E0033` |

## La barra

- Con total conocido (compilar): el dibujo, el porcentaje, la cuenta, el
  módulo que se compila en ese momento y, pasado un segundo, cuánto queda.
  Con `--release` el compilador recorre el programa dos veces: el porcentaje
  es del total y la cuenta, de la pasada.
- Sin total (descargar): un giro, el nombre y el tiempo. `cforge` espera a
  `git`, así que el giro no se mueve mientras dura la descarga; al terminar
  sale `Descargado usuario/repo (1,2 MB)`. Que el giro se mueva queda para
  la 6.30.
- Se redibuja como mucho cada 40 ms y se borra antes de cualquier otra
  línea (un error, un aviso, el resumen).

## Windows

Windows Terminal y la consola clásica (conhost, Windows 10 o posterior):
`cforge` le pide a la consola que procese las secuencias de control; si no
puede, escribe llano. El ancho sale de la consola.

## Limitaciones

- La compilación de un programa chico dura centésimas de segundo: la barra
  alcanza a dibujarse dos o tres veces.
- El compilador escribe sus errores con colores; un programa que falla al
  ejecutarse escribe los suyos sin colores.
- La consola de Windows no se probó en una consola real (ni Windows
  Terminal ni conhost): en Windows solo se prueba que sin terminal la
  salida sea la de siempre.
- Los tamaños van en unidades decimales (1 KB = 1000 bytes), las mismas en
  compilar, descargar y limpiar.

Pruebas: `sh tests/terminal/prueba.sh ./cforge` (sin terminal y con una
seudoterminal). Código: `bootstrap/nativo/terminal.cfv`.

---

# What cforge writes to the terminal

Since 6.29, `cforge` writes in two ways.

**On a terminal**, styled: a status verb right-aligned in 12 columns, a
progress bar redrawn on one line, and a final summary.

```
   Compiling hello (hello.cfv)
   Compiling [==================>           ]  60.00 %   9/15 modules · cripto
    Finished hello · 44.5 KB · native · 15 modules in 0.26 s
```

**Without a terminal** (CI, a pipe, `> file`), plain: the same lines as
before 6.29, byte for byte. No colors, no carriage returns, no bar.

## Rules

| What | How |
|---|---|
| Is there a terminal? | **stderr** is checked. `TERM=dumb` counts as no terminal. |
| Where it goes | Status lines, the bar and the summary go to **stderr**. Standard output belongs to the program. |
| `--color=auto\|always\|never` | `auto` (default): colors only on a terminal. `always`: also without one (verbs and colors, never the bar). `never`: never. |
| `NO_COLOR` | Any value: no colors; the bar stays. It beats `CLICOLOR_FORCE`; `--color` beats both. |
| `CLICOLOR_FORCE` | Anything but `0`: same as `--color=always`. |
| `--quiet`, `-q` | No status lines, bar or summary. Errors are still printed. |
| `--verbose` | One line per compiled module. |
| `--lang en\|es` | Language. Also `CFORGE_IDIOMA`. `LANG`, `LC_MESSAGES` and `LC_ALL` (starting with `en`) apply only to styled lines: without a terminal the system language changes nothing. |
| Width | The terminal's. The bar shrinks, then the module name goes, then the drawing; a line never exceeds the width. |
| UTF-8 | If the terminal is not UTF-8, the spinner and separators are ASCII. |
| `--json`, `--diagnosticos` | Only what was asked for. |

In `cforge run file.cfv …`, `cforge test file.cfv …` and
`cforge file.cfv …`, whatever follows the file belongs to the program.

Colors: green for status verbs, red for `error`, yellow for `warning`, cyan
for `note` and the `= more info` line.

Windows: Windows Terminal and classic conhost (Windows 10 or later); if the
console cannot process control sequences, output is plain.

Limits: a small program compiles in hundredths of a second, so the bar is
drawn two or three times; the spinner does not move while `git` downloads;
the Windows console code was not tested on a real console (only the
no-terminal output is tested on Windows). Sizes use decimal units
(1 KB = 1000 bytes) everywhere.

Tests: `sh tests/terminal/prueba.sh ./cforge`.

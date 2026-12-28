# Órdenes de `cforge` para mantenerlo y revisar proyectos

Cada orden tiene un nombre en español y otro en inglés que hacen lo mismo;
los mensajes salen en el idioma del nombre que uses. English:
[`commands.en.md`](commands.en.md).

## `cforge actualizar` (`update`)

Baja e instala la última versión de C-Forge, o la que pidas:

```sh
cforge actualizar                    # la última
cforge actualizar --version 6.25.0   # una versión concreta (6.25.0 o posterior)
cforge actualizar --forzar           # reinstalar la misma versión
```

Antes de tocar nada comprueba la firma de `SHA256SUMS` con la llave pública
de C-Forge, que va dentro de `cforge` (la misma de `install.sh` e
`install.ps1`, RSA-4096 con SHA-256), y el SHA-256 del paquete. Después prueba
el binario nuevo y recién entonces reemplaza el binario y la biblioteca
estándar, con los mismos pasos que el instalador. Si algo falla, no cambia
nada y no deja archivos temporales.

- Descarga con `curl` (viene con macOS y con Windows 10 o posterior).
- Solo actualiza un `cforge` instalado con `install.sh` o `install.ps1`. Si
  vino del paquete `.deb`, usa `apt`; si lo compilaste tú, usa `git`.
- Si se instaló en `/usr/local` con `sudo`: `sudo cforge actualizar`.
- Las versiones anteriores a la 6.25.0 no tienen firma y no se instalan
  así; para eso está el instalador con `CFORGE_VERSION`.

## `cforge desinstalar` (`uninstall`)

```sh
cforge desinstalar              # muestra lo que borraría; no borra nada
cforge desinstalar --si         # borra cforge, c-forge, la biblioteca y los tipos de archivo .cfv
cforge desinstalar --si --todo  # también la caché de paquetes (~/.cforge)
```

En inglés: `cforge uninstall --yes --all`. En Windows también quita la
carpeta del PATH del usuario y la asociación de los archivos `.cfv`.

## `cforge script`

Ejecuta un archivo suelto que declara sus dependencias en la cabecera, sin
crear un proyecto:

```c
#!/usr/bin/env -S cforge script
//! [dependencias]
//! textos = "vemoris/textos@v1.0.0"
importar "textos"
mostrar(gritar("hola " + argumentos()[0]))
```

```sh
cforge script saludar.cfv mundo
./saludar.cfv mundo        # en Linux y macOS, con chmod +x
```

La primera vez arma un proyecto en la caché del script
(`~/.cforge/scripts/<hash>/`, con su `cforge.toml` y su `cforge.lock`) y
descarga las dependencias; las siguientes usa la caché, sin red. Los
mensajes de la descarga van a la salida de errores, así la salida del script
se puede pasar a otro programa. Un `cforge.toml` de una carpeta superior no
se usa. Sin cabecera, es lo mismo que `cforge archivo.cfv`. La primera línea
`#!` se ignora en cualquier archivo `.cfv`.

## `cforge vigilar` (`watch`)

```sh
cforge vigilar principal.cfv [argumentos del programa]
```

Compila y ejecuta; cada vez que cambia un `.cfv` de la carpeta del archivo
(o de sus subcarpetas) o el `cforge.toml`, detiene el programa si sigue
corriendo, recompila y lo vuelve a ejecutar. Un error al compilar se muestra
y se espera el próximo cambio. Ctrl+C termina todo, también el programa.

Para tus programas hay tres funciones nuevas en la biblioteca:
`programa_lanzar(programa, argumentos)` (devuelve el proceso sin esperarlo),
`programa_estado(proceso)` (`nulo` mientras corre; si no, su código) y
`programa_detener(proceso)`. Y `ejecutar_programa(programa, argumentos)`, que
espera y devuelve el código de salida.

## Dependencias del proyecto

Funcionan dentro de un proyecto (con `cforge.toml`):

| Orden | Qué hace |
|---|---|
| `cforge desactualizados` (`outdated`) | Por cada dependencia: la versión en uso, la más nueva que entra en su rango (`^1.2`, `~1.2`) y la última publicada; marca con `←` las que tienen una más nueva. |
| `cforge sin-usar` (`unused`) | Las dependencias de `cforge.toml` que ningún `.cfv` del proyecto importa. Sale con código 1 si hay alguna, para usarlo en CI. `--quitar` (`--remove`) las quita. |
| `cforge licencias` (`licenses`) | La licencia de cada dependencia: la que declara su `cforge.toml` (`licencia = "MIT"`) o la de su archivo `LICENSE`/`COPYING` (MIT, Apache-2.0, BSD, GPL, LGPL, AGPL, MPL, ISC, Unlicense, Zlib). Con `--permitidas "MIT, Apache-2.0"`, o `[licencias] permitidas = "…"` en `cforge.toml`, sale con código 1 si alguna no está en la lista. |
| `cforge cache` (`cache`) | La caché que comparten todos tus proyectos (`~/.cforge`, o `CFORGE_HOME`): cada versión de cada paquete se baja una sola vez. `cforge cache limpiar [paquetes\|scripts\|indices\|todo]` la borra; se vuelve a bajar cuando haga falta. |

C-Forge no tiene una carpeta de compilación por proyecto (como `target/` de
Rust): compila el programa completo en alrededor de un segundo, así que lo
único que se comparte es lo descargado.

## Proyecto: plantillas, ejemplos y limpieza (6.29)

```sh
cforge nuevo saludo --lib        # biblioteca: saludo.cfv, tests/prueba.cfv y ejemplos/uso.cfv
cforge run --example uso         # ejecuta ejemplos/uso.cfv (o examples/); sin nombre, los lista
cforge build --example uso       # lo compila
cforge limpiar [--simular]       # borra lo que dejó cforge build (clean [--dry-run])
cforge doc saludo.cfv --open     # documentación HTML, abierta en el navegador (--abrir)
```

`limpiar` borra, junto a cada `.cfv` del proyecto, de `ejemplos/`,
`examples/` y `tests/`, los archivos `nombre`, `nombre.exe`, `nombre.wasm`,
`nombre.mjs` y `nombre.d.ts`. Nunca carpetas, fuentes ni `cforge.lock`.
La caché de paquetes es aparte: `cforge cache limpiar`.

## Dependencias por ruta, `--locked` y `--offline` (6.29)

```sh
cforge add ruta:../saludo              # un paquete de esta máquina (también path:)
cforge add ruta:../saludo --como s     # con otro nombre
```

En `cforge.toml` queda `saludo = "ruta:../saludo"`, relativa al proyecto.
No se copia ni se descarga nada: se lee de su carpeta cada vez. Un paquete
descargado no puede declarar dependencias por ruta.

| Opción | Qué hace |
|---|---|
| `--locked` (`--bloqueado`) | `cforge.lock` no se toca. Si falta una dependencia o habría que cambiarlo, es un error. |
| `--offline` (`--sin-red`) | No se usa la red. Si un paquete no está en la caché, o un rango no está resuelto en el lock, es un error. |
| `--frozen` | Las dos. |

Valen en `install`, `build`, `run`, `check` y `test` (antes del archivo).

## `cforge arbol` (`tree`) y `cforge metadatos` (`metadata`)

```sh
cforge arbol            # árbol de dependencias (--ascii: sin dibujos Unicode)
cforge metadatos        # el proyecto y sus dependencias en JSON
```

Ninguna descarga nada. En el árbol, `(*)` marca una dependencia que ya
salió más arriba. El JSON de `metadatos` (`"formato": 1`) trae `paquete`
(nombre, versión, tipo, raíz, manifiesto, principal, candado y
dependencias), `ejemplos` y `paquetes`: por cada dependencia, directa o no,
su alias, especificación, origen (`git`, `registro` o `ruta`), directorio,
archivo principal, commit, SHA-256, versión elegida, si está descargada y
sus propias dependencias.

## `cforge peso` (`bloat`)

```sh
cforge peso principal.cfv --release      # o sin --release; --todo: todas las funciones
```

Compila (sin escribir el ejecutable) y muestra cuánto código aporta cada
archivo (el runtime de C-Forge, cada módulo de la stdlib y los tuyos) y las
20 funciones más grandes, con su tamaño y su porcentaje. Con `--release` es
el código que de verdad queda; sin `--release` incluye todo el runtime.

## `cforge asm`

```sh
cforge asm principal.cfv                       # las funciones del programa
cforge asm principal.cfv sumar --release       # una función, como queda en --release
cforge asm principal.cfv sumar --target linux-arm64
```

Compila sin escribir el ejecutable y desensambla el código de las funciones
nombradas (o de todas las del programa) con la stdlib `desarma`: x86-64 en
sintaxis Intel y ARM64; RISC-V se muestra en palabras de 32 bits. Cada
`call`/`bl` a otra función lleva su nombre al lado. Desensambla todo el
código x86-64 que genera el compilador; en ARM64 quedan como `.word` algunas
instrucciones vectoriales NEON del módulo SIMD.

## `cforge explicar` (`explain`)

```sh
cforge explicar E0027        # también: e27, 27
cforge explicar --lista
```

Los errores frecuentes del compilador terminan con
`= más información: cforge explicar E00NN`. La explicación trae un ejemplo
que falla y su arreglo. Los códigos son estables: uno nuevo se agrega al
final y uno existente no cambia de significado. El modo del editor
(`cforge check --diagnosticos`) no lleva el código.

## `cforge expandir` (`expand`)

```sh
cforge expandir principal.cfv
```

Muestra el programa como lo ve el compilador antes de generar código: cada
`comptime(…)` reemplazado por su valor, el código escrito en inglés pasado
al dialecto en español (el que compila) y los alias de módulos
(`importar "json" como j` → `json_serializar`) resueltos. Muestra solo los
archivos del programa, sin runtime ni stdlib, y sin comentarios. Lo que
imprime se puede guardar y compilar: corre igual que el original.

Todavía no muestra cómo se bajan los genéricos, `async` ni `coincidir` (eso
ocurre al generar el código, no en el texto del programa).

## `cforge auditar` (`audit`)

```sh
cforge auditar                          # en la carpeta del proyecto (lee cforge.lock)
cforge auditar --ignorar CFSA-2026-0001
cforge auditar --sin-red                # con la última base verificada
```

Compara cada dependencia del `cforge.lock` (paquete y versión) con la base
de avisos de seguridad de C-Forge. La base va firmada con la misma llave de
los releases (RSA-4096, SHA-256): si la firma no es válida, no se usa. La
última base verificada queda en `~/.cforge/avisos` y se vuelve a verificar
cada vez que se usa. Sale con 0 si no hay dependencias afectadas, 1 si hay
alguna y 2 si no se pudo auditar.

Los avisos se agregan a `registry/avisos.json` con un pull request; al
llegar a `main`, `.github/workflows/avisos.yml` los firma y los publica.

## `cforge migrar --revisar` (`migrate --check`)

Dice qué hay que cambiar en un programa para el modelo de propiedad de la
6.30, sin tocar ningún archivo:

```sh
cforge migrar --revisar              # el proyecto de esta carpeta
cforge migrar --revisar src/ --detalle
cforge migrar --revisar app.cfv --json
```

Corre el revisor de préstamos juntando todos los errores y prueba los
arreglos en una copia temporal, por vueltas. Separa lo **automático** (el
compilador sabe el arreglo: `&mut`, `mover` o `copiar`) de lo que hay que
ver **a mano**, y cuenta los valores que trata como dueños por no saber
su tipo. Sale con 0 si no hay nada que cambiar, 1 si solo hay cambios
automáticos y 2 si hay algo a mano o un archivo no compila. Escribir los
cambios (`cforge migrar`) llega en la 6.30. Guía:
[`migrar-a-7.md`](migrar-a-7.md).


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
`proceso_lanzar(programa, argumentos)` (devuelve el proceso sin esperarlo),
`proceso_estado(proceso)` (`nulo` mientras corre; si no, su código) y
`proceso_detener(proceso)`. Y `ejecutar_programa(programa, argumentos)`, que
espera y devuelve el código de salida.

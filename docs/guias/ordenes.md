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

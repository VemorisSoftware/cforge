# Usar el VPS como runner de los trabajos de Linux

Instrucciones para conectar el VPS como runner propio de GitHub Actions.
**No está conectado: estos pasos los haces tú.** Regla de seguridad: el VPS
solo corre código de ramas del propio repositorio y de `main`, **nunca** de
pull requests de forks. (English summary at the end.)

## Por qué con cuidado

El repositorio es público. Un runner propio ejecuta lo que diga el workflow
de la rama que se prueba: si aceptara un PR de un fork, cualquiera podría
correr código en tu VPS. Por eso van tres barreras a la vez, no una.

## 1. En GitHub (una vez)

1. **Settings → Actions → General → Fork pull request workflows:** elegir
   *Require approval for all external contributors*.
2. **Settings → Actions → Runner groups** (organización VemorisSoftware):
   crear el grupo `vps-linux`, con acceso solo al repositorio `cforge` y
   **sin** marcar *Allow public repositories* para otros repos.
3. **Settings → Secrets and variables → Actions → Variables:** crear la
   variable `RUNNER_LINUX` **vacía por ahora**. Cuando el runner esté listo,
   su valor será `vps-linux`. Borrarla o vaciarla devuelve todo a los
   runners de GitHub sin tocar el código.

## 2. En el VPS

```sh
# Usuario propio, sin sudo y sin acceso a tus otros proyectos del VPS
sudo useradd --create-home --shell /bin/bash runner-cforge
sudo -iu runner-cforge

# Lo que usa el gate de Linux
#   (como root, antes)  apt-get install -y build-essential git curl nodejs sqlite3 libsqlite3-dev qemu-user gcc-aarch64-linux-gnu gcc-riscv64-linux-gnu

mkdir actions-runner && cd actions-runner
# La URL y el token salen de: Settings → Actions → Runners → New self-hosted runner.
# El token dura una hora y es un secreto: se pega en la terminal del VPS, no en un chat ni en el repo.
curl -o runner.tar.gz -L "URL_QUE_MUESTRA_GITHUB"
tar xzf runner.tar.gz
./config.sh --url https://github.com/VemorisSoftware/cforge --token "TOKEN_DE_UNA_HORA" \
    --runnergroup vps-linux --labels vps-linux --name vps-cforge --ephemeral --unattended
```

`--ephemeral` hace que el runner atienda **un** trabajo y se dé de baja: cada
trabajo empieza limpio. Para que vuelva a registrarse solo, se lanza desde un
servicio que repite `config.sh` + `run.sh` (necesita un token nuevo cada vez:
lo más simple es un token de acceso de la organización con el permiso
*Self-hosted runners: write*, guardado solo en el VPS, en un archivo con
permisos `600` del usuario `runner-cforge`). Si prefieres empezar simple:
sin `--ephemeral` y `sudo ./svc.sh install runner-cforge && sudo ./svc.sh start`,
borrando `_work/` cada noche con cron.

Límites recomendados para el servicio (systemd): `MemoryMax=12G`,
`CPUQuota=600%`, `TasksMax=8192`, `NoNewPrivileges=yes`, `ProtectHome=tmpfs`.

## 3. En los workflows (el cambio que activa el VPS)

En los trabajos de Linux (`linux` de `ci.yml`, las compilaciones cruzadas,
`herramientas.yml`), cambiar `runs-on: ubuntu-latest` por:

```yaml
runs-on: ${{ (github.event_name != 'pull_request' || github.event.pull_request.head.repo.full_name == github.repository) && vars.RUNNER_LINUX || 'ubuntu-latest' }}
```

- PR de un fork → `ubuntu-latest` (runner de GitHub), siempre.
- Rama propia, `main` o `workflow_dispatch` → el VPS, si `RUNNER_LINUX`
  tiene valor; si está vacía, `ubuntu-latest`.

Los trabajos de `release.yml` (los que firman y publican) **se quedan en los
runners de GitHub**: la atestación de procedencia vale más si no sale de una
máquina propia.

## 4. Comprobar antes de confiar

1. Con `RUNNER_LINUX` vacía: nada cambia.
2. Poner `RUNNER_LINUX=vps-linux` y lanzar solo Linux:
   `gh api -X POST repos/VemorisSoftware/cforge/actions/workflows/ci.yml/dispatches -f ref=main -f 'inputs[plataforma]=linux-x64'`.
   En el registro del trabajo debe decir `Runner name: vps-cforge`.
3. Abrir un PR de prueba desde un fork: debe pedir aprobación y, aprobado,
   correr en `ubuntu-latest` (mirar "Runner name" en el registro).
4. Comparar el tiempo del trabajo `Linux x64 (release-check…)` antes y
   después. El gate reparte las comprobaciones entre los núcleos
   (`make release-check`), así que con 8 núcleos debería bajar bastante;
   **sin medir** hasta que lo conectes.

## English summary

Not connected; the owner does it. Three barriers: (1) GitHub requires
approval for all external contributors' workflows; (2) a runner group
`vps-linux` limited to this repository; (3) `runs-on` picks the VPS only
when the event is not a pull request from a fork and the repository
variable `RUNNER_LINUX` is set — otherwise `ubuntu-latest`. The runner runs
as an unprivileged user, ideally `--ephemeral`. Release and signing jobs
stay on GitHub-hosted runners. Registration tokens are secrets: typed on
the VPS only, never in a chat or in the repository.

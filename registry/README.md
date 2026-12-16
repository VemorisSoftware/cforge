# Registro de paquetes C-Forge (formato 2)

**Estado: vacío.** Todavía no hay paquetes revisados y firmados, ni
publicadores con clave aprobada. `pkg.c-forge.org` aún no está alojado.
El índice no lleva contadores de descargas: no existe un contador real.

## Cómo publica un paquete un autor

```sh
cforge pkg keygen mi-clave.pem          # una vez; la clave privada nunca se publica
cforge pkg build                        # <nombre>-<versión>.tar.gz reproducible (lee cforge.toml)
cforge pkg sign saludos-1.0.0.tar.gz mi-clave.pem saludos 1.0.0 \
    --url https://github.com/usuario/saludos/releases/download/v1.0.0/saludos-1.0.0.tar.gz
```

El autor sube el `.tar.gz` a esa URL (por ejemplo, un release de GitHub) y
abre un pull request que agrega la entrada que imprime `sign` (también queda
en `saludos-1.0.0.tar.gz.firma.json`). La revisión del pull request es la
aprobación: se revisa el código del paquete, la identidad de GitHub del
publicador y que su `key_id` sea suya.

## Formato

```json
{
  "format": 2,
  "publishers": {
    "usuario": {
      "nombre": "Nombre visible",
      "github": "usuario",
      "estado": "active",
      "claves": { "<key_id>": "<clave pública Ed25519, 64 hex>" }
    }
  },
  "revocations": [
    { "key_id": "<key_id>" },
    { "paquete": "saludos", "version": "1.0.0" }
  ],
  "packages": {
    "saludos": {
      "descripcion": "…",
      "publisher": "usuario",
      "licencia": "…",
      "versiones": {
        "1.0.0": {
          "url": "https://…/saludos-1.0.0.tar.gz",
          "sha256": "<64 hex>",
          "key_id": "<16 hex>",
          "clave_publica": "<64 hex>",
          "firma": "<128 hex>"
        }
      }
    }
  }
}
```

- `key_id` = primeros 16 hex del SHA-256 de la clave pública (32 bytes).
- Mensaje firmado: `"cforge-pkg/2\n" + nombre + "\n" + versión + "\n" + sha256 + "\n"`.
- La clave privada es PKCS#8 estándar (OpenSSL la lee).

## Lo que verifica `cforge install nombre[@versión]`

Antes de extraer: formato 2, URL `https://`, publicador `active` que autoriza
ese `key_id` con esa clave, nada revocado, archivo de hasta 32 MiB, SHA-256
exacto y firma Ed25519 válida. Al extraer: solo archivos regulares con rutas
internas seguras (sin `..` ni absolutas), hasta 128 MiB, y el `cforge.toml`
del paquete debe declarar el mismo nombre y versión. Nada del paquete se
ejecuta al instalar. El proyecto guarda `pkg:nombre@versión` en `cforge.toml`
y el SHA-256 del árbol en `cforge.lock`.

El índice se lee de `CFORGE_INDICE` (ruta local o URL `https`), por defecto
`https://pkg.c-forge.org/index.json`. Si está definido `CFORGE_REGISTRO`,
`cforge install nombre` usa en cambio el registro por tags de GitHub
(`herramientas/registro`, sin firmas).

Prueba de punta a punta: `tests/paquetes/firmados.sh` (HTTPS real con una CA
de prueba, 10 rechazos: firma, hash, clave no autorizada, publicador
inactivo, revocación, http, campos faltantes, el índice antiguo y rutas
inseguras).

## Avisos de seguridad (`avisos.json`)

`cforge auditar` usa `registry/avisos.json`, firmado por
`.github/workflows/avisos.yml` con la llave de los releases y publicado en el
release preliminar `avisos`. Cada aviso:

```json
{"id": "CFSA-2026-0001", "paquete": "usuario/repo", "vulnerables": ">=1.0.0, <1.2.0",
 "corregida": "1.2.0", "gravedad": "baja|media|alta|crítica",
 "titulo": "…", "titulo_en": "…", "url": "https://…"}
```

`vulnerables` es una lista de condiciones separadas por comas (`<`, `<=`,
`>`, `>=`, `=`) o `*` para todas las versiones.

# Cómo publicar tu paquete

Un paquete de C-Forge es una carpeta con un `cforge.toml` y su código. Esta
guía va de cero a un paquete instalable con `cforge install`. (English:
[publish-package.en.md](publish-package.en.md).) Hay dos paquetes de ejemplo
completos en [`registry/ejemplos/`](../../registry/ejemplos): `saludos` y
`tabla-texto`.

## 1. Crea el paquete

```sh
cforge nuevo saludos
cd saludos
```

`cforge.toml`:

```toml
[paquete]
nombre = "saludos"
version = "1.0.0"
principal = "saludos.cfv"
descripcion = "Saludos según la hora y el idioma"
licencia = "MIT"

[dependencias]
```

- **nombre:** minúsculas, números y guiones. Es lo que se escribe en
  `cforge install`.
- **principal:** el archivo que se importa. Quien use el paquete escribe
  `importar "saludos"` (el nombre del archivo, sin `.cfv`).
- **version:** tres números (`1.0.0`). Sube el primero si rompes algo que
  antes funcionaba.

## 2. Escribe el código pensando en quien lo usa

```cfv
/// Saludo para `nombre` según la hora (0 a 23). `idioma`: "es" o "en".
funcion saludo(nombre, hora, idioma = "es") {
    si (hora < 0 o hora > 23) { lanzar "saludos: la hora va de 0 a 23" }
    …
}
```

- Los comentarios `///` son la documentación: `cforge doc .` la genera.
- Las funciones que empiezan con `_` son privadas.
- Los nombres de un paquete viven junto a los del programa que lo importa:
  usa un prefijo propio en lo que no sea obvio (`saludo_…`, `tabla_…`).
- Los errores, con el nombre del paquete adelante y diciendo qué hacer.

## 3. Pruébalo y revísalo

```sh
cforge test prueba.cfv      # tus pruebas con afirmar(…)
cforge revisar .            # el linter: variables sin usar, capturar vacío…
```

## 4. Empaqueta y firma

```sh
cforge pkg keygen mi-clave.pem     # una sola vez
cforge pkg build                   # saludos-1.0.0.tar.gz (reproducible)
cforge pkg sign saludos-1.0.0.tar.gz mi-clave.pem saludos 1.0.0 \
    --url https://github.com/usuario/saludos/releases/download/v1.0.0/saludos-1.0.0.tar.gz
```

`mi-clave.pem` es tu clave privada: **no se sube a ningún lado**. Guárdala
fuera del repositorio (`.gitignore`) y haz una copia: sin ella no puedes
publicar versiones nuevas con la misma identidad.

`cforge pkg build` da siempre el mismo archivo para el mismo contenido, así
que cualquiera puede comprobar el `sha256` que imprime.

## 5. Publica

1. Crea el tag y el release en GitHub (`v1.0.0`) y sube ahí el `.tar.gz`,
   en la misma URL que le diste a `sign`.
2. Abre un pull request en `VemorisSoftware/cforge` que agregue a
   `registry/index.json` la entrada que imprimió `sign` (también queda en
   `saludos-1.0.0.tar.gz.firma.json`). La primera vez agrega también tu
   publicador (`publishers`) con tu usuario de GitHub y tu clave pública.
3. La revisión del pull request es la aprobación: se mira el código del
   paquete, que el usuario de GitHub sea el tuyo y que la clave sea tuya.

Cuando se fusiona, cualquiera lo instala:

```sh
cforge install saludos@1.0.0
```

`cforge install` comprueba el SHA-256 y la firma Ed25519 antes de extraer
nada. Detalles del formato: [`registry/README.md`](../../registry/README.md).

## Versiones nuevas y retiros

- Una versión publicada no se cambia: se publica otra (`1.0.1`).
- Si se filtra tu clave, avisa: se agrega a `revocations` y las firmas
  hechas con ella dejan de valer.

## Estado, sin adornos

El registro firmado todavía está **vacío** y `pkg.c-forge.org` no está
alojado: hoy el índice es `registry/index.json` de este repositorio. Los
paquetes de `registry/ejemplos/` están listos para empaquetar, pero no
están publicados (falta firmarlos con una clave de publicador aprobada).

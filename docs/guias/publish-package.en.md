# How to publish your package

A C-Forge package is a folder with a `cforge.toml` and its code. This guide
goes from zero to a package installable with `cforge install`. (Español:
[publicar-paquete.md](publicar-paquete.md).) Two complete example packages
live in [`registry/ejemplos/`](../../registry/ejemplos): `saludos` and
`tabla-texto`.

## 1. Create the package

```sh
cforge new saludos
cd saludos
```

`cforge.toml`:

```toml
[paquete]
nombre = "saludos"
version = "1.0.0"
principal = "saludos.cfv"
descripcion = "Greetings by time of day and language"
licencia = "MIT"

[dependencias]
```

- **nombre** (name): lowercase letters, digits and dashes. It is what you
  type in `cforge install`.
- **principal** (main): the file that gets imported. Users write
  `importar "saludos"` (the file name, without `.cfv`).
- **version:** three numbers (`1.0.0`). Bump the first one when you break
  something that used to work.

## 2. Write the code with its users in mind

```cfv
/// Greeting for `nombre` by hour (0 to 23). `idioma`: "es" or "en".
funcion saludo(nombre, hora, idioma = "es") {
    si (hora < 0 o hora > 23) { lanzar "saludos: la hora va de 0 a 23" }
    …
}
```

- `///` comments are the documentation: `cforge doc .` generates it.
- Functions starting with `_` are private.
- A package's names live next to those of the program that imports it: use
  your own prefix where it is not obvious (`saludo_…`, `tabla_…`).
- Errors start with the package name and say what to do.

## 3. Test it and lint it

```sh
cforge test prueba.cfv           # your tests with afirmar(…)
cforge lint . --lang en          # the linter: unused variables, empty catch…
```

## 4. Build and sign

```sh
cforge pkg keygen my-key.pem       # once
cforge pkg build                   # saludos-1.0.0.tar.gz (reproducible)
cforge pkg sign saludos-1.0.0.tar.gz my-key.pem saludos 1.0.0 \
    --url https://github.com/user/saludos/releases/download/v1.0.0/saludos-1.0.0.tar.gz
```

`my-key.pem` is your private key: **never upload it anywhere**. Keep it
outside the repository (`.gitignore`) and make a backup: without it you
cannot publish new versions under the same identity.

`cforge pkg build` always produces the same file for the same content, so
anyone can check the `sha256` it prints.

## 5. Publish

1. Create the tag and the GitHub release (`v1.0.0`) and upload the
   `.tar.gz` there, at the same URL you gave to `sign`.
2. Open a pull request on `VemorisSoftware/cforge` adding to
   `registry/index.json` the entry printed by `sign` (it is also saved in
   `saludos-1.0.0.tar.gz.firma.json`). The first time, also add your
   publisher (`publishers`) with your GitHub user and your public key.
3. The pull request review is the approval: the package code, that the
   GitHub user is yours, and that the key is yours.

Once merged, anyone installs it:

```sh
cforge install saludos@1.0.0
```

`cforge install` checks the SHA-256 and the Ed25519 signature before
extracting anything. Format details: [`registry/README.md`](../../registry/README.md).

## New versions and revocations

- A published version never changes: publish another one (`1.0.1`).
- If your key leaks, tell us: it goes into `revocations` and signatures made
  with it stop being valid.

## Status, plainly

The signed registry is still **empty** and `pkg.c-forge.org` is not hosted:
today the index is `registry/index.json` in this repository. The packages in
`registry/ejemplos/` are ready to build, but they are not published (they
still need to be signed with an approved publisher key).

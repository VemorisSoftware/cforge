# Cómo se publica una versión

English below.

## La versión actual (main)

Se publica sola: al fusionar en `main` un cambio de `VERSION` en el
`Makefile`, `release.yml` espera al CI, compila y verifica en las 6
plataformas, crea la etiqueta y el release (con la marca Latest) y deja en
`main` el commit «Web y README: C-Forge X.Y.Z publicada».

No publica si falta `docs/fuzz/X.Y.Z.md` con 0 fallas, si el CI no está en
verde o si falla la instalación encima de la versión anterior.

## Versiones de mantenimiento (la versión menor anterior)

Van en una rama `trabajo/mantenimiento-X.Y` (el CI corre en cada push a
`trabajo/**`) y se publican subiendo la etiqueta sobre el commit ya
verificado:

```sh
git fetch origin
git tag -a v6.27.4 -m "C-Forge 6.27.4" <commit> && git push origin v6.27.4
```

- El `release.yml` de esa rama publica **sin la marca Latest** y **no toca
  la web ni el README**: los instaladores siguen entregando la versión
  actual. La extensión de VS Code tampoco se publica para una versión
  anterior a la actual.
- **Se pueden subir varias etiquetas seguidas.** Cada etiqueta tiene su
  propia fila de publicación y ninguna cancela a otra. Lo único que va en
  serie entre publicaciones es el trabajo que escribe en `main` (la web y el
  README), que las de mantenimiento no ejecutan.
- Esto vale desde el 22 de diciembre de 2026, también en
  `trabajo/mantenimiento-6.27`. Antes había una sola fila para todo y GitHub
  cancelaba la publicación que estaba en espera al llegar otra etiqueta.

---

# How a version is published

**Current version (main).** Published automatically: merging a `VERSION`
change in the `Makefile` into `main` makes `release.yml` wait for CI, build
and verify on the 6 platforms, create the tag and the release (marked
Latest) and leave the "Web y README" commit on `main`. It does not publish
without `docs/fuzz/X.Y.Z.md` showing 0 failures, with CI not green, or if
installing over the previous version fails.

**Maintenance versions (the previous minor).** They live on a
`trabajo/mantenimiento-X.Y` branch and are published by pushing the tag on
the verified commit. That branch's `release.yml` publishes **without the
Latest mark** and **does not touch the website or the README**. **Several
tags can be pushed in a row:** each tag has its own release queue and none
cancels another; only the job that writes to `main` runs in series. This
holds since 22 December 2026, on `trabajo/mantenimiento-6.27` too.

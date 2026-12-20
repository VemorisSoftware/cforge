# Pruebas del revisor de préstamos (C-Forge 7.0)

(English below.)

Casos de [`docs/PROPIEDAD.md`](../../docs/PROPIEDAD.md). Corren con
`sh tests/propiedad/prueba.sh` (o `make propiedad-check`, que está en el
gate) con `--propiedad`, la vista previa de la 6.27.

- `compila/`: tienen que compilar; si traen `// salida:`, la salida tiene que
  ser esa, línea por línea.
- `falla/`: tienen que fallar con el código, en la línea y con el mensaje de
  la cabecera, en español (`// es:`) y en inglés (`// en:`, con
  `CFORGE_IDIOMA=en`). El mensaje es el principio del error; el «arreglo»
  y la flecha no se comparan.
- Las decisiones de §14 se tomaron el 17 de diciembre de 2026 (2A, 3A, 4A,
  5B y E0043); los casos que dependían de ellas ya están en `compila/` o en
  `falla/`.

- `tolerante/` (6.28): fallan con su mensaje, porque lo de tipo desconocido
  se trata como un dueño (`PROPIEDAD.md` §9); con `--tolerante` (o
  `CFORGE_PROPIEDAD_ESTRICTO=0`) no se sigue, como en la 6.27, y dan su
  `// salida:`.
- `todos/` (6.28): con `--todos` el revisor no para en el primer error.
  `// errores:` dice cuántos tienen que salir y cada `// arreglo:` es una
  línea `archivo:línea:columna<TAB>texto` que tiene que venir con ellos.
- **La stdlib** (6.28): `herramientas/propiedad/portar_stdlib.py --comprobar`
  corre el revisor sobre los 486 módulos. Los del núcleo tienen que pasar
  completos y los de `stdlib_pendientes.txt` no pueden dar más errores que
  los anotados. `CFORGE_PROPIEDAD_SIN_STDLIB=1` se salta este paso.
- Para ver dónde está cada valor que el revisor no pudo seguir:
  `CFORGE_PROPIEDAD_CUENTA=2 cforge check --propiedad archivo.cfv`.

Cada caso es el código y, después de `// ---`, lo que se espera:

```cfv
sea a = [1, 2, 3]
sea b = a
mostrar(a)
// ---
// caso: Usar una lista después de moverla.
// espera: E0026            (o «compila»)
// línea: 3
// es: «a» ya no tiene su valor: se movió a «b» en la línea 2
// en: «a» no longer has its value: it was moved to «b» on line 2
// salida: …                (una por línea; solo en compila/)
```

## English

Borrow-checker cases for C-Forge 7.0. `compila/` must compile (and print
`// salida:` if given), `falla/` must fail with the code, line and message
in Spanish and English. Run `sh tests/propiedad/prueba.sh` (or `make propiedad-check`, part of the
gate); the cases run with `--propiedad`, the 6.27 preview. Since 6.28:
`tolerante/` (fails by default, since unknown-typed values are owners; runs with `--tolerante`), `todos/` (`--todos` reports every
error with its fix) and the stdlib check (the core must pass; the modules in
`stdlib_pendientes.txt` may not get worse).

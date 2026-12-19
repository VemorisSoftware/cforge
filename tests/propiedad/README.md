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
gate); the cases run with `--propiedad`, the 6.27 preview.
